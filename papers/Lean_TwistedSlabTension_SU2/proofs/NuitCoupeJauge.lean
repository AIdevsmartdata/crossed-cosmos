import NuitCoupeCouts
/-! Sitewise adjoint covariance, cf. YM.Work.F05.Actions.slot_gauge.
Truncation is on the integer lengths before squaring the row. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}

local notation "link" => Lattice.gauge

lemma slot_gauge (s : Slot) (U : Config G n) (g : Site n → G.El) (x : Site n) :
    s.atSite (link g U) x = G.adjoint (g x) (s.atSite U x) := by
  unfold Slot.atSite Slot.eval
  simp only [expandAt_gauge, travel_gauge, face_gauge, Gauge.curvature_conjugate]
  simp only [← G.adjoint_mul, Slot.offset, inv_mul_cancel_right, map_zero,zero_add]

lemma row_gauge (h : R.Bounds c σ C Λ) (m : ℕ)
    (U : Config G n) (g : Site n → G.El) (x : Face (Per n)) :
    shortRow R m (link g U) x = G.adjoint (g x.1) (shortRow R m U x) := by
  let L := (G.adjoint (g x.1)).toContinuousLinearMap
  have he (i : ℕ) : R.ellTerms x i (link g U) = L (R.ellTerms x i U) := by
    unfold ellTerms
    rw [slot_gauge,L.map_smul]
    rfl
  have hf := (R.ell_dominated h x).summable U
  have hs : Summable (fun i => if (R.row x.2 i).2.length ≤ m then R.ellTerms x i U else 0) :=
    by
      apply (hf.indicator {i | (R.row x.2 i).2.length ≤ m}).congr
      intro i
      by_cases hi : (R.row x.2 i).2.length ≤ m <;> simp [hi]
  unfold shortRow chop
  change _ = L _
  rw [L.map_tsum hs]
  apply tsum_congr; intro i
  split_ifs
  · exact he _
  · rw [map_zero]

lemma base_gauge (h : R.Bounds c σ C Λ) (p : BudgetPoint) (m : ℕ)
    (U : Config G n) (g : Site n → G.El) (x : Face (Per n)) :
    shortBase R c p m (link g U) x = shortBase R c p m U x := by
  simp only [shortBase,kept,face_gauge,G.chord_conj,row_gauge h,G.norm_adjoint]
  congr!

lemma atom_gauge {k : ℕ} (F : ℕ → Atom G k) (p : BudgetPoint) (m : ℕ)
    (h : ∀ i, (F i).Invariant) (U : Config G n) (g : Site n → G.El) (x : Site n) :
    shortAtom F p m (link g U) x = shortAtom F p m U x := by
  apply chop_eq
  intro i _
  have he : Healthy p.threshold ((F i).footprint x) (link g U) ↔
      Healthy p.threshold ((F i).footprint x) U := by unfold Healthy; rw [gauge_flags]
  unfold Atom.placed
  by_cases hh : Healthy p.threshold ((F i).footprint x) U
  · rw [masked_eq _ _ _ _ (he.mpr hh),masked_eq _ _ _ _ hh]
    simp only [Atom.unmasked,slot_gauge]
    exact h i _ _
  rw [masked_ne _ _ _ _ (mt he.mp hh), masked_ne _ _ _ _ hh]

lemma row_meas (R : PathData G) (m : ℕ) (x : Face (Per n)) :
    Measurable fun U => shortRow R m U x := by
  unfold shortRow chop
  apply Measurable.tsum
  intro i
  by_cases hi : (R.row x.2 i).2.length ≤ m
  · simp only [if_pos hi]
    apply Continuous.measurable
    unfold ellTerms Slot.atSite expandAt
    fun_prop
  · simp only [if_neg hi]
    exact measurable_const

lemma atom_meas {k : ℕ} (F : ℕ → Atom G k) (p : BudgetPoint) (m : ℕ) (x : Site n) :
    Measurable fun U => shortAtom F p m U x := by
  unfold shortAtom chop
  apply Measurable.tsum
  intro i
  by_cases hi : (F i).length ≤ m
  · simp only [if_pos hi]
    exact masked_measurable _ _ _ ((F i).unmasked_cont x).measurable
  · simp only [if_neg hi]
    exact measurable_const

lemma base_meas (R : PathData G) (c : Clip) (p : BudgetPoint) (m : ℕ) (x : Face (Per n)) :
    Measurable fun U => shortBase R c p m U x := by
  classical
  refine (clip_env (G := G) (c := c) p x).meas.add ?_
  exact Measurable.ite (kept_closed c p.threshold x.1).measurableSet
    (((row_meas R m x).norm.pow_const _).div_const _) measurable_const

end Disk.Cut
