/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.NoTwist
/- Extracted from Marge and TraceCube, retaining only the pure one-box proofs. -/

/- Adapted from OneBox4.NoTwist and Grand.PortWilson. Only the initial scalar
comparison changes. All subsequent estimates are unchanged. -/
noncomputable section
namespace OneBox4
open OneBox OneBoxTest4D
open Real (exp exp_nat_mul exp_le_exp)
/-- The cube of side `4 m`: from the inequality to the state `r = 0.1582`. -/
theorem start_without_twistWide {P : ℕ → ℕ → ℕ → ℕ → ℝ} (h : Boxes P) {m : ℕ} (hm : 0 < m) (hpos : 0 < P (4 * m) (4 * m) (4 * m) (4 * m))
    (h1 : P (3 * m) (4 * m) (4 * m) (4 * m) ^ 4 ≤ 1.01402 * P (4 * m) (4 * m) (4 * m) (4 * m) ^ 3) : State P m 3 (4 * m) (4 * m) (4 * m) 0.1582 := by
  have hp := (h.power (4 * m) (4 * m) (4 * m)).comp_mul hm
  obtain ⟨L, T⟩ := hp.top (p := 3) (q := 4) (C := 1.01402) (x := 0.1582) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by simpa only [mul_comm m] using hpos)
    (by simpa only [mul_comm m] using h1) (by norm_num)
  obtain ⟨K, hK, hKm⟩ : ∃ K : ℝ, 0 < K ∧ K ^ m = L := ⟨L ^ ((m : ℝ)⁻¹), Real.rpow_pos_of_pos T.pos _, Real.rpow_inv_natCast_pow T.pos.le hm.ne'⟩
  refine cube_of_bounds h hm (L := K) (by norm_num) hK (fun k hk => ?_) ?_
  · -- the largest base is at least `K`
    have p := h.power (4 * m) (4 * m) (4 * m)
    have a := p.pow_le (p := k) (q := m * k) hk (Nat.le_mul_of_pos_left k hm)
    refine le_of_pow_le_pow_left₀ (n := m * k) (by positivity) (p.nonneg hk) (le_trans ?_ a)
    calc (K ^ k) ^ (m * k) = (L ^ k) ^ k := by rw [← hKm, ← pow_mul, ← pow_mul, ← pow_mul]; congr 1; ring
      _ ≤ _ := pow_le_pow_left₀ (pow_pos T.pos k).le (T.low k hk) k
  · have := T.start
    rw [← hKm, ← pow_mul, mul_comm m 3] at this
    exact this

/-- The proof only needs exchange of the sides and power sums on boxes with even sides. -/
theorem without_twist_of_boxesWide {Z : (Fin 4 → ℕ) → ℝ} (h : Boxes (halve Z)) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h1 : OneInequality Z n 1.01402)
    {M₁ M₂ M₃ : ℕ} (e1 : Even M₁) (e2 : Even M₂) (e3 : Even M₃) (m1 : 2 * n ≤ M₁) (m2 : 2 * n ≤ M₂) (m3 : 2 * n ≤ M₃)
    {J : Type} {t : J → ℝ} (ht : Traces t fun a => Z ![a, M₁, M₂, M₃]) : Gap t (1 / (5 * n)) := by
  obtain ⟨m, rfl⟩ := h4
  have hm : 0 < m := by omega
  obtain ⟨N₁, rfl⟩ := e1.two_dvd
  obtain ⟨N₂, rfl⟩ := e2.two_dvd
  obtain ⟨N₃, rfl⟩ := e3.two_dvd
  have st : State (halve Z) m 3 (4 * m) (4 * m) (4 * m) 0.1582 := by
    refine start_without_twistWide h hm ?_ ?_
    · rw [halve_of_pos _ (by omega) (by omega) (by omega) (by omega)]
      exact h1.1
    · rw [halve_of_pos _ (by omega) (by omega) (by omega) (by omega), halve_of_pos _ (by omega) (by omega) (by omega) (by omega)]
      have e := h1.2
      rwa [show 3 * (4 * m) / 2 = 2 * (3 * m) by omega] at e
  have st3 := free_cut h hm (cut_of_cube (a := N₁) (b := N₂) (c := N₃) (by omega) (by omega) (by omega) st)
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  refine gap_of_halve (by omega) (by omega) (by omega) ht fun {J t} h0 hs hz => ?_
  refine gap_of_cut h (m := 2 * (2 * (2 * m))) (by omega) free_factors (by norm_num) (by norm_num) (by positivity) ?_ st3 h0 hs hz
  have e : -(2 * (1 / (5 * ((4 * m : ℕ) : ℝ))) * ((2 * (2 * (2 * m)) : ℕ) : ℝ)) = -((32 : ℕ) / 40) := by push_cast; field_simp; norm_num
  rw [e]
  exact le_trans (by norm_num) (exp_fortieths 32)
