import DeuxCubes

/-! Module C: one doubling squares a small cube defect. -/

set_option autoImplicit false
set_option maxHeartbeats 1000000
noncomputable section
namespace YM.TroisCylindres
open OneBox OneBox4

/-- `L` is the leading base of `f`; the tail is `f t / L ^ t - 1`. -/
structure Lead (f : ℕ → ℝ) (L : ℝ) : Prop where
  pos : 0 < L
  nonneg : ∀ t, 2 ≤ t → 0 ≤ f t / L ^ t - 1
  anti : ∀ t s, 2 ≤ t → t ≤ s → f s / L ^ s - 1 ≤ f t / L ^ t - 1
  sq : ∀ t, 2 ≤ t → f (2 * t) / L ^ (2 * t) - 1 ≤ (f t / L ^ t - 1) ^ 2

theorem exists_lead {f : ℕ → ℝ} (hf : IsPowerSum f) (hp : 0 < f 2) : ∃ L, Lead f L := by
  classical
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  have hne : ∃ i, 0 < z i := by
    by_contra! hbad
    have he (j) : z j = 0 := le_antisymm (hbad j) (h0 j)
    rw [hz 2 le_rfl] at hp
    simp [he] at hp
  obtain ⟨i, hi, hmax⟩ := OneBox.exists_largest h0 (by decide : 1 ≤ 2) hs hne
  let w : J → ℝ := fun j => z j / z i
  have w0 : ∀ j, 0 ≤ w j := fun j => div_nonneg (h0 j) hi.le
  have w1 : ∀ j, w j ≤ 1 := fun j => (div_le_one hi).mpr (hmax j)
  have wi : w i = 1 := div_self hi.ne'
  let v : ℕ → J → ℝ := fun t j => if j = i then 0 else w j ^ t
  have v0 : ∀ t j, 0 ≤ v t j := fun t j => by
    simp only [v]; split_ifs
    exacts [le_rfl, pow_nonneg (w0 j) t]
  have key : ∀ t, 2 ≤ t → HasSum (v t) (f t / z i ^ t - 1) := by
    intro t ht
    have h1 : HasSum (fun j => w j ^ t) (f t / z i ^ t) := by
      rw [hz t ht]
      simpa only [w, div_pow, div_eq_mul_inv, mul_pow, inv_pow] using
        (OneBox.summable_powers h0 (by decide : 1 ≤ 2) hs ht).hasSum.mul_right ((z i ^ t)⁻¹)
    have h2 : HasSum (fun j => if j = i then (1 : ℝ) else 0) 1 := hasSum_ite_eq i 1
    have e : v t = fun j => w j ^ t - (if j = i then (1 : ℝ) else 0) := by
      funext j
      by_cases hj : j = i
      · simp [v, hj, wi]
      · simp [v, hj]
    rw [e]
    exact h1.sub h2
  refine ⟨z i, hi, fun t ht => ?_, fun t s ht hts => ?_, fun t ht => ?_⟩
  · exact (key t ht).nonneg (v0 t)
  · refine hasSum_le (fun j => ?_) (key s (ht.trans hts)) (key t ht)
    simp only [v]
    split_ifs
    exacts [le_rfl, pow_le_pow_of_le_one (w0 j) (w1 j) hts]
  · have hT := key t ht
    have h2 := key (2 * t) (by omega)
    rw [sq]
    refine hasSum_le (fun j => ?_) h2 (hT.mul_left _)
    have hle : v t j ≤ f t / z i ^ t - 1 := le_hasSum hT j (fun k _ => v0 t k)
    have e : v (2 * t) j = v t j * v t j := by
      simp only [v]
      split_ifs
      · simp
      · rw [two_mul, pow_add]
    rw [e]
    exact mul_le_mul_of_nonneg_right hle (v0 t j)

def lead (f : ℕ → ℝ) : ℝ := by
  classical
  exact if h : ∃ L, Lead f L then Classical.choose h else 1

def tl (f : ℕ → ℝ) (t : ℕ) : ℝ := f t / lead f ^ t - 1

variable {P : Partition}

