#!/usr/bin/env bash
# Reruleaza toate scripturile si testele si rescrie results/. Ruleaza din folderul arhivei.
set -u
cd "$(dirname "$0")"
mkdir -p build logs results
RTL=build/rtl
SRC="$RTL/keccak_top.v $RTL/control_path.v $RTL/data_path.v $RTL/transform.v $RTL/rc.v $RTL/state_ram.v $RTL/stateram_inference.v"
PY=$(command -v python3 || command -v python)

echo "[1/6] Vectori din modelul de referinta (hashlib) + set aleator cu seed"; rm -f data/vectors/v_seed*; $PY src/gen_vectors.py || exit 1; $PY src/gen_random_vectors.py --seed ${SEED:-2026} --count 4 || exit 1
echo "[2/6] Referinta independenta vs hashlib"; $PY ref/shake_ref.py | tee results/ref_check.txt
echo "[3/6] Teste unitare"; $PY -m unittest discover -s tests -v 2>&1 | tee results/unit_tests.txt
echo "[4/6] Validarea planului"; $PY src/validate_plan.py plan/plan_v1.vplan.jsonl | tee results/plan_validation.txt
echo "[5/6] Corectura de portabilitate (D05) si vector players"; $PY src/patch_rtl.py || exit 1
rm -f logs/player_*.log
if command -v iverilog >/dev/null && iverilog -g2012 -I $RTL -o build/player_icarus.vvp tb/player.v $SRC > logs/compile_icarus.log 2>&1; then
  for f in data/vectors/v_*.hex; do v=$(basename $f .hex); vvp build/player_icarus.vvp +VEC=$f +NAME=$v > logs/player_icarus_$v.log 2>&1; done
else
  for f in data/vectors/v_*.hex; do v=$(basename $f .hex); echo "simulator icarus not found or compile failed" > logs/player_icarus_$v.log; done
fi
if command -v verilator >/dev/null && verilator --binary --timing -Wno-fatal -Wno-lint -Wno-style --top-module player -I$RTL -Mdir build/verilator tb/player.v $SRC > logs/compile_verilator.log 2>&1; then
  for f in data/vectors/v_*.hex; do v=$(basename $f .hex); ./build/verilator/Vplayer +VEC=$f +NAME=$v > logs/player_verilator_$v.log 2>&1; done
else
  for f in data/vectors/v_*.hex; do v=$(basename $f .hex); echo "simulator verilator not found or compile failed" > logs/player_verilator_$v.log; done
fi
echo "[6/6] Tabelul cu rezultate"; $PY src/collect_players.py
echo "GATA. Rezultatele sunt in results/"
