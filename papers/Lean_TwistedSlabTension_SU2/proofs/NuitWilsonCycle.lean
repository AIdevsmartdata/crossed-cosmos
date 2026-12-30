import NuitWilsonSigne

/-! Strict nonvanishing of the odd sector is detected by one point
of the continuous projected kernel. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns
open MeasureTheory ChaineHaar PlanLean2 Matrix
open scoped BigOperators Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 1500000

lemma cyc_pos_sq {X : Type} [TopologicalSpace X] [MeasurableSpace X] [BorelSpace X]
    [CompactSpace X] [SecondCountableTopology X] (μ : Measure X) [IsProbabilityMeasure μ]
    [μ.IsOpenPosMeasure] {K : X → X → ℝ} (hc : Continuous (Function.uncurry K))
    (hs : ∀ x y, K x y = K y x) (x : X) (hx : K x x ≠ 0) :
    0 < Noyau.cyc μ K 2 := by
  let f := fun y : Fin 2 → X => K (y 0) (y 1) ^ 2
  have hc' : Continuous (fun y : Fin 2 → X => K (y 0) (y 1)) :=
    hc.comp (f := fun y : Fin 2 → X => (y 0,y 1))
      ((continuous_apply 0).prodMk (continuous_apply 1))
  have hf : Continuous f := hc'.pow 2
  have h : Noyau.cyc μ K 2 = ∫ y, f y ∂(Measure.pi fun _ : Fin 2 => μ) := by
    unfold Noyau.cyc
    refine integral_congr_ae (Filter.Eventually.of_forall fun y => ?_)
    dsimp only
    rw [Fin.prod_univ_two, show finRotate 2 0 = 1 from rfl, show finRotate 2 1 = 0 from rfl,
      hs (y 1) (y 0)]
    exact (sq _).symm
  rw [h]
  exact hf.integral_pos_of_hasCompactSupport_nonneg_nonzero
    (HasCompactSupport.of_compactSpace _) (fun _ => sq_nonneg _)
    (x := fun _ => x) (pow_ne_zero 2 hx)