theorem sec_lead (h : Boxes P) (hp : BoxPositive P) {b c d : ℕ}
    (hb : 2 ≤ b) (hc : 2 ≤ c) (hd : 2 ≤ d) :
    Lead (fun t => P t b c d) (lead (fun t => P t b c d)) := by
  have hex := exists_lead (h.power b c d) (hp 2 b c d le_rfl hb hc hd)
  unfold lead
  rw [dif_pos hex]
  exact Classical.choose_spec hex

/-- Tail of the section `b × c × d` at time `t`. -/
def Q (P : Partition) (b c d t : ℕ) : ℝ := tl (fun k => P k b c d) t

theorem Q_swap12 (h : Boxes P) (b c d t : ℕ) : Q P b c d t = Q P c b d t := by
  unfold Q; rw [funext (fun k => h.symm12 k b c d)]

theorem Q_swap23 (h : Boxes P) (b c d t : ℕ) : Q P b c d t = Q P b d c t := by
  unfold Q; rw [funext (fun k => h.symm23 k b c d)]

section
variable (h : Boxes P) (hp : BoxPositive P) {b c d : ℕ}
  (hb : 2 ≤ b) (hc : 2 ≤ c) (hd : 2 ≤ d)
include h hp hb hc hd

theorem Q_nonneg {t : ℕ} (ht : 2 ≤ t) : 0 ≤ Q P b c d t :=
  (sec_lead h hp hb hc hd).nonneg t ht

theorem Q_anti {t s : ℕ} (ht : 2 ≤ t) (hts : t ≤ s) : Q P b c d s ≤ Q P b c d t :=
  (sec_lead h hp hb hc hd).anti t s ht hts

theorem Q_sq {t : ℕ} (ht : 2 ≤ t) : Q P b c d (2 * t) ≤ Q P b c d t ^ 2 :=
  (sec_lead h hp hb hc hd).sq t ht

theorem log_Q {t : ℕ} (ht : 2 ≤ t) :
    Real.log (P t b c d) =
      t * Real.log (lead (fun k => P k b c d)) + Real.log (1 + Q P b c d t) := by
  have hL := (sec_lead h hp hb hc hd).pos
  have hP := hp t b c d ht hb hc hd
  unfold Q tl
  rw [add_sub_cancel, Real.log_div hP.ne' (pow_pos hL t).ne', Real.log_pow]
  ring

/-- The cost of doubling the time. -/
theorem E_eq {t : ℕ} (ht : 2 ≤ t) :
    2 * Real.log (P t b c d) - Real.log (P (2 * t) b c d) =
      2 * Real.log (1 + Q P b c d t) - Real.log (1 + Q P b c d (2 * t)) := by
  rw [log_Q h hp hb hc hd ht, log_Q h hp hb hc hd (show 2 ≤ 2 * t by omega)]
  push_cast
  ring

theorem E_nonneg {t : ℕ} (ht : 2 ≤ t) :
    0 ≤ 2 * Real.log (P t b c d) - Real.log (P (2 * t) b c d) := by
  rw [E_eq h hp hb hc hd ht]
  have h0 := Q_nonneg h hp hb hc hd ht
  have h2 := Q_nonneg h hp hb hc hd (show 2 ≤ 2 * t by omega)
  have hs := Q_sq h hp hb hc hd ht
  have hle : 1 + Q P b c d (2 * t) ≤ (1 + Q P b c d t) ^ 2 := by nlinarith
  have := Real.log_le_log (by linarith) hle
  rw [Real.log_pow] at this
  push_cast at this
  linarith

theorem E_le {t : ℕ} (ht : 2 ≤ t) :
    2 * Real.log (P t b c d) - Real.log (P (2 * t) b c d) ≤ 2 * Q P b c d t := by
  rw [E_eq h hp hb hc hd ht]
  have h0 := Q_nonneg h hp hb hc hd ht
  have h2 := Q_nonneg h hp hb hc hd (show 2 ≤ 2 * t by omega)
  have h1 := Real.log_le_sub_one_of_pos (show 0 < 1 + Q P b c d t by linarith)
  have h3 := Real.log_nonneg (show 1 ≤ 1 + Q P b c d (2 * t) by linarith)
  linarith

