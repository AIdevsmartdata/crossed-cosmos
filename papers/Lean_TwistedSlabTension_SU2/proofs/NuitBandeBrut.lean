import NuitBandeMesure
set_option autoImplicit false
noncomputable section
namespace Tension.Strip.Path
open MeasureTheory
set_option maxHeartbeats 850000
set_option maxRecDepth 3000
variable {X U : Type} [MeasurableSpace X] [MeasurableSpace U] {n l : ℕ}

abbrev Raw (X U : Type) (n : ℕ) := (Fin n → X) × (Fin (n+1) → U)

def raw (μ : Measure X) (ν : Measure U) (n : ℕ) :=
  (law μ n).prod (law ν (n+1))

instance raw_prob (μ : Measure X) (ν : Measure U)
    [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] (n : ℕ) :
    IsProbabilityMeasure (raw μ ν n) := by unfold raw; infer_instance

def first (p : X × Raw X U n) : Fin (n+1) → X × U :=
  fun i => ((Fin.cons p.1 p.2.1 : Fin (n+1) → X) i, p.2.2 i)

def both (p : (X × X) × Raw X U n × Raw X U l) :=
  Fin.append (first (p.1.1,p.2.1)) (first (p.1.2,p.2.2))

def inside (p : X × Raw X U n × Raw X U l) : Raw X U (n+1+l) :=
  (Fin.append (Fin.snoc p.2.1.1 p.1) p.2.2.1, Fin.append (m := n+1) (n := l+1) p.2.1.2 p.2.2.2)

variable (μ : Measure X) (ν : Measure U)
  [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]

lemma first_mp (n : ℕ) :
    MeasurePreserving first (μ.prod (raw μ ν n)) (law (μ.prod ν) (n+1)) :=
  (zip_mp μ ν (n+1)).comp (((cons_mp μ n).prod (MeasurePreserving.id (law ν (n+1)))).comp
    (MeasurePreserving.symm _ (measurePreserving_prodAssoc μ (law μ n) (law ν (n+1)))))

lemma both_mp (n l : ℕ) : MeasurePreserving (@both X U n l)
    ((μ.prod μ).prod ((raw μ ν n).prod (raw μ ν l)))
    (law (μ.prod ν) (n+1+(l+1))) :=
  (append_mp (μ.prod ν) (n+1) (l+1)).comp
    (((first_mp μ ν n).prod (first_mp μ ν l)).comp (cross μ μ (raw μ ν n) (raw μ ν l)))

lemma snoc_mp (n : ℕ) :
    MeasurePreserving (fun z : X × (Fin n → X) => (Fin.snoc z.2 z.1 : Fin (n+1) → X))
    (μ.prod (law μ n)) (law μ (n+1)) := by
  have h := MeasurePreserving.symm _
    (measurePreserving_piFinSuccAbove (fun _ : Fin (n+1) => μ) (Fin.last n))
  let e := MeasurableEquiv.piFinSuccAbove (fun _ : Fin (n+1) => X) (Fin.last n)
  have he : (⇑e.symm) = fun z : X × (Fin n → X) => (Fin.snoc z.2 z.1 : Fin (n+1) → X) := by
    funext z
    apply e.injective
    rw [e.apply_symm_apply]
    apply Prod.ext
    · change z.1 = (Fin.snoc z.2 z.1 : Fin (n+1) → X) (Fin.last n)
      simp
    · funext i
      change z.2 i = (Fin.snoc z.2 z.1 : Fin (n+1) → X) ((Fin.last n).succAbove i)
      simp
  rw [← he]
  exact h

lemma inside_mp (n l : ℕ) : MeasurePreserving (@inside X U n l)
    (μ.prod ((raw μ ν n).prod (raw μ ν l))) (raw μ ν (n+1+l)) := by
  have pre := ((snoc_mp μ n).prod (MeasurePreserving.id (law ν (n+1)))).comp
    (MeasurePreserving.symm _ (measurePreserving_prodAssoc μ (law μ n) (law ν (n+1))))
  have m := (pre.prod (MeasurePreserving.id (raw μ ν l))).comp
    (MeasurePreserving.symm _ (measurePreserving_prodAssoc μ (raw μ ν n) (raw μ ν l)))
  exact ((append_mp μ (n+1) l).prod (append_mp ν (n+1) (l+1))).comp
    ((cross (law μ (n+1)) (law ν (n+1)) (law μ l) (law ν (l+1))).comp m)
end Tension.Strip.Path
