import NuitMercer
import NuitWilsonDeux
import Contrats

/-! The two projectors on the same Wilson kernel. The time unit is one. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns
open MeasureTheory ChaineHaar PlanLean2 Matrix
open scoped BigOperators Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 1300000

def evenKernel {L : Fin 3 → ℕ} [∀ i, NeZero (L i)] (β : ℝ) :=
  Haar3.Aire.Flux.partie (torsion (L := L) negOne ![true,false,false])
    (noyau (wt β) negOne wall) 1

lemma even_kernel_cont {L : Fin 3 → ℕ} [∀ i, NeZero (L i)] (β : ℝ) :
    Continuous (Function.uncurry (evenKernel (L := L) β)) := by
  have hc := noyau_continu (L := L) (wt_poids β).cont negOne wall
  have hj := torsion_continue (L := L) negOne ![true,false,false]
  exact (hc.add (continuous_const.mul
    (hc.comp ((hj.comp continuous_fst).prodMk continuous_snd)))).div_const 2

lemma even_kernel_sym {L : Fin 3 → ℕ} [∀ i, NeZero (L i)] (β : ℝ) :
    ∀ x y, evenKernel (L := L) β x y = evenKernel β y x :=
  Haar3.Aire.Flux.partie_symm (torsion_involutive negOne_sq _)
    (noyau_sym (wt_poids β) negOne wall) (noyau_torsion (wt β) negOne_comm _ wall) 1

theorem even_cycle (β : ℝ) {N M a : ℕ} (hN : 0 < N) (hM : 0 < M) (ha : 1 ≤ a)
    [hL : ∀ i, NeZero (layout N M i)] :
    Yf β N M a = Noyau.cyc (Measure.pi fun _ : Lien (layout N M) => haarP S.El)
      (evenKernel β) a := by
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

  unfold Yf
  rw [e0,e1]
  let K := noyau (L := L) (wt β) negOne wall
  let J := torsion (L := L) negOne s₁
  have hc : Continuous (Function.uncurry K) := noyau_continu (L := L) hw.cont negOne wall
  obtain ⟨D, -, hDb⟩ := OneBox.exists_bound hc
  have hK : Noyau.Borne K := ⟨hc.measurable,D,hDb⟩
  have hJ : MeasurePreserving J μ μ := torsion_mesure negOne s₁
  obtain ⟨v,rfl⟩ : ∃ v, a = v + 1 := ⟨a-1,by omega⟩
  have h1 := Haar3.Aire.Flux.cyc_partie μ hK hJ (torsion_involutive negOne_sq s₁)
    (noyau_torsion (wt β) negOne_comm s₁ m) (s := 1) (by norm_num) v
  have h3 : traceTordue μ K J (v+1) = ∫ x, Noyau.iter μ K v (J x) x ∂μ :=
    Haar3.Aire.Flux.cyc_tordu μ hK hJ.measurable v
  have h4 : traceTordue μ K id (v+1) = Noyau.cyc μ K (v+1) :=
    traceTordue_id μ K (v+1)
  rw [one_mul] at h1
  change (traceTordue μ K id (v+1) + traceTordue μ K J (v+1))/2 = _
  rw [h4,h3]
  exact h1.symm


def TypePositive (β : ℝ) (N : ℕ) : Prop :=
  ∀ (M : ℕ) (_h : 0 < M) [hL : ∀ i, NeZero (layout N M i)],
    YM.Analysis.NNKernel (fun x y : Lien (layout N M) → S.El => (evenKernel β x y : ℂ)) ∧
    YM.Analysis.NNKernel (fun x y : Lien (layout N M) → S.El => (signedKernel β x y : ℂ))

theorem sectors_of_gram {β : ℝ} (hb : 0 < β) {N : ℕ} (hN : 0 < N)
    (hp : TypePositive β N) : ∃ S, TwistedSlab.WilsonTraces N β S := by
  have he : Powers (Yf β N) := by
    intro M hM
    haveI : ∀ i, NeZero (layout N M i) := by
      intro i; constructor; fin_cases i <;> simp [layout] <;> omega
    let μ : Measure (Lien (layout N M) → S.El) := Measure.pi fun _ => haarP S.El
    haveI : IsProbabilityMeasure μ := by unfold μ; infer_instance
    obtain ⟨I,_,l,hl,_,h⟩ := Tension.Mercer.spectrum μ (even_kernel_cont β)
      (even_kernel_sym β) (hp M hM).1
    refine ⟨I,l,hl,fun t ht => ?_⟩
    rw [even_cycle β hN hM ht]
    exact h t ht
  have ho : Powers (oddY β N) := by
    intro M hM
    haveI : ∀ i, NeZero (layout N M i) := by
      intro i; constructor; fin_cases i <;> simp [layout] <;> omega
    let μ : Measure (Lien (layout N M) → S.El) := Measure.pi fun _ => haarP S.El
    haveI : IsProbabilityMeasure μ := by unfold μ; infer_instance
    obtain ⟨I,_,l,hl,_,h⟩ := Tension.Mercer.spectrum μ (kernel_cont β)
      (kernel_sym β) (hp M hM).2
    refine ⟨I,l,hl,fun t ht => ?_⟩
    rw [odd_cycle β hN hM ht]
    exact h t ht
  obtain ⟨S,hs⟩ := sectors_one hb hN he ho
  exact ⟨S,fun M t hM ht => by simpa only [one_mul] using hs M t hM ht⟩

#print axioms sectors_of_gram
end YM.Copies.TwoSigns
