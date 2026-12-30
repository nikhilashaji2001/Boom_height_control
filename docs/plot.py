"""Draw docs/result.png from the test field (needs matplotlib)."""
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = Path(__file__).parent
rows = list(csv.DictReader(open(HERE.parent / "data" / "field_test.csv")))
time = [float(r["time_s"]) for r in rows]


def heights(gain):  # same steps as matlab/simulate_boom.m
    position = speed = filtered = 0.0
    result = []
    for r in rows:
        error = position - float(r["ground_m"])
        result.append(50 + 100 * error)
        filtered += 0.20 * (error + float(r["noise_m"]) - filtered)
        speed += 0.25 * (max(min(-gain * filtered, 0.4), -0.4) - speed)
        position += 0.05 * speed
    return result


fig, ax = plt.subplots(figsize=(8, 3.8))
ax.axhline(50, color="#9c9c9c", lw=1)
ax.plot(time, heights(0), color="#f47230", lw=2, label="Fixed boom")
ax.plot(time, heights(5.0), color="#257de0", lw=2, label="With controller")
ax.set_xlabel("Time (s)")
ax.set_ylabel("Height above crop (cm)")
ax.set_title("The controller keeps the boom close to 50 cm (simulated field)", loc="left", pad=28)
ax.legend(loc="lower left", bbox_to_anchor=(0, 1), ncols=2, frameon=False)
ax.spines[["top", "right"]].set_visible(False)
ax.grid(axis="y", color="#e8e8e8")
ax.set_xlim(0, 60)
fig.tight_layout()
fig.savefig(HERE / "result.png", dpi=150)
