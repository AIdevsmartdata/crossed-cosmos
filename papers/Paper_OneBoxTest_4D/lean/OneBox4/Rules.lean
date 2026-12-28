/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Sectors

/-!
# The rules for making one side longer (Lemma 4 of the text)

Each rule takes upper bounds of the weights on a box and gives a bound on a longer box. The last hypothesis of each rule, `num`, is an inequality between numbers.
The side which changes is `a`; the other sides are `b`, `c`, `d`. The three planes which do not contain the side `a` are `(b,c)`, `(b,d)`, `(c,d)`.

* `W_double`     : Lemma 4 (b) for the factor 2;
* `U_double`     : Lemma 4 (c) for the factor 2: a flux in a plane which contains the side `a` is almost squared (three versions, for the three planes `(a,b)`, `(a,c)`, `(a,d)`);
* `U_lengthen`   : Lemma 4 (c) from the length 3 to the length 4;
* `U_transverse` : Lemma 4 (d) for the factor 2: a flux in a plane which does not contain the side `a`;
* `tower_chord`  : from the time 4 back to the time 3, in the place of Lemma 4 (e).
-/

noncomputable section

namespace OneBox4

open OneBox

theorem had_nonneg_sum {y : Bool → Bool → Bool → ℝ} (H : ∀ m, 0 ≤ had y m) : 0 ≤ y false false false := by
  have := Finset.sum_nonneg fun m (_ : m ∈ Finset.univ) => H m
  rw [had_sum] at this
  linarith

namespace Cells4

variable {w : Fluxes} (h : Cells4 w)
include h

/-! ### Permutations -/

theorem W_rot (a b c d : ℕ) : W w a b c d = W w b c d a := by rw [h.W01, h.W12, h.W23]

theorem u10 {a b c d : ℕ} {r : ℝ} (H : U w a b c d ≤ r) : U w b a c d ≤ r := (h.U01 a b c d) ▸ H
theorem u01 {a b c d : ℕ} {r : ℝ} (H : U w a b c d ≤ r) : U w a b d c ≤ r := (h.U23 a b c d) ▸ H
theorem u11 {a b c d : ℕ} {r : ℝ} (H : U w a b c d ≤ r) : U w b a d c ≤ r := h.u10 (h.u01 H)

/-! ### Squares -/

theorem tower_nonneg (e₁ e₂ e₃ : Bool) (b c d : ℕ) (m : Bool × Bool × Bool) {a : ℕ} (ha : 2 ≤ a) : 0 ≤ tower w e₁ e₂ e₃ b c d m a := (h.power e₁ e₂ e₃ b c d m).nonneg ha

theorem tower_double (e₁ e₂ e₃ : Bool) (b c d : ℕ) (m : Bool × Bool × Bool) {a : ℕ} (ha : 2 ≤ a) : tower w e₁ e₂ e₃ b c d m (2 * a) ≤ tower w e₁ e₂ e₃ b c d m a ^ 2 := by
  have := (h.power e₁ e₂ e₃ b c d m).pow_le_mul (m := a) (p := 1) (q := 2) le_rfl (by omega) one_le_two
  simpa only [mul_one, pow_one, mul_comm a 2] using this

/-- **Lemma 4 (b)**, factor 2: `W(2a) ≤ W(a)² + S`. -/
theorem W_double {a b c d : ℕ} {W₀ u₁ u₂ u₃ R : ℝ} (hW : W w b c d a ≤ W₀) (h1 : U w b c a d ≤ u₁) (h2 : U w b d a c ≤ u₂) (h3 : U w c d a b ≤ u₃)
    (num : W₀ ^ 2 + (4 * u₁ ^ 2 + 2 * u₂ ^ 2 + u₃ ^ 2) ≤ R)
    (ha : 2 ≤ a := by norm_num) (hb : 2 ≤ b := by norm_num) (hc : 2 ≤ c := by norm_num) (hd : 2 ≤ d := by norm_num) : W w b c d (2 * a) ≤ R := by
  rw [← h.W_rot] at hW ⊢
  have s := Finset.sum_le_sum fun m (_ : m ∈ Finset.univ) => h.tower_double false false false b c d m ha
  have s1 := had_sum fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ (2 * a) b c d
  have s2 := had_sq fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ a b c d
  have s3 := (h.small false false false (a := a) hb hc hd).sq
  simp only [tower] at s
  rw [s1, s2] at s
  have t0 := pow_le_pow_left₀ (h.W_nonneg ha) hW 2
  have t1 := pow_le_pow_left₀ (h.U_nonneg hb) h1 2
  have t2 := pow_le_pow_left₀ (h.U_nonneg hb) h2 2
  have t3 := pow_le_pow_left₀ (h.U_nonneg hc) h3 2
  unfold W at t0 ⊢
  linarith

