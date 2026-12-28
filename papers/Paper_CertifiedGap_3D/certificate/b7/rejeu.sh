#!/bin/bash
# outils/vast lancer --fils 1 --duree 3600 --memoire 12 --fichiers verifications/YM55/rejeu.sh verifications/eventail/B7_prog/{*.py,*.cpp,certificat.sh} -- 'bash verifications/YM55/rejeu.sh 2.4'
set -eu
dest="$PWD/sortie"
cd verifications/eventail/B7_prog
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
journal="$dest/rejeu.$1.txt"
{
 date -u; hostname; uname -a; grep -m1 'model name' /proc/cpuinfo; g++ --version | head -1
 python3 -c 'import numpy,sys,mpmath; print(sys.version,numpy.__version__,mpmath.__version__)'
 echo "Commande : bash certificat.sh $*"
 sha256sum ../../YM55/rejeu.sh *.py *.cpp certificat.sh
 test ! -e ../B7_cache && test ! -e ../B7_spectres && test ! -e libb7col3.so || exit 3
 result=0
 bash certificat.sh "$@" || result=$?
 echo "Retour $result"
 date -u
 sha256sum *.so ../B7_journaux/* ../B7_spectres/* || :
 cp -a ../B7_spectres ../B7_journaux "$dest"/ || :
 exit "$result"
} > "$journal" 2>&1
