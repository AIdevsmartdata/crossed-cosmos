#!/bin/bash
# Depuis bas, bash production17.sh 16 6 2 3.2 0.01 /chemin/de/sortie
set -euo pipefail
export OPENBLAS_NUM_THREADS=1
E=$1 K=$2 a=$3 b=$4 h=$5 out=$6
mkdir -p "$out"
prefix="$out/c4b_E${E}_K${K}"
echo bash production17.sh "$@"
sha256sum production17.sh c3.py c4.py c4bloc.py entiers.py bloc44.cpp
g++ --version
python3 --version
g++ -O3 -march=native -std=c++17 -ffp-contract=off bloc44.cpp -o bloc44
if [ "$#" -gt 6 ]
then cp "$7" "$prefix.essais"
else python3 -I c4.py essais "$a" "$b" "$h" "$K" > "$prefix.essais"
fi
./bloc44 "$E" "$K" < "$prefix.essais" > "$prefix.carres"
python3 -I c4bloc.py "$a" "$b" "$h" "$K" "$prefix.essais" "$prefix.carres" "$prefix"
sha256sum "$prefix".{essais,carres} "$prefix"_{points,cellules}.json
