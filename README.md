# INNOVOLT PS02: Event-Driven NMOS & PMOS RNM Models in SystemVerilog

## 1. Overview
This repository implements parameterized, event-driven Real-Number Models (RNM) for NMOS and PMOS transistors in SystemVerilog, demonstrated in a 3-stage CMOS ring oscillator and compared against the **SkyWater SKY130 PDK** in `ngspice`.

## 2. Tools & Simulation Setup
- **Target Event-Driven Simulator:** Verilator 5.020 (`--binary --timing -Wno-fatal`)
- **Reference SPICE Simulator:** ngspice-42
- **Reference PDK:** SkyWater SKY130 (`sky130A/libs.tech/ngspice/sky130.lib.spice`, corner `tt`)
  - Devices: `sky130_fd_pr__nfet_01v8` (`w=1, l=0.15`), `sky130_fd_pr__pfet_01v8` (`w=2, l=0.15`)
- **Time Unit / Precision:** `` `timescale 1ns/1fs `` (1 ns time unit, 1 fs precision)
- **Fixed Update Interval ($\Delta t$):** `1.0 ps` (compatible with 1 fs precision)

## 3. Modelling Equations & Parameters
### Transistor Current Model (Level-1 Square Law)
For NMOS ($V_{ov} = V_{GS} - V_{th}$, $V_{DS} = V_D - V_S$):
- **Cutoff** ($V_{ov} \le 0$ or $V_{DS} \le 0$): $I_D = 0$
- **Linear/Triode** ($V_{DS} < V_{ov}$): $I_D = \beta (V_{ov} V_{DS} - \frac{1}{2} V_{DS}^2)$
- **Saturation** ($V_{DS} \ge V_{ov}$): $I_D = \frac{1}{2} \beta V_{ov}^2$

PMOS uses complementary terms ($V_{ov} = V_{SG} - |V_{th}|$, $V_{SD} = V_S - V_D$).

### Fitted Parameters (from SKY130 $I_D$-$V_G$ Sweep)
| Parameter | NMOS (`nmos_rnm.sv`) | PMOS (`pmos_rnm.sv`) |
| :--- | :--- | :--- |
| Threshold Voltage ($V_{th}$) | `0.415 V` | `0.493 V` |
| Transconductance ($\beta$) | `562.6 uA/V^2` | `495.8 uA/V^2` |

### Node Voltage Update (`node_cap.sv`)
$$v(t + \Delta t) = v(t) + \frac{(I_{PMOS} - I_{NMOS}) \cdot \Delta t}{C}$$
Clamped to `[0, 1.8] V`. Effective stage capacitance **`C = 10.5 fF`** (`5 fF` explicit load + `5.5 fF` fitted term representing device parasitics, calibrated to the SKY130 ring frequency).

## 4. Event-Control Mechanism
- A `tick` clock toggles every $\Delta t / 2$ solely to schedule periodic evaluation events (it does **not** force the oscillator).
- **Race-condition prevention:** Transistors evaluate drain currents on `posedge tick`; node capacitors integrate currents into voltages on `negedge tick`. This avoids zero-delay loops and gives one current evaluation and one voltage update per time step.

## 5. Results & Validation
### RNM vs. SKY130 (ngspice) Comparison
| Model | Period | Frequency | Error vs. SKY130 |
| :--- | :--- | :--- | :--- |
| **SKY130 Reference (ngspice)** | `229.2 ps` | `4.36 GHz` | Reference |
| **RNM (un-tuned placeholder)** | `409.0 ps` | `2.44 GHz` | -44.0% |
| **RNM (fitted $V_{th}, \beta$, C=5 fF)** | `108.8 ps` | `9.19 GHz` | +110.8% |
| **RNM (fitted + C=10.5 fF)** | **`227.0 ps`** | **`4.41 GHz`** | **`+1.1%`** |

### Fixed Time-Step ($\Delta t$) Sweep (2 ns window)
| $\Delta t$ | Time Steps | Period | Frequency |
| :--- | :--- | :--- | :--- |
| `0.1 ps` | `20,000` | `225.94 ps` | `4.43 GHz` |
| `0.5 ps` | `4,000` | `226.50 ps` | `4.42 GHz` |
| `1.0 ps` | `2,000` | `227.00 ps` | `4.41 GHz` |
| `5.0 ps` | `400` | `232.00 ps` | `4.31 GHz` |

`1.0 ps` provides the best balance: increasing resolution 10x to `0.1 ps` changes the period by only `0.5%` while increasing the number of time steps from `2,000` to `20,000`.

## 6. Bonus: Scaling and Speedup Benchmark
Parameters and `C` are unchanged from the 3-stage calibration. Transistor sizes and load are also the same.

| Stages | SKY130 Period | RNM Period | Frequency Error | Stage Updates (20 ns) | SKY130 Runtime | RNM Runtime |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `5` | `390.89 ps` | `381.78 ps` | `+2.4%` | `100,000` | `9.83 s` | `< 0.01 s` |
| `11` | `860.31 ps` | `839.95 ps` | `+2.4%` | `220,000` | `8.78 s` | `< 0.01 s` |
| `51` | `3988.71 ps` | `3894.25 ps` | `+2.4%` | `1,020,000` | `10.63 s` | `< 0.01 s` |

- **Stage updates** are `N x time steps`, so they grow linearly with the number of stages.
- **Runtime** is end-to-end wall-clock time. SPICE time includes loading the SKY130 library, which likely dominates at these sizes. RNM time excludes the Verilator build. The ratio is therefore not a pure solver speedup.

![Scaling benchmark](benchmark_scaling.png)

## 7. Bonus: Extended Benchmark Circuits
All circuits reuse `nmos_rnm` and `pmos_rnm` with the same fitted parameters. Run them with `bash run_bonus.sh`.

- **NAND and NOR** (`tb_nand.sv`, `tb_nor.sv`): all four input combinations give the correct logic level (0 V or 1.8 V).
- **Current-starved ring** (`tb_csro.sv`, 5 stages): the control voltage sets the frequency. The PMOS bias is an ideal `1.8 V - VCTRL`.

| VCTRL | 0.8 V | 1.0 V | 1.2 V | 1.5 V | 1.8 V |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Frequency (GHz) | 0.343 | 0.727 | 1.017 | 1.280 | 1.457 |

Internal series nodes use an assumed `2 fF`. These circuits have not been compared with SKY130.

## 8. Bonus: Adaptive Event Control
`tb_adapt.sv` with `node_cap_var.sv` chooses each step from the net current, targeting `0.02 V` per step, limited to `0.5-5 ps` in `0.1 ps` increments. A change at the input ends the current step at once. The fixed-step core is unchanged.

| Mode (single inverter, 20.5 ns) | Steps | Average 50% Delay |
| :--- | :--- | :--- |
| Fixed 1 ps | `20,470` | `20.74 ps` |
| Adaptive | `5,563` | `20.27 ps` |

This is about 3.7x fewer steps with a delay difference of under 0.5 ps. The input is idle most of the time, so a ring oscillator should not be expected to save as much.

## 9. How to Reproduce
Requirements: Verilator 5.020, ngspice 42, the SKY130 PDK, and Python with `numpy` and `matplotlib`. Set `PDK_ROOT` if the PDK is not in `~/.ciel`.

```bash
# 3-stage RNM ring oscillator
verilator --binary --timing -Wno-fatal tb_ring.sv pmos_rnm.sv nmos_rnm.sv node_cap.sv --top-module tb
./obj_dir/Vtb

