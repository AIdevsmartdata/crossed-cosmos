import NuitCoupeLocale
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def density (R : PathData G) (c : Clip) (p : BudgetPoint) (b : ℝ)
    (U : Config G n) (x : Site n) :=
  b * ((∑ i : PlaqAxes, R.baseTerm c p U (x,i)) +
    (atomSeries R.cubic p U x + atomSeries R.quartic p U x)) + atomSeries R.loop p U x

def densityM (R : PathData G) (c : Clip) (p : BudgetPoint) (b : ℝ)
    (m : ℕ) (U : Config G n) (x : Site n) :=
  b * ((∑ i : PlaqAxes, shortBase R c p m U (x,i)) +
    (shortAtom R.cubic p m U x + shortAtom R.quartic p m U x)) + shortAtom R.loop p m U x

def price (C Λ b : ℝ) :=
  |b| * (Fintype.card PlaqAxes * (4*C^2) + C*2^3+C*2^4) + Λ*2^2

lemma density_full (R : PathData G) (c : Clip) (p : BudgetPoint)
    (b : ℝ) (U : Config G n) :
    R.principal c p b U = ∑ x, density R c p b U x := by
  unfold PathData.principal density
  conv_rhs => rw [Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_add_distrib]
  rw [Fintype.sum_prod_type]

lemma density_cost (h : R.Bounds c σ C Λ) (p : BudgetPoint) (b : ℝ)
    (m : ℕ) (U : Config G n) (x : Site n) :
    |density R c p b U x - densityM R c p b m U x| ≤
      price C Λ b * Real.exp (-(σ*m)) := by
  have hh : |(∑ i : PlaqAxes, R.baseTerm c p U (x,i)) -
      ∑ i : PlaqAxes, shortBase R c p m U (x,i)| ≤
      Fintype.card PlaqAxes * (4*C^2 * Real.exp (-(σ*m))) := by
    rw [← Finset.sum_sub_distrib]
    apply (Finset.abs_sum_le_sum_abs _ _).trans
    refine (Finset.sum_le_sum (fun i _ => base_diff h p m U (x,i))).trans_eq ?_
    simp
  unfold density densityM
  rw [add_sub_add_comm,← mul_sub,add_sub_add_comm,add_sub_add_comm (atomSeries R.cubic p U x)]
  apply (abs_add_le ..).trans
  rw [abs_mul]
  have hi := (abs_add_le ..).trans (add_le_add (atom_diff R.cubic p h.width h.three m U x)
    (atom_diff R.quartic p h.width h.four m U x))
  exact (add_le_add (mul_le_mul_of_nonneg_left ((abs_add_le ..).trans (add_le_add hh hi))
    (abs_nonneg b)) (atom_diff R.loop p h.width h.two m U x)).trans_eq (by unfold price; ring)

lemma density_gauge (h : R.Bounds c σ C Λ) (p : BudgetPoint) (b : ℝ)
    (m : ℕ) (U : Config G n) (g : Site n → G.El) (x : Site n) :
    densityM R c p b m (Lattice.gauge g U) x = densityM R c p b m U x := by
  simp only [densityM, base_gauge h, atom_gauge R.cubic p m (fun i => (h.invariant i).2.1),
    atom_gauge R.quartic p m (fun i => (h.invariant i).2.2),
    atom_gauge R.loop p m (fun i => (h.invariant i).1)]

lemma density_meas (R : PathData G) (c : Clip) (p : BudgetPoint)
    (b : ℝ) (m : ℕ) (x : Site n) :
    Measurable fun U => densityM R c p b m U x :=
  (measurable_const.mul ((Finset.measurable_sum _ fun i _ =>
    base_meas R c p m (x,i)).add ((atom_meas R.cubic p m x).add
      (atom_meas R.quartic p m x)))).add (atom_meas R.loop p m x)

lemma density_local (R : PathData G) (c : Clip) (p : BudgetPoint)
    (b : ℝ) (m : ℕ) (x : Site n) :
    LocalOn (box x (radius c p m)) (fun U => densityM R c p b m U x) := by
  intro U V h
  have ht := fun (i : PlaqAxes) => base_local R c p m U V (x,i) h
  have hr : m + 8 ≤ radius c p m := by unfold radius; omega
  simp only [densityM, ht, atom_local R.cubic p _ _ hr U V x h,
    atom_local R.quartic p _ _ hr U V x h, atom_local R.loop p _ _ hr U V x h]

end Disk.Cut
