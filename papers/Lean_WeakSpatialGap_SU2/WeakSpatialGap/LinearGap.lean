import WeakSpatialGap.LinearMixing
import WeakSpatialGap.Main
import WeakSpatialGap.StatementLinear

/-!
# Linear mixing time, file 4: the gaps with constants of order 1/β

The time `D` of the exchange inequality is now `k` blocks of `2 (⌊5β⌋ + 1)` steps, so `D ≤ 2 k (1 + 5β)`.
-/

set_option linter.unusedSectionVars false

open MeasureTheory Filter Topology WeakSpatial
open scoped BigOperators

noncomputable section

namespace UniformGapTorus

/-- `k` blocks. -/
def linSteps (β : ℝ) (k : ℕ) : ℕ := k * (2 * (halfBlock β + 1))

theorem one_le_linSteps (β : ℝ) {k : ℕ} (hk : 1 ≤ k) : 1 ≤ linSteps β k :=
  Nat.mul_pos hk (by omega)

theorem linSteps_le {β : ℝ} (hβ : 0 ≤ β) (k : ℕ) :
    (linSteps β k : ℝ) ≤ 2 * k * (1 + 5 * β) := by
  unfold linSteps
  push_cast
  have h := halfBlock_le hβ
  have hk : (0 : ℝ) ≤ k := Nat.cast_nonneg k
  nlinarith

theorem linSteps_mixing {β : ℝ} (hβ : 0 ≤ β) (k : ℕ) (x y : SU2) :
    |iter haar (linkKernel β) (linSteps β (k + 1) - 1) x y - 1| ≤ 2 / 3 * (1 / 4) ^ k :=
  link_mixing_linear hβ k x y

theorem one_add_le_max (β : ℝ) : 1 + 5 * β ≤ 6 * max 1 β := by
  have h1 := le_max_left (1 : ℝ) β
  have h2 := le_max_right (1 : ℝ) β
  linarith

/-- If `D ≤ c` and `|b| ≤ 1 / (a c)` then `a D |b| ≤ 1`. -/
theorem small_of_le {a c b : ℝ} {D : ℕ} (ha : 0 < a) (hc : 0 < c) (hD : (D : ℝ) ≤ c)
    (hb : |b| ≤ 1 / (a * c)) : a * (D * |b|) ≤ 1 := by
  rw [le_div_iff₀ (by positivity)] at hb
  have h1 : (D : ℝ) * |b| ≤ c * |b| := mul_le_mul_of_nonneg_right hD (abs_nonneg b)
  have h2 := mul_le_mul_of_nonneg_left h1 ha.le
  linarith

/-- Both gaps on the rectangle, for any time `D` at which one link is mixed. -/
theorem gaps_of_mixing (β b : ℝ) (L₁ L₂ D : ℕ) (hD : 1 ≤ D)
    (hmix : ∀ x y, |iter haar (linkKernel β) (D - 1) x y - 1| ≤ 1 / 360)
    (hb : 360 * (D * |b|) ≤ 1) {m : ℝ} (hm0 : 0 < m) (hm : m ≤ Real.log 2 / D) :
    Gap (temporalKernel β b L₁ L₂) m ∧ Gap (wilsonKernel β b L₁ L₂) m := by
  have hX : CrossRatio (Measure.pi fun _ : Link L₁ L₂ => haar) (torus β b L₁ L₂).step D
      (Fintype.card (Link L₁ L₂) + Fintype.card (Site L₁ L₂)) := by
    refine exchangeIneq SU2 haar (Link L₁ L₂) (Site L₁ L₂) (torus β b L₁ L₂) D hD 4 2
      (fun p => card_boundary p) (fun e => ?_) (1 / 360) hmix (by norm_num) ?_
    · convert card_faces e
      rfl
    · have e : (8 * (3 * (((4 : ℕ) : ℝ) + 1) * (((2 : ℕ) : ℝ) + 1)) : ℝ) = 360 := by norm_num
      rw [e]; exact hb
  have hg : Gap (temporalKernel β b L₁ L₂) m :=
    HasGap.mono hm (temporalGap_of_crossRatio β b L₁ L₂ D hD (by positivity) hX)
  exact ⟨hg, wilsonGap_of_temporalGap β b L₁ L₂ hm0 hg⟩

