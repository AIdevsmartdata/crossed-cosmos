import YM.Copies.L7.Compare
import YM.Copies.L7.DeveloppementSymbole

/-!
The symbol used for both integrals depends on the density R, but the threshold for x depends only on the stage and a strict bound on the Wilson quantity.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open YM.RG YM.Lattice YM.Wilson Filter

theorem compare_at_level (st : Stage) {u : ℝ} (hu : u < 1/9)
    (hw : ∀ᶠ b : ℕ in atTop, yWilson b 3 ≤ u) :
    ∀ᶠ x : ℝ in atTop, ∀ b : Side, 100 * (Real.log x)^2 ≤ (b.val:ℝ) →
      ∀ {θ : ℝ} {R : Rep (groupe Om) b}, LevelZero st θ x R →
        y (Dev.symbol st.clip.direct R.path.row) b.val 3 ≤ 1/9 := by
  obtain ⟨N,hN⟩ := eventually_atTop.1
    (y_le_of_wilson (st.width/2) (st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2)
      st.clip.direct hu hw)
  filter_upwards [Real.tendsto_log_atTop.eventually
    (eventually_ge_atTop ((N:ℝ)+1))] with x hx
  intro b hb θ R hR
  have hn : (N:ℝ) ≤ b.val := by linarith [sq_nonneg (Real.log x - 1/2)]
  exact hN b.val (by exact_mod_cast hn) _ (Dev.level_admissible hR)

#print axioms compare_at_level
end YM.Copies.L7
