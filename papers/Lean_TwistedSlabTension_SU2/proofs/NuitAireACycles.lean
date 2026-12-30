import NuitAireAImpair
import NuitAireAHauteur
import NuitAireAEchange

/-! Read the same two insertions with the width as transfer direction.
The trace is unnormalized in four colours. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 550000
set_option maxRecDepth 4096

variable {N M u v t : ℕ} [NeZero N] [NeZero M] [NeZero t]

theorem w_cycle (β : ℝ) (a : Short N) (hu : 0 < u) (hv : 0 < v) (hm : u < M) (ht : v < t) :
    w β a u v M t * Yf β N M t =
      ∫ b, cycle β (fun _ => 1) b * colors a v hm b ∂vol N t M := by
  have he := physical β (fun _ : Fin M => 1) (fun _ => by norm_num)
    (rectangle (M := t) a v u) (colors a v hm) (continuous_colors a v hm)
    (colors_parity a ht hm 1 (by norm_num)) (colors_pack a v hm)
  rw [w,div_mul_cancel₀ _ (Yf_pos β (NeZero.pos N) (hu.trans hm) (hv.trans ht)).ne',even]
  rw [weighted_exchange β a false (NeZero.pos N) (hu.trans hm) (hv.trans ht),
    weighted_exchange β a true (NeZero.pos N) (hu.trans hm) (hv.trans ht),one_mul] at he
  exact he

def windingPair (a : Short N) (u : ℕ) (U : Field N M t) :=
  half (upward a t 0 U) * half (upward a t u U)

lemma weighted_trace (β : ℝ) (r : Bool) (a : Short N) (v : ℕ) :
    weighted β N t M r (fun U => 4 * windingPair a v U) =
      4 * weighted β N M t r (loops a v) := by
  rw [weighted_eq,weighted_eq]
  unfold law
  rw [weighted_change (sides_swap N t M) β r (loops a v)]
  rw [← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
  dsimp only [loops,windingPair]
  rw [across_exchange,across_exchange,mul_assoc]

theorem trace_cycle (β : ℝ) (a : Short N) (hv : 0 < v) (ht : v < t) :
    4 * z β a v M t * Yf β N M t =
      ∫ b, cycle β (fun _ => 1) b * traceR a v b ∂vol N t M := by
  have he := physical β (fun _ : Fin M => 1) (fun _ => by norm_num)
    (fun U : Field N t M => 4 * windingPair a v U) (traceR a v)
    (continuous_traceR a v) (traceR_parity a v) (traceR_pack a v)
  rw [weighted_trace,weighted_trace,one_mul] at he
  rw [← he,mul_assoc,z,div_mul_cancel₀ _
    (Yf_pos β (NeZero.pos N) (NeZero.pos M) (hv.trans ht)).ne',even]
  ring

#print axioms w_cycle
#print axioms trace_cycle
end Area.Wilson
