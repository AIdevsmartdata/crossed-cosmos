#!/bin/bash
# Accord 39 : pente du test a deux cubes, D_N'(b) = 96 N^4 (plaquette moyenne sur N^4 - plaquette moyenne sur (2N)^4), N = 4, 6, 8, 12. Suit la mesure elmag ; Lean reste prioritaire.
cd "$(dirname "$0")"; until grep -q 'TOUT_FINI\|ECHEC' etatcv.txt; do sleep 2; done; rm -f cubes.txt etatcubes.txt; FIN=$(date -d '21:46' +%s)
for k in 1 2 3 4; do R=$((FIN - $(date +%s))); if [ $k = 1 ]; then T=1500; else T=$(( R/(5-k) - 15 )); fi; [ "$T" -lt 600 ] && break; g=0
 un() { g=$((g+1)); s=${2/./}; nice -n 10 ./elmagcv $1 $1 $1 $1 $2 $T $(( k*1000000 + g*7919 + 10#$s )) $3 >> cubes.txt & }
 for b in 1.40 1.50 1.60 1.70 1.80 1.90 2.00 2.10 2.20 2.30 2.40 2.50 2.70 3.00 3.50 4.50 6.00 9.00; do un 4 $b 3000; un 8 $b 1500; done
 for b in 2.10 2.20 2.30 2.40 2.50 2.70 3.00 4.50; do un 16 $b 400; un 16 $b 400; done
 for b in 1.90 2.00 2.10 2.20 2.30 2.40 2.50 2.60 2.80 3.20 4.00 6.00; do un 6 $b 2000; un 12 $b 800; done
 for b in 2.30 2.40 2.50 2.60 2.80; do un 24 $b 200; un 24 $b 200; un 12 $b 800; done; un 24 3.20 200
 echo "$(date +%T) tranche $k lancee, $(pgrep -xc elmagcv) programmes, $T s" >> etatcubes.txt; wait; echo "$(date +%T) tranche $k finie, $(wc -l < cubes.txt) lignes" >> etatcubes.txt; done; echo "$(date +%T) CUBES_FINI" >> etatcubes.txt
