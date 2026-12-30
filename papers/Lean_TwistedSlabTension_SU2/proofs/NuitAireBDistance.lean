import NuitAireBReflet
import NuitAireBNorme

set_option autoImplicit false
noncomputable section
namespace Area
open MeasureTheory
set_option linter.unusedSectionVars false
set_option maxHeartbeats 850000

variable {X : Type} [TopologicalSpace X] [T2Space X] [MeasurableSpace X]
    [BorelSpace X] [CompactSpace X] [SecondCountableTopology X]
    (μ : Measure X) [IsFiniteMeasure μ]
    {d : ℕ} {B : X → Fin d → ℝ} {K : X → X → ℝ}
    {L : X × Fin d → X × Fin d → ℝ}
    (hK : Continuous (Function.uncurry K)) (hL : Continuous (Function.uncurry L))
    (hB : Continuous B) (sK : ∀ x y, K x y = K y x) (sL : ∀ x y, L x y = L y x)
    (bB : ∀ x, ∑ i, (B x i)^2 ≤ 1)
    {m n u s M : ℕ}

local notation "λₘ" => μ.prod (Measure.count (α := Fin d))

variable {r : ℕ → ℝ} {a : ℝ} (ha : 0 < a)
    (hy : ∀ i : ℕ, 0 < i → Z μ K i = a^i * (1+r i))
    (hr : ∀ i : ℕ, 0 < i → 0 ≤ r i)
    {t t' : ℕ}

include hK hL hB sK in
lemma band_br (a : ℝ) (hs : u < s) (ht : s < t) :
    W μ K L B u t / a^t =
      br μ μ (scale (a^s) (band μ K L B u s)) (scale (a^(t-s)) (pow μ K (t-s))) := by
  rw [W_band μ hK hL hB sK hs ht,scale_br,← _root_.pow_add,
    Nat.add_sub_of_le ht.le,div_eq_inv_mul]

include hK hL hB sK sL bB ha hy hr in
lemma band_diff (hu : 0 < u) (hs : u < s) (ht : s < t) (ht' : s < t')
    (hw : W μ K L B (2*u) (2*s) ≤ Z μ K (2*s)) :
    |W μ K L B u t / a^t - W μ K L B u t' / a^t'| ≤
      Real.sqrt ((1+r (2*s)) * (r (2*(t-s))+r (2*(t'-s)))) := by
  have hc := scale_continuous (a^s) (band_continuous μ hK hL hB u s)
  have hd := scale_continuous (a^(t-s)) (pow_continuous μ hK (t-s))
  have he := scale_continuous (a^(t'-s)) (pow_continuous μ hK (t'-s))
  have hf : Continuous (Function.uncurry (fun x y =>
        scale (a^(t-s)) (pow μ K (t-s)) x y -
        scale (a^(t'-s)) (pow μ K (t'-s)) x y)) := hd.sub he
  have hx := scale_diag μ ha ((band_le μ hK hL hB sK sL bB hu hs).trans
    (hw.trans_eq (hy (2*s) (by omega))))
  have hz := power_diff μ hK sK ha hy hr (show 0 < t-s by omega) (show 0 < t'-s by omega)
  rw [band_br μ hK hL hB sK a hs ht,band_br μ hK hL hB sK a hs ht',
    ← br_sub μ μ hc hd he]
  exact (Real.sqrt_sq_eq_abs _).symm.le.trans (Real.sqrt_le_sqrt
    ((br_cauchy μ μ hc hf).trans (mul_le_mul hx hz (br_nonneg _ _ _)
      (add_nonneg zero_le_one (hr _ (by omega))))))

#print axioms band_diff
end Area
