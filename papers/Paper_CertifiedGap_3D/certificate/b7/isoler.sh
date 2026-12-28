#!/bin/bash
# Keep the delivered c5.py unchanged on disk. Substitute the absolute data
# prefix in a temporary working copy, with sole input the replay's five files.
set -euo pipefail
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
p=verifications/YM55/resultats/b724
q=verifications/eventail/B7_prog/c5.py
{
  date -u
  sha256sum verifications/YM55/isoler.sh "$q" "$p"/rejeu.2.4.txt
  sed 's|/root/physique/verifications/eventail/B7_spectres/|verifications/YM55/resultats/b724/B7_spectres/|g' "$q" > local5.py
  diff -u "$q" local5.py || test "$?" -eq 1
  sha256sum local5.py
  test "$(find "$p/B7_spectres" -type f | wc -l)" = 5
  sed -n 's|  ../B7_spectres/|  verifications/YM55/resultats/b724/B7_spectres/|p' "$p"/rejeu.2.4.txt | sha256sum -c
  sha256sum "$p"/B7_spectres/*
  python3 -B -I local5.py 2.4 etat_b2.4_34.npz ritz_b2.4_44_00_s6_f12.npz
  python3 -B -I verifications/YM55/intervalle/extract.py "$p"/B7_spectres 2.4 --output sortie/replay.json
  python3 -B -I verifications/YM55/intervalle/propagation.py sortie/replay.json
} 2>&1 | tee sortie/c5.txt
