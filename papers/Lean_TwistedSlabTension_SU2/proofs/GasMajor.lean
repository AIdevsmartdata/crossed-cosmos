import Zero
import YM.Work.H03
import YM.RG.ActivityBounds

/-!
# Positive majorant of the forced gas

The new coefficients read only the flags meeting the old supports. Their
suprema are intrinsic, so the original permutations of whole labels work
even when the witnesses to the site budgets have no equivariance.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open Lattice Wilson RG MeasureTheory
open scoped BigOperators Classical

section Majorant
variable {G : Gauge} {s : Side} {p : BudgetPoint} {δ w σ C Λ : ℝ}
variable {a : Activities G s} {Q : Rep G s}

def sharpAddress (d : ForcedAddress G s) : ForcedAddress G s :=
  { d with extraTest := fun _ => True }

def sharpPrice (a : Activities G s) (i : ℕ) : ℝ :=
  sSup (Set.range (fun U => ‖a.K i U‖))

def sharpValue (a : Activities G s) (p : BudgetPoint) (i : ℕ) (U : Config G s) : ℝ :=
  if (sharpAddress (a.forced i)).eligible p.threshold U then sharpPrice a i else 0

def sharpK (a : Activities G s) (p : BudgetPoint) : Activities G s :=
  { a with forced := fun i => sharpAddress (a.forced i), K := sharpValue a p }

private lemma sharpPrice_bounds {i : ℕ} {b : ℝ} (hb : ∀ U, ‖a.K i U‖ ≤ b) :
    (0 ≤ sharpPrice a i ∧ ∀ U, ‖a.K i U‖ ≤ sharpPrice a i) ∧ sharpPrice a i ≤ b := by
  have hr : ∀ y ∈ Set.range (fun U => ‖a.K i U‖), y ≤ b := by
    rintro _ ⟨U, rfl⟩
    exact hb U
  have hu (U : Config G s) : ‖a.K i U‖ ≤ sharpPrice a i :=
    le_csSup ⟨_,hr⟩ (Set.mem_range_self U)
  exact ⟨⟨(norm_nonneg _).trans (hu 1), hu⟩, csSup_le (Set.range_nonempty _) hr⟩

private lemma sharpPrice_moves {r : Signed} {b : Site s} (m : a.Moves r b) (i : ℕ) :
    sharpPrice a (m.kp i) = sharpPrice a i := by
  have onto : Function.Surjective (pull r b : Config G s → Config G s) := by
    intro U
    refine ⟨pull r⁻¹ (-((r⁻¹).act b)) U, ?_⟩
    rw [pull_pull, show affine r⁻¹ (-((r⁻¹).act b)) b = (0 : Site s) by simp [affine],
      inv_mul_cancel, pull_one]
    funext e
    simp [Lattice.translate]
  unfold sharpPrice
  apply congrArg sSup
  ext y
  constructor
  · rintro ⟨U,rfl⟩
    exact ⟨pull r b U, congrArg (fun z : ℝ => ‖z‖) (m.valuesK i U).symm⟩
  · rintro ⟨U,rfl⟩
    obtain ⟨V,rfl⟩ := onto U
    exact ⟨V, congrArg (fun z : ℝ => ‖z‖) (m.valuesK i V)⟩

