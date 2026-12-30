import NuitLargeBDebut
import NuitAireDFixe

/-! The Wilson partition functions are the two traces of one positive kernel. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory ChaineHaar PlanLean2 YM.Copies
set_option maxHeartbeats 650000
set_option maxRecDepth 8192

lemma power_iter {X : Type} [MeasurableSpace X] (ν : Measure X) (K : X → X → ℝ) (n : ℕ) :
    pow ν K (n+1) = Noyau.iter ν K n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [pow,Noyau.iter,ih]
    rfl

lemma twisted_cycle {X : Type} [MeasurableSpace X] (ν : Measure X) [IsProbabilityMeasure ν]
    {K : X → X → ℝ} (hK : Noyau.Borne K) {J : X → X} (hJ : Measurable J)
    {t : ℕ} (ht : 0 < t) :
    traceTordue ν K J t = Overlap.twist ν K J t := by
  obtain ⟨m,rfl⟩ : ∃ m, t = m+1 := ⟨t-1,by omega⟩
  rw [Overlap.twist,power_iter]
  exact Haar3.Aire.Flux.cyc_tordu ν hK hJ m

variable {N M t : ℕ} [NeZero N] [NeZero M]

def plain (β : ℝ) (x y : Slice N M) : ℝ := noyau (wt β) negOne wall x y

lemma plain_cont (β : ℝ) :
    Continuous (Function.uncurry (plain (N:=N) (M:=M) β)) :=
  noyau_continu (wt_poids β).cont negOne wall

lemma plain_sym (β : ℝ) (x y : Slice N M) : plain β x y = plain β y x :=
  noyau_sym (wt_poids β) negOne wall _ _

lemma plain_nn (β : ℝ) (x y : Slice N M) : 0 ≤ plain β x y :=
  integral_nonneg fun h => (step_pos β x h y).le

lemma plain_bounded (β : ℝ) : Noyau.Borne (plain (N:=N) (M:=M) β) := by
  have hc := plain_cont (N:=N) (M:=M) β
  obtain ⟨D, -, hD⟩ := OneBox.exists_bound hc
  exact ⟨hc.measurable,D,hD⟩

lemma both_traces (β : ℝ) (N M : ℕ) [NeZero N] [NeZero M] (ht : 0 < t) :
    boxZ β N false M t = Overlap.twist (μ N M) (plain β) id t ∧
    boxZ β N true M t = Overlap.twist (μ N M) (plain β) T t := by
  have hn := NeZero.pos N
  have hm := NeZero.pos M
  haveI : NeZero t := ⟨ht.ne'⟩
  haveI hs := sides_pos hn hm ht
  haveI hs' : ∀ i, NeZero ((Fin.cons t (layout N M) : Fin 4 → ℕ) i) := hs
  rw [← twisted_cycle _ (plain_bounded β) measurable_id ht,
    ← twisted_cycle _ (plain_bounded β) continuous_T.measurable ht,
    boxZ,boxZ,dif_pos ⟨hn,hm,ht⟩,dif_pos ⟨hn,hm,ht⟩]
  constructor
  · have h1 := Zt_trace (L := layout N M) (wt_poids β) negOne_comm negOne_sq (a := t)
      (κ := flux false) (s := fun _ => false) (m := wall) (by decide) (fun i j => rfl)
    have h2 : torsion (L := layout N M) negOne (fun _ => false) = id :=
      funext fun X => torsion_nulle negOne X
    rw [h2] at h1
    exact h1
  · exact Zt_trace (L := layout N M) (wt_poids β) negOne_comm negOne_sq (a := t)
      (κ := flux true) (s := twist) (m := wall) (by decide) (by decide)

#print axioms both_traces
end Area.Wilson