/-- Three space-time dimensions, slightly better form: `b₀ = 1 / (3600 (1 + 5β))` and
`m = log 2 / (10 (1 + 5β))`. The sides may be 0. -/
theorem linearGap_affine {β : ℝ} (hβ : 0 ≤ β) {b : ℝ} (hb : |b| ≤ 1 / (3600 * (1 + 5 * β)))
    (L₁ L₂ : ℕ) :
    Gap (temporalKernel β b L₁ L₂) (Real.log 2 / (10 * (1 + 5 * β))) ∧
      Gap (wilsonKernel β b L₁ L₂) (Real.log 2 / (10 * (1 + 5 * β))) := by
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hD1 : 1 ≤ linSteps β 5 := one_le_linSteps β (by norm_num)
  have hD0 : (0 : ℝ) < linSteps β 5 := by exact_mod_cast hD1
  have hD : (linSteps β 5 : ℝ) ≤ 10 * (1 + 5 * β) := by
    refine (linSteps_le hβ 5).trans (le_of_eq ?_)
    push_cast; ring
  refine gaps_of_mixing β b L₁ L₂ (linSteps β 5) hD1
    (fun x y => (linSteps_mixing hβ 4 x y).trans (by norm_num)) ?_ (by positivity) ?_
  · refine small_of_le (by norm_num) (by positivity) hD (hb.trans (le_of_eq ?_))
    congr 1; ring
  · exact div_le_div_of_nonneg_left hl.le hD0 hD

/-- **Three space-time dimensions, constants of order 1/β.** -/
theorem linearGap : LinearGap := by
  intro β hβ b hb L₁ L₂ _ _
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hM : (0 : ℝ) < max 1 β := lt_max_of_lt_left one_pos
  have h6 := one_add_le_max β
  have hb' : |b| ≤ 1 / (3600 * (1 + 5 * β)) :=
    hb.trans (div_le_div_of_nonneg_left zero_le_one (by positivity) (by linarith))
  have hm : Real.log 2 / (60 * max 1 β) ≤ Real.log 2 / (10 * (1 + 5 * β)) :=
    div_le_div_of_nonneg_left hl.le (by positivity) (by linarith)
  have h := linearGap_affine hβ hb' L₁ L₂
  exact ⟨HasGap.mono hm h.1, HasGap.mono hm h.2⟩

end UniformGapTorus

namespace UniformGapDim

open UniformGapTorus (SU2 haar halfTrace next linkKernel mass linSteps)

variable {n : ℕ} {L : Fin n → ℕ}

