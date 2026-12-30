import NuitDisqueTrial

/-!
Product Haar is unchanged by a finite split of all copy-links into
one common exterior and one free index set per marked tile. Signs and
orientation reversals can be chosen independently link by link.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory YM YM.Copies PlanLean2
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 2000

variable {A E I K L G : Type} [Fintype A] [Fintype E] [Fintype I] [Fintype K] [Fintype L]
    [MeasurableSpace G]

def assemble (e : A ⊕ (E × I) ≃ K × L) (p : (A → G) × (E → I → G)) (k : K) (l : L) : G :=
  Sum.elim p.1 (fun z => p.2 z.1 z.2) (e.symm (k,l))

theorem assemble_pres (μ : Measure G) [IsProbabilityMeasure μ] (e : A ⊕ (E × I) ≃ K × L) :
    MeasurePreserving (assemble (G := G) e)
      ((Measure.pi (fun _ => μ)).prod (Measure.pi (fun _ => Measure.pi (fun _ => μ))))
      (Measure.pi (fun _ => Measure.pi (fun _ => μ))) := by
  have h₁ := (MeasurePreserving.id (Measure.pi fun _ : A => μ)).prod (mesure_tableau μ E I).symm
  have h₂ := (measurePreserving_sumPiEquivProdPi (X := fun _ : A ⊕ (E × I) => G)
    (fun _ => μ)).symm
  have h₃ := (measurePreserving_piCongrLeft (α := fun _ => G) (fun _ => μ) e.symm).symm
  exact (mesure_tableau μ K L).comp (h₃.comp (h₂.comp h₁))

variable {N : ℕ}

def joinWires (e : A ⊕ (E × I) ≃ Fin 81 × Lien (Disk.Wilson.Square N))
    (change : Fin 81 → Lien (Disk.Wilson.Square N) → S.El → S.El)
    (p : (A → S.El) × (E → I → S.El)) : Disk.Wilson.Field (Disk.Wilson.Square N) 81 :=
  fun k l => change k l (assemble e p k l)

theorem joinWires_pres [∀ i, NeZero (Disk.Wilson.Square N i)] (e : A ⊕ (E × I) ≃ Fin 81 × Lien (Disk.Wilson.Square N))
    (change : Fin 81 → Lien (Disk.Wilson.Square N) → S.El → S.El)
    (hc : ∀ k l, MeasurePreserving (change k l) S.probHaar S.probHaar) :
    MeasurePreserving (joinWires e change)
      ((Measure.pi (fun _ => S.probHaar)).prod
        (Measure.pi (fun _ => Measure.pi (fun _ => S.probHaar))))
      (Disk.Wilson.du (Disk.Wilson.Square N) 81) := by
  have hp := measurePreserving_pi _ _ fun k => measurePreserving_pi _ _ (hc k)
  unfold Disk.Wilson.du
  rw [haar_same]
  exact hp.comp (assemble_pres S.probHaar e)

#print axioms joinWires_pres
end Disk.Engine
