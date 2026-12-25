import sys, os

N = int(sys.argv[1])
home = os.environ["HOME"]
lines = [
    f"{N}-stage ring oscillator, SKY130 reference",
    f".lib {home}/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt",
    "Vdd vdd 0 1.8",
    "",
]
for i in range(1, N + 1):
    inp = f"n{N}" if i == 1 else f"n{i-1}"
    out = f"n{i}"
    lines.append(f"XP{i} {out} {inp} vdd vdd sky130_fd_pr__pfet_01v8 w=2 l=0.15")
    lines.append(f"XN{i} {out} {inp} 0 0 sky130_fd_pr__nfet_01v8 w=1 l=0.15")
    lines.append(f"C{i} {out} 0 5f")
    lines.append("")

ic = " ".join([f"v(n{i})={'1.8' if i % 2 == 0 else '0'}" for i in range(1, N + 1)])
lines += [
    f".ic {ic}",
    ".control",
    "tran 1p 20n 0 1p uic",
    "meas tran period trig v(n1) val=0.9 rise=2 targ v(n1) val=0.9 rise=3",
    "let freq = 1/period",
    "print freq",
    "quit",
    ".endc",
    ".end",
]
with open(f"ring_sky130_{N}.spice", "w") as f:
    f.write("\n".join(lines) + "\n")
