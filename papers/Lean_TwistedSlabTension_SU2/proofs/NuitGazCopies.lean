import NuitGazGram
import NuitWilsonCycle

/-!
Product transfer on a rectangular section.  The order of the finite
products in time and in the copy index is exchanged by an actual
measure-preserving transpose.  All positive time lengths are included.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns.Bare
open PlanLean2 MeasureTheory ChaineHaar YM.Analysis
open scoped BigOperators Topology Matrix.Norms.Frobenius
set_option maxHeartbeats 650000
set_option maxRecDepth 4096

section Exchange

variable (I J A : Type) [Fintype I] [Fintype J] [MeasurableSpace A]

def transpose : (I → J → A) ≃ᵐ (J → I → A) where
  toFun x j i := x i j
  invFun y i j := y j i
  left_inv _ := rfl
  right_inv _ := rfl
  measurable_toFun := measurable_pi_lambda _ fun j => measurable_pi_lambda _ fun i =>
    (measurable_pi_apply j).comp (measurable_pi_apply i)
  measurable_invFun := measurable_pi_lambda _ fun i => measurable_pi_lambda _ fun j =>
    (measurable_pi_apply i).comp (measurable_pi_apply j)

variable {A}
theorem transpose_preserving (ρ : Measure A) [IsProbabilityMeasure ρ] :
    MeasurePreserving (transpose I J A)
      (Measure.pi fun _ => Measure.pi fun _ => ρ)
      (Measure.pi fun _ => Measure.pi fun _ => ρ) := by
  have swap := (measurePreserving_piCongrLeft (α := fun _ : I × J => A)
    (fun _ => ρ) (Equiv.prodComm J I)).symm
  exact (mesure_tableau ρ J I).comp (swap.comp (mesure_tableau ρ I J).symm)

lemma product_cyc (k : ℕ) (ρ : Measure A) [IsProbabilityMeasure ρ]
    (R : A → A → ℝ) (v : ℕ) :
    Noyau.cyc (Measure.pi fun _ : Fin k => ρ)
      (fun x y => ∏ i : Fin k, R (x i) (y i)) v = Noyau.cyc ρ R v ^ k := by
  let f (z : Fin v → A) := ∏ t, R (z t) (z (finRotate v t))
  have he := (transpose_preserving (Fin v) (Fin k) ρ).integral_comp'
    (g := fun y : Fin k → Fin v → A => ∏ i, f (y i))
  unfold Noyau.cyc
  calc
    _ = ∫ x : Fin v → Fin k → A, ∏ i, f (fun t => x t i)
        ∂(Measure.pi fun _ => Measure.pi fun _ => ρ) := by
      exact integral_congr_ae (Filter.Eventually.of_forall fun x => Finset.prod_comm)
    _ = ∫ y : Fin k → Fin v → A, ∏ i, f (y i)
        ∂(Measure.pi fun _ => Measure.pi fun _ => ρ) := he
    _ = _ := by
      rw [integral_fintype_prod_eq_prod (fun _ => f), Finset.prod_const,
        Finset.card_univ, Fintype.card_fin]

end Exchange

abbrev X (k : ℕ) (L : Fin 3 → ℕ) := Fin k → Lien L → S.El
abbrev U (k : ℕ) (L : Fin 3 → ℕ) := Fin k → Site L → S.El
def Z (k N M : ℕ) (β : ℝ) (v : ℕ) := boxZ β N false M v ^ k

section Kernels
variable (k : ℕ) (L : Fin 3 → ℕ) [∀ i, NeZero (L i)]

def μ : Measure (X k L) := Measure.pi fun _ => Measure.pi fun _ => haarP S.El
def ν : Measure (U k L) := Measure.pi fun _ => Measure.pi fun _ => haarP S.El

instance : IsProbabilityMeasure (μ k L) := by unfold μ; infer_instance
instance : IsProbabilityMeasure (ν k L) := by unfold ν; infer_instance

def K (β : ℝ) (x y : X k L) : ℝ :=
  ∏ i, noyau (wt β) negOne wall (x i) (y i)

