import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

stages = np.array([5, 11, 51])
t_rnm = np.array([381.78, 839.95, 3894.25])
t_sky = np.array([390.89, 860.31, 3988.71])
wall_rnm = np.array([0.01, 0.005, 0.01])   # 0.00s shown as 5 ms floor
wall_sky = np.array([9.83, 8.78, 10.63])

fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.3))

# Left: Period scaling
ax1.plot(stages, t_sky, "o-", linewidth=2, markersize=7, label="SKY130 (ngspice)")
ax1.plot(stages, t_rnm, "s--", linewidth=1.8, markersize=6, label="RNM (Verilator)")
ax1.set_xlabel("Ring Oscillator Stages (N)")
ax1.set_ylabel("Oscillation Period (ps)")
ax1.set_title("Period Scaling (~2.4% Error, N = 5, 11, 51)")
ax1.set_xticks(stages)
ax1.grid(True, linestyle=":", alpha=0.7)
ax1.legend()

# Right: Runtime comparison (log scale)
x = np.arange(len(stages))
w = 0.35
ax2.bar(x - w/2, wall_sky, w, label="SKY130 (ngspice)")
ax2.bar(x + w/2, wall_rnm, w, label="RNM (Verilator)")
ax2.set_yscale("log")
ax2.set_xticks(x)
ax2.set_xticklabels([f"N={n}" for n in stages])
ax2.set_ylabel("Wall-Clock Runtime (s, log scale)")
ax2.set_title("End-to-End Runtime (excl. Verilator build)")
ax2.grid(True, axis="y", linestyle=":", alpha=0.7)
ax2.legend()

plt.tight_layout()
plt.savefig("benchmark_scaling.png", dpi=200)
print("Saved benchmark_scaling.png")
