#!/usr/bin/env bash
# From the numerical bundle directory. The reduced tables are built afresh.
set -euo pipefail
export OPENBLAS_NUM_THREADS=1
out=$(mktemp -d)
echo "New C1 and C2 tables in $out"
python3 -B -I haut/merge.py "$out" resultats/{ind26,ind30,large,huge} > "$out/merge.txt"
python3 -B -I intervalle/addpair.py "$out"/final_{2.55,2.6,2.65,2.7}.json \
 bas/c3_E24_K7_cellules.json bas/c4_E18_K6_cellules.json \
 --left 2.6 --right 2.7 --chords --flux-parts 14

