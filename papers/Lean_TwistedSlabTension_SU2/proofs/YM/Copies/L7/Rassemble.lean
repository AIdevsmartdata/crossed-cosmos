import YM.Copies.L7.MajorationWilson
import YM.Copies.L7.CompareNiveau
import YM.Copies.L7.Trois

/-! The two Laplace inequalities suffice. The determinant comparison is a
theorem, uniform in every admissible family at a fixed stage. -/
noncomputable section
namespace YM.Copies.L7
open YM.RG YM.Lattice Filter

theorem comparison_proved (st : Stage) :
    ∀ᶠ x : ℝ in atTop, ∀ b : Side, 100 * (Real.log x)^2 ≤ (b.val:ℝ) →
      ∀ {θ : ℝ} {R : Rep (groupe Om) b}, LevelZero st θ x R →
        y (Dev.symbol st.clip.direct R.path.row) b.val 3 ≤ 1/9 :=
  compare_at_level st (by norm_num : (0.108:ℝ) < 1/9) wilson_eventually

theorem three_of_laplace (h : ∀ (st : Stage) (θ C : ℝ) (A : ℕ),
    ∀ᶠ x in atTop, ∀ b : Side, (b.val:ℝ) ≤ C * (Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
        let Q := Dev.symbol st.clip.direct R.path.row
        (1-1/1000:ℝ) * principal Q .long b.val 3 (x/81) ≤
          integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x) ∧
        integrale (x/81) st.clip.direct R.path.row false (big b.val 3) (9 * seuil x) ≤
          (1+1/1000:ℝ) * principal Q .short b.val 3 (x/81)) : ThreeEstimates := by
  intro st θ C A _ _
  let M := st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2
  refine ⟨|M|,abs_nonneg _,?_⟩
  filter_upwards [h st θ C A, comparison_proved st] with x hl hc
  intro b _ hlo hhi R hR
  obtain ⟨h1,h2⟩ := hl b hhi R hR
  have hh := Dev.level_admissible hR
  exact ⟨Dev.symbol st.clip.direct R.path.row,
    fun k i j => (q_real_bound hh k i j).trans (le_abs_self M),
    h1,h2,hc b hlo hR⟩

#print axioms comparison_proved
#print axioms three_of_laplace
end YM.Copies.L7
