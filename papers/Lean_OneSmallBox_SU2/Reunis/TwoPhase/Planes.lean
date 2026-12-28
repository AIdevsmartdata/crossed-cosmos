/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Rates
import TwoPhase.Kernels
import OneBox.TransferPositivity

/-!
# The partition functions of SU(2) satisfy the hypotheses of the abstract criteria

The axis 0 is the time, the axis 1 the width, and the short axis 2 has the fixed length `s`. The unit of length `u` is two lattice steps for every real `β` (`κ = 1`), or one lattice step for `β ≥ 0`, where
the transfer operator is nonnegative (`κ = 2`). The only input from the lattice is the symmetry `Z8_sym01`, the reading of the sectors as traces of kernels (`secteur8_cyc`, `lecture8`), and the positivity of
the weights.
-/

noncomputable section

namespace TwoPhase

open MeasureTheory ChaineHaar ChaineHaar.Haar OneBox Haar3 Haar3.Aire Haar3.Aire.Flux Haar3.Torsions Haar3.Cube

/-- Every partition function with twists is positive: it is the integral of a positive function. -/
theorem Z8_pos (β : ℝ) (x y z : Bool) (a b c : ℕ) : 0 < Z8 β x y z a b c := integral_poidsK_pos _ _

theorem sector_continuous (β : ℝ) (z h₁ h₂ : Bool) (a b : ℕ) : Continuous (Function.uncurry (noyauS8 β z h₁ h₂ a b)) :=
  partie_continue (flip_continue8 a b) (partie_continue (flip1_continue8 a b) (noyau8_continu β z a b) _) _

/-! ## Traces of kernels are sums of powers -/

section Spectrum

variable {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X] {μ : Measure X} [IsProbabilityMeasure μ] {K : X → X → ℝ}

/-- Squares of real numbers whose power sums are the traces of the kernel: the unit of time is two steps. -/
theorem Family.of_traces {f : ℕ → ℝ} {J : Type} {l : J → ℝ} (h : ∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (f a)) : Family 1 (fun k => f (2 * k)) (fun j => l j ^ 2) where
  nonneg j := sq_nonneg _
  summable := by simpa only [pow_one] using (h 2 le_rfl).summable
  sum {k} hk := by
    simp only [← pow_mul]
    exact (h (2 * k) (by omega)).tsum_eq.symm

/-- Nonnegative numbers whose power sums are the traces of the kernel: the unit of time is one step. -/
theorem Family.of_traces_pos {f : ℕ → ℝ} {J : Type} {l : J → ℝ} (h : ∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (f a)) (h0 : ∀ j, 0 ≤ l j) : Family 2 (fun k => f (1 * k)) l where
  nonneg := h0
  summable := (h 2 le_rfl).summable
  sum {k} hk := by simpa only [one_mul] using (h k hk).tsum_eq.symm

end Spectrum

/-- The traces over the sectors are sums of powers, for the unit `u` and the exponents `k ≥ κ`. This is all that the criteria use of the lattice, with the symmetry and the positivity of the weights. -/
def Reading (β : ℝ) (s u κ : ℕ) : Prop :=
  1 ≤ κ ∧ ∀ (x h₁ h₂ : Bool) (b : ℕ), ∃ (J : Type) (z : J → ℝ), Family κ (fun a => secteur (Z8 β) x h₁ h₂ (u * a) (u * b) s) z

theorem reading_even (β : ℝ) (s : ℕ) : Reading β s 2 1 := by
  refine ⟨le_rfl, fun x h₁ h₂ b => ?_⟩
  obtain ⟨C, hC0, hCb⟩ := exists_bound (sector_continuous β x h₁ h₂ s (2 * b))
  obtain ⟨J, -, l, -, h⟩ := exists_spectrum (μ := mesTranche2 s (2 * b)) (sector_continuous β x h₁ h₂ s (2 * b)) hC0 hCb (noyauS8_symm β x h₁ h₂ _ _)
  exact ⟨J, _, (Family.of_traces h).congr fun k hk => secteur8_cyc β x h₁ h₂ (2 * b) s (by omega : 1 ≤ 2 * k)⟩

