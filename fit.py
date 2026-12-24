import numpy as np

d = np.loadtxt("iv.txt", skiprows=1)
v = d[:, 0]
mask = v >= 0.9

for name, i in [("NMOS", d[:, 1]), ("PMOS", d[:, 2])]:
    m, b = np.polyfit(v[mask], np.sqrt(i[mask]), 1)
    print(f"{name}: VTH = {-b/m:.3f} V   BETA = {2*m*m*1e6:.1f} uA/V^2")
