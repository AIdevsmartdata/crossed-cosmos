import NuitDisqueSignes
import NuitGazSignes
import Contrats

/-!
The uniform prior on sign fields splits the Wilson box into the even
trace and the odd trace. The pointwise conditional estimate survives
integration without any lower bound on the coupling or on the volume.
-/
set_option autoImplicit false
noncomputable section
namespace TwistedSlab.Signs
open MeasureTheory YM.Copies
set_option maxHeartbeats 650000

variable {I : Type} [Fintype I] [DecidableEq I] [Nonempty I]
    {β C : ℝ} {M t N : ℕ} {S : Tension.Sectors}

omit [DecidableEq I] [Nonempty I] in
lemma parity_trace (hm : 1 ≤ M) (ht : 1 ≤ t) (h : WilsonTraces N β S) (s : I → Bool) :
    boxZ β N (decide (parity s = -1)) M t =
      S.even.Y M t + parity s * S.odd.Y M t := by
  by_cases hs : parity s = -1
  · simp [hs,(h M t hm ht).2,sub_eq_add_neg]
  · have hh : parity s = 1 :=
      (sq_eq_one_iff.mp (parity_sq s)).resolve_right hs
    rw [decide_eq_false hs,hh,one_mul]
    exact (h M t hm ht).1

lemma prior {X : Type} [MeasurableSpace X] {μ : Measure X}
    (hb : 0 < β) (w : X → ℝ) (c : X → I → ℝ)
    (hw : ∀ x, 0 ≤ w x) (hc : ∀ x i, |c x i| ≤ C) (A D : ℝ)
    (hi : ∀ s, Integrable (fun x => w x * weight β (c x) s) μ)
    (he : ∀ s, (∫ x, w x * weight β (c x) s ∂μ) = A + parity s * D) :
    D ≤ Real.tanh (β*C)^Fintype.card I * A := by
  let v (s : I → Bool) (x : X) := w x * weight β (c x) s
  let q := Real.tanh (β*C)^Fintype.card I
  let n : ℝ := Fintype.card (I → Bool)
  have hn : 0 < n := by unfold n; positivity
  have ha : Integrable (fun x => ∑ s, v s x) μ :=
    integrable_finsetSum _ (fun s _ => hi s)
  have hd : Integrable (fun x => ∑ s, parity s * v s x) μ :=
    integrable_finsetSum _ (fun s _ => (hi s).const_mul _)
  have hb₁ : (∫ x, ∑ s, v s x ∂μ) = n*A := by
    rw [integral_finsetSum _ (f := v) (fun s _ => hi s)]
    simp only [v,he,Finset.sum_add_distrib,← Finset.sum_mul,parity_sum,zero_mul,add_zero,
      Finset.sum_const,Finset.card_univ,nsmul_eq_mul,n]
  have hb₂ : (∫ x, ∑ s, parity s * v s x ∂μ) = n*D := by
    have hu (s : I → Bool) : (∫ x, parity s * v s x ∂μ) = parity s * A + D := by
      rw [integral_const_mul,show (∫ x, v s x ∂μ) = _ from he s,mul_add,← mul_assoc,← sq,
        parity_sq,one_mul]
    rw [integral_finsetSum _ (f := fun s x => parity s * v s x)
      (fun s _ => (hi s).const_mul _)]
    simp only [hu,Finset.sum_add_distrib,← Finset.sum_mul,parity_sum,zero_mul,zero_add,
      Finset.sum_const,Finset.card_univ,nsmul_eq_mul,n]
  apply le_of_mul_le_mul_left _ hn
  change n * D ≤ n * (q*A)
  rw [← hb₂,mul_left_comm n q,← hb₁,← integral_const_mul]
  apply integral_mono hd (ha.const_mul q)
  intro x
  change (∑ s, parity s * (w x * weight β (c x) s)) ≤ q * ∑ s, w x * weight β (c x) s
  simp_rw [mul_left_comm (parity _) (w x),← Finset.mul_sum]
  rw [mul_left_comm q]
  exact mul_le_mul_of_nonneg_left (conditional hb _ (hc x)) (hw x)

lemma ratio [NeZero t] [NeZero M] (hb : 0 < β) (hm : 1 ≤ M) (ht : 1 ≤ t)
    (h : WilsonTraces N β S) (a : Disk.Wilson.SignedIntegral β N M t) :
    S.odd.Y M t ≤ Real.tanh (β * (N:ℝ)^2) ^ (M*t) * S.even.Y M t := by
  obtain ⟨X,m,μ,w,c,hw,hc,he⟩ := a
  letI : MeasurableSpace X := m
  have hh := prior (μ := μ) hb w c hw hc (S.even.Y M t) (S.odd.Y M t)
    (fun s => (he s).1) (fun s => (he s).2.trans (parity_trace hm ht h s))
  simpa only [Fintype.card_prod,ZMod.card,Nat.mul_comm t M] using hh

#print axioms ratio
end TwistedSlab.Signs
