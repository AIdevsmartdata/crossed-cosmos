import NuitDisqueCanal
import NuitDisquePolaire

/-!
Numerical margins for the smooth curvature comparison. The array x
contains the leading, transported curvature in a signed channel. The
budget allows an error of 0.02 in both squared direct costs and 10⁻⁵
in the squared residual of all rows combined.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut Disk.Collar
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000

variable {G : Gauge} {n : Side} {B : ℝ} {Q : Rep G n} {m : ℕ}
    {mask : Finset (Site n)} {X : Config G n} {f : ℝ → ℝ}

def Close (Q : Rep G n) (m : ℕ) (mask : Finset (Site n))
    (X : Config G n) (f : ℝ → ℝ) : Prop :=
  ∀ s, ∃ x : Array G mask,
    norm x ≤ 2 * Disk.Axis.polarEnergy f + 0.02 ∧
    chordCost mask X s ≤ norm x + 0.02 ∧
    norm (error (ideal Q.path x) (values Q m mask X s)) ≤ 0.00001

lemma direct_le {c : Clip} {R : PathData G} (h : R.metric_zero c) :
    c.direct ≤ 1 := by
  let i : PlaqAxes := ⟨(0,1), by decide⟩
  have he := h i i
  simp only [↓reduceIte] at he
  have hn : 0 ≤ ∑ j, R.symbol0 j i * R.symbol0 j i :=
    Finset.sum_nonneg fun j _ => mul_self_nonneg _
  linarith only [he,hn]

lemma Close.cost (h : Close Q m mask X f) (hb : 0 ≤ Q.beta)
    (hb' : Q.beta ≤ 1.0005*81*B) (hp : 0 < B) (hm : Q.path.metric_zero Q.clip)
    (hf : Disk.Axis.polarEnergy f < 45.6) :
    kinetic Q m mask X ≤ 45.7 * 81 * B := by
  refine kinetic_upper Q hb hm m mask X fun s => ?_
  obtain ⟨x,hx,hd,he⟩ := h s
  refine ⟨x,0.0005,0.02,0.00001,by norm_num,hd,he,?_⟩
  have hc : (1+0.0005) * norm x + Q.clip.direct*0.02 +
      (1+(0.0005:ℝ)⁻¹)*0.00001 ≤ 91.31 := by
    norm_num
    linarith only [hx,hf,direct_le hm]
  apply (mul_le_mul_of_nonneg_left hc (by positivity : 0 ≤ Q.beta/2)).trans
  linarith only [hb',hp]

#print axioms Close.cost
end Disk.Mode
