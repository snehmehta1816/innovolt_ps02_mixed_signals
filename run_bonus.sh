#!/bin/bash
# Builds and runs the extended circuits and the adaptive-step comparison
set -e
M="pmos_rnm.sv nmos_rnm.sv"
run() {   # usage: run <verilator args...>
  rm -rf obj_dir
  verilator --binary --timing -Wno-fatal "$@" $M --top-module tb > build.log 2>&1 || { cat build.log; exit 1; }
  ./obj_dir/Vtb | grep -v '\$finish'
}
echo "== NAND";  run tb_nand.sv node_cap.sv
echo "== NOR";   run tb_nor.sv node_cap.sv
echo "== Current-starved ring"
for V in 0.8 1.0 1.2 1.5 1.8; do run -GVCTRL=$V tb_csro.sv node_cap.sv; done
echo "== Fixed vs adaptive step"
for A in 0 1; do run -GADAPT=$A tb_adapt.sv node_cap_var.sv; done
