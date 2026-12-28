#!/usr/bin/env bash
# Run in Bash with assertions enabled. All numerical jobs get a fresh work tree.
set -euo pipefail
cd "$(dirname "$0")"
base=$PWD
unset COND PROFCUT PARTS PYTHONOPTIMIZE PYTHONPATH
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1
case "$1" in
 quick)
  sha256sum -c SHA256SUMS > /dev/null
  python3 -B -I seuil/larger_constants.py 0.040 0.080 4 --full
  bash check26.sh
  bash check27.sh
  bash check273.sh
  bash check275.sh
  exit;;
 upper|lower|b7|cross|all|sample) ;;
 *) echo 'Usage: bash reproduce.sh quick|upper|lower|b7|cross|all|sample' >&2; exit 2;;
esac
work=$(mktemp -d)
echo "New work directory $work"
mkdir -p "$work/run"
cp -R intervalle haut bas seuil check26.sh check27.sh check273.sh check275.sh compare.py "$work/run/"
mkdir -p "$work/run/resultats"
case "$1" in
 all|upper|sample)
 for name in ind01 ind0 ind2 ind26 ind30 large huge full; do
  mkdir -p "$work/$name/verifications/YM55" "$work/$name/sortie"
  cp -R "archives/$name" "$work/$name/verifications/YM55/haut"
  (cd "$work/$name" && bash verifications/YM55/haut/commande.sh)
  cp -R "$work/$name/sortie" "$work/run/resultats/$name"
  if test "$1" = sample; then exit 0; fi
 done;;
 *) cp -R resultats/ind* resultats/large resultats/huge resultats/full "$work/run/resultats/";;
esac
case "$1" in
 all|lower)
 (
  cd "$work/run/bas"
  bash rejouer.sh 20 7 0 3 0.005
  bash rejouer.sh 24 7 2.4 3.2 0.005
  bash production44.sh 16 6 2 3.2 0.01 . "$base/bas/c4_E16_K6.essais"
  cmp c4_E16_K6_cellules.json "$base/bas/c4_E16_K6_cellules.json"
  bash production44.sh 18 6 2.4 3.2 0.01 . "$base/bas/c4_E18_K6.essais"
  cmp c4_E18_K6_cellules.json "$base/bas/c4_E18_K6_cellules.json"
  bash production17.sh 18 6 2.4 3.2 0.01 . "$base/bas/c4_E18_K6.essais"
  cmp c4b_E18_K6_cellules.json "$base/bas/c4b_E18_K6_cellules.json"
 );;
esac
case "$1" in
 all|upper|lower)
 (cd "$work/run" && bash check26.sh && bash check27.sh && bash check273.sh && bash check275.sh)
 exit;;
 b7)
 mkdir -p "$work/verifications/eventail/B7_prog" "$work/verifications/YM55" "$work/sortie"
 cp b7/*.{cpp,py} b7/certificat.sh "$work/verifications/eventail/B7_prog/"
 cp b7/rejeu.sh "$work/verifications/YM55/"
 # Only the directory containing the data changes in the delivered script.
 cd "$work"
 sed -i 's|/root/physique/verifications/eventail/B7_spectres/|../B7_spectres/|g' verifications/eventail/B7_prog/c5.py
 bash verifications/YM55/rejeu.sh 2.4
 cat sortie/rejeu.2.4.txt;;
 cross)
 cp -R resultats/b7* "$work/run/resultats/"
 cd "$work/run"
 for b in 2.0 2.2 2.3 2.35 2.4 2.6; do
  d=resultats/b7${b/./}
  python3 -B -I intervalle/extract.py "$d"/B7_spectres "$b" --output "$d"/replay.json
 done
 python3 -B -I compare.py;;
esac
