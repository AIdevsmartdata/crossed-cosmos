import NuitAireCCas
import NuitAireACycles
import NuitAireBRotPack

/-! The Wilson models in the two physical directions use the same
normalization. In the width direction the measured endpoint is the
trace of a quaternion action, hence the factor four. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory YM.Copies
set_option maxHeartbeats 960000
set_option maxRecDepth 4096
variable {N M v t : ℕ}

theorem time_model (β : ℝ) (a : Short N) (hn : 0 < N) (hm : 0 < M) :
    Model (Yf β N M) (fun v t => z β a v M t * Yf β N M t)
      (fun t => (boxZ β N false M t - boxZ β N true M t) / 2) := by
  letI : NeZero N := ⟨hn.ne'⟩
  letI : NeZero M := ⟨hm.ne'⟩
  refine Cycle.scalar_model (μ N M) (ν N M) ν_inv (p := p β 1) (q := p β (-1))
    (continuous_p β 1) (continuous_p β (-1)) (p_back β 1) (p_back β (-1))
    (b := pole a) (continuous_pole a) (fun x => half_bound _) ?_ ?_ ?_
  · intro t ht
    letI : NeZero t := ⟨ht.ne'⟩
    exact even_cycle β N M t
  · intro v t hv ht
    letI : NeZero t := ⟨(hv.trans ht).ne'⟩
    exact z_cycle (M := M) β a hv ht
  · intro t ht
    letI : NeZero t := ⟨ht.ne'⟩
    exact odd_cycle β N M t

theorem width_model (β : ℝ) (a : Short N) (hn : 0 < N) (hv : 0 < v) (ht : v < t) :
    Model (fun M => Yf β N M t) (fun u M => w β a u v M t * Yf β N M t)
      (fun M => 4 * z β a v M t * Yf β N M t) := by
  letI : NeZero N := ⟨hn.ne'⟩
  letI : NeZero t := ⟨(hv.trans ht).ne'⟩
  refine Cycle.matrix_model (μ N t) (ν N t) ν_inv (p := p β 1)
    (R := R a v) (B := B a v) (continuous_p β 1) (continuous_R a v)
    (continuous_B a v) (p_back β 1) (R_inv a v) (norm_B a v) ?_ ?_ ?_
  · intro M hm
    letI : NeZero M := ⟨hm.ne'⟩
    exact width_cycle β N M t
  · intro u M hu hm
    letI : NeZero M := ⟨(hu.trans hm).ne'⟩
    exact w_cycle β a hu hv hm ht
  · intro M hm
    letI : NeZero M := ⟨hm.ne'⟩
    exact trace_cycle (M := M) β a hv ht

#print axioms time_model
#print axioms width_model
end Area.Wilson