def step (β : ℝ) (x : X k L) (u : U k L) (y : X k L) : ℝ :=
  ∏ i, pas (wt β) negOne wall (x i) (u i) (y i)

theorem K_eq (β : ℝ) (x y : X k L) :
    K k L β x y = ∫ u, step k L β x u y ∂ν k L := by
  unfold ν step
  rw [integral_fintype_prod_eq_prod
    (fun i (u : Site L → S.El) => pas (wt β) negOne wall (x i) u (y i))]
  rfl

theorem step_cont (β : ℝ) :
    Continuous (fun p : (X k L × X k L) × U k L => step k L β p.1.1 p.2 p.1.2) := by
  unfold step
  refine continuous_finsetProd _ fun i _ => ?_
  exact (pas_continu (L := L) (wt_poids β).cont negOne wall).comp
    (f := fun p : (X k L × X k L) × U k L => ((p.1.1 i,p.1.2 i),p.2 i)) (by fun_prop)

theorem hc (β : ℝ) : Continuous (Function.uncurry (K k L β)) := by
  change Continuous (fun p : X k L × X k L =>
    ∏ i, noyau (wt β) negOne wall (p.1 i) (p.2 i))
  refine continuous_finsetProd _ fun i _ => ?_
  exact (noyau_continu (L := L) (wt_poids β).cont negOne wall).comp
    (f := fun p : X k L × X k L => (p.1 i,p.2 i)) (by fun_prop)

theorem hs (β : ℝ) (x y : X k L) : K k L β x y = K k L β y x :=
  Finset.prod_congr rfl fun _ _ => noyau_sym (wt_poids β) negOne wall _ _

theorem hp {β : ℝ} (hb : 0 ≤ β) :
    NNKernel (fun x y => (K k L β x y : ℂ)) := by
  have aux (s : Finset (Fin k)) :
      NNKernel (fun x y : X k L =>
        ∏ i ∈ s, (noyau (wt β) negOne wall (x i) (y i) : ℂ)) := by
    induction s using Finset.induction_on with
    | empty => simp only [Finset.prod_empty]; exact NNKernel.one
    | @insert i s hi ih =>
      simp only [Finset.prod_insert hi]
      exact ((noyau_nnKernel hb wall).titled (fun x : X k L => x i)).times ih
  simp only [K, Complex.ofReal_prod]
  exact aux Finset.univ

end Kernels

theorem single_zero (β : ℝ) {N M : ℕ} (hN : 0 < N) (hM : 0 < M)
    [∀ i, NeZero (layout N M i)] (v : ℕ) (hv : 1 ≤ v) :
    Noyau.cyc (Measure.pi fun _ : Lien (layout N M) => haarP S.El)
      (noyau (wt β) negOne wall) v = boxZ β N false M v := by
  let L := layout N M
  haveI : NeZero v := ⟨(show 0 < v from hv).ne'⟩
  haveI hs := sides_pos hN hM hv
  haveI hs' : ∀ i, NeZero ((Fin.cons v L : Fin 4 → ℕ) i) := hs
  unfold boxZ
  rw [dif_pos ⟨hN,hM,hv⟩]
  have h := Zt_trace (L := L) (wt_poids β) negOne_comm negOne_sq
    (a := v) (κ := flux false) (s := fun _ => false) (m := wall)
    (by decide) (fun i j => rfl)
  rw [show torsion (L := L) negOne (fun _ => false) = id from
    funext fun x => torsion_nulle negOne x, traceTordue_id] at h
  exact h.symm

theorem zero (k : ℕ) (β : ℝ) {N M : ℕ} (hN : 0 < N) (hM : 0 < M)
    [∀ i, NeZero (layout N M i)] (v : ℕ) (hv : 1 ≤ v) :
    Noyau.cyc (μ k (layout N M)) (K k (layout N M) β) v = Z k N M β v := by
  unfold μ K Z
  rw [product_cyc, single_zero β hN hM v hv]

#check zero
#print axioms K_eq
#print axioms hp
#print axioms zero
end YM.Copies.TwoSigns.Bare
