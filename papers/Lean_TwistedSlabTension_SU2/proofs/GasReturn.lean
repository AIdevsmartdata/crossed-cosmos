import GasExplicit

/-!
Physical sector comparison for the auxiliary positive chain. The
normalizer always comes from the original Wilson measure at cutoff N.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Function Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical

open Legato
set_option maxRecDepth 8192

variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}

def gasZ81 (H : History G81) (N : ℕ) :=
  partition G81 (H.S.side N 0) (H.β N 0 N)

def gasP81 (H : History G81) (N : ℕ) (u v : Om) :=
  (law G81 (H.S.side N 0) (H.β N 0 N)).real (Sector (H.S.side N 0) (gasHol81 u v))

def gasLeak81 (H : History G81) (N h : ℕ) (M : ℝ) :=
  6 * M * (((H.S.period 0).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2)) * (1/3)^N +
  8 * M * (((H.S.period 0).val : ℝ)^4 * Real.exp (-401*H.levels.clock.bar/2)) * (1/3)^h

private lemma gasConvert {z g Z B P : ℝ} (hg : 0 < g) (hz : g ≤ z) (hp : 0 < Z)
    (log_bound : Real.log (z/g) ≤ B) (scale : g/Z ≤ P) :
    (z-g)/Z ≤ (Real.exp B - 1) * P := by
  have he : z/g ≤ Real.exp B := by
    exact (Real.log_le_iff_le_exp (div_pos (hg.trans_le hz) hg)).mp log_bound
  have hb : 1 ≤ Real.exp B := le_trans ((one_le_div hg).mpr hz) he
  calc
    _ = (z/g-1)*(g/Z) := by field_simp <;> ring
    _ ≤ _ := mul_le_mul (sub_le_sub he le_rfl) scale (div_pos hg hp).le (sub_nonneg.mpr hb)

def gasBudget81 (M : ℝ) : Prop :=
  ∀ H : History G81, H.Selected → 1 ≤ H.levels.clock.bar →
    H.levels.clock.kernel.penalty = 401 → ∀ N h : ℕ, h ≤ N →
    (law G81 (H.S.side N 0) (H.β N 0 N)).real (Plat (proj Om) _)ᶜ +
      (∑ j ∈ Finset.Ico h N, loss H N 0 j (proj Om)) ≤ gasLeak81 H N h M

theorem gasBudget81_exists : ∃ M : ℝ, 0 < M ∧ gasBudget81 M := by
  obtain ⟨M,hm,hp⟩ := copies_penalty_budget Om om81_large
  exact ⟨M,hm,fun H sel bar pen N h cut => hp H sel bar pen N 0 h cut⟩

set_option maxHeartbeats 5600000 in
theorem physicalMass81 {M : ℝ} (hb : gasBudget81 M) (B : Org.Bolt A)
    (bar : 1 ≤ A.B.a.clock.bar) (pen : A.B.a.clock.kernel.penalty = 401)
    (N h : ℕ) (cut : h ≤ N) (Q : ∀ i, i ≤ h → PostRep A 0 i)
    (safe : ∀ i (hi : i ≤ h), SafePost A N 0 (ladderRadius A.B.a h) i (Q i hi))
    (good : ∀ U, flags (B.history N 0 h).p.threshold U = ∅ →
        (Q h le_rfl).eval U = (B.history N 0 h).eval U)
    (u v : Om)
    (pos : 0 < bucket (marked (tag81 A u v)) Q h)
    (bd : Real.log (bucket (tag81 A u v) Q h / bucket (marked (tag81 A u v)) Q h) ≤
          gasBound81 A h Q (noiseConstant G81)) :
    let H := A.B.bake.make B.history
    (bucket (tag81 A u v) Q h - bucket (marked (tag81 A u v)) Q h) / gasZ81 H N ≤
      (Real.exp (gasBound81 A h Q (noiseConstant G81)) - 1) *
        (gasP81 H N u v + gasLeak81 H N h M) := by
  let H := A.B.bake.make B.history
  let T := tag81 A u v
  have ht : MeasurableSet (T h) := sec_meas (fibers Om) _
  have sub : marked T h ⊆ T h := fun _ hU => hU.2
  have hm : MeasurableSet (marked T h) := (goodSites_measurable A 0 h).inter ht
  have hz : bucket (marked T) Q h ≤ bucket T Q h := by
    simp only [bucket,dif_pos (le_refl h)]
    exact setIntegral_mono_set (safe h le_rfl).integrable.integrableOn
      (Eventually.of_forall (safe h le_rfl).2.2.2) (Eventually.of_forall fun _ hx => sub hx)
  have he : bucket (marked T) Q h ≤
      ∫ U in T h, (H.rep N 0 h).eval U ∂prior G81 (H.S.side h 0) := by
    rw [bucket,dif_pos (le_refl h)]
    refine le_trans (b := ∫ U in marked T h, (H.rep N 0 h).eval U
      ∂prior G81 (H.S.side h 0)) ?_ ?_
    · apply le_of_eq
      apply setIntegral_congr_fun hm
      intro U hU
      apply good
      rw [((B.sticks N 0).prices h (Nat.zero_le h) cut).1.point]
      exact hU.1
    · exact setIntegral_mono_set (eval_int H B.choice N 0 h cut).integrableOn
        (Eventually.of_forall (eval_nonneg H B.choice N 0 h cut))
        (Eventually.of_forall fun _ hx => sub hx)
  have hZ : 0 < gasZ81 H N := partition_pos _
  apply gasConvert pos hz hZ bd
  refine (div_le_div_of_nonneg_right he hZ.le).trans ?_
  have hend := (two_ends H B.choice (detects Om) (fibers Om)
    {fun i => cls Om (gasHol81 u v i)} N 0 h cut).trans (hb H B.choice bar pen N h cut)
  rw [abs_sub_comm] at hend
  exact sub_le_iff_le_add'.mp ((le_abs_self _).trans hend)

#print axioms physicalMass81
end YM.PhysicalNext.Repeat.ClearanceR
