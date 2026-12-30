import NuitSignDWalk

/-! A lower bound for the squared overlap suffices in both directions. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open Filter
open scoped Topology InnerProductSpace
set_option maxHeartbeats 550000
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

variable {P U : E →L[ℝ] E} {ψ φ : E} {N : ℕ} {d : ℝ}

def loss (N : ℕ) (d : ℝ) : ℝ := Real.sqrt (4*N*d)

lemma swap_error (hu : ∀ x, ‖U x‖ ≤ ‖x‖) (hψ : ‖ψ‖ = 1) (hφ : ‖φ‖ = 1)
    (hp : 0 ≤ ⟪φ,U ψ⟫_ℝ) (ho : 1 - 2 * (N:ℝ) * d ≤ ⟪φ,U ψ⟫_ℝ^2) :
    ‖U ψ - φ‖ ≤ loss N d := by
  have ha := hu ψ
  rw [hψ] at ha
  have hb : ⟪φ,U ψ⟫_ℝ ≤ 1 := by
    refine (le_abs_self _).trans ((abs_real_inner_le_norm _ _).trans ?_)
    rw [hφ,one_mul]; exact ha
  have hh := pow_le_pow_left₀ (norm_nonneg _) ha 2
  have hw := mul_le_of_le_one_right hp hb
  apply Real.le_sqrt_of_sq_le
  rw [norm_sub_sq_real,hφ,real_inner_comm φ (U ψ)]
  nlinarith only [hh,ho,hw]

theorem from_overlap (hψ : ‖ψ‖ = 1) (hφ : ‖φ‖ = 1) (hz : ⟪ψ,φ⟫_ℝ = 0)
    (hd : 0 ≤ d) (hp : ‖P‖ ≤ 1) (he : P ψ = ψ) (hf : P φ = Real.exp (-d) • φ)
    (hu : ∀ x, ‖U x‖ ≤ ‖x‖) (hs : ⟪φ,U ψ⟫_ℝ = ⟪ψ,U φ⟫_ℝ)
    (ha : 0 ≤ ⟪φ,U ψ⟫_ℝ) (ho : 1 - 2 * (N:ℝ) * d ≤ ⟪φ,U ψ⟫_ℝ^2) :
    System P U ψ φ d (loss N d) := by
  refine ⟨hψ,hφ,hz,hd,?_,he,hf,hu,swap_error hu hψ hφ ha ho,?_⟩
  · intro x
    exact (P.le_opNorm x).trans (mul_le_of_le_one_left (norm_nonneg _) hp)
  · rw [hs] at ha ho
    exact swap_error hu hφ hψ ha ho

lemma loss_budget {ε : ℝ} (he : 0 < ε) (hn : 1 ≤ N) (hd : 0 ≤ d)
    (hc : (N:ℝ)*d ≤ min (ε^2/16) (ε/2)) : loss N d + d ≤ ε := by
  obtain ⟨h₁,h₂⟩ := le_min_iff.mp hc
  have h₃ := le_mul_of_one_le_left hd (show (1:ℝ) ≤ N by exact_mod_cast hn)
  have hl : loss N d ≤ ε / 2 :=
    (Real.sqrt_le_iff).mpr ⟨by positivity,by nlinarith only [h₁]⟩
  linarith

#print axioms from_overlap
end Tension.Telegraph