/-- Each link lies on at most `2 (n - 1)` plaquettes. -/
theorem card_faces_sharp (e : Link L) :
    (Finset.univ.filter fun p : Site L × Plane n => e ∈ boundary p).card ≤ 2 * (n - 1) := by
  classical
  obtain ⟨w, k⟩ := e
  -- a face through the link is recovered from the other axis `l ≠ k` and the choice of the origin
  have hsub : (Finset.univ.filter fun p : Site L × Plane n => (w, k) ∈ boundary p) ⊆
      ((Finset.univ : Finset (Fin n)).erase k).biUnion fun l =>
        (Finset.univ.filter fun p : Site L × Plane n => p.1 = w ∧
          ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))) ∪
        (Finset.univ.filter fun p : Site L × Plane n => shift p.1 l = w ∧
          ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))) := by
    intro p hp
    obtain ⟨l, h1, h2⟩ := face_cases w k p (Finset.mem_filter.1 hp).2
    have hne : l ≠ k := by
      have hlt := p.2.2
      rcases h2 with ⟨a, b⟩ | ⟨a, b⟩
      · rw [a, b] at hlt; exact hlt.ne'
      · rw [a, b] at hlt; exact hlt.ne
    refine Finset.mem_biUnion.2 ⟨l, Finset.mem_erase.2 ⟨hne, Finset.mem_univ _⟩,
      Finset.mem_union.2 ?_⟩
    rcases h1 with h1 | h1
    · exact Or.inl (Finset.mem_filter.2 ⟨Finset.mem_univ _, h1, h2⟩)
    · exact Or.inr (Finset.mem_filter.2 ⟨Finset.mem_univ _, h1, h2⟩)
  have hplane : ∀ (l : Fin n) (p q : Plane n),
      ((p.val.1 = k ∧ p.val.2 = l) ∨ (p.val.1 = l ∧ p.val.2 = k)) →
      ((q.val.1 = k ∧ q.val.2 = l) ∨ (q.val.1 = l ∧ q.val.2 = k)) → p = q := by
    intro l p q hp hq
    have p1 := p.2
    have q1 := q.2
    refine Subtype.ext (Prod.ext ?_ ?_) <;>
      rcases hp with ⟨a, b⟩ | ⟨a, b⟩ <;> rcases hq with ⟨c, d⟩ | ⟨c, d⟩ <;>
      rw [a, b] at p1 <;> rw [c, d] at q1 <;> simp only [a, b, c, d] <;>
      first
        | rfl
        | exact absurd p1 (lt_asymm q1)
  refine (Finset.card_le_card hsub).trans (Finset.card_biUnion_le.trans ?_)
  have hl : ∀ l ∈ (Finset.univ : Finset (Fin n)).erase k,
      ((Finset.univ.filter fun p : Site L × Plane n => p.1 = w ∧
          ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))) ∪
        (Finset.univ.filter fun p : Site L × Plane n => shift p.1 l = w ∧
          ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k)))).card ≤ 2 := by
    intro l _
    refine (Finset.card_union_le _ _).trans ?_
    have a1 : (Finset.univ.filter fun p : Site L × Plane n => p.1 = w ∧
        ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))).card ≤ 1 :=
      Finset.card_le_one.2 fun a ha b hb => by
        have ha := (Finset.mem_filter.1 ha).2
        have hb := (Finset.mem_filter.1 hb).2
        exact Prod.ext (ha.1.trans hb.1.symm) (hplane l _ _ ha.2 hb.2)
    have a2 : (Finset.univ.filter fun p : Site L × Plane n => shift p.1 l = w ∧
        ((p.2.val.1 = k ∧ p.2.val.2 = l) ∨ (p.2.val.1 = l ∧ p.2.val.2 = k))).card ≤ 1 :=
      Finset.card_le_one.2 fun a ha b hb => by
        have ha := (Finset.mem_filter.1 ha).2
        have hb := (Finset.mem_filter.1 hb).2
        exact Prod.ext (shift_injective l (ha.1.trans hb.1.symm)) (hplane l _ _ ha.2 hb.2)
    omega
  refine (Finset.sum_le_sum hl).trans ?_
  simp [Finset.card_erase_of_mem, mul_comm]