lemma sharpK_valid (h : a.Valid p δ w) : (sharpK a p).Valid p δ w := by
  refine ⟨⟨h.regular.smooth, h.regular.at_flat, h.regular.vanish⟩,
    ?_, ?_, h.boundE, ?_⟩
  · have tm (i : ℕ) : MeasurableSet {U | (sharpAddress (a.forced i)).extraTest U} := by
      exact MeasurableSet.univ
    refine ⟨?_, fun _ _ _ => Iff.rfl, ?_, tm, ?_, fun _ _ _ _ _ => rfl, ?_⟩
    · intro i k U
      change sharpValue a p i (gauge k U) = sharpValue a p i U
      have he := Work.H03.eligible_gauge p.threshold (sharpAddress (a.forced i)) k U Iff.rfl
      simp only [sharpValue, he]
    · intro i
      change Measurable (sharpValue a p i)
      unfold sharpValue
      exact Measurable.ite (Work.H03.eligible_measurable _ _ (tm i))
        measurable_const measurable_const
    · intro i U V ha hf
      change sharpValue a p i U = sharpValue a p i V
      have he := Work.H03.eligible_reads p.threshold (sharpAddress (a.forced i))
        (fun _ _ _ _ => rfl) U V ha hf
      simp only [sharpValue, he]
    · intro i U hn
      by_contra he
      exact hn (show sharpValue a p i U = 0 from if_neg he)
  · intro r b
    obtain ⟨m⟩ := h.moves r b
    refine ⟨⟨m.ep, m.kp, m.reg_site, m.reg_support, m.forced_support,
      m.forced_inventory, fun _ _ => Iff.rfl, m.valuesE, ?_⟩⟩
    intro i U
    change sharpValue a p (m.kp i) U = sharpValue a p i (pull r b U)
    have he := Work.H03.eligible_send r b p.threshold U
      (sharpAddress (a.forced i)) (sharpAddress (a.forced (m.kp i)))
      (m.forced_support i) (m.forced_inventory i) Iff.rfl
    simp only [sharpValue, he, sharpPrice_moves m i]
  · obtain ⟨b,hb,hs⟩ := h.boundK
    refine ⟨b, fun i => ⟨(hb i).1, fun U => ?_⟩, hs⟩
    have hu := sharpPrice_bounds (a := a) (i := i) (hb i).2
    change ‖sharpValue a p i U‖ ≤ b i
    unfold sharpValue
    split
    · rw [Real.norm_eq_abs, abs_of_nonneg hu.1.1]
      exact hu.2
    · rw [norm_zero]
      exact (hb i).1

private lemma sharpK_same {U V : Config G s}
    (hf : flags p.threshold U = flags p.threshold V) (b : Finset ℕ) :
    (sharpK a p).admissible p V b ↔ a.admissible p U b := by
  unfold Activities.admissible
  rw [hf]
  exact Iff.rfl

lemma sharpK_occurrence (h : a.Valid p δ w) {U V : Config G s}
    (hf : flags p.threshold U = flags p.threshold V) (b : Finset ℕ) :
    ‖a.gasOccurrence p b U‖ ≤ (sharpK a p).gasOccurrence p b V := by
  unfold Activities.gasOccurrence
  by_cases hb : a.admissible p U b
  · rw [if_pos hb, if_pos ((sharpK_same (a := a) hf b).mpr hb), norm_prod]
    refine Finset.prod_le_prod (fun _ _ => norm_nonneg _) ?_
    intro i _
    obtain ⟨c,hc,_⟩ := h.boundK
    have hp := (sharpPrice_bounds (a := a) (i := i) (hc i).2).1
    change ‖a.K i U‖ ≤ sharpValue a p i V
    unfold sharpValue
    split
    · exact hp.2 U
    · next he =>
        have hz : a.K i U = 0 := by
          by_contra hn
          apply he
          exact ⟨hf ▸ (h.forced.permit i U hn).1, trivial⟩
        rw [hz, norm_zero]
  · rw [if_neg hb, if_neg (mt (sharpK_same (a := a) hf b).mp hb), norm_zero]

lemma sharpK_gas (h : a.Valid p δ w) {U V : Config G s}
    (hf : flags p.threshold U = flags p.threshold V) :
    |a.gas p U| ≤ (sharpK a p).gas p V := by
  have hs := (Activities.gasSeries h).absolute U
  have ht := (Activities.gasSeries (sharpK_valid h)).summable V
  rw [← Real.norm_eq_abs]
  exact (norm_tsum_le_tsum_norm hs).trans
    (hs.tsum_le_tsum (sharpK_occurrence h hf) ht)

