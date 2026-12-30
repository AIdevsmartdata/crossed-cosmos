import NuitGazChemins

/-! The sign coefficient is the sum of the normalized real traces
in one long-plane column. All independent factors stay in the weight. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson.Central
open MeasureTheory PlanLean2 YM.Copies
open scoped BigOperators
set_option maxHeartbeats 960000

def cost (u : S.El) := 1 - S.price u

lemma flipped_price (u : S.El) : S.price (negOne*u) = 2 - S.price u := by
  rw [← priceZ_neg, ← priceZ_one, priceZ, priceZ]
  push_cast
  ring

lemma cost_bounded (u : S.El) : |cost u| ≤ 1 := by
  have ha (v : S.El) : 0 ≤ S.price v := by
    linarith only [sq_nonneg (S.chord v), S.chord_price v]
  have hb := ha (negOne*u)
  rw [flipped_price] at hb
  unfold cost
  exact abs_le.mpr ⟨by linarith only [hb], by linarith only [ha u]⟩

def signReal (b : Bool) : ℝ := if b then -1 else 1

lemma ratio (β : ℝ) (u : S.El) (b : Bool) :
    wt β (center (bit b) * u) =
      wt β u * Real.exp (β * (signReal b - 1) * cost u) := by
  unfold wt
  rw [← Real.exp_add]
  cases b
  · simp [bit,center_zero,signReal]
  · simp only [bit, if_true, center_one, flipped_price, signReal, cost]
    congr 1
    ring

variable {L : Shape} [∀ i, NeZero (L i)]

def priceAt (q : Field L 1) (x : Site L) (i j : Fin 4) :=
  center (seam false x i j) * plaq (q 0) x i j

def coefficient (q : Field L 1) (x : Site L) := cost (priceAt q x 0 1)

def factor (β : ℝ) (q : Field L 1) (s : Point L → Bool) (x : Site L) (i j : Fin 4) :=
  if i = 0 ∧ j = 1 then Real.exp (β * (signReal (s (x 0,x 1)) - 1) * coefficient q x)
  else 1

lemma ratio_face (β : ℝ) (q : Field L 1) (s : Point L → Bool) (x : Site L) (i j : Fin 4) :
    (if i < j then wt β (center (seam (total s) x i j) * plaq (rotate (paths s) q 0) x i j)
      else 1) =
    (if i < j then wt β (priceAt q x i j) else 1) * factor β q s x i j := by
  by_cases hij : i < j
  · rw [if_pos hij, if_pos hij, rotate_paths s q x i j hij, ratio]
    by_cases h : i = 0 ∧ j = 1
    · obtain ⟨rfl,rfl⟩ := h
      simp only [localSign,factor,coefficient,priceAt, and_self, if_true]
    · simp [factor,priceAt,localSign,h,signReal]
  · have h : ¬ (i = 0 ∧ j = 1) := by omega
    simp [hij,factor,h]

omit [∀ i, NeZero (L i)] in
lemma factor_site (β : ℝ) (q : Field L 1) (s : Point L → Bool) (x : Site L) :
    (∏ i, ∏ j, factor β q s x i j) =
      Real.exp (β * (signReal (s (x 0,x 1)) - 1) * coefficient q x) := by
  rw [Finset.prod_eq_single_of_mem 0 (Finset.mem_univ _)]
  · rw [Finset.prod_eq_single_of_mem 1 (Finset.mem_univ _)]
    · simp [factor]
    · intro j _ hj
      simp [factor,hj]
  · intro i _ hi
    simp [factor,hi]

lemma density_shift (β : ℝ) (q : Field L 1) (s : Point L → Bool) :
    density β (total s) (translate (paths s) 1 q) =
      density β false q *
        ∏ x : Site L, Real.exp (β * (signReal (s (x 0,x 1)) - 1) * coefficient q x) := by
  have hu (b : Bool) (Q : Field L 1) :
      density β b Q = ∏ x : Site L, ∏ i : Fin 4, ∏ j : Fin 4,
        if i < j then wt β (center (seam b x i j) * plaq (Q 0) x i j) else 1 := by
    simp only [density,Fintype.prod_unique, show (default : Fin 1) = 0 from rfl, dens, center_seam]
  rw [hu, hu]
  change (∏ x : Site L, ∏ i : Fin 4, ∏ j : Fin 4, if i < j then
    wt β (center (seam (total s) x i j) * plaq (rotate (paths s) q 0) x i j) else 1) = _
  simp_rw [ratio_face,Finset.prod_mul_distrib,factor_site]
  rfl

#print axioms density_shift
end Disk.Wilson.Central
