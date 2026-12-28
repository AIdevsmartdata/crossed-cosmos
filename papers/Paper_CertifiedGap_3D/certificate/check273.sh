#!/usr/bin/env bash
# From the numerical bundle directory. The reduced tables are built afresh.
set -euo pipefail
export OPENBLAS_NUM_THREADS=1
out=$(mktemp -d)
echo "New C1 and C2 tables in $out"
python3 -B -I haut/merge.py "$out" resultats/{huge,full} > "$out/merge.txt"
python3 -B -I intervalle/addpair.py "$out"/final_{2.55,2.6,2.65,2.7,2.75,2.8,3.0}.json \
 bas/c3_E24_K7_cellules.json bas/c4b_E18_K6_cellules.json \
 --left 2.7 --right 2.73 --step .005 --flux-parts 14 --details

