import csv
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

with open("ring.csv") as f:
    rows = list(csv.DictReader(f))

t = [float(r["time_ns"]) * 1000 for r in rows]   # ns -> ps

fig, axes = plt.subplots(3, 1, figsize=(10, 6), sharex=True)
for ax, name in zip(axes, ["v1", "v2", "v3"]):
    ax.plot(t, [float(r[name]) for r in rows])
    ax.set_ylabel(name + " (V)")
    ax.grid(True)
axes[0].set_title("3-stage CMOS ring oscillator (RNM model)")
axes[-1].set_xlabel("Time (ps)")
plt.tight_layout()
plt.savefig("ring.png", dpi=200)
print("Saved ring.png")