theorem le_E {t : ℕ} (ht : 2 ≤ t) :
    Real.log (1 + Q P b c d t) ≤
      2 * Real.log (P t b c d) - Real.log (P (2 * t) b c d) := by
  rw [E_eq h hp hb hc hd ht]
  have h2 := Q_nonneg h hp hb hc hd (show 2 ≤ 2 * t by omega)
  have ha := Q_anti h hp hb hc hd ht (show t ≤ 2 * t by omega)
  have := Real.log_le_log (show 0 < 1 + Q P b c d (2 * t) by linarith)
    (show 1 + Q P b c d (2 * t) ≤ 1 + Q P b c d t by linarith)
  linarith

end

theorem tail_arith {q y y₂ : ℝ} (hq0 : 0 ≤ q) (hq : q ≤ 1 / 40) (hy : 0 ≤ y)
    (h2 : 0 ≤ y₂) (hsq : y₂ ≤ y ^ 2) (hle : y₂ ≤ y)
    (hm : (1 + y) ^ 2 ≤ (1 + q) ^ 4 * (1 + y₂)) : y ≤ 11 / 5 * q := by
  have h4 : (1 + q) ^ 4 ≤ 1 + 21 / 5 * q := by
    have h1 : q ^ 2 ≤ q / 40 := by nlinarith
    have h3 : q ^ 3 ≤ q / 1600 := by nlinarith
    have h5 : q ^ 4 ≤ q / 64000 := by nlinarith
    nlinarith
  have hA : 0 ≤ (1 + q) ^ 4 := by positivity
  have hy1 : 1 + y ≤ (1 + q) ^ 4 := by
    have : (1 + y) * (1 + y) ≤ (1 + q) ^ 4 * (1 + y) := by
      have := mul_le_mul_of_nonneg_left (show 1 + y₂ ≤ 1 + y by linarith) hA
      nlinarith
    exact le_of_mul_le_mul_right this (by linarith)
  have hys : y ≤ 27 / 250 := by linarith
  have hm2 : (1 + y) ^ 2 ≤ (1 + 21 / 5 * q) * (1 + y ^ 2) :=
    hm.trans (mul_le_mul h4 (by linarith) (by linarith) (by linarith))
  have hy2 : y ^ 2 ≤ 3 / 250 := by nlinarith
  have := mul_le_mul_of_nonneg_left hy2 hq0
  nlinarith

/-- Lengthening one side of the section from `2n` to `4n`, at time `n`. -/
theorem lengthen (h : Boxes P) (hp : BoxPositive P) {n b c : ℕ} (hn : 2 ≤ n)
    (hb : 2 ≤ b) (hc : 2 ≤ c) (hq : Q P (2 * n) b c n ≤ 1 / 40) :
    Q P (4 * n) b c n ≤ 11 / 5 * Q P (2 * n) b c n := by
  have h2n : 2 ≤ 2 * n := by omega
  have h4n : 2 ≤ 4 * n := by omega
  have q0 := Q_nonneg h hp h2n hb hc hn
  have y0 := Q_nonneg h hp h4n hb hc hn
  have y2 := Q_nonneg h hp h4n hb hc h2n
  refine tail_arith q0 hq y0 y2 (Q_sq h hp h4n hb hc hn)
    (Q_anti h hp h4n hb hc hn (by omega)) ?_
  -- the side `4n` as time
  have A : Real.log (P n (4 * n) b c) ≤ 2 * Real.log (P n (2 * n) b c) := by
    have := E_nonneg h hp hn hb hc h2n
    rw [show 2 * (2 * n) = 4 * n by omega, h.symm01 (2 * n) n b c,
      h.symm01 (4 * n) n b c] at this
    linarith
  have B : ((4 * n : ℕ) : ℝ) * Real.log (lead (fun k => P k (2 * n) b c)) ≤
      Real.log (P (2 * n) (4 * n) b c) := by
    rw [h.symm01 (2 * n) (4 * n) b c, log_Q h hp h2n hb hc h4n]
    have := Real.log_nonneg (show 1 ≤ 1 + Q P (2 * n) b c (4 * n) by
      have := Q_nonneg h hp h2n hb hc h4n
      linarith)
    linarith
  have C := log_Q h hp h2n hb hc hn
  have D := log_Q h hp h4n hb hc hn
  have E := log_Q h hp h4n hb hc h2n
  have key : 2 * Real.log (1 + Q P (4 * n) b c n) ≤
      4 * Real.log (1 + Q P (2 * n) b c n) + Real.log (1 + Q P (4 * n) b c (2 * n)) := by
    push_cast at B C D E
    linarith
  have p1 : 0 < 1 + Q P (4 * n) b c n := by linarith
  have p2 : 0 < 1 + Q P (2 * n) b c n := by linarith
  have p3 : 0 < 1 + Q P (4 * n) b c (2 * n) := by linarith
  rw [← Real.log_le_log_iff (pow_pos p1 2) (mul_pos (pow_pos p2 4) p3),
    Real.log_mul (pow_pos p2 4).ne' p3.ne', Real.log_pow, Real.log_pow]
  push_cast
  exact key

