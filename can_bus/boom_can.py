"""Run the boom controller with every value travelling over a virtual CAN bus.

The bus is software only. Two nodes share it: the machine (sensor and cylinder)
and the controller. Run this file to see the results.
"""
import csv
from pathlib import Path

import can
import cantools

HERE = Path(__file__).parent
DBC = cantools.database.load_file(HERE / "boom.dbc")
TS, MAX_SPEED, LAG, A, KP = 0.05, 0.40, 0.25, 0.20, 5.0  # as in boom_settings.m
TIMEOUT_STEPS = 3  # stop the cylinder after 3 missing messages (0.15 s)


def send(bus, name, values):
    message = DBC.get_message_by_name(name)
    bus.send(can.Message(arbitration_id=message.frame_id, is_extended_id=False,
                         data=message.encode(values)))


def receive(bus, name):
    """Return the values of the next frame, or None if there is no frame."""
    frame = bus.recv(timeout=0)
    if frame is None or frame.arbitration_id != DBC.get_message_by_name(name).frame_id:
        return None
    return DBC.decode_message(frame.arbitration_id, frame.data)


class Controller:
    def __init__(self, bus, use_timeout=True):
        self.bus, self.use_timeout = bus, use_timeout
        self.filtered = self.command = 0.0
        self.missing = self.counter = 0

    def step(self):
        values = receive(self.bus, "BoomHeight")
        if values is None:
            self.missing += 1
            if self.use_timeout and self.missing >= TIMEOUT_STEPS:
                self.command = 0.0  # safe state: hold the boom still
        else:
            self.missing = 0
            self.filtered += A * (values["HeightError"] - self.filtered)
            self.command = max(min(-KP * self.filtered, MAX_SPEED), -MAX_SPEED)
        send(self.bus, "BoomCommand", {"Speed": self.command, "Counter": self.counter})
        self.counter = (self.counter + 1) % 256


def run(field="field_test", silent=(0, 0), use_timeout=True):
    """Drive over one field. The sensor sends nothing between silent[0] and silent[1] s."""
    with open(HERE.parent / "data" / f"{field}.csv") as file:
        rows = [{k: float(v) for k, v in row.items()} for row in csv.DictReader(file)]
    errors, position, speed = [], 0.0, 0.0
    with can.Bus("boom", interface="virtual") as machine, \
            can.Bus("boom", interface="virtual") as control:
        controller = Controller(control, use_timeout)
        for k, row in enumerate(rows):
            error = position - row["ground_m"]
            errors.append(error)
            if not silent[0] <= row["time_s"] < silent[1]:
                send(machine, "BoomHeight",
                     {"HeightError": error + row["noise_m"], "Counter": k % 256})
            controller.step()
            command = receive(machine, "BoomCommand")["Speed"]
            speed += LAG * (command - speed)
            position += TS * speed
    rms = 100 * (sum(e * e for e in errors) / len(errors)) ** 0.5
    return rms, 100 * max(abs(e) for e in errors)


if __name__ == "__main__":
    cases = [("All messages arrive", {}),
             ("Sensor silent for 2 s, with timeout", {"silent": (10, 12)}),
             ("Sensor silent for 2 s, no timeout", {"silent": (10, 12), "use_timeout": False})]
    for name, options in cases:
        rms, worst = run(**options)
        print(f"{name:38} RMS error {rms:5.2f} cm, worst {worst:6.2f} cm")