theorem reading_pos {β : ℝ} (hβ : 0 ≤ β) (s : ℕ) : Reading β s 1 2 := by
  refine ⟨one_le_two, fun x h₁ h₂ b => ?_⟩
  obtain ⟨J, z, h0, hs, h⟩ := cyc_isPowerSum (μ := mesTranche2 s (1 * b)) (sector_continuous β x h₁ h₂ s (1 * b)) (noyauS8_symm β x h₁ h₂ _ _) (posForm_sector hβ x h₁ h₂ s (1 * b))
  refine ⟨J, z, ⟨h0, hs, fun {k} hk => ?_⟩⟩
  rw [secteur8_cyc β x h₁ h₂ (1 * b) s (by omega : 1 ≤ 1 * k), one_mul k]
  exact h k hk

/-! ## The eight twists: criterion 2 -/

/-- A quarter of the sum over `y`, `z`: the trace over the neutral sector. -/
theorem neutral_eq (β : ℝ) (x : Bool) (a b s : ℕ) :
    secteur (Z8 β) x false false a b s = (Z8 β x false false a b s + Z8 β x false true a b s + Z8 β x true false a b s + Z8 β x true true a b s) / 4 := by
  unfold secteur
  simp only [Fintype.sum_bool, Haar3.Cube.sg, Bool.false_and, Bool.false_eq_true, ite_false]
  ring

theorem sectors_eight {β : ℝ} {s u κ : ℕ} (R : Reading β s u κ) : Sectors κ (fun x a b => secteur (Z8 β) x false false (u * a) (u * b) s) where
  pos := R.1
  symm {a b} _ _ := by
    simp only [neutral_eq]
    simp only [Z8_sym01 β _ _ _ (u * a) (u * b)]
    ring
  family x b _ := R.2 x false false b
  dom {a b} ha _ := by
    -- the trace over the sector `h₁ = true` of the exchanged box is nonnegative
    have pos : ∀ y, 0 ≤ secteur (Z8 β) y true false (u * b) (u * a) s := fun y => by
      obtain ⟨J, z, F⟩ := R.2 y true false a
      exact F.value_nonneg (by assumption)
    have p0 := pos false
    have p1 := pos true
    unfold secteur at p0 p1
    simp only [Fintype.sum_bool, Haar3.Cube.sg, Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_true, ite_false] at p0 p1
    simp only [neutral_eq]
    simp only [Z8_sym01 β _ _ _ (u * a) (u * b)]
    linarith

theorem sum_eight (β : ℝ) (a b s : ℕ) :
    ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z a b s = 4 * (secteur (Z8 β) false false false a b s + secteur (Z8 β) true false false a b s) := by
  simp only [neutral_eq, Fintype.sum_bool]
  ring

theorem sum_eight_pos (β : ℝ) (a b s : ℕ) : 0 < secteur (Z8 β) false false false a b s + secteur (Z8 β) true false false a b s := by
  simp only [neutral_eq]
  have := Z8_pos β
  linarith [this false false false a b s, this false false true a b s, this false true false a b s, this false true true a b s,
    this true false false a b s, this true false true a b s, this true true false a b s, this true true true a b s]

/-! ## The four twists: criterion 1 -/

/-- Half of the sum over `y`: the trace over the states which are even under the centre, on the ordinary section (`x = false`) or on the section with a twist (`x = true`). -/
def evenTrace (β : ℝ) (s : ℕ) (x : Bool) (a b : ℕ) : ℝ := (Z8 β x false false a b s + Z8 β x true false a b s) / 2

/-- The trace over the states of the ordinary section which are odd under the centre. -/
def oddTrace (β : ℝ) (s a b : ℕ) : ℝ := (Z8 β false false false a b s - Z8 β false true false a b s) / 2

