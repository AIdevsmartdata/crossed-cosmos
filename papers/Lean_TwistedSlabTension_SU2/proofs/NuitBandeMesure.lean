import NuitBande
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
set_option maxHeartbeats 850000
set_option maxRecDepth 3000
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {n l : ℕ}

instance law_prob (μ : Measure X) [IsProbabilityMeasure μ] (r : ℕ) :
    IsProbabilityMeasure (law μ r) := by unfold law; infer_instance

variable {Y V : Type} [MeasurableSpace Y] [MeasurableSpace V]
variable (μ : Measure X) (ν : Measure U) (ξ : Measure Y) (η : Measure V)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
    [IsProbabilityMeasure ξ] [IsProbabilityMeasure η]

lemma sw : MeasurePreserving Prod.swap (μ.prod ν) (ν.prod μ) := by
  exact ⟨measurable_swap, Measure.prod_swap⟩

lemma cross : MeasurePreserving
    (fun p : (X × U) × Y × V => ((p.1.1,p.2.1),(p.1.2,p.2.2)))
    ((μ.prod ν).prod (ξ.prod η)) ((μ.prod ξ).prod (ν.prod η)) := by
  have mid := (measurePreserving_prodAssoc ξ ν η).comp
    (((sw ν ξ).prod (MeasurePreserving.id η)).comp
      (MeasurePreserving.symm _ (measurePreserving_prodAssoc ν ξ η)))
  exact (MeasurePreserving.symm _ (measurePreserving_prodAssoc μ ξ (ν.prod η))).comp
    (((MeasurePreserving.id μ).prod mid).comp (measurePreserving_prodAssoc μ ν (ξ.prod η)))

lemma append_mp (n m : ℕ) :
    MeasurePreserving (fun z : (Fin n → X) × (Fin m → X) => Fin.append z.1 z.2)
      ((law μ n).prod (law μ m)) (law μ (n+m)) := by
  have h := (measurePreserving_piCongrLeft (α := fun _ => X)
    (fun _ : Fin (n+m) => μ) finSumFinEquiv).comp
      (measurePreserving_sumPiEquivProdPi_symm (X := fun _ => X) (fun _ : Fin n ⊕ Fin m => μ))
  refine (show _ = (fun z : (Fin n → X) × (Fin m → X) => Fin.append z.1 z.2) from ?_) ▸ h
  funext z i
  obtain ⟨j,rfl⟩ := finSumFinEquiv.surjective i
  rw [Function.comp_apply, MeasurableEquiv.piCongrLeft_apply_apply]
  cases j with
  | inl t => exact (Fin.append_left z.1 z.2 t).symm
  | inr t => exact (Fin.append_right z.1 z.2 t).symm

lemma cons_mp (n : ℕ) : MeasurePreserving
    (fun z : X × (Fin n → X) => (Fin.cons z.1 z.2 : Fin (n+1) → X))
    (μ.prod (law μ n)) (law μ (n+1)) := by
  let e := MeasurableEquiv.piFinSuccAbove (fun _ : Fin (n+1) => X) (0 : Fin (n+1))
  have h := MeasurePreserving.symm e
    (measurePreserving_piFinSuccAbove (fun _ : Fin (n+1) => μ) 0)
  have he : (⇑e.symm) = fun z : X × (Fin n → X) => (Fin.cons z.1 z.2 : Fin (n+1) → X) := by
    funext z
    apply e.injective
    rw [e.apply_symm_apply]
    apply Prod.ext
    · change z.1 = (Fin.cons z.1 z.2 : Fin (n+1) → X) 0
      simp
    · funext i
      change z.2 i = (Fin.cons z.1 z.2 : Fin (n+1) → X) ((0 : Fin (n+1)).succAbove i)
      simp
  rw [← he]
  exact h

lemma zip_mp (n : ℕ) : MeasurePreserving
    (fun z : (Fin n → X) × (Fin n → U) => fun i => (z.1 i,z.2 i))
    ((law μ n).prod (law ν n)) (law (μ.prod ν) n) := by
  induction n with
  | zero =>
    refine ⟨by fun_prop, ?_⟩
    symm
    apply Measure.pi_eq
    intro s hs
    rw [Measure.map_apply (by fun_prop) (MeasurableSet.univ_pi hs)]
    simp [Set.pi, law]
  | succ n ih =>
    have h := (cons_mp (μ.prod ν) n).comp
      (((MeasurePreserving.id (μ.prod ν)).prod ih).comp
        ((cross μ (law μ n) ν (law ν n)).comp
          ((measurePreserving_piFinSuccAbove (fun _ : Fin (n+1) => μ) 0).prod
           (measurePreserving_piFinSuccAbove (fun _ : Fin (n+1) => ν) 0))))
    refine h.congr (by fun_prop) (Filter.Eventually.of_forall fun z => ?_)
    funext i
    change Fin.cons (α := fun _ : Fin (n+1) => X × U) (z.1 0,z.2 0)
      (fun j => (z.1 ((0 : Fin (n+1)).succAbove j),z.2 ((0 : Fin (n+1)).succAbove j))) i = _
    refine Fin.cases ?_ (fun j => ?_) i <;> simp
end Tension.Strip.Path
