#!/bin/bash
# Independent kernels for this package. Usage: verify_kernels.sh PACKAGE_DIR TOOLS_DIR > second_kernels.txt
# PACKAGE_DIR: this package, already compiled with "lake build". TOOLS_DIR holds three compiled tools:
#   lean4export  https://github.com/leanprover/lean4export  tag v4.34.0            commit 076e8e57707e813375e8f9da8bf989799ace9680   (lake build)
#   lean4lean    https://github.com/digama0/lean4lean       branch arena-v4.34.0   commit d51e8adaabaaed19d838adbece49757d2a770b3c   (lake build lean4lean)
#   nanoda_lib   https://github.com/ammkrn/nanoda_lib                              commit 7aa17cf6d5aca6a298db935f5a317076db2d1e25   (cargo build --release)
# (1) lean4lean checks each module; (2) lean4export writes the main theorems and everything they use; (3) nanoda checks that file, where any axiom
# beyond propext, Classical.choice and Quot.sound is an error; (4) three false statements must be refused.
P=$(readlink -f "$1") || exit 64; T=$(readlink -f "$2") || exit 64; N=$(mktemp -d); trap 'rm -r "$N"' EXIT; cd "$P" || exit 71
E=$T/lean4export/.lake/build/bin/lean4export; L=$T/lean4lean/.lake/build/bin/lean4lean; K=$T/nanoda_lib/target/release/nanoda_bin
M="Model HaarParts Walks Weights Expansion Geometry Averages Counting Proposition Checks Slices TorusTrace Spectral SliceKernel OddPolynomials OddGap Fidelity"
M="$M StatesDefinitions StatesOnTorus StatesReflection StatesFolding StatesPolynomials StatesDensity StatesLimits StatesAbsolute StatesTheorem StatesFidelity"
S="Statement CheckStatement StatementStates CheckStates"
D="CheckStates.theorem_1_1 CheckStates.infiniteVolumeScreening CheckStates.equality_at_zero CheckStatement.screening CheckStatement.oddSectorGap CheckStatement.left_side_pos CheckStatement.two_sites"
D="$D Ecran.theoreme_1_1 Ecran.ecrantage_etats Ecran.ecrantage_lu Ecran.LimitePeriodique.reflexion_positive Ecran.limite_faible Ecran.mesurable_tribu_iff Ecran.temoin_limite Ecran.egalite_zero"
D="$D Ecran.exempleJauge_admissible Ecran.exemple_ecrante Ecran.lecture_tore Ecran.lecture_Z Ecran.trou_impair Ecran.proposition_2_1 Ecran.Fidelite.proposition_2_1_relue Ecran.deux_points Ecran.monomes"
B="Nat String String.mk Char Char.ofNat List eagerReduce Quot Quot.mk Quot.lift Quot.ind propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight"
date -u '+%F %T UTC'; lean --version; for m in $M; do sha256sum Ecran/$m.lean; done; for m in $S; do sha256sum $m.lean; done
LP=$(lake env printenv LEAN_PATH); export LEAN_PATH=$LP
echo "== lean4lean ($(git -C $T/lean4lean rev-parse --short HEAD))"
for m in $(for x in $M; do echo Ecran.$x; done) $S; do o=$($L $m 2>&1); c=$?; echo "$m: $(echo "$o" | grep -o 'checked [0-9]* declarations' | tail -n 1), exit code $c"; done
echo "== lean4export ($(git -C $T/lean4export rev-parse --short HEAD)), $(echo $D | wc -w) theorems with everything they use"
$E CheckStates -- $B $D > $N/export.ndjson 2> $N/err; echo "exit code $?, $(wc -l < $N/export.ndjson) lines, sha256 $(sha256sum < $N/export.ndjson | cut -c1-64)"; head -n 3 $N/err
nanoda() { cat > $N/$1.json <<JSON
{ "export_file_path": "$2", "use_stdin": false, "num_threads": 8, "stack_size_bytes": 536870912, "permitted_axioms": ["propext", "Classical.choice", "Quot.sound"],
  "unpermitted_axiom_hard_error": true, "nat_extension": true, "string_extension": true, "pp_declars": [$(echo $3 | sed 's/[^ ][^ ]*/"&"/g; s/ /, /g')], "pp_options": { "proofs": false, "width": 120 },
  "print_axioms": true, "pp_to_stdout": false, "pp_output_path": "$N/$1.pp.txt", "print_success_message": true }
JSON
: > $N/$1.pp.txt; $K $N/$1.json > $N/$1.log 2>&1; echo "$1: exit code $?, $(grep -i -m1 'no errors\|error\|assert' $N/$1.log | cut -c1-200)"; }
echo "== nanoda ($(git -C $T/nanoda_lib rev-parse --short HEAD), $(grep -m1 '^version' $T/nanoda_lib/Cargo.toml))"; nanoda proof $N/export.ndjson "$D"
echo "== false statements"
echo "FalseOne: 1 = 2 by sorry; nanoda must refuse the axiom sorryAx"
echo "FalseTwo: 1 = 2 by an ill-typed proof, added without check; both kernels must refuse it"
echo "FalseThree: the screening bound of the periodic limits with t + 1 in the place of t, \"proved\" by the proof of the true bound, added without check; both kernels must refuse it"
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
cat > $F/FalseThree.lean <<'LEAN'
import CheckStates
open Lean MeasureTheory ElectricScreening
open scoped ComplexConjugate
/-- `ScreeningBound` with `t + 1` in the place of `t` on the right side. -/
def TooStrong {d : ℕ} (β : ℝ) (ν : Measure (ZField d)) : Prop :=
  ∀ (j : Fin d) (t : ℕ) (F G : ZField d → ℂ), Measurable F → Measurable G → MemLp F 2 ν → MemLp G 2 ν →
    DependsOnlyOn {x | x j ≤ 0} F → DependsOnlyOn {x | (t : ℤ) ≤ x j} G → (IsOdd ν F ∨ IsOdd ν G) →
      ‖∫ ω, conj (F ω) * G ω ∂ν - conj (∫ ω, F ω ∂ν) * ∫ ω, G ω ∂ν‖
        ≤ Real.exp (-(rate d * (t + 1) / β)) * √(∫ ω, ‖F ω‖ ^ 2 ∂ν) * √(∫ ω, ‖G ω‖ ^ 2 ∂ν)
