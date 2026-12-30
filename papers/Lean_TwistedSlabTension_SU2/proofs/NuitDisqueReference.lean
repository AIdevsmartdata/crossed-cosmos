import NuitDisqueGaz
import NuitDisqueHistoire

/-!
Reference typicality. Use the same joint field for both sector events.
Only the simultaneous bad event in the reference sector is charged.
-/
set_option autoImplicit false
noncomputable section
namespace Disk
open MeasureTheory

variable {Ω : Type*} [MeasurableSpace Ω] {ν : Measure Ω} [IsFiniteMeasure ν]

lemma typical_integral {SJ Sh : Bool → Set Ω} {η p q : ℝ} (hd : Disagreement ν SJ Sh η)
    (hp : ν.real (SJ false) = p) {f : Ω → ℝ} (hi : Integrable f ν)
    (hval : ∀ ω, f ω ∈ Set.Icc (0:ℝ) 1) {B : Set Ω} (hB : MeasurableSet B)
    (herr : ν.real B + η ≤ p * q)
    (hok : ∀ ω ∈ Sh false, ω ∉ B → f ω = 1) :
    (∫ ω in Sh false, f ω ∂ν) ∈ Set.Icc (p * (1-q)) (p * (1+q)) := by
  have hc := change_sector hd false (integrable_const (1:ℝ)) (L := 1)
    (fun _ => by simp) zero_le_one
  simp only [setIntegral_const, smul_eq_mul, mul_one, hp, one_mul] at hc
  have hv : 0 ≤ ν.real B := measureReal_nonneg
  constructor
  · have hb : (∫ ω in Sh false, B.indicator (fun _ => (1:ℝ)) ω ∂ν) ≤ ν.real B := by
      calc
        _ ≤ ∫ ω, B.indicator (fun _ => (1:ℝ)) ω ∂ν :=
          setIntegral_le_integral ((integrable_const _).indicator hB)
            (Filter.Eventually.of_forall fun ω => Set.indicator_nonneg
              (fun _ _ => zero_le_one) ω)
        _ = _ := by rw [integral_indicator hB, setIntegral_const, smul_eq_mul, mul_one]
    have hlo : (∫ ω in Sh false, (1:ℝ) - B.indicator (fun _ => (1:ℝ)) ω ∂ν) ≤
        ∫ ω in Sh false, f ω ∂ν := by
      refine setIntegral_mono_on ((integrable_const _).sub
        ((integrable_const _).indicator hB)).integrableOn hi.integrableOn (hd.meash false)
        fun ω hω => ?_
      by_cases hw : ω ∈ B
      · rw [Set.indicator_of_mem hw, sub_self]
        exact (hval ω).1
      · rw [Set.indicator_of_notMem hw, sub_zero, hok ω hω hw]
    have hind : Integrable (B.indicator (fun _ => (1:ℝ))) (ν.restrict (Sh false)) :=
      (integrable_const _).indicator hB
    rw [integral_sub (integrable_const (1:ℝ)) hind,
      setIntegral_const, smul_eq_mul, mul_one] at hlo
    linarith [(abs_le.mp hc).2]
  · have hhi : (∫ ω in Sh false, f ω ∂ν) ≤ ∫ _ω in Sh false, (1:ℝ) ∂ν :=
      integral_mono hi.integrableOn (integrable_const _) (fun ω => (hval ω).2)
    rw [setIntegral_const, smul_eq_mul, mul_one] at hhi
    linarith [(abs_le.mp hc).1]

variable {Y V X Flag : Type*} [MeasurableSpace V]

def cleanTest (D : Core Y V) (coord : Tile → X → Option (Y × V))
    (bad : X → Flag) (empty : Flag) (E : Mark) (z : X) : ℝ :=
  clear empty (bad z) * prodOn (readAt D coord false) E z

lemma clean_range (D : Core Y V) (coord : Tile → X → Option (Y × V))
    (bad : X → Flag) (empty : Flag) (E : Mark) (z : X) :
    cleanTest D coord bad empty E z ∈ Set.Icc (0:ℝ) 1 := by
  classical
  by_cases hb : bad z = empty
  · simpa [cleanTest, clear, hb] using test_range D coord E z
  · simp [cleanTest, clear, hb]

lemma passes_all (D : Core Y V) (coord : Tile → X → Option (Y × V))
    {bad : X → Flag} {empty : Flag} (E : Mark) (z : X) (hb : bad z = empty)
    (h : ∀ i, ∃ y v, coord i z = some (y,v) ∧ D.A y v) :
    cleanTest D coord bad empty E z = 1 := by
  classical
  simp only [cleanTest, clear, hb, if_true, one_mul]
  refine Finset.prod_eq_one fun i _ => ?_
  obtain ⟨y,v,he,ha⟩ := h i
  simp [readAt, he, Core.localValue, Core.value, ha]

#print axioms typical_integral
end Disk