/-- The form required by the kernel norm estimate. The real eigenvalues may have either sign.
Use only the traces at positive even times, starting with the Hilbert–Schmidt norm squared. -/
theorem gap_of_even_tracesWide {Z : (Fin 4 → ℕ) → ℝ} (h : Boxes (halve Z))
    {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h1 : OneInequality Z n 1.01402)
    {M₁ M₂ M₃ : ℕ} (e1 : Even M₁) (e2 : Even M₂) (e3 : Even M₃)
    (m1 : 2 * n ≤ M₁) (m2 : 2 * n ≤ M₂) (m3 : 2 * n ≤ M₃)
    {J : Type} {l : J → ℝ}
    (ht : ∀ k : ℕ, 0 < k → HasSum (fun j => l j ^ (2 * k)) (Z ![2 * k, M₁, M₂, M₃])) :
    ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * exp (-(1 / (5 * (n : ℝ)))) := by
  have tr : Traces (fun j => |l j|) (fun a => Z ![a, M₁, M₂, M₃]) := by
    refine ⟨fun _ => abs_nonneg _, ?_, ?_⟩
    · simpa only [sq_abs, mul_one] using (ht 1 one_pos).summable
    · intro a ha hp
      obtain ⟨k, rfl⟩ := ha.two_dvd
      exact (ht k (by omega)).tsum_eq.symm.trans
        (tsum_congr fun j => by rw [pow_mul, pow_mul, sq_abs])
  obtain ⟨i, hi, hrest⟩ := without_twist_of_boxesWide h hn h4 h1 e1 e2 e3 m1 m2 m3 tr
  exact ⟨i, abs_pos.mp hi, hrest⟩

/-- In the four-argument convention of the Wilson integral, time is last.
The conclusion can be fed directly to the kernel norm estimate. -/
theorem ratio_gapWide (Z : ℕ → ℕ → ℕ → ℕ → ℝ)
    (h : Boxes fun a b c d => if a = 0 ∨ b = 0 ∨ c = 0 ∨ d = 0 then 0
      else Z (2 * b) (2 * c) (2 * d) (2 * a))
    {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (hpos : 0 < Z (2*n) (2*n) (2*n) (2*n))
    (hR : Z (2*n) (2*n) (2*n) (3*n/2) ^ 4 ≤ 1.01402 * Z (2*n) (2*n) (2*n) (2*n) ^ 3)
    {U V W : ℕ} (eU : Even U) (eV : Even V) (eW : Even W)
    (hU : 2*n ≤ U) (hV : 2*n ≤ V) (hW : 2*n ≤ W)
    {J : Type} {l : J → ℝ} (hl : ∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Z U V W a)) :
    ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * exp (-(1 / (5 * (n : ℝ)))) :=
  gap_of_even_tracesWide (Z := fun L => Z (L 1) (L 2) (L 3) (L 0))
    h hn h4 ⟨hpos, hR⟩ eU eV eW hU hV hW (l := l) (fun k hk => hl (2*k) (by omega))
end OneBox4
end

noncomputable section
namespace OneBox4
open OneBox OneBoxTest4D
open Real (exp exp_nat_mul exp_le_exp)

variable {P : ℕ → ℕ → ℕ → ℕ → ℝ}

