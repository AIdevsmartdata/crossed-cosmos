#!/bin/bash
# Runs all programs and writes each output next to its program: about forty minutes with four processes, ten without the last size of layer_simulation.
#   PYTHON=python3 bash run_all.sh        (Python 3 with numpy, scipy and mpmath)
cd "$(dirname "$0")" || exit 1
PY="${PYTHON:-python3} -I"; export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
one() { n=$1; shift; $PY "$n.py" "$@" > "$n.out" 2>&1; }
( one removed_characters 8 16 32 64 128 256 512 1024 2048 ) &
( one removed_simulation 4 12 ) &
( one layer_simulation 2 16 32 64 ) &
( for p in handles u1_limit subgroups u1_box removed_proof removed_variants periodic_set modulated_z2 modulated_geometry duality layer_checks; do one $p; done ) &
wait
