import NuitCoupeDensite
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 240000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def loc (Q : Rep G n) (m : ℕ) (x : Site n) (U : Config G n) :=
  (Fintype.card Signed : ℝ)⁻¹ * ∑ s : Signed,
    densityM Q.path Q.clip Q.p Q.beta m (pull s 0 U) ((s⁻¹).act x)

def cut (Q : Rep G n) (Z : ℝ) (m : ℕ) (U : Config G n) :=
  Real.log Z - Q.v * Fintype.card (Site n) + ∑ x, loc Q m x U

lemma loc_meas (Q : Rep G n) (m : ℕ) (x : Site n) : Measurable (loc Q m x) :=
  measurable_const.mul (Finset.measurable_sum _ fun s _ =>
    (density_meas Q.path Q.clip Q.p Q.beta m ((s⁻¹).act x)).comp
      (continuous_pull s 0).measurable)

lemma cut_meas (Q : Rep G n) (Z : ℝ) (m : ℕ) : Measurable (cut Q Z m) :=
  measurable_const.add (Finset.measurable_sum _ fun x _ => loc_meas Q m x)

lemma read_local (d : Step) (U V : Config G n) (x z : Site n) (r : ℕ)
    (h : Agrees (box z r) U V) (hx : x ∈ box z r) (hy : x + d.vec ∈ box z r) :
    d.read U x = d.read V x := by
  rcases d with ⟨i,hb|hb⟩
  · simp only [Step.read, Step.used, Bool.false_eq_true, if_false]
    apply h _ hx
    simpa [Step.vec] using hy
  · have he : x - step i ∈ box z r := by simpa [Step.vec, sub_eq_add_neg] using hy
    simp only [Step.read,Step.used,if_true]
    exact congrArg Inv.inv (h (x-step i,i) he (by simpa using hx))

lemma pull_local (s : Signed) (U V : Config G n) (z : Site n) (r : ℕ)
    (h : Agrees (box z r) U V) :
    Agrees (box ((s⁻¹).act z) r) (pull s 0 U) (pull s 0 V) := by
  have hh (x : Site n) (hx : x ∈ box ((s⁻¹).act z) r) : s.act x ∈ box z r := by
    change pdist (z - s.act x) ≤ r
    change pdist ((s⁻¹).act z - x) ≤ r at hx
    rw [← pdist_invariant s, Signed.act_sub, Signed.act_inv] at hx
    exact hx
  intro e ha hb
  unfold pull affine
  rw [add_zero]
  apply read_local _ _ _ _ _ _ h (hh _ ha)
  rw [Step.vec_rotate,Step.vec_pos,← Signed.act_add]
  exact hh _ hb

lemma pull_g (U : Config G n) (t : Site n → G.El) (s : Signed) :
    pull s 0 (Lattice.gauge t U) =
      Lattice.gauge (fun i => t (affine s 0 i)) (pull s 0 U) := by
  funext ⟨x,i⟩
  change ((posDir i).rotate s).read (Lattice.gauge t U) (affine s 0 x) = _
  rw [Step.gauge_read]
  simp only [Lattice.gauge, Step.vec_rotate, Step.vec_pos, pull, affine, Signed.act_add, add_zero]

lemma loc_agrees (Q : Rep G n) (hp : Q.path.Bounds Q.clip σ C Λ)
    (m : ℕ) (x : Site n) (U V : Config G n) (g : Site n → G.El)
    (h : Agrees (box x (radius Q.clip Q.p m)) (Lattice.gauge g U) V) :
    loc Q m x U = loc Q m x V := by
  unfold loc
  refine congrArg (fun y : ℝ => (Fintype.card Signed : ℝ)⁻¹ * y) ?_
  apply Finset.sum_congr rfl
  intro s _
  have he := density_local Q.path Q.clip Q.p Q.beta m ((s⁻¹).act x) _ _ (pull_local s _ _ x _ h)
  dsimp only at he
  rw [pull_g,density_gauge hp] at he
  exact he

end Disk.Cut
