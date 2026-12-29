import YM.Copies.L7.CompareCentre

/-! Transport de la dérivée de logDet_six et contrôle sur chaque fenêtre
de six pas, même quand les représentants centrés changent de cellule. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Compare
open Finset

def line (Q : Symbol) (k : Mom) (t : ℝ) := relativeLog Q (ldSlice k t)

theorem shifted_back (k : Mom) : ldShift (centered k) (fun i => turn (k i)) = k := by
  funext i
  simp [ldShift,centered,center]

theorem uniform_six {σ C c : ℝ} (hσ : 0 < σ) (hC : 0 < C) (hc : 0 < c) :
    ∃ M : ℝ, 0 < M ∧ ∀ {Q : Symbol}, Admissible Q σ C c →
      ∀ (k : Mom) (t : ℝ), 0 < radius k t →
      (∀ j : ℕ, DifferentiableAt ℝ (iteratedDeriv j (line Q k)) t) ∧
        |iteratedDeriv 6 (line Q k) t| ≤ M / (radius k t)^5 := by
  obtain ⟨M,hM,H⟩ := logDet_six hσ hC hc
  refine ⟨M,hM,?_⟩
  intro Q hQ k t ht
  let z := ldSlice k t
  let q := centered z
  let r := Real.sqrt (∑ j, (q j)^2)
  have he : r^2 = ∑ j, (q j)^2 := Real.sq_sqrt (by positivity)
  have hle : radius k t ≤ r :=
    (sq_le_sq₀ (norm_nonneg _) (Real.sqrt_nonneg _)).mp (by rw [he]; exact radius_sq q)
  have hr := ht.trans_le hle
  obtain ⟨hd,hb⟩ := H (Q := Q) hQ.metric_zero hQ.hermitian hQ.elliptic hQ.extension q
    (fun i => center_bound (z i)) hr he
  let n : Dir → ℤ := fun i => turn (z i)
  have hs : ldShift q n = z := shifted_back z
  have ht' : q 3 + 2 * Real.pi * n 3 = t := congrFun hs 3
  have hf : (fun u => ldRelative Q (ldSlice z u)) = line Q k := by
    funext u
    have hu : ldSlice z u = ldSlice k u := by
      funext i; by_cases h : i = 3 <;> simp [z,ldSlice,h]
    rw [hu]; rfl
  have hs' (j : ℕ) := ld_relative_translate (Q := Q) hQ.periodic q n j (q 3) (hd j)
  simp only [hs,ht',hf] at hs'
  refine ⟨fun j => (hs' j).1, ?_⟩
  rw [(hs' 6).2]
  exact hb.trans (div_le_div_of_nonneg_left hM.le (by positivity) (pow_le_pow_left₀ ht.le hle 5))

def window {b m : ℕ} (M : ℝ) (a : Colour) (p : TransverseMode b m) (i : ℕ) :=
  (3^5 * M) * (1 / (radius (transverse a p) ((i:ℝ) * mesh (m*b)))^5)

theorem uniform_grid {σ C c : ℝ} (hσ : 0 < σ) (hC : 0 < C) (hc : 0 < c) :
    ∃ M : ℝ, 0 < M ∧ ∀ {Q : Symbol}, Admissible Q σ C c →
      ∀ {b m : ℕ}, 0 < b → 3 ≤ m →
      54 * |y Q b m - yWilson b m| ≤
        mesh (m*b)^6 * ∑ a : Colour, ∑ p : TransverseMode b m, ∑ i ∈ range (m*b),
          (2 * window M a p (3*i) + window M a p (3*i+1) + window M a p (3*i+2)) := by
  obtain ⟨M,hM,H⟩ := uniform_six hσ hC hc
  refine ⟨M,hM,?_⟩
  intro Q hQ b m hb hm
  have hpos (a : Colour) (p : TransverseMode b m) (t : ℝ) :
      0 < radius (transverse a p) t := lt_of_lt_of_le (by positivity) (gap hb a p t)
  refine y_sub_wilson_grid_bound hb (by omega) hQ (window M) ?_ ?_
  · intro a p j _ t
    exact (H hQ _ _ (hpos a p t)).1 j
  · intro a p i _ t ht
    let s := (i:ℝ) * mesh (m*b)
    let k := transverse a p
    have ht' := hpos a p t
    have hs := hpos a p s
    have hle : radius k s ≤ 3 * radius k t := by
      have hh := triangle k s t ht.1
      have hg := gap_mesh hb hm a p t
      change 3 * mesh (m*b) ≤ radius k t at hg
      have hu : t ≤ s + 6 * mesh (m*b) := ht.2
      linarith
    apply (H hQ _ _ ht').2.trans
    unfold window
    rw [← mul_div_assoc, mul_one]
    apply (div_le_div_iff₀ (pow_pos ht' 5) (pow_pos hs 5)).mpr
    exact (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hs.le hle 5) hM.le).trans_eq
      (by dsimp only [s,k]; ring)

#print axioms uniform_grid
end YM.Copies.L7.Compare