# 3-stage SKY130 reference and plots
bash run_spice.sh ring_sky130.spice
python3 plot.py
python3 compare.py

# Parameter fitting
bash run_spice.sh iv.spice
python3 fit.py

# Delta-t sweep
for dt in 0.1e-12 0.5e-12 1e-12 5e-12; do
  verilator --binary --timing -Wno-fatal -GDT=$dt tb_ring_dt.sv pmos_rnm.sv nmos_rnm.sv node_cap.sv --top-module tb
  ./obj_dir/Vtb | grep "^DT="
done
python3 plot_dt.py   # uses the sweep results entered in the script

# 5, 11 and 51 stage benchmark
for N in 5 11 51; do
  verilator --binary --timing -Wno-fatal -GN=$N tb_ring_n.sv pmos_rnm.sv nmos_rnm.sv node_cap.sv --top-module tb
  time ./obj_dir/Vtb
  python3 gen_sky130_n.py $N
  time bash run_spice.sh ring_sky130_$N.spice
done
python3 plot_bench.py   # uses the benchmark results entered in the script
```

## 10. Known Limitations
- `C = 10.5 fF` was calibrated to the SKY130 3-stage frequency, so the period match is not an independent validation.
- The square law was fitted to saturation current for `V_GS >= 0.9 V`. NMOS current is about 37% high at `V_GS = 0.9 V`, and the linear region was not fitted.
- No subthreshold current, channel-length modulation or explicit velocity saturation.
- Signal-flow model: no reverse conduction and no Miller coupling.
- Node voltages are clamped to 0-1.8 V, so overshoot is not modelled.
