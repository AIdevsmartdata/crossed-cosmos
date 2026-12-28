#!/bin/bash
# Controle du paquet « grand » par trois verificateurs, sur la machine louee. 
# Usage, dans le dossier neuf qui ne contient que les sources : bash receipts/verify_kernels.sh [ETAPE...]    (etapes : build axiomes l4l nanoda temoins ; toutes par defaut)
# Resultats dans $P/recu/. Variables : COEURS (liste pour taskset, "0-3"), PAQUETS (dossier .lake/packages deja compile, Mathlib).
P=$(cd "$(dirname "$0")/.." && pwd); T=${TOOLS:-$HOME/kernels}; R=$P/recu; N=$P/.noyaux; PAQUETS=${PAQUETS:-$HOME/packages}; COEURS=${COEURS:-0-3}
export PATH=$HOME/.elan/bin:$PATH LEAN_NUM_THREADS=${FILS:-4}; cd "$P" || exit 71; mkdir -p $R $N
ETAPES=${*:-build axiomes l4l nanoda temoins}
a_faire() { [[ " $ETAPES " == *" $1 "* ]]; }
J="nice -n 3 taskset -c $COEURS"
sources() { find . \( -path ./.lake -o -path ./.noyaux -o -path ./recu \) -prune -o -name '*.lean' -print | sed 's|^\./||' | LC_ALL=C sort; }
module_de() { local m=${1%.lean}; m=${m#Reunis/}; m=${m#receipts/}; echo "${m//\//.}"; }
GROUPES="Dim4 Dim3 TwoPhase Screening"
decls_de() { { sed -n 's/^#print axioms //p' Reunis/AxiomesTous/$1.lean; [ $1 = Dim4 ] && sed -n 's/^#print axioms //p' CheckGrand.lean receipts/CheckFinal.lean; } | awk '!vu[$0]++' | tr '\n' ' '; }
racine_de() { [ $1 = Dim4 ] && echo CheckFinal || echo AxiomesTous.$1; }

if a_faire build; then
  rm -rf .lake; mkdir -p .lake; ln -s $PAQUETS .lake/packages
  { date -u '+%F %T UTC'; lean --version; echo "Mathlib $(git -C $PAQUETS/mathlib rev-parse HEAD), local changes: $(git -C $PAQUETS/mathlib status --porcelain | wc -l)"; echo "cores: $COEURS"; } > $R/environment.txt
  sha256sum $(sources) lakefile.toml lake-manifest.json lean-toolchain > $R/sources.sha256
  grep -nE '\b(sorry|sorryAx|admit|native_decide|axiom|unsafe|implemented_by|maxHeartbeats|skipKernelTC)\b' $(sources) > $R/forbidden_words.txt
  s=$(date +%s); $J lake build > $R/build.log 2>&1; c=$?
  echo "lake build: code $c, $(( $(date +%s) - s )) s ; lines with 'declaration uses sorry' or \"uses 'sorry'\": $(grep -cE "declaration uses .?sorry|uses 'sorry'" $R/build.log) ; warnings: $(grep -c '^warning' $R/build.log) ; $(tail -n 1 $R/build.log)" > $R/build.txt
  [ $c = 0 ] || exit 1
fi
if a_faire axiomes || a_faire l4l || a_faire nanoda || a_faire temoins; then
  export LEAN_PATH=$(lake env printenv LEAN_PATH)
  $J lake env lean -R receipts -o .lake/build/lib/lean/CheckFinal.olean receipts/CheckFinal.lean > $N/final.out 2>&1 || { cat $N/final.out; echo "CheckFinal FAILED" > $R/axioms.txt; exit 1; }
fi
if a_faire axiomes; then
  { for g in $GROUPES; do $J lake env lean Reunis/AxiomesTous/$g.lean || echo "FAILED $g"; done; $J lake env lean CheckGrand.lean || echo "FAILED CheckGrand"; cat $N/final.out; } > $R/axioms.txt 2>&1
  { echo "lines: $(grep -c "depends on axioms\|does not depend" $R/axioms.txt)"; echo "distinct axiom lists:"; tr '\n' ' ' < $R/axioms.txt | grep -o "depends on axioms: \[[^]]*\]" | sed 's/  */ /g' | sort | uniq -c
    echo "distinct theorem names: $(sed -n "s/^.*'\(.*\)' depends on axioms.*/\1/p" $R/axioms.txt | LC_ALL=C sort -u | wc -l) (the four Check files share names only inside a group)"
    echo "without axioms: $(grep -c 'does not depend' $R/axioms.txt)"; echo "failures: $(grep -c FAILED $R/axioms.txt)"; } > $R/axioms_summary.txt
fi
if a_faire l4l; then
  L=$T/lean4lean/.lake/build/bin/lean4lean; X=$R/lean4lean.txt
  # lean4lean verifie tous les modules dont le nom commence par l'argument : un appel par nom de tete.
  TETES=$( (for f in $(sources); do module_de $f; done) | cut -d. -f1 | LC_ALL=C sort -u)
  { echo "lean4lean $(git -C $T/lean4lean rev-parse --short HEAD)"; date -u '+%F %T UTC'; } > $X; : > $N/l4l_modules.txt
  for m in $TETES; do
    s=$(date +%s); $J timeout 7200 $L --verbose $m > $N/l4l_$m.txt 2>&1; c=$?
    sed -n 's/^replaying //p' $N/l4l_$m.txt >> $N/l4l_modules.txt
    echo "$m: $(grep -c '^replaying ' $N/l4l_$m.txt) module(s), $(grep '^checked' $N/l4l_$m.txt || tail -n 3 $N/l4l_$m.txt | tr '\n' ' '), code $c, $(( $(date +%s) - s )) s" >> $X
  done
  for f in $(sources); do module_de $f; done | LC_ALL=C sort -u > $N/attendus.txt; LC_ALL=C sort -u $N/l4l_modules.txt > $N/vus.txt
  { echo "source modules: $(wc -l < $N/attendus.txt) ; modules replayed: $(wc -l < $N/vus.txt)"; echo "source modules not replayed: $(LC_ALL=C comm -23 $N/attendus.txt $N/vus.txt | tr '\n' ' ')"; date -u '+%F %T UTC'; } >> $X
fi
BUILTINS="Nat String String.mk Char Char.ofNat List eagerReduce optParam autoParam semiOutParam outParam Quot Quot.mk Quot.lift Quot.ind propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList"
EXP=$T/lean4export/.lake/build/bin/lean4export
nanoda() { # nom export "decls a imprimer"
  cat > $N/$1.json <<JSON
{ "export_file_path": "$2", "use_stdin": false, "num_threads": 4, "stack_size_bytes": 536870912, "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"],
  "unpermitted_axiom_hard_error": true, "nat_extension": true, "string_extension": true, "pp_declars": [$(echo $3 | sed 's/[^ ][^ ]*/"&"/g; s/ /, /g')], "pp_options": { "proofs": false, "width": 120 },
  "print_axioms": true, "pp_to_stdout": false, "pp_output_path": "$N/$1.pp.txt", "print_success_message": true }
JSON
  : > $N/$1.pp.txt; $J timeout 7200 $T/nanoda_lib/target/release/nanoda_bin $N/$1.json > $N/$1.log 2>&1; return $?; }
if a_faire nanoda; then
  X=$R/nanoda.txt; { echo "lean4export $(git -C $T/lean4export rev-parse --short HEAD) ; nanoda $(git -C $T/nanoda_lib rev-parse --short HEAD), $(grep -m1 '^version' $T/nanoda_lib/Cargo.toml)"; date -u '+%F %T UTC'; } > $X
  for g in $GROUPES; do
    D=$(decls_de $g); s=$(date +%s)
    $J timeout 7200 $EXP $(racine_de $g) -- $BUILTINS $D > $N/export_$g.ndjson 2> $N/export_$g.err; c=$?
    echo "$g export: code $c, $(echo $D | wc -w) final theorems, $(wc -l < $N/export_$g.ndjson) lines, $(stat -c %s $N/export_$g.ndjson) bytes, sha256 $(sha256sum < $N/export_$g.ndjson | cut -c1-64), $(( $(date +%s) - s )) s $(tail -n 2 $N/export_$g.err)" >> $X
    s=$(date +%s); nanoda $g $N/export_$g.ndjson "$D"; c=$?
    echo "$g nanoda: code $c, $(( $(date +%s) - s )) s : $(tail -n 4 $N/$g.log | tr '\n' ' ' | cut -c1-600)" >> $X
    cp $N/$g.pp.txt $R/statements_$g.txt
  done
  date -u '+%F %T UTC' >> $X
fi
if a_faire temoins; then
  X=$R/witnesses.txt; F=$N/faux; rm -rf $F; mkdir -p $F; { echo "false witnesses: each one must be REFUSED"; date -u '+%F %T UTC'; } > $X
  printf 'theorem TemoinFaux1 : (1 : Nat) = 2 := by sorry\n' > $F/TemoinFaux1.lean
  cat > $F/TemoinFaux2.lean <<'LEAN'
import Lean
open Lean
set_option debug.skipKernelTC true in
run_meta do
  let t := mkApp3 (mkConst ``Eq [Level.one]) (mkConst ``Nat) (mkNatLit 0) (mkNatLit 1)
  let v := mkApp2 (mkConst ``Eq.refl [Level.one]) (mkConst ``Nat) (mkNatLit 0)
  addDecl <| .thmDecl { name := `TemoinFaux2, levelParams := [], type := t, value := v }
LEAN
  cat > $F/TemoinFaux3.lean <<'LEAN'
import CheckFinal
open Lean
/- A false statement about the package ("test (R) fails at beta = 0"), with the proof of its negation, added without the kernel. -/
set_option debug.skipKernelTC true in
run_meta do
  let t := mkApp (mkConst ``Not) (mkConst ``OneSmallBox.RatioAtZero)
  addDecl <| .thmDecl { name := `TemoinFaux3, levelParams := [], type := t, value := mkConst ``OneSmallBox.Bridge.ratioAtZero }
LEAN
  for k in 1 2 3; do
    n=TemoinFaux$k
    echo "--- $n" >> $X; sed 's/^/    /' $F/$n.lean >> $X
    LEAN_PATH=$F:$LEAN_PATH $J lake env lean -R $F -o $F/$n.olean $F/$n.lean > $F/$k.out 2>&1; echo "Lean compiles it (expected code 0): code $?" >> $X
    echo "lake env sees: $(LEAN_PATH=$F:$LEAN_PATH lake env printenv LEAN_PATH | tr ':' '\n' | grep -c faux) witness dir in LEAN_PATH" > /dev/null
    if [ $k != 1 ]; then LEAN_PATH=$F:$LEAN_PATH $J $T/lean4lean/.lake/build/bin/lean4lean $n > $F/$k.l4l 2>&1; c=$?; echo "lean4lean: code $c (expected not 0) : $(grep -A8 'found a problem' $F/$k.l4l | grep -v '^/\|^backtrace')" >> $X; fi
    LEAN_PATH=$F:$LEAN_PATH $EXP $n -- $BUILTINS $n > $F/$n.ndjson 2> $F/$k.err; echo "export: code $?" >> $X
    nanoda faux$k $F/$n.ndjson $n; c=$?; echo "nanoda: code $c (expected not 0) : $(grep -v '^ *$' $N/faux$k.log | head -n 6)" >> $X
  done
  # 4 : l'export reel de la dimension 4, modifie : la preuve d'OneSmallBox.memoryTest est remplacee par la preuve du theoreme qui le precede dans le fichier.
  echo "--- witness 4: the real dimension 4 export, one number changed (the proof term of OneSmallBox.memoryTest)" >> $X
  cat > $F/modifie.py <<'PY'
import json, sys
src, dst, target = sys.argv[1], sys.argv[2], sys.argv[3].split(".")
names = {0: []}; previous = None; done = 0
with open(src) as f, open(dst, "w") as g:
    for line in f:
        if line.startswith('{"in":') or (line.startswith('{') and '"in":' in line and ('"str":{"pre"' in line or '"num":{' in line)):
            r = json.loads(line)
            if "str" in r: names[r["in"]] = names[r["str"]["pre"]] + [r["str"]["str"]]
            elif "num" in r: names[r["in"]] = names[r["num"]["pre"]] + [str(r["num"]["i"])]
        elif '"thm":{' in line:
            r = json.loads(line)
            t = r["thm"]
            if names.get(t["name"]) == target:
                assert previous is not None and previous[1] != t["value"]
                print("changed: value %d of %s replaced by value %d of %s" % (t["value"], ".".join(target), previous[1], ".".join(names[previous[0]])))
                t["value"] = previous[1]; line = json.dumps(r, separators=(",", ":")) + "\n"; done += 1
            else: previous = (t["name"], t["value"])
        g.write(line)
assert done == 1
PY
  python3 -I $F/modifie.py $N/export_Dim4.ndjson $F/modified.ndjson OneSmallBox.memoryTest >> $X 2>&1; echo "modification: code $? ; differing lines: $(diff $N/export_Dim4.ndjson $F/modified.ndjson | grep -c '^>')" >> $X
  s=$(date +%s); nanoda faux4 $F/modified.ndjson ""; c=$?; echo "nanoda: code $c (expected not 0), $(( $(date +%s) - s )) s : $(grep -v '^ *$' $N/faux4.log | head -n 6)" >> $X
  date -u '+%F %T UTC' >> $X
fi
date -u '+%F %T UTC FINISHED' >> $R/done.txt
