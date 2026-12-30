import NuitCoupeCanaux
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def mainSite (Q : Rep G n) (m : ℕ) (x : Site n) (U : Config G n) :=
  (Fintype.card Signed : ℝ)⁻¹ * ∑ s : Signed, Q.beta * ∑ i : PlaqAxes,
    shortBase Q.path Q.clip Q.p m (pull s 0 U) ((s⁻¹).act x,i)

def kinetic (Q : Rep G n) (m : ℕ) (mask : Finset (Site n)) (U : Config G n) :=
  ∑ x ∈ mask, mainSite Q m x U

lemma shortBase_nonneg (R : PathData G) (c : Clip) (p : BudgetPoint)
    (m : ℕ) (U : Config G n) (f : Face (Per n)) :
    0 ≤ shortBase R c p m U f := by
  have ht := p.threshold_pos
  have hc := c.quadratic_pos
  have hl := c.tail_pos
  unfold shortBase
  apply add_nonneg
  · unfold clipped
    split
    · positivity
    · rename_i h
      have := ht.trans (not_le.mp h)
      positivity
  · split <;> positivity

lemma mainSite_nonneg (Q : Rep G n) (hb : 0 ≤ Q.beta) (m : ℕ) (x : Site n) (U : Config G n) :
    0 ≤ mainSite Q m x U :=
  mul_nonneg (by positivity) (Finset.sum_nonneg fun s _ => mul_nonneg hb
    (Finset.sum_nonneg fun i _ => shortBase_nonneg ..))

lemma kinetic_nonneg (Q : Rep G n) (hb : 0 ≤ Q.beta) (m : ℕ)
    (mask : Finset (Site n)) (U : Config G n) : 0 ≤ kinetic Q m mask U :=
  Finset.sum_nonneg fun _ _ => mainSite_nonneg Q hb _ _ _

end Disk.Cut