lemma cyc_one_to_two {X : Type} [TopologicalSpace X] [MeasurableSpace X] [BorelSpace X]
    [CompactSpace X] [SecondCountableTopology X] (μ : Measure X) [IsProbabilityMeasure μ]
    [μ.IsOpenPosMeasure] {K : X → X → ℝ} (hc : Continuous (Function.uncurry K))
    (hs : ∀ x y, K x y = K y x) (hp : 0 < Noyau.cyc μ K 1) :
    0 < Noyau.cyc μ K 2 := by
  by_cases h : ∀ x, K x x = 0
  · have hh : Noyau.cyc μ K 1 = 0 := by
      unfold Noyau.cyc
      simp only [Fin.prod_univ_one, show finRotate 1 0 = 0 from rfl, h, integral_zero]
    exact (hp.ne' hh).elim
  push Not at h
  obtain ⟨x,hx⟩ := h
  exact cyc_pos_sq μ hc hs x hx

abbrev layout (N M : ℕ) : Fin 3 → ℕ := ![M, N, N]
def wall : Fin 3 → Fin 3 → Bool := fun i j => flux false i.succ j.succ

def signedKernel {L : Fin 3 → ℕ} [∀ i, NeZero (L i)] (β : ℝ) :=
  Haar3.Aire.Flux.partie (torsion (L := L) negOne ![true,false,false])
    (noyau (wt β) negOne wall) (-1)

lemma kernel_cont {L : Fin 3 → ℕ} [∀ i, NeZero (L i)] (β : ℝ) :
    Continuous (Function.uncurry (signedKernel (L := L) β)) := by
  have hc := noyau_continu (L := L) (wt_poids β).cont negOne wall
  have hj := torsion_continue (L := L) negOne ![true,false,false]
  exact (hc.add (continuous_const.mul
    (hc.comp ((hj.comp continuous_fst).prodMk continuous_snd)))).div_const 2

lemma kernel_sym {L : Fin 3 → ℕ} [∀ i, NeZero (L i)] (β : ℝ) :
    ∀ x y, signedKernel (L := L) β x y = signedKernel β y x :=
  Haar3.Aire.Flux.partie_symm (torsion_involutive negOne_sq _)
    (noyau_sym (wt_poids β) negOne wall) (noyau_torsion (wt β) negOne_comm _ wall) (-1)

theorem odd_cycle (β : ℝ) {N M a : ℕ} (hN : 0 < N) (hM : 0 < M) (ha : 1 ≤ a)
    [hL : ∀ i, NeZero (layout N M i)] :
    oddY β N M a = Noyau.cyc (Measure.pi fun _ : Lien (layout N M) => haarP S.El)
      (signedKernel β) a := by
  let L : Fin 3 → ℕ := layout N M
  let m := wall
  let s₁ : Fin 3 → Bool := ![true, false, false]
  let μ : Measure (Lien L → S.El) := Measure.pi fun _ => haarP S.El
  haveI : IsProbabilityMeasure μ := by unfold μ; infer_instance
  have hw := wt_poids β
  have h0 : 0 < a := by omega
  haveI : NeZero a := ⟨h0.ne'⟩
  haveI hs := sides_pos hN hM h0
  haveI hs' : ∀ i, NeZero ((Fin.cons a L : Fin 4 → ℕ) i) := hs
  have e0 : boxZ β N false M a = traceTordue μ (noyau (wt β) negOne m) id a := by
    unfold boxZ; rw [dif_pos ⟨hN,hM,h0⟩]
    have h1 := Zt_trace (L := L) hw negOne_comm negOne_sq (a := a) (κ := flux false) (s := fun _ => false) (m := m)
      (by decide) (fun i j => rfl)
    have h2 : torsion (L := L) negOne (fun _ => false) = id := funext fun X => torsion_nulle negOne X
    rw [h2] at h1; exact h1
  have e1 : boxZ β N true M a = traceTordue μ (noyau (wt β) negOne m) (torsion negOne s₁) a := by
    unfold boxZ; rw [dif_pos ⟨hN,hM,h0⟩]
    exact Zt_trace (L := L) hw negOne_comm negOne_sq (a := a) (κ := flux true) (s := s₁) (m := m)
      (by decide) (by decide)

  unfold oddY fluxY
  rw [e0,e1]
  let K := noyau (L := L) (wt β) negOne wall
  let J := torsion (L := L) negOne s₁
  have hc : Continuous (Function.uncurry K) := noyau_continu (L := L) hw.cont negOne wall
  obtain ⟨D, -, hDb⟩ := OneBox.exists_bound hc
  have hK : Noyau.Borne K := ⟨hc.measurable,D,hDb⟩
  have hJ : MeasurePreserving J μ μ := torsion_mesure negOne s₁
  obtain ⟨v,rfl⟩ : ∃ v, a = v + 1 := ⟨a-1,by omega⟩
  have h1 := Haar3.Aire.Flux.cyc_partie μ hK hJ (torsion_involutive negOne_sq s₁)
    (noyau_torsion (wt β) negOne_comm s₁ m) (s := -1) (by norm_num) v
  have h3 : traceTordue μ K J (v+1) = ∫ x, Noyau.iter μ K v (J x) x ∂μ :=
    Haar3.Aire.Flux.cyc_tordu μ hK hJ.measurable v
  have h4 : traceTordue μ K id (v+1) = Noyau.cyc μ K (v+1) :=
    traceTordue_id μ K (v+1)
  change (traceTordue μ K id (v+1) + -1 * traceTordue μ K J (v+1))/2 = _
  rw [h4,h3]
  exact h1.symm

theorem odd_two_of_one (β : ℝ) {N M : ℕ} (hN : 0 < N) (hM : 0 < M)
    (h : 0 < oddY β N M 1) : 0 < oddY β N M 2 := by
  haveI hL : ∀ i, NeZero (layout N M i) := by
    intro i; constructor; fin_cases i <;> simp [layout] <;> omega
  haveI : (haarP S.El).IsOpenPosMeasure := by unfold haarP; infer_instance
  rw [odd_cycle β hN hM (by decide : 1 ≤ 1)] at h
  rw [odd_cycle β hN hM (by decide : 1 ≤ 2)]
  exact cyc_one_to_two _ (kernel_cont β) (kernel_sym β) h

#print axioms odd_two_of_one
end YM.Copies.TwoSigns