/-- Both gaps on the box, for any time `D` at which one link is mixed: `r` links on a face, `s` faces
on a link. -/
theorem gaps_of_mixing (β b : ℝ) (L : Fin n → ℕ) (D : ℕ) (hD : 1 ≤ D) (r s : ℕ)
    (hr : ∀ p : Site L × Plane n, (boundary p).card ≤ r)
    (hs : ∀ e : Link L, (Finset.univ.filter fun p : Site L × Plane n => e ∈ boundary p).card ≤ s)
    (δ : ℝ) (hmix : ∀ x y, |iter haar (linkKernel β) (D - 1) x y - 1| ≤ δ)
    (hδ : 8 * (3 * ((r : ℝ) + 1) * ((s : ℝ) + 1)) * δ ≤ 1)
    (hb : 8 * (3 * ((r : ℝ) + 1) * ((s : ℝ) + 1)) * (D * |b|) ≤ 1) {m : ℝ} (hm0 : 0 < m)
    (hm : m ≤ Real.log 2 / D) :
    Gap (temporalKernel β b L) m ∧ Gap (wilsonKernel β b L) m := by
  have hX : CrossRatio (Measure.pi fun _ : Link L => haar) (box β b L).step D
      (Fintype.card (Link L) + Fintype.card (Site L × Plane n)) :=
    UniformGapTorus.exchangeIneq SU2 haar (Link L) (Site L × Plane n) (box β b L) D hD r s
      hr (fun e => by convert hs e; rfl) δ hmix hδ hb
  have hg : Gap (temporalKernel β b L) m :=
    HasGap.mono hm (temporalGap_of_crossRatio β b L D hD (by positivity) hX)
  exact ⟨hg, wilsonGap_of_temporalGap β b L hm0 hg⟩

theorem five_mul_le_four_pow {n : ℕ} (hn : 2 ≤ n) : 5 * (2 * (n : ℝ) - 1) ≤ 4 ^ n := by
  induction n, hn using Nat.le_induction with
  | base => norm_num
  | succ n hn ih =>
    have h2 : (2 : ℝ) ≤ n := by exact_mod_cast hn
    rw [pow_succ]
    push_cast
    linarith

/-- `n + 1` space-time dimensions, slightly better form: `b₀ = 1 / (240 (2n - 1) (n + 3) (1 + 5β))`
and `m = log 2 / (2 (n + 3) (1 + 5β))`. The sides may be 0. -/
theorem linearGapDim_affine (hn : 1 ≤ n) {β : ℝ} (hβ : 0 ≤ β) {b : ℝ}
    (hb : |b| ≤ 1 / (240 * (2 * (n : ℝ) - 1) * ((n : ℝ) + 3) * (1 + 5 * β))) (L : Fin n → ℕ) :
    Gap (temporalKernel β b L) (Real.log 2 / (2 * ((n : ℝ) + 3) * (1 + 5 * β))) ∧
      Gap (wilsonKernel β b L) (Real.log 2 / (2 * ((n : ℝ) + 3) * (1 + 5 * β))) := by
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hn1 : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have h2n : 0 < 2 * (n : ℝ) - 1 := by linarith
  have hD1 : 1 ≤ linSteps β (n + 3) := UniformGapTorus.one_le_linSteps β (by omega)
  have hD0 : (0 : ℝ) < linSteps β (n + 3) := by exact_mod_cast hD1
  have hD : (linSteps β (n + 3) : ℝ) ≤ 2 * ((n : ℝ) + 3) * (1 + 5 * β) := by
    refine (UniformGapTorus.linSteps_le hβ (n + 3)).trans (le_of_eq ?_)
    push_cast; ring
  have hmix := UniformGapTorus.linSteps_mixing hβ (n + 2)
  have hsmall : 120 * (2 * (n : ℝ) - 1) * (linSteps β (n + 3) * |b|) ≤ 1 := by
    refine UniformGapTorus.small_of_le (by positivity) (by positivity) hD (hb.trans (le_of_eq ?_))
    congr 1; ring
  have hm : Real.log 2 / (2 * ((n : ℝ) + 3) * (1 + 5 * β)) ≤ Real.log 2 / linSteps β (n + 3) :=
    div_le_div_of_nonneg_left hl.le hD0 hD
  rcases Nat.lt_or_ge n 2 with h | h
  · -- one axis: there is no plaquette inside the slice
    obtain rfl : n = 1 := by omega
    refine gaps_of_mixing β b L (linSteps β (1 + 3)) hD1 0 0 (fun p => ?_)
      (fun e => card_faces_sharp e) (1 / 24)
      (fun x y => (hmix x y).trans (by norm_num)) (by norm_num) ?_ (by positivity) hm
    · exact absurd p.2.2 (by rw [Subsingleton.elim p.2.1.1 p.2.1.2]; exact lt_irrefl _)
    · have h0 : 0 ≤ (linSteps β (1 + 3) : ℝ) * |b| := by positivity
      norm_num at hsmall ⊢
      linarith
  · have hcast : ((2 * (n - 1) : ℕ) : ℝ) + 1 = 2 * (n : ℝ) - 1 := by
      push_cast [Nat.cast_sub hn]; ring
    have h4 : (8 * (3 * (((4 : ℕ) : ℝ) + 1) * (((2 * (n - 1) : ℕ) : ℝ) + 1)) : ℝ) =
        120 * (2 * (n : ℝ) - 1) := by rw [hcast]; push_cast; ring
    refine gaps_of_mixing β b L (linSteps β (n + 3)) hD1 4 (2 * (n - 1))
      (fun p => card_boundary p) (fun e => card_faces_sharp e) (1 / (120 * (2 * (n : ℝ) - 1)))
      (fun x y => (hmix x y).trans ?_) ?_ ?_ (by positivity) hm
    · have h5 := five_mul_le_four_pow h
      have e : (2 / 3 : ℝ) * (1 / 4) ^ (n + 2) = 1 / (24 * 4 ^ n) := by
        rw [pow_add, one_div_pow]
        field_simp
        norm_num
      rw [e]
      exact div_le_div_of_nonneg_left zero_le_one (by positivity) (by linarith)
    · rw [h4]
      exact le_of_eq (mul_one_div_cancel (by positivity))
    · rw [h4]; exact hsmall