def TheFalseStatement : Prop := ∀ (d : ℕ) (β : ℝ), 2 ≤ d → 1 ≤ β → ∀ μ : Measure (ZField d), IsPeriodicLimit β μ → TooStrong β μ
def TheTrueStatement : Prop := ∀ (d : ℕ) (β : ℝ), 2 ≤ d → 1 ≤ β → ∀ μ : Measure (ZField d), IsPeriodicLimit β μ → ScreeningBound β μ
theorem trueProof : TheTrueStatement := fun d β hd hβ μ hμ => ((CheckStates.infiniteVolumeScreening d β hd hβ).2.1 μ hμ).2
/-- It is indeed false: at `t = 0` the true bound is an equality between positive numbers. -/
theorem itIsFalse : ¬TheFalseStatement := fun H => by
  obtain ⟨μ, hμ⟩ := (CheckStates.infiniteVolumeScreening 2 1 le_rfl le_rfl).1
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ := CheckStates.equality_at_zero le_rfl hμ 0 (x := 0) rfl
  have h := H 2 1 le_rfl le_rfl μ hμ 0 0 _ _ h1 h1 h2 h2 h3 h4 (Or.inl h5)
  have hr : 0 < rate 2 := by rw [CheckStatement.rate_eq]; linarith [Ecran.Fidelite.cPublie_valeurs.1.1]
  have he : Real.exp (-(rate 2 * (((0 : ℕ) : ℝ) + 1) / 1)) < 1 := Real.exp_lt_one_iff.2 (by rw [Nat.cast_zero, zero_add, mul_one, div_one]; linarith)
  have hA := mul_pos (Real.sqrt_pos.2 h7) (Real.sqrt_pos.2 h7)
  rw [h6, mul_assoc] at h
  nlinarith
set_option debug.skipKernelTC true in
run_meta addDecl <| .thmDecl { name := `FalseThree, levelParams := [], type := mkConst ``TheFalseStatement, value := mkConst ``trueProof }
#print axioms itIsFalse
LEAN
export LEAN_PATH=$LP:$F
for k in FalseOne FalseTwo FalseThree; do
  lake env lean -R $F -o $F/$k.olean $F/$k.lean > $F/$k.out 2>&1; echo "$k compiled by Lean, exit code $? (0 expected: the test is that the other kernels refuse it)"; grep "error\|'itIsFalse' depends" $F/$k.out
  [ $k != FalseOne ] && { o=$($L $k 2>&1); echo "lean4lean on $k: exit code $?, $(echo "$o" | grep -i -m1 'mismatch\|expected to have type' | cut -c1-160)"; }
  $E $k -- $B $k > $F/$k.ndjson 2> $F/err; nanoda $k $F/$k.ndjson $k
done
date -u '+%F %T UTC'
