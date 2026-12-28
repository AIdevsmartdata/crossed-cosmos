#!/bin/bash
# Depuis le répertoire bas,
#   bash rejouer.sh 20 7 0 3 0.005
#   bash rejouer.sh 22 7 2 3.2 0.005
#   bash rejouer.sh 24 7 2.4 3.2 0.005
# Les .essais sont les coefficients dyadiques utilisés dans les calculs de cette série.
# production.sh peut aussi les régénérer par optimisation flottante sur la machine cible.
set -euo pipefail
E=$1 K=$2 a=$3 b=$4 h=$5
prefix="c3_E${E}_K${K}"
echo bash rejouer.sh "$@"
sha256sum rejouer.sh entiers.py c3.py profils.cpp "$prefix".essais "$prefix"_{points,cellules}.json
g++ -O3 -march=native -std=c++17 -ffp-contract=off profils.cpp -o profils
./profils "$E" "$K" < "$prefix.essais" > "$prefix.carres"
sha256sum "$prefix.carres"
python3 -I entiers.py "$a" "$b" "$h" "$K" "$prefix"
