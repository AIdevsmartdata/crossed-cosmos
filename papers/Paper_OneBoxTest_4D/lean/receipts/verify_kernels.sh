#!/bin/bash
# Controle du projet test4d par deux noyaux independants, sur la machine louee, apres « lake build ».
# Usage, sur la machine : bash receipts/verify_kernels.sh DOSSIER
# (1) lean4lean sur chaque module ; (2) lean4export de la cloture des declarations finales ; (3) nanoda, axiomes permis : les trois, tout autre axiome est une erreur ;
# (4) trois temoins faux, qui doivent etre refuses : 1 = 2 par sorry ; 1 = 2 par une preuve mal typee ; et le theoreme 1 SANS sa seconde inegalite, enonce faux (l'exemple (c) le refute), glisse sans controle.
D=${1:-test4d}; P=${LEAN_DIR:-$HOME/lean}/$D; T=${TOOLS:-$HOME/kernels}; N=$T/controle_$D; mkdir -p $N; export PATH=$HOME/.elan/bin:$PATH; cd $P || exit 71
R=CheckPlanA2; MODS="OneBox4.PowerSums OneBox4.Larger OneBox4.Rounds Statement4D OneBox4.NoTwist OneBox4.Sectors OneBox4.Rules OneBox4.Caps OneBox4.Chain OneBox4.Pairs OneBox4.Family OneBox4.Test OneBox4.Examples OneBox4.Operators"
[ -f OneBox4/Diagonal.lean ] && MODS="$MODS OneBox4.Diagonal"; MODS="$MODS CheckStatement4D CheckPlanA2"
DECLS="CheckStatement4D.test CheckStatement4D.testWithoutTwist CheckStatement4D.testAllSections CheckStatement4D.otherPairs CheckStatement4D.examples CheckStatement4D.formsAgree CheckStatement4D.operatorTest CheckStatement4D.operatorTestWithoutTwist PlanLean2.test4D PlanLean2.test4DSansTorsion"
X=$T/recu_$D.txt; exec > $X 2>&1; date '+%F %T'; lean --version; sha256sum $(for m in $MODS; do echo "${m//.//}.lean"; done)
echo "mots interdits dans les sources :"; grep -nE '\b(sorry|admit|native_decide|axiom|unsafe|implemented_by|maxHeartbeats)\b' $(for m in $MODS; do echo "${m//.//}.lean"; done) || echo "aucun"
LP=$(lake env printenv LEAN_PATH); export LEAN_PATH=$LP
echo "== lean4lean ($(git -C $T/lean4lean rev-parse --short HEAD))"
for m in $MODS; do timeout 3000 $T/lean4lean/.lake/build/bin/lean4lean $m > $N/l4l.txt 2>&1; c=$?; echo "$m : $(tail -n 2 $N/l4l.txt | tr '\n' ' ') code $c"; done
echo "== lean4export ($(git -C $T/lean4export rev-parse --short HEAD))"
BUILTINS="Nat String String.mk Char Char.ofNat List eagerReduce optParam autoParam semiOutParam outParam Quot Quot.mk Quot.lift Quot.ind propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList"
timeout 3000 $T/lean4export/.lake/build/bin/lean4export $R -- $BUILTINS $DECLS > $N/export.ndjson 2> $N/export.err; echo "code $? ; $(wc -l < $N/export.ndjson) lignes ; sha256 $(sha256sum < $N/export.ndjson | cut -c1-64) ; $(tail -n 1 $N/export.err)"
nanoda() { cat > $N/$1.json <<JSON
{ "export_file_path": "$2", "use_stdin": false, "num_threads": 8, "stack_size_bytes": 536870912, "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"],
  "unpermitted_axiom_hard_error": true, "nat_extension": true, "string_extension": true, "pp_declars": [$(echo $3 | sed 's/[^ ][^ ]*/"&"/g; s/ /, /g')], "pp_options": { "proofs": false, "width": 120 },
  "print_axioms": true, "pp_to_stdout": false, "pp_output_path": "$N/$1.pp.txt", "print_success_message": true }
JSON
: > $N/$1.pp.txt; timeout 3400 $T/nanoda_lib/target/release/nanoda_bin $N/$1.json > $N/$1.log 2>&1; echo "nanoda $1 : code $? ; $(tail -n 2 $N/$1.log | tr '\n' ' ' | cut -c1-300)"; }
echo "== nanoda ($(git -C $T/nanoda_lib rev-parse --short HEAD), $(grep -m1 '^version' $T/nanoda_lib/Cargo.toml))"; nanoda preuve $N/export.ndjson "$DECLS"
echo "== temoins faux (les noyaux doivent les refuser)"
F=$N/faux; rm -rf $F; mkdir -p $F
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
import CheckStatement4D
open Lean OneBoxTest4D
/-- Le theoreme 1 sans la seconde inegalite. -/
def TestSansFlux : Prop :=
  ∀ Z, TwistedFamily Z → ∀ n : ℕ, 0 < n → 4 ∣ n → 0 < W Z ![2 * n, 2 * n, 2 * n, 2 * n] ∧
      W Z ![3 * n / 2, 2 * n, 2 * n, 2 * n] ^ 4 ≤ (1 + 1 / 200) * W Z ![2 * n, 2 * n, 2 * n, 2 * n] ^ 3 →
    ∀ M : ℕ, Even M → 8 * n ≤ M → ∀ {J : Type} {t : J → ℝ}, Traces t (fun a => Z (fun _ => false) ![a, M, M, M]) → Gap t (1 / (4 * n))
/-- Cet enonce est faux : l'exemple (c). Preuve ordinaire, acceptee par Lean. -/
theorem testSansFlux_faux : ¬ TestSansFlux := fun H => by
  obtain ⟨-, -, Z, hZ, h, hM⟩ := CheckStatement4D.examples
  obtain ⟨J, t, ht, no⟩ := hM 32 (by norm_num)
  exact no _ (by norm_num) (H Z hZ 4 (by norm_num) (dvd_refl 4) (h 4 (by norm_num) (dvd_refl 4)) 32 (by decide) (by norm_num) ht)
#print axioms testSansFlux_faux
set_option debug.skipKernelTC true in
run_meta do
  addDecl <| .thmDecl { name := `TemoinFaux3, levelParams := [], type := mkConst ``TestSansFlux, value := mkConst ``CheckStatement4D.test }
LEAN
export LEAN_PATH=$LP:$F
for k in 1 2 3; do
  (cd $P && lake env lean -R $F -o $F/TemoinFaux$k.olean $F/TemoinFaux$k.lean > $F/$k.out 2>&1; echo "temoin $k compile par Lean : code $? (attendu 0) $(grep -m1 "axioms" $F/$k.out | cut -c1-160)")
  [ $k != 1 ] && { $T/lean4lean/.lake/build/bin/lean4lean TemoinFaux$k > $N/l4l.txt 2>&1; c=$?; echo "lean4lean temoin $k : code $c (attendu : pas 0) ; $(tail -n 3 $N/l4l.txt | tr '\n' ' ' | cut -c1-300)"; }
  $T/lean4export/.lake/build/bin/lean4export TemoinFaux$k -- $BUILTINS TemoinFaux$k > $F/faux$k.ndjson 2> $F/$k.err; nanoda faux$k $F/faux$k.ndjson TemoinFaux$k
  grep -i -m3 'axiom\|mismatch\|error\|assert' $N/faux$k.log | cut -c1-220
done
rm -f $N/export.ndjson $F/*.ndjson
date '+%F %T'; echo FINI