/-- The four single-side doublings. -/
theorem cube_chain (h : Boxes P) {n : ℕ} :
    cube P n =
      8 * (2 * Real.log (P n n n n) - Real.log (P (2 * n) n n n)) +
      4 * (2 * Real.log (P n (2 * n) n n) - Real.log (P (2 * n) (2 * n) n n)) +
      2 * (2 * Real.log (P n (2 * n) (2 * n) n) - Real.log (P (2 * n) (2 * n) (2 * n) n)) +
      (2 * Real.log (P n (2 * n) (2 * n) (2 * n)) -
        Real.log (P (2 * n) (2 * n) (2 * n) (2 * n))) := by
  have e1 : P n (2 * n) n n = P (2 * n) n n n := h.symm01 _ _ _ _
  have e2 : P n (2 * n) (2 * n) n = P (2 * n) (2 * n) n n := by
    rw [h.symm01 n (2 * n), h.symm12 (2 * n) n]
  have e3 : P n (2 * n) (2 * n) (2 * n) = P (2 * n) (2 * n) (2 * n) n := by
    rw [h.symm01 n (2 * n), h.symm12 (2 * n) n, h.symm23 (2 * n) (2 * n) n]
  rw [e1, e2, e3]
  unfold cube
  ring

theorem cube_nonneg {P : Partition} (h : Boxes P) (hp : BoxPositive P) {n : ℕ} (hn : 2 ≤ n) :
    0 ≤ cube P n := by
  have h2 : 2 ≤ 2 * n := by omega
  have E0 := E_nonneg h hp hn hn hn hn
  have E1 := E_nonneg h hp h2 hn hn hn
  have E2 := E_nonneg h hp h2 h2 hn hn
  have E3 := E_nonneg h hp h2 h2 h2 hn
  rw [cube_chain h]
  linarith

