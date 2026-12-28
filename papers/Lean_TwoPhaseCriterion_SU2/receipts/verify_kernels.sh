#!/bin/bash
# Independent kernels for the two-phase criterion (the tools lean4lean, lean4export and nanoda are in the folder TOOLS).
# Usage, on the computing machine: noyaux.sh PROJECT_FOLDER OUTPUT_FOLDER "module1 module2 ..." "declaration1 declaration2 ..."      (receipt: OUTPUT_FOLDER/receipt.txt)
# (1) lean4lean on every module; (2) lean4export of the closure of the declarations; (3) nanoda, with the three usual axioms only; (4) three false statements, which must be refused.
P=$1; N=$2; MODS=$3; DECLS=$4; T=${TOOLS:-$HOME/kernels}; mkdir -p $N; export PATH=$HOME/.elan/bin:$PATH; cd $P || exit 71
X=$N/receipt.txt; exec > $X 2>&1; date '+%F %T'; lean --version; sha256sum $(for m in $MODS; do echo "${m//.//}.lean"; done)
LP=$(lake env printenv LEAN_PATH); export LEAN_PATH=$LP
echo "== lean4lean ($(git -C $T/lean4lean rev-parse --short HEAD))"
for m in $MODS; do echo "$m : $(nice -n 5 timeout 3000 $T/lean4lean/.lake/build/bin/lean4lean $m 2>&1 | tail -n 2 | tr '\n' ' ') code ${PIPESTATUS[0]}"; done
echo "== lean4export ($(git -C $T/lean4export rev-parse --short HEAD))"
BUILTINS="Nat String String.mk Char Char.ofNat List eagerReduce optParam autoParam semiOutParam outParam Quot Quot.mk Quot.lift Quot.ind propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList"
R=${MODS##* }
nice -n 5 timeout 3000 $T/lean4export/.lake/build/bin/lean4export $R -- $BUILTINS $DECLS > $N/export.ndjson 2> $N/export.err; echo "code $? ; $(wc -l < $N/export.ndjson) lines ; sha256 $(sha256sum < $N/export.ndjson | cut -c1-64) ; $(tail -n 1 $N/export.err)"
nanoda() { cat > $N/$1.json <<JSON
{ "export_file_path": "$2", "use_stdin": false, "num_threads": 6, "stack_size_bytes": 536870912, "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"],
  "unpermitted_axiom_hard_error": true, "nat_extension": true, "string_extension": true, "pp_declars": [$(echo $3 | sed 's/[^ ][^ ]*/"&"/g; s/ /, /g')], "pp_options": { "proofs": false, "width": 120 },
  "print_axioms": true, "pp_to_stdout": false, "pp_output_path": "$N/$1.pp.txt", "print_success_message": true }
JSON
: > $N/$1.pp.txt; nice -n 5 timeout 3400 $T/nanoda_lib/target/release/nanoda_bin $N/$1.json > $N/$1.log 2>&1; echo "nanoda $1 : code $? ; $(tail -n 2 $N/$1.log | tr '\n' ' ' | cut -c1-300)"; }
echo "== nanoda ($(git -C $T/nanoda_lib rev-parse --short HEAD), $(grep -m1 '^version' $T/nanoda_lib/Cargo.toml))"; nanoda proof $N/export.ndjson "$DECLS"
echo "== false statements. 1: 1 = 2 by sorry (nanoda must refuse the axiom sorryAx). 2: 1 = 2 with an ill-typed proof, added without check. 3: the negation of statement 5 with the proof of statement 5 (2 and 3: both kernels must refuse)"
F=$N/false; rm -rf $F; mkdir -p $F
printf 'theorem TemoinFaux1 : (1 : Nat) = 2 := by sorry\n' > $F/TemoinFaux1.lean
cat > $F/TemoinFaux2.lean <<'LEAN'
import Lean
open Lean
set_option debug.skipKernelTC true in
run_meta do
  let t := mkApp3 (mkConst ``Eq [Level.one]) (mkConst ``Nat) (mkNatLit 1) (mkNatLit 2)
  let v := mkApp2 (mkConst ``Eq.refl [Level.one]) (mkConst ``Nat) (mkNatLit 1)
  addDecl <| .thmDecl { name := `TemoinFaux2, levelParams := [], type := t, value := v }
LEAN
cat > $F/TemoinFaux3.lean <<'LEAN'
import CheckStatement
open Lean
set_option debug.skipKernelTC true in
run_meta do
  addDecl <| .thmDecl { name := `TemoinFaux3, levelParams := [], type := mkApp (mkConst ``Not) (mkConst ``OneInequality.FalseAtZero), value := mkConst ``CheckStatement.falseAtZero }
LEAN
export LEAN_PATH=$LP:$F
for k in 1 2 3; do
  lake env lean -R $F -o $F/TemoinFaux$k.olean $F/TemoinFaux$k.lean > $F/$k.out 2>&1; echo "false statement $k compiled by Lean without the check : code $? (expected 0)"
  [ $k != 1 ] && echo "lean4lean, false statement $k : $($T/lean4lean/.lake/build/bin/lean4lean TemoinFaux$k 2>&1 | tail -n 3 | tr '\n' ' ' | cut -c1-300)"
  $T/lean4export/.lake/build/bin/lean4export TemoinFaux$k -- $BUILTINS TemoinFaux$k > $F/faux$k.ndjson 2> $F/$k.err; nanoda faux$k $F/faux$k.ndjson TemoinFaux$k
  grep -i -m3 'axiom\|mismatch\|error\|assert' $N/faux$k.log | cut -c1-220
done
date '+%F %T'; echo DONE