/-- **Lemma 4 (c)**, factor 2, for any electric flux `e`: `w_e(2a) ≤ w_e(a) (w_e(a) + V)`. -/
theorem electric_double (e₁ e₂ e₃ : Bool) {a b c d : ℕ} {u v₁ v₂ v₃ R : ℝ} (hu : w e₁ e₂ e₃ false false false a b c d ≤ u) (h1 : U w b c a d ≤ v₁) (h2 : U w b d a c ≤ v₂) (h3 : U w c d a b ≤ v₃)
    (num : u * (u + (4 * v₁ + 2 * v₂ + v₃)) ≤ R) (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) (hd : 2 ≤ d) : w e₁ e₂ e₃ false false false (2 * a) b c d ≤ R := by
  have u0 := h.electric_nonneg e₁ e₂ e₃ (b := b) (c := c) (d := d) ha
  have v0 : 0 ≤ 4 * v₁ + 2 * v₂ + v₃ := by linarith [h.U_nonneg (b := c) (c := a) (d := d) hb, h.U_nonneg (b := d) (c := a) (d := c) hb, h.U_nonneg (b := d) (c := a) (d := b) hc]
  have T : ∀ m, tower w e₁ e₂ e₃ b c d m (2 * a) ≤ tower w e₁ e₂ e₃ b c d m a * (u + (4 * v₁ + 2 * v₂ + v₃)) := fun m => by
    refine (h.tower_double e₁ e₂ e₃ b c d m ha).trans ?_
    rw [pow_two]
    refine mul_le_mul_of_nonneg_left ?_ (h.tower_nonneg e₁ e₂ e₃ b c d m ha)
    have := h.tower_le e₁ e₂ e₃ (a := a) hb hc hd m
    linarith
  have s := Finset.sum_le_sum fun m (_ : m ∈ Finset.univ) => T m
  rw [← Finset.sum_mul] at s
  have s1 := had_sum fun h₁ h₂ h₃ => w e₁ e₂ e₃ h₁ h₂ h₃ (2 * a) b c d
  have s2 := had_sum fun h₁ h₂ h₃ => w e₁ e₂ e₃ h₁ h₂ h₃ a b c d
  simp only [tower] at s
  rw [s1, s2] at s
  have t := mul_le_mul_of_nonneg_right hu (add_nonneg (u0.trans hu) v0)
  linarith

/-- **Lemma 4 (c)**, factor 2: `u(2a) ≤ u(a) (u(a) + V)` for a plane which contains the side `a`. Here the plane is `(b,a)`. -/
theorem U_double {a b c d : ℕ} {u v₁ v₂ v₃ R : ℝ} (hu : U w b a c d ≤ u) (h1 : U w b c a d ≤ v₁) (h2 : U w b d a c ≤ v₂) (h3 : U w c d a b ≤ v₃)
    (num : u * (u + (4 * v₁ + 2 * v₂ + v₃)) ≤ R)
    (ha : 2 ≤ a := by norm_num) (hb : 2 ≤ b := by norm_num) (hc : 2 ≤ c := by norm_num) (hd : 2 ≤ d := by norm_num) : U w b (2 * a) c d ≤ R := by
  rw [← h.U01] at hu ⊢
  exact h.electric_double true false false hu h1 h2 h3 num ha hb hc hd

/-- The same rule for the plane `(c,a)`: only the order of the three fluxes in `V` changes. -/
theorem U_double' {a b c d : ℕ} {u v₁ v₂ v₃ R : ℝ} (hu : U w c a b d ≤ u) (h1 : U w b c a d ≤ v₁) (h2 : U w b d a c ≤ v₂) (h3 : U w c d a b ≤ v₃)
    (num : u * (u + (4 * v₁ + 2 * v₂ + v₃)) ≤ R)
    (ha : 2 ≤ a := by norm_num) (hb : 2 ≤ b := by norm_num) (hc : 2 ≤ c := by norm_num) (hd : 2 ≤ d := by norm_num) : U w c (2 * a) b d ≤ R := by
  have e : ∀ {k : ℕ}, U w c k b d = w false true false false false false k b c d := fun {k} => by
    unfold U
    rw [h.swap01, h.swap12]
  rw [e] at hu ⊢
  exact h.electric_double false true false hu h1 h2 h3 num ha hb hc hd

