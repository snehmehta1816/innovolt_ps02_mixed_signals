#!/bin/bash
# Usage: bash run_spice.sh <netlist.spice>
# Set PDK_ROOT if the PDK is not in ~/.ciel
set -e
LIB="${PDK_ROOT:-$HOME/.ciel}/sky130A/libs.tech/ngspice/sky130.lib.spice"
[ -f "$LIB" ] || { echo "SKY130 library not found: $LIB"; exit 1; }
sed "s|@PDK_LIB@|$LIB|" "$1" > _run.spice
ngspice -b _run.spice
rm _run.spice