lemma sharpK_flags (a : Activities G s) {U V : Config G s}
    (hf : flags p.threshold U = flags p.threshold V) :
    (sharpK a p).gas p U = (sharpK a p).gas p V := by
  unfold Activities.gas
  apply tsum_congr
  intro b
  unfold Activities.gasOccurrence
  by_cases hb : a.admissible p U b
  · rw [if_pos ((sharpK_same (a := a) (p := p) (U := U) rfl b).mpr hb),
      if_pos ((sharpK_same (a := a) hf b).mpr hb)]
    apply Finset.prod_congr rfl
    intro i _
    change sharpValue a p i U = sharpValue a p i V
    have he : (sharpAddress (a.forced i)).eligible p.threshold U ↔
        (sharpAddress (a.forced i)).eligible p.threshold V := by
      unfold ForcedAddress.eligible
      rw [hf]
      rfl
    unfold sharpValue
    by_cases hz : (sharpAddress (a.forced i)).eligible p.threshold U
    · rw [if_pos hz, if_pos (he.mp hz)]
    · rw [if_neg hz, if_neg (mt he.mpr hz)]
  · rw [if_neg (mt (sharpK_same (a := a) (p := p) (U := U) rfl b).mp hb),
      if_neg (mt (sharpK_same (a := a) hf b).mp hb)]

def sharpRep (Q : Rep G s) : Rep G s :=
  { Q with activities := sharpK Q.activities Q.p }

lemma sharpRep_lawful (h : Q.Lawful σ C Λ δ w) : (sharpRep Q).Lawful σ C Λ δ w :=
  ⟨h.paths, sharpK_valid h.labels⟩

lemma sharpRep_gas (h : Q.Lawful σ C Λ δ w) {U V : Config G s}
    (hf : flags Q.p.threshold U = flags Q.p.threshold V) :
    |Q.activities.gas Q.p U| ≤ (sharpRep Q).activities.gas Q.p V :=
  sharpK_gas h.labels hf

lemma sharpRep_nonneg (h : Q.Lawful σ C Λ δ w) (U : Config G s) :
    0 ≤ (sharpRep Q).eval U := by
  exact mul_nonneg (Real.exp_pos (Q.exponent U)).le
    ((abs_nonneg _).trans (sharpRep_gas h (U := U) (V := U) rfl))

lemma sharpRep_good (Q : Rep G s) {U : Config G s} (hu : flags Q.p.threshold U = ∅) :
    (sharpRep Q).eval U = Q.eval U := by
  change Real.exp (Q.exponent U) * (sharpRep Q).activities.gas Q.p U =
    Real.exp (Q.exponent U) * Q.activities.gas Q.p U
  rw [(sharpRep Q).activities.gas_one Q.p hu, Q.activities.gas_one Q.p hu]

lemma sharpRep_eval_le (h : Q.Lawful σ C Λ δ w) (U : Config G s) :
    |Q.eval U| ≤ (sharpRep Q).eval U := by
  rw [Rep.eval, abs_mul, abs_of_pos (Real.exp_pos _)]
  exact mul_le_mul_of_nonneg_left (sharpRep_gas h (U := U) (V := U) rfl) (Real.exp_pos _).le

end Majorant

open RG.Shoot RG.Supply Org Roost

variable {G : Gauge} {X : Metals G} {D : Rolls X.p} {A : Alloy X D}
    {N m n : ℕ} {Q : Rep G (A.B.a.S.side m n)}

lemma sharpRep_lives (h : Lives (Roof.spatial A).bake N m n Q) :
    Lives (Roof.spatial A).bake N m n (sharpRep Q) :=
  ⟨h.path, h.point, h.clip, sharpRep_lawful h.valid, trivial⟩

end YM.PhysicalNext.Repeat.ClearanceR

