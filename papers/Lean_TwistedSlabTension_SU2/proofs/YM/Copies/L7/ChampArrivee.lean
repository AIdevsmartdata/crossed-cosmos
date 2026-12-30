import YM.Copies.L7.ChampLaplace
import YM.Copies.L7.Fenetre

/-!
The two integral estimates in the formal statement use the symbol of the quadratic form for the rows at the current level.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Dev
open YM.Lattice YM.Wilson YM.RG Filter
theorem level_laplaceT (st : Stage) (θ C : ℝ) (A : ℕ) :
    ∀ᶠ x in atTop, ∀ b : Side, (b.val:ℝ) ≤ C * (Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
        let Q := symbol st.clip.direct R.path.row
        (1-1/1000:ℝ) * principal Q .long b.val 3 (x/81) ≤
          integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x) ∧
        integrale (x/81) st.clip.direct R.path.row false (big b.val 3) (9 * seuil x) ≤
          (1+1/1000:ℝ) * principal Q .short b.val 3 (x/81) := by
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
  letI : ∀ i, NeZero (side .long b.val 3 i) :=
    (inferInstance : ∀ i, NeZero (big b.val 9 i))
  letI : ∀ i, NeZero (side .short b.val 3 i) :=
    (inferInstance : ∀ i, NeZero (big b.val 3 i))
  letI : NeZero (widthT .long b.val 3) := (inferInstance : NeZero (9 * b.val))
  letI : NeZero (widthT .short b.val 3) := (inferInstance : NeZero (3 * b.val))
  have h : seuil x ≤ 9 * seuil x := by
    have hn : 0 ≤ seuil x := by unfold seuil mon; positivity
    linarith
  obtain ⟨_,_,_,hl⟩ := hx b.val hb' hb .long (seuil x) le_rfl h
  obtain ⟨_,_,_,hs⟩ := hx b.val hb' hb .short (9 * seuil x) h le_rfl
  have h₃ : b.val ≤ 3*3*b.val := by omega
  have h₄ : b.val ≤ 3*b.val := by omega
  exact ⟨(principal_laplaceT (T := .long) hb' (by decide : 0 < 3) h₃ h₃
    (level_bounds hR) hl).1,
    (principal_laplaceT (T := .short) hb' (by decide : 0 < 3) h₃ h₄
    (level_bounds hR) hs).2⟩

#print axioms level_laplaceT
end YM.Copies.L7.Dev