/-- The same rule for the plane `(d,a)`. -/
theorem U_double'' {a b c d : ℕ} {u v₁ v₂ v₃ R : ℝ} (hu : U w d a b c ≤ u) (h1 : U w b c a d ≤ v₁) (h2 : U w b d a c ≤ v₂) (h3 : U w c d a b ≤ v₃)
    (num : u * (u + (4 * v₁ + 2 * v₂ + v₃)) ≤ R)
    (ha : 2 ≤ a := by norm_num) (hb : 2 ≤ b := by norm_num) (hc : 2 ≤ c := by norm_num) (hd : 2 ≤ d := by norm_num) : U w d (2 * a) b c ≤ R := by
  have e : ∀ {k : ℕ}, U w d k b c = w false false true false false false k b c d := fun {k} => by
    unfold U
    rw [h.swap01, h.swap12, h.swap23]
  rw [e] at hu ⊢
  exact h.electric_double false false true hu h1 h2 h3 num ha hb hc hd

/-- **Lemma 4 (c)** from the length 3 to the length 4: `u(4)³ ≤ u(3)³ B`, where `B` bounds every tower at the time 3. -/
theorem U_lengthen {b c d : ℕ} {u B R : ℝ} (hu : U w 3 b c d ≤ u) (hB : ∀ m, tower w true false false b c d m 3 ≤ B) (hR : 0 ≤ R) (num : u ^ 3 * B ≤ R ^ 3) : U w 4 b c d ≤ R := by
  have B0 : 0 ≤ B := (h.tower_nonneg true false false b c d (false, false, false) (a := 3) (by norm_num)).trans (hB _)
  obtain ⟨c₀, hc₀, hc₀3⟩ : ∃ c₀ : ℝ, 0 ≤ c₀ ∧ c₀ ^ 3 = B := ⟨B ^ (((3 : ℕ) : ℝ)⁻¹), Real.rpow_nonneg B0 _, Real.rpow_inv_natCast_pow B0 three_ne_zero⟩
  have u0 : 0 ≤ U w 3 b c d := h.U_nonneg (by norm_num)
  have s := Finset.sum_le_sum fun m (_ : m ∈ Finset.univ) => (by
    have t0 := h.tower_nonneg true false false b c d m (a := 3) (by norm_num)
    have p := (h.power true false false b c d m).pow_le (p := 3) (q := 4) (by norm_num) (by norm_num)
    refine le_of_pow_le_pow_left₀ three_ne_zero (mul_nonneg t0 hc₀) (p.trans ?_)
    rw [mul_pow, hc₀3, pow_succ]
    exact mul_le_mul_of_nonneg_left (hB m) (pow_nonneg t0 3) : tower w true false false b c d m 4 ≤ tower w true false false b c d m 3 * c₀)
  rw [← Finset.sum_mul] at s
  have s1 := had_sum fun h₁ h₂ h₃ => w true false false h₁ h₂ h₃ 4 b c d
  have s2 := had_sum fun h₁ h₂ h₃ => w true false false h₁ h₂ h₃ 3 b c d
  simp only [tower] at s
  rw [s1, s2] at s
  have s' : U w 4 b c d ≤ U w 3 b c d * c₀ := by unfold U; linarith
  refine le_of_pow_le_pow_left₀ three_ne_zero hR ((pow_le_pow_left₀ (h.U_nonneg (by norm_num)) (s'.trans (mul_le_mul_of_nonneg_right hu hc₀)) 3).trans ?_)
  rw [mul_pow, hc₀3]
  exact num

/-- **Lemma 4 (d)**, factor 2: the plane `(c,d)` does not contain the side `a` which is doubled. The number `ℓ` is a lower bound of `W` on the longer box. -/
theorem U_transverse {a b c d : ℕ} {W₀ ℓ u₁ u₂ u₃ R : ℝ} (hW : W w b c d a ≤ W₀) (hℓ : ℓ ≤ W w b c d (2 * a)) (h3 : U w c d b a ≤ u₃) (h1 : U w b c a d ≤ u₁) (h2 : U w b d a c ≤ u₂)
    (num : (W₀ + u₃) ^ 2 + (8 * u₁ ^ 2 + 4 * u₂ ^ 2) - ℓ ≤ R)
    (ha : 2 ≤ a := by norm_num) (hb : 2 ≤ b := by norm_num) (hc : 2 ≤ c := by norm_num) (hd : 2 ≤ d := by norm_num) : U w c d b (2 * a) ≤ R := by
  rw [← h.W_rot] at hW hℓ
  rw [h.U23] at h3 ⊢
  have ha2 : 2 ≤ 2 * a := by omega
  have s : ∑ m₁ : Bool, ∑ m₂ : Bool, had (fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ (2 * a) b c d) (m₁, m₂, false) ≤
      ∑ m₁ : Bool, ∑ m₂ : Bool, had (fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ a b c d) (m₁, m₂, false) ^ 2 :=
    Finset.sum_le_sum fun m₁ _ => Finset.sum_le_sum fun m₂ _ => h.tower_double false false false b c d (m₁, m₂, false) ha
  rw [had_half_false, had_half_sq] at s
  have s3 := (h.small false false false (a := a) hb hc hd).half_sq
  -- the weight `w` with one unit of flux in the plane `(c,d)` is `U c d a b`
  have e : ∀ {k : ℕ}, w false false false false false true k b c d = U w c d k b := fun {k} => by
    unfold U
    rw [h.swap12, h.swap01, h.swap23, h.swap12]
  simp only [e] at s s3
  have W0 := h.W_nonneg (b := b) (c := c) (d := d) ha
  have t0 := pow_le_pow_left₀ (add_nonneg W0 (h.U_nonneg (a := c) (b := d) (c := a) (d := b) hc)) (add_le_add hW h3) 2
  have t1 := pow_le_pow_left₀ (h.U_nonneg hb) h1 2
  have t2 := pow_le_pow_left₀ (h.U_nonneg hb) h2 2
  unfold W at t0 hℓ
  linarith

end Cells4

/-! ### From the time 4 back to the time 3 -/

/-- The straight line `α + β y` through or below the two end points of the graph of `y ^ (3/4)` is below the graph between them. -/
theorem chord_le {lo hi α β y z : ℝ} (h0 : 0 < lo) (hy1 : lo ≤ y) (hy2 : y ≤ hi) (hz : 0 ≤ z) (hyz : y ^ 3 ≤ z ^ 4) (n1 : (α + β * lo) ^ 4 ≤ lo ^ 3) (n2 : (α + β * hi) ^ 4 ≤ hi ^ 3) :
    α + β * y ≤ z := by
  have q : ∀ {t : ℝ}, 0 ≤ t → (t ^ (3 / 4 : ℝ)) ^ 4 = t ^ 3 := fun {t} ht => by
    rw [← Real.rpow_natCast, ← Real.rpow_mul ht]
    norm_num
  have hhi : 0 < hi := h0.trans_le (hy1.trans hy2)
  have y0 : 0 < y := h0.trans_le hy1
  have e1 : α + β * lo ≤ lo ^ (3 / 4 : ℝ) := le_of_pow_le_pow_left₀ four_ne_zero (Real.rpow_nonneg h0.le _) (by rw [q h0.le]; exact n1)
  have e2 : α + β * hi ≤ hi ^ (3 / 4 : ℝ) := le_of_pow_le_pow_left₀ four_ne_zero (Real.rpow_nonneg hhi.le _) (by rw [q hhi.le]; exact n2)
  have e3 : y ^ (3 / 4 : ℝ) ≤ z := le_of_pow_le_pow_left₀ four_ne_zero hz (by rw [q y0.le]; exact hyz)
  refine le_trans ?_ e3
  rcases hy1.eq_or_lt with rfl | hlt
  · exact e1
  have hd : 0 < hi - lo := by linarith
  have hconc := (Real.concaveOn_rpow (by norm_num : (0 : ℝ) ≤ 3 / 4) (by norm_num : (3 / 4 : ℝ) ≤ 1)).2 (Set.mem_Ici.2 h0.le) (Set.mem_Ici.2 hhi.le)
    (div_nonneg (by linarith) hd.le : 0 ≤ (hi - y) / (hi - lo)) (div_nonneg (by linarith) hd.le : 0 ≤ (y - lo) / (hi - lo)) (by field_simp; ring)
  simp only [smul_eq_mul] at hconc
  have e4 : (hi - y) / (hi - lo) * lo + (y - lo) / (hi - lo) * hi = y := by field_simp; ring
  rw [e4] at hconc
  refine le_trans ?_ hconc
  have a1 := mul_le_mul_of_nonneg_left e1 (div_nonneg (by linarith) hd.le : 0 ≤ (hi - y) / (hi - lo))
  have a2 := mul_le_mul_of_nonneg_left e2 (div_nonneg (by linarith) hd.le : 0 ≤ (y - lo) / (hi - lo))
  have e5 : α + β * y = (hi - y) / (hi - lo) * (α + β * lo) + (y - lo) / (hi - lo) * (α + β * hi) := by field_simp; ring
  rw [e5]
  exact add_le_add a1 a2

namespace Cells4

variable {w : Fluxes} (h : Cells4 w)
include h

/-- In every magnetic sector the trace at the time 3 is above a linear function of the trace at the time 4. Here `v` bounds `V` at the time 4, and `lo`, `hi` bound the traces at the time 4. -/
theorem tower_chord {b c d : ℕ} {v₁ v₂ v₃ lo hi α β : ℝ} (h1 : U w b c 4 d ≤ v₁) (h2 : U w b d 4 c ≤ v₂) (h3 : U w c d 4 b ≤ v₃) (h0 : 0 < lo)
    (hlo : lo + (4 * v₁ + 2 * v₂ + v₃) ≤ W w 4 b c d) (hhi : W w 4 b c d + (4 * v₁ + 2 * v₂ + v₃) ≤ hi) (n1 : (α + β * lo) ^ 4 ≤ lo ^ 3) (n2 : (α + β * hi) ^ 4 ≤ hi ^ 3)
    (hb : 2 ≤ b := by norm_num) (hc : 2 ≤ c := by norm_num) (hd : 2 ≤ d := by norm_num) (m : Bool × Bool × Bool) :
    α + β * tower w false false false b c d m 4 ≤ tower w false false false b c d m 3 := by
  have a1 := h.tower_le false false false (a := 4) hb hc hd m
  have a2 := h.le_tower false false false (a := 4) hb hc hd m
  unfold W at hlo hhi
  exact chord_le h0 (by linarith) (by linarith) (h.tower_nonneg false false false b c d m (by norm_num)) ((h.power false false false b c d m).pow_le (by norm_num) (by norm_num)) n1 n2

omit h in
/-- The mean over the eight sectors. -/
theorem W_chord {b c d : ℕ} {α β : ℝ} (H : ∀ m, α + β * tower w false false false b c d m 4 ≤ tower w false false false b c d m 3) : α + β * W w 4 b c d ≤ W w 3 b c d := by
  have s := Finset.sum_le_sum fun m (_ : m ∈ Finset.univ) => H m
  rw [Finset.sum_add_distrib, ← Finset.mul_sum] at s
  have s1 := had_sum fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ 4 b c d
  have s2 := had_sum fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ 3 b c d
  simp only [tower] at s
  rw [s1, s2] at s
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_bool, nsmul_eq_mul] at s
  unfold W
  norm_num at s
  linarith

/-- The mean over the four sectors with a twist in the plane `(c,d)`: an upper bound of the flux in this plane at the time 3. -/
theorem U_chord {b c d : ℕ} {α β : ℝ} (H : ∀ m, α + β * tower w false false false b c d m 4 ≤ tower w false false false b c d m 3) :
    U w c d 3 b ≤ W w 3 b c d - (α + β * (W w 4 b c d - U w c d 4 b)) := by
  have s : ∑ m₁ : Bool, ∑ m₂ : Bool, (α + β * had (fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ 4 b c d) (m₁, m₂, true)) ≤
      ∑ m₁ : Bool, ∑ m₂ : Bool, had (fun h₁ h₂ h₃ => w false false false h₁ h₂ h₃ 3 b c d) (m₁, m₂, true) :=
    Finset.sum_le_sum fun m₁ _ => Finset.sum_le_sum fun m₂ _ => H (m₁, m₂, true)
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum] at s
  rw [had_half_true, had_half_true] at s
  have e : ∀ {k : ℕ}, w false false false false false true k b c d = U w c d k b := fun {k} => by
    unfold U
    rw [h.swap12, h.swap01, h.swap23, h.swap12]
  simp only [e, Finset.sum_const, Finset.card_univ, Fintype.card_bool, nsmul_eq_mul] at s
  unfold W
  norm_num at s
  linarith

end Cells4

end OneBox4
