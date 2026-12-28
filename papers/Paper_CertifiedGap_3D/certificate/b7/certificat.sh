#!/bin/bash
# Certificat complet a un couplage, sans la file commune (pour une machine reservee) : certificat.sh BETA [c1 de l'etat d'essai, defaut 0.06] [Emax sur 3x4, defaut 18]
# Un coeur, environ 20 minutes a 2.4, 1.2 Go. Variables : PY (python avec numpy, mpmath), CXX (g++). Reprend ou il s'etait arrete.
# Pour beta >= 2.6, ajouter l'espace d'essai E<=6 a coupure 16 (pris en compte tout seul par c5.py) : c2.py BETA 2 4 0 0 6 16 1e-11
set -e; cd "$(dirname "$0")"; b=$1; c=${2:-0.06}; em=${3:-18}; PY=${PY:-python3}; CXX=${CXX:-g++}; export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1; mkdir -p ../B7_cache ../B7_spectres ../B7_journaux
[ -s libb7col3.so ] || $CXX -O3 -march=native -std=c++17 -shared -fPIC -DNW_=3 b7col.cpp -o libb7col3.so
[ -s libb7col4.so ] || $CXX -O3 -march=native -std=c++17 -shared -fPIC -DNW_=4 b7col.cpp -o libb7col4.so
[ -s libb7etat.so ] || $CXX -O3 -march=native -std=c++17 -shared -fPIC b7etat.cpp -o libb7etat.so
J=../B7_journaux/certificat_$b.txt; f() { echo "== $*" | tee -a $J; $PY -B "$@" 2>&1 | tee -a $J | tail -n 3; [ ${PIPESTATUS[0]} -eq 0 ]; }
f c1.py $b 0 0 100000 10 2; f c1.py $b 1 0 100000 10 2
f c2.py $b 2 4 0 0 8 14 1e-11 100000
case $b in 2.[6-9]*|3*) f c2.py $b 2 4 0 0 6 16 1e-11 100000;; esac
f c3b.py $b 3 4 $c 0 $em 1000000
f c2.py $b 4 4 0 0 6 12 1e-13 100000
f c5.py $b etat_b${b}_34.npz ritz_b${b}_44_00_s6_f12.npz
