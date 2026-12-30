import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parents[1] / "can_bus"))
from boom_can import DBC, run


def test_message_keeps_a_negative_height_error():
    data = DBC.encode_message("BoomHeight", {"HeightError": -0.123, "Counter": 7})
    values = DBC.decode_message("BoomHeight", data)
    assert round(values["HeightError"], 3) == -0.123 and values["Counter"] == 7


def test_can_result_matches_the_matlab_code():
    rms, worst = run()
    assert abs(rms - 1.99) < 0.02 and abs(worst - 8.70) < 0.1


def test_timeout_limits_the_worst_error():
    _, with_timeout = run(silent=(10, 12))
    _, without = run(silent=(10, 12), use_timeout=False)
    assert with_timeout < without
