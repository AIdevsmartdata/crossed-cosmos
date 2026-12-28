#!/bin/bash
# outils/vast lancer --fils 4 --duree 3000 --memoire 28 --fichiers verifications/YM55/haut/{porte1.cpp,trace.py,lot.sh} -- 'bash verifications/YM55/haut/lot.sh 4 10 16 8 14 17 1e-14 2.4'
set -eu -o pipefail
export OMP_NUM_THREADS=$1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 BLIS_NUM_THREADS=1
p=verifications/YM55/haut
E=$2;F=$3;A=$4;B=$5;K=$6;eps=$7;shift 7
exec > >(tee sortie/haut.txt) 2>&1
date -u; hostname; uname -a; g++ --version | head -1
python3 -c 'import numpy,scipy,sys; print(sys.version,numpy.__version__,scipy.__version__)'
echo "$OMP_NUM_THREADS $E $F $A $B $K $eps $*"
sha256sum "$p"/{lot.sh,porte1.cpp,trace.py}
if test -f "$p"/cond.py; then sha256sum "$p"/cond.py; fi
if test -f "$p"/compact.py; then sha256sum "$p"/compact.py; fi
echo "COND=${COND:-0} PROFCUT=${PROFCUT:-20} PARTS=${PARTS:-all}"
g++ -std=c++17 -O3 -march=native -fopenmp -fno-fast-math -ffp-contract=off "$p/porte1.cpp" -o porte
sha256sum porte
for part in ${PARTS:-c10 c11 c2}; do
 case "$part" in
 c10) hx=0;ey=2;c=$E;f=$F;;
 c11) hx=1;ey=2;c=$E;f=$F;;
 c2) hx=0;ey=4;c=$A;f=$B;;
 esac
 ./porte 2 "$ey" "$hx" 0 "$c" "$f" "$K" "$eps" "$part" "$@"
 sha256sum "$part"/*
 python3 -I "$p/trace.py" "$part" "$part" sortie "$c" "$f" "$@"
 rm -f -- "$part"/B*.bin
done
if test -z "${PARTS:-}"; then python3 -I "$p/trace.py" final - sortie 0 0 "$@"; fi
sha256sum sortie/*.json
date -u