theorem evenTrace_eq (β : ℝ) (s : ℕ) (x : Bool) (a b : ℕ) : evenTrace β s x a b = secteur (Z8 β) x false false a b s + secteur (Z8 β) x false true a b s := by
  unfold evenTrace secteur
  simp only [Fintype.sum_bool, Haar3.Cube.sg, Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_true, ite_false]
  ring

theorem sectors_four {β : ℝ} {s u κ : ℕ} (R : Reading β s u κ) : Sectors κ (fun x a b => evenTrace β s x (u * a) (u * b)) where
  pos := R.1
  symm {a b} _ _ := by
    unfold evenTrace
    simp only [Z8_sym01 β _ _ _ (u * a) (u * b)]
    ring
  family x b _ := by
    obtain ⟨J, z, F⟩ := R.2 x false false b
    obtain ⟨J', w, G⟩ := R.2 x false true b
    exact ⟨J ⊕ J', _, (F.union G R.1).congr fun k _ => evenTrace_eq β s x _ _⟩
  dom {a b} _ hb := by
    have pos : ∀ y h₂, 0 ≤ secteur (Z8 β) y true h₂ (u * b) (u * a) s := fun y h₂ => by
      obtain ⟨J, z, F⟩ := R.2 y true h₂ a
      exact F.value_nonneg hb
    have p0 := add_nonneg (pos false false) (pos false true)
    have p1 := add_nonneg (pos true false) (pos true true)
    unfold secteur at p0 p1
    simp only [Fintype.sum_bool, Haar3.Cube.sg, Bool.false_and, Bool.true_and, Bool.false_eq_true, ite_true, ite_false] at p0 p1
    unfold evenTrace
    simp only [Z8_sym01 β _ _ _ (u * a) (u * b)]
    linarith

theorem odd_four {β : ℝ} {s u κ : ℕ} : OddStates κ (fun x a b => evenTrace β s x (u * a) (u * b)) (fun a b => oddTrace β s (u * a) (u * b)) where
  le {a b} _ _ := by
    unfold evenTrace oddTrace
    linarith [Z8_pos β false true false (u * a) (u * b) s]
  near {a b} _ _ := by
    unfold evenTrace oddTrace
    rw [Z8_sym01 β false true false (u * a) (u * b)]
    linarith [Z8_pos β true true false (u * b) (u * a) s]

theorem even_four_pos (β : ℝ) (s a b : ℕ) : 0 < evenTrace β s false a b + evenTrace β s true a b := by
  unfold evenTrace
  linarith [Z8_pos β false false false a b s, Z8_pos β false true false a b s, Z8_pos β true false false a b s, Z8_pos β true true false a b s]

/-! ## The traces of the even and of the odd part of the transfer kernel -/

/-- The part of sign `e = ±1` of the transfer kernel under the flip of the links along the short axis. -/
theorem trace_part (β : ℝ) (s L : ℕ) {e : ℝ} (he : e * e = 1) {a : ℕ} (ha : 1 ≤ a) :
    Noyau.cyc (mesTranche2 s L) (partie (Haar3.Aire.flip s L) (noyau2 β s L) e) a = (Z8 β false false false a L s + e * Z8 β false true false a L s) / 2 := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le' ha
  rw [cyc_partie _ (noyau2_borne β s L) (flip_preserve s L) (flip_flip s L) (noyau2_flip_flip β s L) he m]
  have h1 : Noyau.cyc (mesTranche2 s L) (noyau2 β s L) (m + 1) = Z8 β false false false (m + 1) L s := by
    rw [Z8_sym02, Z8_sans, Z3_cyc]
  have h2 : ∫ x, Noyau.iter (mesTranche2 s L) (noyau2 β s L) m (Haar3.Aire.flip s L x) x ∂(mesTranche2 s L) = Z8 β false true false (m + 1) L s := by
    rw [Z8_sym02]
    exact (lecture8 β false true false s L m).symm
  rw [h1, h2]

end TwoPhase