/-- One doubling squares a small defect. -/
theorem cube_double {P : Partition} (h : Boxes P) (hp : BoxPositive P) {n : ℕ} (hn : 2 ≤ n)
    (hs : cube P n ≤ 1 / 200) : cube P (2 * n) ≤ 100000 * cube P n ^ 2 := by
  have h2 : 2 ≤ 2 * n := by omega
  have h4 : 2 ≤ 4 * n := by omega
  set s := cube P n with hsdef
  have s0 : 0 ≤ s := cube_nonneg h hp hn
  -- the tail of the section `(2n)³`
  have q0n := Q_nonneg h hp h2 h2 h2 hn
  have hq0 : Q P (2 * n) (2 * n) (2 * n) n ≤ 201 / 200 * s := by
    have E0 := E_nonneg h hp hn hn hn hn
    have E1 := E_nonneg h hp h2 hn hn hn
    have E2 := E_nonneg h hp h2 h2 hn hn
    have E3 := le_E h hp h2 h2 h2 hn
    have hlog : Real.log (1 + Q P (2 * n) (2 * n) (2 * n) n) ≤ s := by
      rw [hsdef, cube_chain h]
      linarith
    have hexp : 1 + Q P (2 * n) (2 * n) (2 * n) n ≤ Real.exp s := by
      have := Real.exp_le_exp.mpr hlog
      rwa [Real.exp_log (by linarith)] at this
    have hb := Real.abs_exp_sub_one_sub_id_le (x := s) (by rw [abs_of_nonneg s0]; linarith)
    have hb' := (le_abs_self _).trans hb
    have : s ^ 2 ≤ s / 200 := by nlinarith
    linarith
  -- lengthen the three sides, one after the other
  have l1 := lengthen h hp hn h2 h2 (hq0.trans (by linarith))
  have q1 : Q P (4 * n) (2 * n) (2 * n) n ≤ 2212 / 1000 * s := by linarith
  have e1 : Q P (4 * n) (2 * n) (2 * n) n = Q P (2 * n) (4 * n) (2 * n) n := Q_swap12 h _ _ _ _
  have l2 := lengthen h hp hn h4 h2 (e1 ▸ q1.trans (by linarith))
  have q2 : Q P (4 * n) (4 * n) (2 * n) n ≤ 4867 / 1000 * s := by
    rw [← e1] at l2; linarith
  have e2 : Q P (4 * n) (4 * n) (2 * n) n = Q P (2 * n) (4 * n) (4 * n) n := by
    rw [Q_swap23 h, Q_swap12 h]
  have l3 := lengthen h hp hn h4 h4 (e2 ▸ q2.trans (by linarith))
  have q3 : Q P (4 * n) (4 * n) (4 * n) n ≤ 11 * s := by
    rw [← e2] at l3; linarith
  -- at time `2n` the tails are squared
  have sq : ∀ b c d : ℕ, 2 ≤ b → 2 ≤ c → 2 ≤ d → Q P b c d n ≤ 11 * s →
      Q P b c d (2 * n) ≤ 121 * s ^ 2 := by
    intro b c d hb hc hd hq
    refine (Q_sq h hp hb hc hd hn).trans ?_
    have := pow_le_pow_left₀ (Q_nonneg h hp hb hc hd hn) hq 2
    nlinarith
  have F0 := (E_le h hp h2 h2 h2 h2).trans (mul_le_mul_of_nonneg_left
    (sq _ _ _ h2 h2 h2 (hq0.trans (by linarith))) zero_le_two)
  have F1 := (E_le h hp h4 h2 h2 h2).trans (mul_le_mul_of_nonneg_left
    (sq _ _ _ h4 h2 h2 (q1.trans (by linarith))) zero_le_two)
  have F2 := (E_le h hp h4 h4 h2 h2).trans (mul_le_mul_of_nonneg_left
    (sq _ _ _ h4 h4 h2 (q2.trans (by linarith))) zero_le_two)
  have F3 := (E_le h hp h4 h4 h4 h2).trans (mul_le_mul_of_nonneg_left
    (sq _ _ _ h4 h4 h4 q3) zero_le_two)
  rw [cube_chain h, show 2 * (2 * n) = 4 * n by omega]
  rw [show 2 * (2 * n) = 4 * n by omega] at F0 F1 F2 F3
  nlinarith [sq_nonneg s]

theorem cube_iterate {P : Partition} (h : Boxes P) (hp : BoxPositive P) {n : ℕ} (hn : 2 ≤ n)
    (hs : cube P n ≤ 1 / 1000000) (j : ℕ) :
    100000 * cube P (2 ^ j * n) ≤ (100000 * cube P n) ^ (2 ^ j) := by
  have s0 := cube_nonneg h hp hn
  have x0 : 0 ≤ 100000 * cube P n := by positivity
  have x1 : 100000 * cube P n ≤ 1 / 10 := by linarith
  induction j with
  | zero => simp
  | succ j ih =>
    have hm : 2 ≤ 2 ^ j * n := hn.trans (Nat.le_mul_of_pos_left n (by positivity))
    have hle : (100000 * cube P n) ^ (2 ^ j) ≤ 1 / 10 :=
      (pow_le_of_le_one x0 (x1.trans (by norm_num)) (by positivity)).trans x1
    have c0 := cube_nonneg h hp hm
    have hd := cube_double h hp hm (by linarith)
    rw [show 2 ^ (j + 1) * n = 2 * (2 ^ j * n) by ring, pow_succ (2 : ℕ), pow_mul]
    refine le_trans ?_ (pow_le_pow_left₀ (by positivity : (0:ℝ) ≤ 100000 * cube P (2 ^ j * n)) ih 2)
    rw [mul_pow]
    nlinarith

#print axioms cube_nonneg
#print axioms cube_double
#print axioms cube_iterate
end YM.TroisCylindres
end
