import NuitHistoireChampLaplace
import NuitHistoireFenetre
import NuitHistoireDepliage

/-! The upper Laplace estimate on the cube, for the current quadratic symbol. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre.Dev
open YM.Copies.L7.Dev YM.Lattice YM.Wilson YM.RG Filter

lemma side_eq (b : ℕ) : side .short b 1 = YM.Copies.Carre.cube b := by
  funext i
  fin_cases i <;> simp [side,YM.Copies.Carre.cube]

theorem square_laplace (st : Stage) (θ C : ℝ) (A : ℕ) :
    ∀ᶠ x in atTop, ∀ b : Side, (b.val:ℝ) ≤ C * (Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
        let Q := symbol st.clip.direct R.path.row
        integrale (x/81) st.clip.direct R.path.row false (YM.Copies.Carre.cube b.val) (9 * seuil x) ≤
          (1+1/1000:ℝ) * principal Q .short b.val 1 (x/81) := by
  have hc : 0 < 2 * min st.clip.direct (1/16) :=
    mul_pos (by norm_num) (lt_min st.clip.quadratic_pos (by norm_num))
  have hM : 0 < 48 * (st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2) + 1/2 := by
    have := st.clip.quadratic_pos
    positivity
  filter_upwards [Window.eventually_window hc hM
    (cubic st.clip.direct st.paths st.width) C A] with x hx
  intro b hb R hR
  have hb' : 0 < b.val := b.property
  letI : NeZero b.val := ⟨hb'.ne'⟩
  letI : ∀ i, NeZero (side .short b.val 1 i) := by
    rw [side_eq]
    exact YM.Copies.Carre.cube_pos b
  letI : NeZero (widthT .short b.val 1) := (inferInstance : NeZero (1 * b.val))
  have h : seuil x ≤ 9 * seuil x := by
    have hn : 0 ≤ seuil x := by unfold seuil mon; positivity
    linarith
  obtain ⟨_,_,_,hs⟩ := hx b.val hb' hb .short (9 * seuil x) h le_rfl
  have h₃ : b.val ≤ 1*b.val := by simp
  have hh := (principal_laplaceT (T := .short) hb' (by decide : 0 < 1) h₃ h₃ (level_bounds hR) hs).2
  simpa only [side_eq] using hh

#print axioms square_laplace
end YM.Copies.L7.Carre.Dev
