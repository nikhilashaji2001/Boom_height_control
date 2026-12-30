# Spray boom height control

A field sprayer carries a wide boom that should stay 50 cm above the crop. On
uneven ground that is hard. This project designs a controller for the boom height
in MATLAB, rebuilds it as a Simulink model and then runs it with all values
travelling over a virtual CAN bus.

![Boom height on the test field, fixed and with controller](docs/result.png)

## How it works

```
ground + noise -> height sensor -> filter -> controller -> speed limit -> cylinder -> boom
                        |  CAN: BoomHeight (288)     |  CAN: BoomCommand (289)
```

| Part | Folder | What it does |
|---|---|---|
| MATLAB | `matlab/` | simulates the boom, chooses filter and gain, tests the result |
| Simulink | `matlab/build_simulink_model.m` | builds the same system from blocks and compares it with the script |
| CAN | `can_bus/` | sends sensor values and commands as CAN frames, described in `boom.dbc` |

The filter and gain are chosen on one field and tested on another. The gain is
limited by a rule: the speed command may change by at most 2 cm/s per step on
average, so that the cylinder does not shake.

## Results on the test field

| Case | RMS height error | Worst error |
|---|---|---|
| Fixed boom | 8.08 cm | 16.86 cm |
| With controller | 1.99 cm | 8.70 cm |
| Controller over CAN | 1.99 cm | 8.70 cm |
| Sensor silent for 2 s, with timeout | 2.37 cm | 9.15 cm |
| Sensor silent for 2 s, no timeout | 2.53 cm | 14.40 cm |

- Without the filter the height error would be smaller (1.66 cm), but the command
  would change about six times as much per step.
- If three messages in a row are missing, the controller stops the cylinder.

## Limits

- Everything is simulated: ground, sensor noise, cylinder and CAN bus. The numbers
  describe this model and not a real sprayer.
- The CAN bus is a software bus. No CAN hardware was used.
- The table comes from GNU Octave, which runs the same `.m` files, and from Python.
  The Simulink model has not been run yet.

## Run it

MATLAB and Simulink, in the `matlab` folder:

```
run_boom                % fixed boom against controller
tune_boom               % how filter and gain were chosen
build_simulink_model    % builds and runs the Simulink model
```

CAN, with Python:

```
pip install -r requirements.txt
python can_bus/boom_can.py
python -m pytest
```

Built in December 2026 with the help of an AI assistant.