/-- The last enlargement, before squaring the ratio. All lengths are in pairs of links. -/
theorem Cut.traceStep (h : Boxes P) {a b c m : ℕ} (hm : 0 < m)
    {g : ℝ} (hg : 0 ≤ g) (ht : 2.25 ^ 2 * 0.2792 ^ 2 ≤ exp (-(g * m)))
    (st : Cut P a b c m (0.2792 ^ 2)) (j : ℕ)
    (ha : a ≤ 8 * (2^j*m)) (hb : b ≤ 8 * (2^j*m)) (hc : c ≤ 8 * (2^j*m)) :
    State P (2^j*m) 3 a b c ((4/9) * exp (-(g * ((2^j*m : ℕ) : ℝ)))) := by
  have ht1 : exp (-(g * m)) ≤ 1 := Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
  obtain ⟨s, s0, s1, s2, S⟩ :=
    st.iterate h hm free_factors (by norm_num) (by norm_num) ht ht1 j
  have A := CutAt.step h (by positivity : 0 < 2^j*m) (by norm_num) le_rfl
    (by norm_num) (by norm_num) S (free_factors.round s0 s1)
  unfold CutAt at A
  rw [min_eq_left ha, min_eq_left hb, min_eq_left hc] at A
  refine A.mono (by positivity) ?_
  have e : exp (-(g * m)) ^ (2 ^ j : ℕ) = exp (-(g * ((2^j*m : ℕ) : ℝ))) := by
    rw [← exp_nat_mul]
    congr 1
    push_cast
    ring
  rw [e] at s2
  linarith

