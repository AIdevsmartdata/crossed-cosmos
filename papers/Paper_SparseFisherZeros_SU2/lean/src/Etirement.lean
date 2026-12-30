import OneBox4.Larger

/-! Spatial stretching, formula (2) of DESCENTE_trois_cylindres.
This is the Boxes interface used by B2BoxPure. Lengths for a halved Wilson
partition function count pairs of links. Thus topLog is the logarithm of
the top squared transfer eigenvalue, and p0 is in units of 16 sites. -/

set_option autoImplicit false
noncomputable section
namespace YM.TroisCylindres
open OneBox OneBox4

/-- Two bounds on a trace determine its asymptotic logarithmic slope. -/
structure Rate (f : ℕ → ℝ) (L : ℝ) : Prop where
  lower : ∀ k : ℕ, 2 ≤ k → (k : ℝ) * L ≤ Real.log (f k)
  growth : ∀ k l : ℕ, 2 ≤ k → k ≤ l →
    Real.log (f l) - Real.log (f k) ≤ ((l : ℝ) - k) * L

theorem slope_le_zero {D C : ℝ} (h : ∀ k : ℕ, 2 ≤ k → (k : ℝ) * D ≤ C) :
    D ≤ 0 := by
  by_contra! hD
  obtain ⟨k, hk⟩ := exists_nat_gt (C / D)
  have hc := (div_lt_iff₀ hD).mp hk
  have hh := h (k + 2) (by omega)
  push_cast at hh
  linarith only [hc, hh, hD]

theorem Rate.compare {f g : ℕ → ℝ} {L M A B : ℝ}
    (hf : Rate f L) (hg : Rate g M) (hA : 0 ≤ A) (hB : 0 ≤ B)
    (h : ∀ k : ℕ, 2 ≤ k → A * Real.log (f k) ≤ B * Real.log (g k)) :
    A * L ≤ B * M := by
  apply sub_nonpos.mp
  apply slope_le_zero (C := B * (Real.log (g 2) - 2 * M))
  intro k hk
  have hl := mul_le_mul_of_nonneg_left (hf.lower k hk) hA
  have hu := mul_le_mul_of_nonneg_left (hg.growth 2 k le_rfl hk) hB
  have hm := h k hk
  push_cast at hu
  ring_nf at hl hu hm ⊢
  linarith only [hl, hu, hm]

theorem Rate.unique {f : ℕ → ℝ} {L M : ℝ} (hf : Rate f L) (hg : Rate f M) :
    L = M := by
  have h (x y : ℝ) (hx : Rate f x) (hy : Rate f y) : x ≤ y := by
    simpa using hx.compare hy (A := 1) (B := 1) zero_le_one zero_le_one
      (fun _ _ => le_rfl)
  exact le_antisymm (h L M hf hg) (h M L hg hf)

/-- Total definition. Only the case of a positive power sum is used. -/
def topLog (f : ℕ → ℝ) : ℝ := by
  classical
  exact if h : ∃ L, Rate f L then Classical.choose h else 0

theorem Rate.eq_topLog {f : ℕ → ℝ} {L : ℝ} (hr : Rate f L) :
    topLog f = L := by
  have hex : ∃ M, Rate f M := ⟨L, hr⟩
  unfold topLog
  rw [dif_pos hex]
  exact Rate.unique (Classical.choose_spec hex) hr