/-- **`n + 1` space-time dimensions, constants of order 1/β.** -/
theorem linearGapDim : LinearGapDim := by
  intro n hn β hβ b hb L _
  have hl : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hM : (0 : ℝ) < max 1 β := lt_max_of_lt_left one_pos
  have h6 := UniformGapTorus.one_add_le_max β
  have hn1 : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have h2n : 0 < 2 * (n : ℝ) - 1 := by linarith
  have hb' : |b| ≤ 1 / (240 * (2 * (n : ℝ) - 1) * ((n : ℝ) + 3) * (1 + 5 * β)) := by
    refine hb.trans (div_le_div_of_nonneg_left zero_le_one (by positivity) ?_)
    calc 240 * (2 * (n : ℝ) - 1) * ((n : ℝ) + 3) * (1 + 5 * β)
        ≤ 240 * (2 * (n : ℝ) - 1) * ((n : ℝ) + 3) * (6 * max 1 β) :=
          mul_le_mul_of_nonneg_left h6 (by positivity)
      _ = _ := by ring
  have hm : Real.log 2 / (12 * ((n : ℝ) + 3) * max 1 β) ≤
      Real.log 2 / (2 * ((n : ℝ) + 3) * (1 + 5 * β)) := by
    refine div_le_div_of_nonneg_left hl.le (by positivity) ?_
    calc 2 * ((n : ℝ) + 3) * (1 + 5 * β) ≤ 2 * ((n : ℝ) + 3) * (6 * max 1 β) :=
          mul_le_mul_of_nonneg_left h6 (by positivity)
      _ = _ := by ring
  have h := linearGapDim_affine hn hβ hb' L
  exact ⟨HasGap.mono hm h.1, HasGap.mono hm h.2⟩

end UniformGapDim

#print axioms UniformGapTorus.link_mixing_linear
#print axioms UniformGapTorus.linearGap_affine
#print axioms UniformGapTorus.linearGap
#print axioms UniformGapDim.linearGapDim_affine
#print axioms UniformGapDim.linearGapDim