/-- An arbitrary representation by nonnegative power sums. The same maximizing
index works for the gap and for the trace bound at every later time. -/
theorem State.trace_all {m a b c : ℕ} (hm : 0 < m) {g : ℝ}
    (st : State P m 3 a b c ((4/9) * exp (-(g * m))))
    {J : Type} {t : J → ℝ} (h0 : ∀ j, 0 ≤ t j) (hs : Summable fun j => t j ^ 2)
    (ht : ∀ k, 2 ≤ k → P k a b c = ∑' j, t j ^ k) :
    ∃ i, 0 < t i ∧ (∀ j, j ≠ i → t j ≤ t i * exp (-g)) ∧
      ∀ k, 3*m ≤ k → P k a b c ≤ (1 + (4/9)^3 * exp (-(g * k))) * t i ^ k := by
  classical
  obtain ⟨J', z, i', z0, zs, hz, hi', -, B⟩ := st
  obtain ⟨i, hi, hratio, H⟩ := state_of_bounds (P := P) (b := a) (c := b) (d := c)
    (r := (4/9)*exp (-(g*m))) hm (by positivity) hi'
    (fun k hk => by rw [hz k hk]; exact (summable_powers z0 one_le_two zs hk).le_tsum i' fun j _ => pow_nonneg (z0 j) _)
    (by have := B 3 le_rfl; rwa [← pow_mul, mul_comm m 3] at this) h0 hs ht
  have gap (j) (hj : j ≠ i) : t j ≤ t i * exp (-g) := by
    refine le_of_pow_le_pow_left₀ hm.ne' (by positivity) ((hratio j hj).trans ?_)
    rw [mul_pow, ← exp_nat_mul, show (m:ℝ) * -g = -(g*m) by ring, mul_comm (t i ^ m)]
    exact mul_le_mul_of_nonneg_right (by linarith [Real.exp_pos (-(g*m))]) (by positivity)
  refine ⟨i,hi,gap,?_⟩
  let w (j : J) := if j = i then 0 else t j
  have w0 (j) : 0 ≤ w j := by unfold w; split_ifs; exacts [le_rfl, h0 j]
  have wt (j) : w j ≤ t j := by unfold w; split_ifs; exacts [h0 j, le_rfl]
  have wg (j) : w j ≤ t i * exp (-g) := by
    unfold w
    split_ifs with hj
    · positivity
    · exact gap j hj
  have ws : ∀ {k}, 2 ≤ k → Summable fun j => w j ^ k := fun {k} hk =>
    Summable.of_nonneg_of_le (fun j => pow_nonneg (w0 j) _)
      (fun j => pow_le_pow_left₀ (w0 j) (wt j) k) (summable_powers h0 one_le_two hs hk)
  have split : ∀ k, 2 ≤ k → P k a b c = t i ^ k + ∑' j, w j ^ k := fun k hk => by
    rw [ht k hk, (summable_powers h0 one_le_two hs hk).tsum_eq_add_tsum_ite i]
    congr 1
    refine tsum_congr fun j => ?_
    unfold w
    split_ifs
    · rw [zero_pow (by omega)]
    · rfl
  have rest : ∑' j, w j ^ (3*m) ≤ (4/9)^3 * (t i * exp (-g)) ^ (3*m) := by
    have H3 := H 3 le_rfl
    rw [← pow_mul, mul_comm m 3, split _ (by omega), mul_pow, ← exp_nat_mul] at H3
    rw [mul_pow, ← exp_nat_mul]
    push_cast
    rw [show (3:ℝ) * m * -g = 3 * -(g*m) by ring]
    push_cast at H3
    linarith
  intro k hk
  rw [split k (by omega)]
  have he : k - 3*m + 3*m = k := by omega
  have hpow : ∑' j, w j ^ k ≤ (4/9)^3 * (t i * exp (-g)) ^ k := by
    calc
      _ ≤ (t i * exp (-g)) ^ (k-3*m) * ∑' j, w j ^ (3*m) := by
        rw [← tsum_mul_left]
        refine (ws (by omega : 2 ≤ k)).tsum_le_tsum (fun j => ?_)
          ((ws (by omega : 2 ≤ 3*m)).mul_left _)
        conv_lhs => rw [← he, pow_add]
        exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (w0 j) (wg j) _)
          (pow_nonneg (w0 j) _)
      _ ≤ _ := by
        refine (mul_le_mul_of_nonneg_left rest (by positivity :
          0 ≤ (t i * exp (-g)) ^ (k-3*m))).trans_eq ?_
        rw [mul_left_comm, ← pow_add, he]
  rw [mul_pow, ← exp_nat_mul, show (k:ℝ) * -g = -(g*k) by ring] at hpow
  linarith

lemma traceScale {d N : ℕ} (hd : 0 < d) (hN : 4*d ≤ N) :
    ∃ j : ℕ, 4*(2^j*d) ≤ N ∧ N ≤ 8*(2^j*d) := by
  have H : ∃ j : ℕ, N ≤ 8*(2^j*d) := by
    refine ⟨N, ?_⟩
    have h : N ≤ 2^N := Nat.lt_two_pow_self.le
    have := Nat.le_mul_of_pos_right (2^N) hd
    omega
  refine ⟨Nat.find H, ?_, Nat.find_spec H⟩
  cases e : Nat.find H with
  | zero => simpa using hN
  | succ j =>
    have hh := Nat.find_min H (show j < Nat.find H by omega)
    rw [show 4*(2^(j+1)*d) = 8*(2^j*d) by ring]
    omega

/-- At time N on the N-cube (half-length units). The test parameter n
is measured in single links, hence the factor two in the decay rate. -/
theorem traceCube {Z : (Fin 4 → ℕ) → ℝ} (h : Boxes (halve Z))
    {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h1 : OneInequality Z n 1.01402)
    {N : ℕ} (hN : 8*n ≤ N)
    {J : Type} {t : J → ℝ} (h0 : ∀ j, 0 ≤ t j) (hs : Summable fun j => t j ^ 2)
    (ht : ∀ k, 2 ≤ k → halve Z k N N N = ∑' j, t j ^ k) :
    ∃ i, 0 < t i ∧ (∀ j, j ≠ i → t j ≤ t i * exp (-(2 * (1 / (5 * (n:ℝ)))))) ∧
      ∀ k, N ≤ k → halve Z k N N N ≤
        (1 + (4/9)^3 * exp (-(2 * (1 / (5 * (n:ℝ))) * k))) * t i ^ k := by
  obtain ⟨m, rfl⟩ := h4
  have hm : 0 < m := by omega
  have st : State (halve Z) m 3 (4 * m) (4 * m) (4 * m) 0.1582 := by
    refine start_without_twistWide h hm ?_ ?_
    · rw [halve_of_pos _ (by omega) (by omega) (by omega) (by omega)]
      exact h1.1
    · rw [halve_of_pos _ (by omega) (by omega) (by omega) (by omega), halve_of_pos _ (by omega) (by omega) (by omega) (by omega)]
      have e := h1.2
      rwa [show 3 * (4 * m) / 2 = 2 * (3 * m) by omega] at e
  have st3 := free_cut h hm (cut_of_cube (a := N) (b := N) (c := N) (by omega) (by omega) (by omega) st)
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  obtain ⟨j,hlo,hhi⟩ := traceScale (d := 2*(2*(2*m))) (N := N) (by omega) (by omega)
  have hg : 2.25 ^ 2 * 0.2792 ^ 2 ≤
      exp (-(2 * (1 / (5 * ((4 * m : ℕ) : ℝ))) * ((2 * (2 * (2 * m)) : ℕ) : ℝ))) := by
    have e : -(2 * (1 / (5 * ((4 * m : ℕ) : ℝ))) * ((2 * (2 * (2 * m)) : ℕ) : ℝ)) = -((32 : ℕ) / 40) := by push_cast; field_simp; norm_num
    rw [e]
    exact le_trans (by norm_num) (exp_fortieths 32)
  have H := st3.traceStep h (by omega) (by positivity) hg j hhi hhi hhi
  obtain ⟨i,hi,gi,bi⟩ := H.trace_all (by positivity) h0 hs ht
  exact ⟨i,hi,gi,fun k hk => bi k (by omega)⟩

/-- Full lattice units, with real eigenvalues of either sign. -/
theorem traceCube_even {Z : (Fin 4 → ℕ) → ℝ} (h : Boxes (halve Z))
    {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) (h1 : OneInequality Z n 1.01402)
    {M : ℕ} (eM : Even M) (hM : 16*n ≤ M)
    {J : Type} {l : J → ℝ}
    (ht : ∀ k : ℕ, 0 < k → HasSum (fun j => l j ^ (2*k)) (Z ![2*k,M,M,M])) :
    ∃ i, l i ≠ 0 ∧ (∀ j, j ≠ i → |l j| ≤ |l i| * exp (-(1/(5*(n:ℝ))))) ∧
      Z ![M,M,M,M] / (l i ^ M) ≤ 1 + (4/9)^3 * exp (-((M:ℝ)/(5*n))) := by
  obtain ⟨N,rfl⟩ := eM.two_dvd
  have hp : 0 < N := by omega
  have hs : Summable (fun j => (l j ^ 2)^2) := by
    simpa only [pow_mul] using (ht 2 (by omega)).summable
  obtain ⟨i,hi,gi,bi⟩ := traceCube h hn h4 h1 (N := N) (by omega)
    (t := fun j => l j ^ 2) (fun j => sq_nonneg _) hs (fun k hk => by
      rw [halve_of_pos _ (by omega) hp hp hp]
      exact (ht k (by omega)).tsum_eq.symm.trans (tsum_congr fun j => pow_mul _ _ _))
  have hi' : l i ≠ 0 := by intro he; simp [he] at hi
  refine ⟨i,hi',fun j hj => ?_,?_⟩
  · refine le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ?_
    rw [sq_abs, mul_pow, sq_abs, ← exp_nat_mul]
    simpa only [Nat.cast_ofNat, mul_neg] using gi j hj
  · have H := bi N le_rfl
    rw [halve_of_pos _ hp hp hp hp, ← pow_mul] at H
    have hpos : 0 < l i ^ (2*N) := by rw [pow_mul]; exact pow_pos hi _
    refine (div_le_iff₀ hpos).mpr ?_
    rw [show -(((2*N : ℕ):ℝ)/(5*n)) = -(2 * (1/(5*(n:ℝ))) * N) by push_cast; ring]
    exact H
end OneBox4
#print axioms OneBox4.traceCube_even
