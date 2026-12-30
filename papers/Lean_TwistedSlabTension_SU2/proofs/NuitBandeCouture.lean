import NuitBandeBon
import NuitBandeIndices

/-! Algebra of the cut. For a gap of length zero the two marked
pieces meet directly, producing the squared Hilbert-Schmidt norm.
Longer gaps give a genuine power of the unmarked kernel. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory ChaineHaar
set_option maxHeartbeats 670000
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U]
  {μ : Measure X} {ν : Measure U} {K : X → X → ℝ} {a : X → U → X → ℝ}

lemma Laws.reverse_power (h : Laws μ ν) (ha : ∀ l, Good (wt a : Read X U l))
    (hk : ∀ x y, K x y = ∫ u, a x u y ∂ν) (hs : ∀ x y, K x y = K y x) (r : ℕ) :
    ∀ x y, ker μ ν r (wt a) y x = Noyau.iter μ K r x y := by
  induction r with
  | zero =>
    intro x y
    rw [h.base,← hk,hs,Noyau.iter]
  | succ r ih =>
    intro x y
    have hc := h.compose (n := r) (m := 0) (wt a) (wt a) (ha _) (ha _) y x
    rw [cat_wt] at hc
    rw [Noyau.iter,Noyau.conv]
    refine hc.trans (integral_congr_ae (Filter.Eventually.of_forall fun z => ?_))
    dsimp only
    rw [ih,h.base,← hk,hs z x,mul_comm]

lemma Laws.one_strip (h : Laws μ ν) (ha : ∀ l, Good (wt a : Read X U l))
    (hp : ∀ r x y, ker μ ν r (wt a) y x = Noyau.iter μ K r x y)
    (n r : ℕ) (F : Read X U (n+1)) (hF : Good F) :
    single μ K (ker μ ν n ((wt a : Read X U (n+1)) * F)) (r+1) =
      ∫ z : Fin (n+1+(r+1)) → X × U, ring a z * front (by omega) F z
        ∂law (μ.prod ν) (n+1+(r+1)) := by
  have hc := h.cycle (n := n) (m := r) ((wt a : Read X U (n+1)) * F) (wt a) ((ha _).mul hF) (ha _)
  simp_rw [close_one] at hc
  rw [hc,single,Nat.add_sub_cancel]
  simp_rw [hp]
  rfl

variable [InvolutiveInv U] [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]

lemma Laws.touching (h : Laws μ ν) (ha : ∀ l, Good (wt a : Read X U l))
    (hi : MeasurePreserving (fun u : U => u⁻¹) ν ν)
    (hs : ∀ x u y, a x u y = a y u⁻¹ x) (n : ℕ) (F : Read X U (n+1)) (hF : Good F) :
    pair μ K (ker μ ν n ((wt a : Read X U (n+1)) * F)) 0 =
      ∫ z : Fin (n+1+(n+1)) → X × U,
        ring a z * (front (by omega) F z * rear (by omega) F z)
        ∂law (μ.prod ν) (n+1+(n+1)) := by
  have hg := (ha (n+1)).mul hF
  have hc := h.cycle (n := n) (m := n) _ _ hg (hg.back hi.measurable)
  simp_rw [close_zero hs] at hc
  rw [hc,pair,Noyau.hs]
  simp_rw [ker_back μ ν hi,pow_two]

lemma Laws.two_strips (h : Laws μ ν) (ha : ∀ l, Good (wt a : Read X U l))
    (hp : ∀ r x y, ker μ ν r (wt a) y x = Noyau.iter μ K r x y)
    (hi : MeasurePreserving (fun u : U => u⁻¹) ν ν)
    (hs : ∀ x u y, a x u y = a y u⁻¹ x)
    (n r : ℕ) (F : Read X U (n+1)) (hF : Good F) :
    pair μ K (ker μ ν n ((wt a : Read X U (n+1)) * F)) (r+1) =
      ∫ z : Fin (n+1+(r+1+(n+1))) → X × U,
        ring a z * (front (by omega) F z * rear (by omega) F z)
        ∂law (μ.prod ν) (n+1+(r+1+(n+1))) := by
  have hg := (ha (n+1)).mul hF
  have hj := hg.back hi.measurable
  have hc := h.cycle (n := n) (m := r+1+n) _ _ hg ((ha (r+1)).cat hj)
  simp_rw [close_two hs] at hc
  have hc' := h.compose (n := r) (m := n) _ _ (ha (r+1)) hj
  refine Eq.trans ?_ hc.symm
  rw [pair,join]
  simp_rw [hc',ker_back μ ν hi,hp]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x =>
    integral_congr_ae (Filter.Eventually.of_forall fun y => ?_))
  dsimp only [Noyau.conv]
  exact congrArg (_ * ·) (integral_congr_ae (Filter.Eventually.of_forall fun _ => mul_comm _ _))

end Tension.Strip.Path
