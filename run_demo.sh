#!/usr/bin/env bash
# Demo: ruleaza circuitul pe un mesaj adus de recenzent.  ./run_demo.sh "mesajul tau"
set -e
cd "$(dirname "$0")"
PY=$(command -v python3 || command -v python)
mkdir -p build logs
$PY src/make_vector.py --text "$1"
[ -d build/rtl ] || $PY src/patch_rtl.py
RTL=build/rtl
iverilog -g2012 -I $RTL -o build/player_icarus.vvp tb/player.v $RTL/keccak_top.v $RTL/control_path.v $RTL/data_path.v $RTL/transform.v $RTL/rc.v $RTL/state_ram.v $RTL/stateram_inference.v 2> logs/compile_demo.log
vvp build/player_icarus.vvp +VEC=data/vectors/v_demo.hex +NAME=demo | grep -v readmemh | tee logs/player_icarus_demo.log
