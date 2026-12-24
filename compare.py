import csv
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

# Load RNM data
with open("ring.csv") as f:
    rows = list(csv.DictReader(f))
t_rnm = np.array([float(r["time_ns"]) * 1000 for r in rows])  # ps
v1_rnm = np.array([float(r["v1"]) for r in rows])

# Load SKY130 data
sky = np.loadtxt("sky130.txt", skiprows=1)
t_sky = sky[:, 0] * 1e12  # s -> ps
v1_sky = sky[:, 1]

plt.figure(figsize=(10, 4.5))
plt.plot(t_sky, v1_sky, label="SKY130 (ngspice) — 4.36 GHz", linewidth=2)
plt.plot(t_rnm, v1_rnm, "--", label="RNM (Verilator) — 4.41 GHz", linewidth=1.6)
plt.xlim(0, 1200)
plt.xlabel("Time (ps)")
plt.ylabel("v1 (V)")
plt.title("3-Stage Ring Oscillator: RNM Model vs. SKY130 Reference")
plt.grid(True)
plt.legend()
plt.tight_layout()
plt.savefig("compare.png", dpi=200)
print("Saved compare.png")
