import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

dt_ps = [0.1, 0.5, 1.0, 5.0]
events = [20000, 4000, 2000, 400]
freq_ghz = [4.43, 4.42, 4.41, 4.31]
sky130_ghz = 4.36

fig, ax1 = plt.subplots(figsize=(8.5, 4.8))

# Left axis: Frequency
color1 = "#1f77b4"
ax1.set_xlabel(r"Fixed Update Interval $\Delta t$ (ps)")
ax1.set_ylabel("Oscillation Frequency (GHz)", color=color1)
l1 = ax1.plot(dt_ps, freq_ghz, "o-", color=color1, linewidth=2, markersize=7, label="RNM Frequency")
l2 = ax1.axhline(sky130_ghz, color=color1, linestyle="--", linewidth=1.3, alpha=0.7, label=f"SKY130 Ref ({sky130_ghz} GHz)")
ax1.tick_params(axis="y", labelcolor=color1)
ax1.set_ylim(4.20, 4.52)
ax1.set_xscale("log")
ax1.set_xticks(dt_ps)
ax1.get_xaxis().set_major_formatter(matplotlib.ticker.ScalarFormatter())
ax1.grid(True, which="major", linestyle=":", alpha=0.7)

# Right axis: Event Count
ax2 = ax1.twinx()
color2 = "#d62728"
ax2.set_ylabel("Scheduled Events (in 2 ns)", color=color2)
l3 = ax2.plot(dt_ps, events, "s--", color=color2, linewidth=2, markersize=7, label="Event Count")
ax2.tick_params(axis="y", labelcolor=color2)
ax2.set_yscale("log")

# Combined legend
lines = l1 + [l2] + l3
labels = [line.get_label() for line in lines]
ax1.legend(lines, labels, loc="center right")

plt.title(r"Trade-off: Frequency Accuracy vs. Event Count Across $\Delta t$")
plt.tight_layout()
plt.savefig("dt_sweep.png", dpi=200)
print("Saved dt_sweep.png")