theorem rate_of_spectrum {f : ℕ → ℝ} {J : Type} {z : J → ℝ}
    (h0 : ∀ j, 0 ≤ z j) (hs : Summable fun j => z j ^ 2)
    (hz : ∀ k, 2 ≤ k → f k = ∑' j, z j ^ k)
    (i : J) (hi : 0 < z i) (hmax : ∀ j, z j ≤ z i) :
    Rate f (Real.log (z i)) ∧ ∀ k, 2 ≤ k → 0 < f k := by
  have low (k) (hk : 2 ≤ k) : z i ^ k ≤ f k := by
    rw [hz k hk]
    exact (summable_powers h0 one_le_two hs hk).le_tsum i (fun j _ => pow_nonneg (h0 j) k)
  have pos (k) (hk : 2 ≤ k) : 0 < f k := (pow_pos hi k).trans_le (low k hk)
  refine ⟨⟨?_, ?_⟩, pos⟩
  · intro k hk
    simpa only [Real.log_pow] using Real.log_le_log (pow_pos hi k) (low k hk)
  · intro k l hk hkl
    have hu : f l ≤ f k * z i ^ (l - k) := by
      rw [hz l (hk.trans hkl), hz k hk, ← tsum_mul_right]
      exact (summable_powers h0 one_le_two hs (hk.trans hkl)).tsum_le_tsum
        (pow_split h0 hkl hmax) ((summable_powers h0 one_le_two hs hk).mul_right _)
    have hlog := Real.log_le_log (pos l (hk.trans hkl)) hu
    rw [Real.log_mul (pos k hk).ne' (pow_pos hi _).ne', Real.log_pow, Nat.cast_sub hkl] at hlog
    linarith only [hlog]

theorem topLog_of_spectrum {f : ℕ → ℝ} {J : Type} {z : J → ℝ}
    (h0 : ∀ j, 0 ≤ z j) (hs : Summable fun j => z j ^ 2)
    (hz : ∀ k, 2 ≤ k → f k = ∑' j, z j ^ k)
    (i : J) (hi : 0 < z i) (hmax : ∀ j, z j ≤ z i) :
    topLog f = Real.log (z i) :=
  (rate_of_spectrum h0 hs hz i hi hmax).1.eq_topLog

theorem rate_at {f : ℕ → ℝ} (hf : IsPowerSum f) {n : ℕ} (hn : 2 ≤ n) (hp : 0 < f n) :
    Rate f (topLog f) ∧ ∀ k, 2 ≤ k → 0 < f k := by
  obtain ⟨J, z, h0, hs, hz⟩ := hf
  have hne : ∃ i, 0 < z i := by
    by_contra! h
    have he (j) : z j = 0 := le_antisymm (h j) (h0 j)
    rw [hz n hn] at hp
    simp only [he, zero_pow (by omega : n ≠ 0), tsum_zero] at hp
    exact (lt_irrefl _) hp
  obtain ⟨i, hi, hmax⟩ := exists_largest h0 one_le_two hs hne
  obtain ⟨hr, hpos⟩ := rate_of_spectrum h0 hs hz i hi hmax
  rw [hr.eq_topLog]
  exact ⟨hr, hpos⟩

abbrev Partition := ℕ → ℕ → ℕ → ℕ → ℝ

def BoxPositive (P : Partition) : Prop :=
  ∀ t b c d : ℕ, 2 ≤ t → 2 ≤ b → 2 ≤ c → 2 ≤ d → 0 < P t b c d

def sectionP (P : Partition) (b c d : ℕ) : ℝ :=
  topLog (fun k => P k b c d) / ((b : ℝ) * c * d)

def p0 (P : Partition) (n : ℕ) : ℝ :=
  topLog (fun k => P k n n n) / (n : ℝ) ^ 3

def logZNorm (P : Partition) (n t : ℕ) : ℝ :=
  Real.log (P t n n n) - (t : ℝ) * topLog (fun k => P k n n n)

variable {P : Partition}

/-- Positivity of just one cube suffices, even away from the test sizes. -/
theorem box_positive (h : Boxes P) {n : ℕ} (hn : 2 ≤ n) (hp : 0 < P n n n n) :
    BoxPositive P := by
  intro t b c d ht hb hc hd
  have grow {x y z k : ℕ} (hk : 2 ≤ k) (hx : 0 < P n x y z) : 0 < P k x y z :=
    (rate_at (h.power x y z) hn hx).2 k hk
  have h₁ : 0 < P d n n n := grow hd hp
  have h₂ : 0 < P c d n n := grow hc (by rw [h.symm01 n d n n]; exact h₁)
  have h₃ : 0 < P b c d n := grow hb (by
    rw [h.symm01 n c d n, h.symm12 c n d n]
    exact h₂)
  apply grow ht
  rw [h.symm01 n b c d, h.symm12 b n c d, h.symm23 b c n d]
  exact h₃

theorem section_rate (h : Boxes P) (hp : BoxPositive P) {b c d : ℕ}
    (hb : 2 ≤ b) (hc : 2 ≤ c) (hd : 2 ≤ d) :
    Rate (fun k => P k b c d) (topLog (fun k => P k b c d)) :=
  (rate_at (h.power b c d) le_rfl (hp 2 b c d le_rfl hb hc hd)).1

theorem sectionP_cube (P : Partition) (n : ℕ) : sectionP P n n n = p0 P n := by
  unfold sectionP p0
  rw [show (n : ℝ) * n * n = (n : ℝ) ^ 3 by ring]

theorem sectionP_swap12 (h : Boxes P) (b c d : ℕ) :
    sectionP P b c d = sectionP P c b d := by
  unfold sectionP
  rw [funext (fun k => h.symm12 k b c d), mul_comm (b : ℝ) (c : ℝ)]

theorem sectionP_swap23 (h : Boxes P) (b c d : ℕ) :
    sectionP P b c d = sectionP P b d c := by
  unfold sectionP
  rw [funext (fun k => h.symm23 k b c d), mul_right_comm (b : ℝ) (c : ℝ) (d : ℝ)]

/-- Transverse monotonicity follows by taking the top growth rates in
the power-sum comparison after exchanging two axes. -/
theorem sectionP_axis (h : Boxes P) (hp : BoxPositive P) {n s c d : ℕ}
    (hn : 2 ≤ n) (hns : n ≤ s) (hc : 2 ≤ c) (hd : 2 ≤ d) :
    sectionP P s c d ≤ sectionP P n c d := by
  have hs := hn.trans hns
  have hh (k : ℕ) (hk : 2 ≤ k) :
      (n : ℝ) * Real.log (P k s c d) ≤ (s : ℝ) * Real.log (P k n c d) := by
    have ht : P s k c d ^ n ≤ P n k c d ^ s := (h.power k c d).pow_le hn hns
    rw [h.symm01 s k c d, h.symm01 n k c d] at ht
    simpa only [Real.log_pow] using Real.log_le_log (pow_pos (hp k s c d hk hs hc hd) n) ht
  have htop := (section_rate h hp hs hc hd).compare (section_rate h hp hn hc hd)
    (A := (n : ℝ)) (B := (s : ℝ)) (by positivity) (by positivity) hh
  have hn0 : 0 < n := by omega
  have hs0 : 0 < s := by omega
  have hc0 : 0 < c := by omega
  have hd0 : 0 < d := by omega
  unfold sectionP
  apply (div_le_div_iff₀ (by positivity : 0 < (s : ℝ) * c * d)
    (by positivity : 0 < (n : ℝ) * c * d)).mpr
  convert mul_le_mul_of_nonneg_right htop (by positivity : 0 ≤ (c : ℝ) * d) using 1 <;> ring

theorem sectionP_le_cube (h : Boxes P) (hp : BoxPositive P) {n b c d : ℕ}
    (hn : 2 ≤ n) (hb : n ≤ b) (hc : n ≤ c) (hd : n ≤ d) :
    sectionP P b c d ≤ p0 P n := by
  calc
    _ ≤ sectionP P n c d := sectionP_axis h hp hn hb (hn.trans hc) (hn.trans hd)
    _ = sectionP P c n d := sectionP_swap12 h n c d
    _ ≤ sectionP P n n d := sectionP_axis h hp hn hc hn (hn.trans hd)
    _ = sectionP P d n n := by rw [sectionP_swap23 h n n d, sectionP_swap12 h n d n]
    _ ≤ sectionP P n n n := sectionP_axis h hp hn hd hn hn
    _ = _ := sectionP_cube P n

theorem p0_antitone (h : Boxes P) {n s : ℕ} (hn : 2 ≤ n) (hp : 0 < P n n n n)
    (hns : n ≤ s) : p0 P s ≤ p0 P n := by
  rw [← sectionP_cube P s]
  exact sectionP_le_cube h (box_positive h hn hp) hn hns hns hns

theorem axis_growth (h : Boxes P) (hp : BoxPositive P) {n s b c d : ℕ}
    (hn : 2 ≤ n) (hns : n ≤ s) (hb : n ≤ b) (hc : n ≤ c) (hd : n ≤ d) :
    Real.log (P s b c d) - Real.log (P n b c d) ≤
      ((s : ℝ) - n) * (((b : ℝ) * c * d) * p0 P n) := by
  have hb0 : 0 < b := by omega
  have hc0 : 0 < c := by omega
  have hd0 : 0 < d := by omega
  have htop := sectionP_le_cube h hp hn hb hc hd
  unfold sectionP at htop
  have hrate := section_rate h hp (hn.trans hb) (hn.trans hc) (hn.trans hd)
  refine (hrate.growth n s hn hns).trans (mul_le_mul_of_nonneg_left ?_
    (sub_nonneg.mpr (by exact_mod_cast hns : (n : ℝ) ≤ s)))
  rw [mul_comm ((b : ℝ) * c * d)]
  exact (div_le_iff₀ (by positivity : 0 < (b : ℝ) * c * d)).mp htop

/-- At fixed time t, the three increments have total volume t(s³ - n³). -/
theorem spatial_growth (h : Boxes P) {n s t : ℕ} (hn : 2 ≤ n)
    (hp : 0 < P n n n n) (hns : n ≤ s) (hnt : n ≤ t) :
    Real.log (P t s s s) - Real.log (P t n n n) ≤
      (t : ℝ) * ((s : ℝ)^3 - (n : ℝ)^3) * p0 P n := by
  have hpos := box_positive h hn hp
  have h₁ := axis_growth h hpos hn hns (le_refl n) (le_refl n) hnt
  have h₂ := axis_growth h hpos hn hns hns (le_refl n) hnt
  have h₃ := axis_growth h hpos hn hns hns hns hnt
  rw [h.symm01 n s n t] at h₂
  rw [h.symm01 n s s t, h.symm12 s n s t] at h₃
  rw [h.symm01 t s s s, h.symm12 s t s s, h.symm23 s s t s,
      h.symm01 t n n n, h.symm12 n t n n, h.symm23 n n t n]
  ring_nf at h₁ h₂ h₃ ⊢
  linarith only [h₁, h₂, h₃]

theorem topLog_cube (P : Partition) {n : ℕ} (hn : 0 < n) :
    topLog (fun k => P k n n n) = (n : ℝ)^3 * p0 P n := by
  unfold p0
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  field_simp <;> ring

/-- Stronger form of (2), allowing t and s to differ. -/
theorem etirement (h : Boxes P) {n s t : ℕ} (hn : 2 ≤ n)
    (hp : 0 < P n n n n) (hns : n ≤ s) (hnt : n ≤ t) :
    logZNorm P s t - logZNorm P n t ≤
      (t : ℝ) * (s : ℝ)^3 * (p0 P n - p0 P s) := by
  have hsp := spatial_growth h hn hp hns hnt
  unfold logZNorm
  rw [topLog_cube P (show 0 < s by omega), topLog_cube P (show 0 < n by omega)]
  ring_nf at hsp ⊢
  linarith only [hsp]

theorem etirement_8 (h : Boxes P) {n : ℕ} (hn : 2 ≤ n) (hp : 0 < P n n n n) :
    logZNorm P (8*n) (6*n) - logZNorm P n (6*n) ≤
      6 * 8^3 * (n : ℝ)^4 * (p0 P n - p0 P (8*n)) := by
  have he := etirement h hn hp (show n ≤ 8*n by omega) (show n ≤ 6*n by omega)
  push_cast at he
  exact he.trans_eq (by ring)

/-- g is defined relative to any reference pressure. For the upper bound
on the trace it suffices to know that this pressure lies below p0(s). -/
def excess (P : Partition) (p : ℝ) (n : ℕ) : ℝ :=
  (n : ℝ)^4 * (p0 P n - p)

/-- Formula (2). The bound on g(s) does not require the reference pressure
to be a limit, and the first comparison retains the full pressure drop. -/
theorem etirement_cube (h : Boxes P) {n r : ℕ} {p : ℝ} (hn : 2 ≤ n)
    (hp : 0 < P n n n n) (hr : 1 ≤ r) (href : p ≤ p0 P (r*n)) :
    logZNorm P (r*n) (r*n) ≤ logZNorm P n (r*n) +
      ((r*n : ℕ) : ℝ)^4 * (p0 P n - p0 P (r*n)) ∧
    logZNorm P n (r*n) + ((r*n : ℕ) : ℝ)^4 * (p0 P n - p0 P (r*n)) ≤
      logZNorm P n (r*n) + (r : ℝ)^4 * excess P p n ∧
    excess P p (r*n) ≤ (r : ℝ)^4 * excess P p n := by
  have hns : n ≤ r*n := Nat.le_mul_of_pos_left n hr
  have he := etirement h hn hp hns hns
  have hm := p0_antitone h hn hp hns
  refine ⟨?_, ?_, ?_⟩
  · rw [show ((r*n : ℕ) : ℝ)^4 = ((r*n : ℕ) : ℝ) * ((r*n : ℕ) : ℝ)^3 by ring]
    linarith only [he]
  · unfold excess
    rw [Nat.cast_mul, mul_pow, mul_assoc ((r : ℝ)^4)]
    exact add_le_add le_rfl (mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left (sub_le_sub_left href _) (by positivity)) (by positivity))
  · unfold excess
    rw [Nat.cast_mul, mul_pow, mul_assoc ((r : ℝ)^4)]
    exact mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left (sub_le_sub hm le_rfl) (by positivity)) (by positivity)

#print axioms p0_antitone
#print axioms etirement_8
#print axioms etirement_cube
end YM.TroisCylindres
end
