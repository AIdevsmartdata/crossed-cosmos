#!/bin/bash
# Run from the root of the calculations package. Use logarithmic chords by default.
set -euo pipefail
export OPENBLAS_NUM_THREADS=1
python3 -B -I intervalle/resserre.py \
  intervalle/zero.json resultats/ind{0,01}/final_*.json \
  resultats/ind2/final_{2.05,2.1,2.15,2.2,2.25}.json \
  resultats/ind26/final_*.json bas/c3_E{20,24}_K7_cellules.json \
  bas/c4_E16_K6_cellules.json --left 0 --right 2.6 --flux-parts 3 --chords "$@"
