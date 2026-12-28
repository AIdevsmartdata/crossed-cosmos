#!/bin/bash
# Independent kernels for this package. Usage: verify_kernels.sh PACKAGE_DIR TOOLS_DIR > second_kernels.txt
# PACKAGE_DIR: this package, already compiled with "lake build". TOOLS_DIR holds three compiled tools:
#   lean4export  https://github.com/leanprover/lean4export  tag v4.34.0            commit 076e8e57707e813375e8f9da8bf989799ace9680   (lake build)
#   lean4lean    https://github.com/digama0/lean4lean       branch arena-v4.34.0   commit d51e8adaabaaed19d838adbece49757d2a770b3c   (lake build lean4lean)
#   nanoda_lib   https://github.com/ammkrn/nanoda_lib                              commit 7aa17cf6d5aca6a298db935f5a317076db2d1e25   (cargo build --release)
# (1) lean4lean checks each module; (2) lean4export writes the main theorems and everything they use; (3) nanoda checks that file, where any axiom
# beyond propext, Classical.choice and Quot.sound is an error; (4) two false statements must be refused.
export PATH=$HOME/.elan/bin:$PATH
P=$(readlink -f "$1") || exit 64; T=$(readlink -f "$2") || exit 64; N=$(mktemp -d); trap 'rm -r "$N"' EXIT; cd "$P" || exit 71
E=$T/lean4export/.lake/build/bin/lean4export; L=$T/lean4lean/.lake/build/bin/lean4lean; K=$T/nanoda_lib/target/release/nanoda_bin
M="Haar3 OneBox.PowerSums OneBox.Sectors OneBox.Chain OneBox.Squares OneBox.Rectangles OneBox.Abstract OneBox.Operators OneBox.Diagonal OneBox.KernelTrace OneBox.KernelGap OneBox.Positivity OneBox.TransferPositivity OneBox.Wilson OneBox.Limit Statement CheckStatement StatementLimit CheckLimit"
D="CheckStatement.abstractTest CheckStatement.abstractTest_rectangles CheckStatement.wilsonHypotheses CheckStatement.gapFromOneBox CheckStatement.kernelReadsLattice CheckLimit.limitFromOneBox CheckStatement.gapFromOneBox_six CheckStatement.gapFromOneBox_real CheckStatement.other_eigenvalues CheckStatement.strong_coupling OneBox.one_box_test OneBox.one_box_test_rectangles OneBox.one_box_test_operators OneBox.wilson_gap OneBox.wilson_gap_even OneBox.limit_from_one_box"
B="Nat String String.mk Char Char.ofNat List eagerReduce Quot Quot.mk Quot.lift Quot.ind propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight"
date -u '+%F %T UTC'; lean --version; for m in $M; do sha256sum "${m//.//}.lean"; done
LP=$(lake env printenv LEAN_PATH); export LEAN_PATH=$LP
echo "== lean4lean ($(git -C $T/lean4lean rev-parse --short HEAD))"
for m in $M; do o=$($L $m 2>&1); c=$?; echo "$m: $(echo "$o" | grep -o 'checked [0-9]* declarations' | tail -n 1), exit code $c"; [ $c = 0 ] || echo "$o" | tail -n 3; done
echo "== lean4export ($(git -C $T/lean4export rev-parse --short HEAD))"
$E CheckLimit -- $B $D > $N/export.ndjson 2> $N/err; echo "exit code $?, $(wc -l < $N/export.ndjson) lines, sha256 $(sha256sum < $N/export.ndjson | cut -c1-64)"; head -n 3 $N/err
nanoda() { cat > $N/$1.json <<JSON
{ "export_file_path": "$2", "use_stdin": false, "num_threads": 4, "stack_size_bytes": 536870912, "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"],
  "unpermitted_axiom_hard_error": true, "nat_extension": true, "string_extension": true, "pp_declars": [$(echo $3 | sed 's/[^ ][^ ]*/"&"/g; s/ /, /g')], "pp_options": { "proofs": false, "width": 120 },
  "print_axioms": true, "pp_to_stdout": false, "pp_output_path": "$N/$1.pp.txt", "print_success_message": true }
JSON
: > $N/$1.pp.txt; $K $N/$1.json > $N/$1.log 2>&1; echo "$1: exit code $?, $(grep -i -m1 'no errors\|error\|assert' $N/$1.log | cut -c1-200)"; }
echo "== nanoda ($(git -C $T/nanoda_lib rev-parse --short HEAD), $(grep -m1 '^version' $T/nanoda_lib/Cargo.toml))"; nanoda proof $N/export.ndjson "$D"
echo "== false statements: 1 = 2 by sorry (nanoda must refuse the axiom sorryAx); 1 = 2 by an ill-typed proof added without check (both kernels must refuse it)"
F=$N/false; mkdir -p $F
printf 'theorem FalseOne : (1 : Nat) = 2 := by sorry\n' > $F/FalseOne.lean
cat > $F/FalseTwo.lean <<'LEAN'
import Lean
open Lean
set_option debug.skipKernelTC true in
run_meta do
  let t := mkApp3 (mkConst ``Eq [Level.one]) (mkConst ``Nat) (mkNatLit 1) (mkNatLit 2)
  let v := mkApp2 (mkConst ``Eq.refl [Level.one]) (mkConst ``Nat) (mkNatLit 1)
  addDecl <| .thmDecl { name := `FalseTwo, levelParams := [], type := t, value := v }
LEAN
export LEAN_PATH=$LP:$F
for k in FalseOne FalseTwo; do
  lake env lean -R $F -o $F/$k.olean $F/$k.lean > $F/$k.out 2>&1; echo "$k compiled by Lean, exit code $? (0 expected: the test is that the other kernels refuse it)"
  [ $k = FalseTwo ] && { o=$($L FalseTwo 2>&1); echo "lean4lean on FalseTwo: exit code $?, $(echo "$o" | grep -i -m1 'mismatch\|expected to have type' | cut -c1-160)"; }
  $E $k -- $B $k > $F/$k.ndjson 2> $F/err; nanoda $k $F/$k.ndjson $k
done
date -u '+%F %T UTC'
