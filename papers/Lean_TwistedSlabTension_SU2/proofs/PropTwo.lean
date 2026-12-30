import Boundary
import Slope
import LocalGap
import Path

/-! Proposition 2 on positive spectral blocks. No renormalization module. -/
set_option autoImplicit false
noncomputable section

namespace Tension
open Filter
open scoped Topology

theorem proposition_two : PropositionTwo := by
  intro S N k d Lstar H ρ D h hs
  have hn := h.size
  have h9 : 9*N ≤ d*N := by
    obtain ⟨j,hj,-⟩ := hs
    rw [hj, show 9 * 3^j * N = side N j by unfold side; ring]
    exact side_large N j
  have hl : 1 ≤ d*N := by omega
  have hl' : 0 < (↑(d*N) : ℝ) := by exact_mod_cast (show 0 < d*N from hl)
  obtain ⟨f, hf, he⟩ := S.even.slope
  obtain ⟨f', -, ho⟩ := S.odd.slope
  obtain ⟨hr, hq⟩ := h.stopping hs h9 le_rfl
  have hbound := h.boundary hs he
  have estimate : ∀ M : ℕ, 9*N ≤ M →
      ρ * (M : ℝ) / (2 * (d : ℝ)^2 * (N : ℝ)^2) ≤ S.gap M := by
    intro M hM
    rw [mul_assoc (2:ℝ), ← mul_pow, ← Nat.cast_mul]
    have hm : 1 ≤ M := by omega
    rcases le_total (d*N) M with hle | hle
    · exact long_gap S hl hle h.rho_pos hq hr (hf M hm) hbound
    obtain ⟨ha,hb⟩ := h.stopping hs hM hle
    have hu := local_gap S hm hl h.rho_pos hb ha
    have hv : (M : ℝ) ≤ ↑(d*N) := by exact_mod_cast hle
    apply (div_le_iff₀ (by positivity)).mpr
    linarith only [mul_le_mul_of_nonneg_left hu hl'.le,
      mul_le_mul_of_nonneg_left hv h.rho_pos.le]
  refine ⟨h.even_gap, estimate, f-f', ?_⟩
  have lim : Tendsto (fun M : ℕ => S.gap M / (M : ℝ)) atTop (𝓝 (f-f')) := by
    simpa only [Sectors.gap, sub_div] using he.sub ho
  refine ⟨lim, ge_of_tendsto lim ?_⟩
  filter_upwards [eventually_ge_atTop (9*N)] with M hM
  have hp : (0 : ℝ) < M := by exact_mod_cast (show 0 < M by omega)
  apply (le_div_iff₀ hp).mpr
  rw [div_mul_eq_mul_div]
  exact estimate M hM

#print axioms proposition_two
end Tension
