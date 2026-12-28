/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import TwoPhase.Criteria
import TwoPhase.Planes

/-!
# The criteria for SU(2)

The statements of `Criteria.lean` are proved here: `critereCinqQuarts`, `critereAvecTaux`, `critereDeuxPhases`. The versions `neutral_gap` and `two_vacua_of_box` are more general: with the unit `u = 1` they
hold for `β ≥ 0` at every integer width.
-/

noncomputable section

namespace TwoPhase

open MeasureTheory ChaineHaar OneBox Haar3 Haar3.Aire Haar3.Aire.Flux Haar3.Torsions Haar3.Cube Real

/-! ## Criterion 2 -/

/-- From the numbers `z j = |l j| ^ u` back to the eigenvalues. -/
theorem ratio_root {u : ℕ} (hu : u ≠ 0) {a b q : ℝ} (hq : 0 ≤ q) (h : |a| ^ u ≤ q ^ u * |b| ^ u) : |a| ≤ q * |b| :=
  le_of_pow_le_pow_left₀ hu (mul_nonneg hq (abs_nonneg _)) (by rwa [mul_pow])

/-- A quarter of the sum of the eight partition functions of the box `a × b × s`. -/
def quarter (β : ℝ) (s a b : ℕ) : ℝ := (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z a b s) / 4

theorem quarter_eq (β : ℝ) (s a b : ℕ) : quarter β s a b = secteur (Z8 β) false false false a b s + secteur (Z8 β) true false false a b s := by
  unfold quarter
  rw [sum_eight]
  ring

/-- **One vacuum in the neutral sector**, with the traces: the gap of `Trou`, and `lam ^ a ≤ quarter ≤ (1 + q ^ a) lam ^ a`, the upper bound for the times `a ≥ L/2`. The times are multiples of `u`. -/
def UnVide (β : ℝ) (s L u : ℕ) (q : ℝ) : Prop :=
  ∃ (ψ : (Lien2 s L → HH1) → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ U, 0 < ψ U) ∧ (∀ U, ∫ U', noyauS8 β false false false s L U U' * ψ U' ∂mesTranche2 s L = lam * ψ U) ∧
    (∀ f : (Lien2 s L → HH1) → ℝ, MemLp f 2 (mesTranche2 s L) → ∫ U, f U * ψ U ∂mesTranche2 s L = 0 →
      ∫ U, (∫ U', noyauS8 β false false false s L U U' * f U' ∂mesTranche2 s L) ^ 2 ∂mesTranche2 s L ≤ (lam * q) ^ 2 * ∫ U, f U ^ 2 ∂mesTranche2 s L) ∧
    (∀ a, 2 ≤ u * a → lam ^ (u * a) ≤ quarter β s (u * a) L) ∧ ∀ a, L ≤ 2 * (u * a) → quarter β s (u * a) L ≤ (1 + q ^ (u * a)) * lam ^ (u * a)

theorem UnVide.trou {β : ℝ} {s L u : ℕ} {q : ℝ} (h : UnVide β s L u q) : Trou (mesTranche2 s L) (noyauS8 β false false false s L) q := by
  obtain ⟨ψ, lam, h1, h2, h3, h4, h5, -⟩ := h
  exact ⟨ψ, lam, h1, h2, h3, h4, h5⟩

/-- The gap in the neutral sector, in the unit `u` of length: `l = u m`, `L = u N`, and `q ^ l = e^{-1/6} · 4 h`. The eigenvalues enter through a family `z` with `z j = |l j| ^ u`. -/
theorem neutral_gap {β : ℝ} {s u κ : ℕ} (R : Reading β s u κ) (hu : u ≠ 0) (hκ : ∀ a, 2 ≤ u * a → κ ≤ a) {m N : ℕ} (hm : κ ≤ m) {h : ℝ} (h0 : 0 ≤ h) (h1 : h ≤ 1 / 4)
    (test : (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (u * m) (u * (2 * m)) s) ^ 2 ≤ 4 * (1 + h) * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (u * (2 * m)) (u * (2 * m)) s)
    (hN : 2 * m ≤ N) {q : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1) (hq : q ^ (u * m) = exp (-(1 / 6)) * (4 * h))
    (fam : ∀ {J : Type} {l : J → ℝ}, (∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc (mesTranche2 s (u * N)) (noyauS8 β false false false s (u * N)) a)) →
      (PosForm (mesTranche2 s (u * N)) (noyauS8 β false false false s (u * N)) → ∀ j, 0 ≤ l j) →
        Family κ (fun k => Noyau.cyc (mesTranche2 s (u * N)) (noyauS8 β false false false s (u * N)) (u * k)) (fun j => |l j| ^ u)) :
    UnVide β s (u * N) u q := by
  refine one_vacuum (sector_continuous β _ _ _ _ _) (noyauS8_symm β _ _ _ _ _) (noyauS8_neutre_pos β _ _ _) hq0 hq1
    (R := fun lam => (∀ a, 2 ≤ u * a → lam ^ (u * a) ≤ quarter β s (u * a) (u * N)) ∧ ∀ a, u * N ≤ 2 * (u * a) → quarter β s (u * a) (u * N) ≤ (1 + q ^ (u * a)) * lam ^ (u * a)) fun {J l} ht hp => ?_
  have k1 := R.1
  have F := (fam ht hp).congr (g := fun a => secteur (Z8 β) false false false (u * a) (u * N) s) fun k hk =>
    secteur8_cyc β false false false (u * N) s (Nat.one_le_iff_ne_zero.2 (Nat.mul_ne_zero hu (by omega)) : 1 ≤ u * k)
  rw [sum_eight, sum_eight] at test
  obtain ⟨i, -, hj, tr⟩ := (sectors_eight R).gap_two hm h0 h1 (sum_eight_pos β _ _ s) (by nlinarith) hN (Q := q ^ u) (pow_nonneg hq0 u) (by rw [← pow_mul, hq]) F
  refine ⟨i, fun j hji => ?_, fun a ha => ?_, fun a ha => ?_⟩
  · rw [mul_comm]
    exact ratio_root hu hq0 (hj j hji)
  · obtain ⟨J', w, G⟩ := R.2 true false false N
    have a1 := F.term_le k1 (hκ a ha) i
    have a2 := G.value_nonneg (hκ a ha)
    rw [quarter_eq, pow_mul]
    linarith
  · have a1 := tr a (Nat.le_of_mul_le_mul_left (by rw [mul_left_comm]; exact ha) (Nat.pos_of_ne_zero hu))
    rw [quarter_eq, pow_mul, pow_mul]
    exact a1

/-- The factor of `CritereAvecTaux`. -/
theorem rate_pow {h : ℝ} (h0 : 0 < h) {l : ℕ} (hl : 0 < l) : exp (-((1 / 6 + log (1 / (4 * h))) / l)) ^ l = exp (-(1 / 6)) * (4 * h) := by
  have hl' : (l : ℝ) ≠ 0 := by exact_mod_cast hl.ne'
  rw [← exp_nat_mul, one_div (4 * h), log_inv, show (l : ℝ) * -((1 / 6 + -log (4 * h)) / l) = -(1 / 6) + log (4 * h) by field_simp; ring, exp_add, exp_log (by positivity)]

theorem rate_lt_one {h : ℝ} (h0 : 0 < h) (h1 : h ≤ 1 / 4) {l : ℕ} (hl : 0 < l) : exp (-((1 / 6 + log (1 / (4 * h))) / l)) < 1 := by
  have hl' : (0 : ℝ) < l := by exact_mod_cast hl
  have a : 0 ≤ log (1 / (4 * h)) := log_nonneg ((one_le_div (by positivity)).2 (by linarith))
  rw [exp_lt_one_iff]
  exact neg_lt_zero.2 (by positivity)

/-- Criterion 2 with the rate and the traces, every real `β`, even lengths. -/
theorem critere_avec_traces {β h : ℝ} {s l L : ℕ} (hl : 0 < l) (hle : Even l) (h0 : 0 < h) (h1 : h ≤ 1 / 4)
    (test : (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z l (2 * l) s) ^ 2 ≤ 4 * (1 + h) * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * l) (2 * l) s) (hLe : Even L) (hL : 2 * l ≤ L) :
    UnVide β s L 2 (exp (-((1 / 6 + log (1 / (4 * h))) / l))) := by
  have r1 := rate_pow h0 hl
  have r2 := rate_lt_one h0 h1 hl
  obtain ⟨m, rfl⟩ := hle.two_dvd
  obtain ⟨N, rfl⟩ := hLe.two_dvd
  exact neutral_gap (reading_even β s) two_ne_zero (fun a ha => by omega) (by omega) h0.le h1 test (by omega) (exp_pos _).le r2 r1 fun ht _ => by
    simp only [sq_abs]
    exact Family.of_traces ht

/-- **Criterion 2 with the rate**, every real `β`, even widths. -/
theorem critereAvecTaux : CritereAvecTaux := fun _ _ _ _ _ hl hle h0 h1 test _ hLe hL => (critere_avec_traces hl hle h0 h1 test hLe hL).trou

/-- **Criterion 2**, the form `5/4` of the texts. -/
theorem critereCinqQuarts : CritereCinqQuarts := by
  intro β s l hs hl hle test L hLe hL
  have a := critereAvecTaux β (1 / 4) s l hs hl hle (by norm_num) le_rfl (by linarith) L hLe hL
  rwa [show (1 : ℝ) / 6 + log (1 / (4 * (1 / 4))) = 1 / 6 by norm_num, div_div] at a

/-- **Criterion 2 for `β ≥ 0`**: every integer width `L ≥ 2 l`, and every `l ≥ 2`, even or odd. -/
theorem critere_positif {β : ℝ} (hβ : 0 ≤ β) {h : ℝ} (h0 : 0 < h) (h1 : h ≤ 1 / 4) {s l L : ℕ} (hl : 2 ≤ l)
    (test : (∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z l (2 * l) s) ^ 2 ≤ 4 * (1 + h) * ∑ x : Bool, ∑ y : Bool, ∑ z : Bool, Z8 β x y z (2 * l) (2 * l) s) (hL : 2 * l ≤ L) :
    UnVide β s L 1 (exp (-((1 / 6 + log (1 / (4 * h))) / l))) := by
  have hl0 : 0 < l := by omega
  have a := neutral_gap (reading_pos hβ s) one_ne_zero (fun a ha => by omega) (m := l) (N := L) hl h0.le h1 (by simpa only [one_mul] using test) hL (exp_pos _).le (rate_lt_one h0 h1 hl0)
    (by rw [one_mul]; exact rate_pow h0 hl0) fun {J l} ht hp => by
      have b := Family.of_traces_pos ht (hp (posForm_sector hβ _ _ _ _ _))
      have c : (fun j => |l j| ^ 1) = l := funext fun j => by rw [pow_one, abs_of_nonneg (hp (posForm_sector hβ _ _ _ _ _) j)]
      rwa [c]
  rwa [one_mul] at a

/-! ## Criterion 1 -/

/-- Two vacua, with a bound `ε` for the relative distance of their eigenvalues, and the traces: the partition function without twist is `lam ^ a + |mu| ^ a` up to `2 (q lam) ^ a` for the times `a ≥ L`. The times
are multiples of `u`. -/
def DeuxVidesProches (β : ℝ) (s L u : ℕ) (q ε : ℝ) : Prop :=
  ∃ (ψ φ : (Lien2 s L → HH1) → ℝ) (lam mu : ℝ), 0 < lam ∧ q * lam < |mu| ∧ |mu| ≤ lam ∧ Continuous ψ ∧ Continuous φ ∧ (∀ U, 0 < ψ U) ∧ (∀ U, ψ (Haar3.Aire.flip s L U) = ψ U) ∧
    (∀ U, φ (Haar3.Aire.flip s L U) = -φ U) ∧
    (∀ U, ∫ U', noyau2 β s L U U' * ψ U' ∂(mesTranche2 s L) = lam * ψ U) ∧ (∀ U, ∫ U', noyau2 β s L U U' * φ U' ∂(mesTranche2 s L) = mu * φ U) ∧ φ ≠ 0 ∧
    (∀ f : (Lien2 s L → HH1) → ℝ, MemLp f 2 (mesTranche2 s L) → ∫ U, f U * ψ U ∂(mesTranche2 s L) = 0 → ∫ U, f U * φ U ∂(mesTranche2 s L) = 0 →
      ∫ U, (∫ U', noyau2 β s L U U' * f U' ∂(mesTranche2 s L)) ^ 2 ∂(mesTranche2 s L) ≤ (q * lam) ^ 2 * ∫ U, f U ^ 2 ∂(mesTranche2 s L)) ∧
    (1 - ε) * lam ≤ |mu| ∧
    ((∀ a, 2 ≤ u * a → lam ^ (u * a) + |mu| ^ (u * a) ≤ Z8 β false false false (u * a) L s) ∧
      ∀ a, L ≤ u * a → Z8 β false false false (u * a) L s ≤ lam ^ (u * a) + |mu| ^ (u * a) + 2 * (q * lam) ^ (u * a)) ∧ (0 ≤ β → 0 < mu)

theorem DeuxVidesProches.deuxVides {β : ℝ} {s L u : ℕ} {q ε : ℝ} (h : DeuxVidesProches β s L u q ε) : DeuxVides β s L q := by
  obtain ⟨ψ, φ, lam, mu, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, -⟩ := h
  exact ⟨ψ, φ, lam, mu, h1, h2, h3, h4, h5, h6, Filter.Eventually.of_forall fun U => by rw [h7, one_mul], Filter.Eventually.of_forall fun U => by rw [h8, neg_one_mul], h9, h10, h11, h12⟩

/-- The two vacua, in the unit `u` of length: the boxes `3m × 4m` and `4m × 4m`, the width `u N`, `N ≥ 4 m`, and `q ^ (4 u m) = e^{-3/2}`. -/
theorem two_vacua_of_box {β : ℝ} {s u κ : ℕ} (R : Reading β s u κ) (hu : u ≠ 0) (hκ : ∀ a, 2 ≤ u * a → κ ≤ a) {m N : ℕ} (hm : κ ≤ m)
    (test : W₂ β s (u * (3 * m)) (u * (4 * m)) ^ 4 ≤ 1.094 * W₂ β s (u * (4 * m)) (u * (4 * m)) ^ 3) (hN : 4 * m ≤ N) {q ε : ℝ} (hq0 : 0 ≤ q) (hq1 : q < 1) (hq : q ^ (u * (4 * m)) = exp (-(3 / 2)))
    (hε : ∀ n : ℕ, N ≤ 2 ^ n * (8 * m) → exp (-(3 / 2)) ^ 2 ^ n ≤ ε)
    (fam : ∀ {J : Type} {l : J → ℝ} {e : ℝ}, (∀ a, 2 ≤ a → HasSum (fun j => l j ^ a) (Noyau.cyc (mesTranche2 s (u * N)) (partie (Haar3.Aire.flip s (u * N)) (noyau2 β s (u * N)) e) a)) →
      (e * e = 1) → (PosForm (mesTranche2 s (u * N)) (partie (Haar3.Aire.flip s (u * N)) (noyau2 β s (u * N)) e) → ∀ j, 0 ≤ l j) →
        Family κ (fun k => Noyau.cyc (mesTranche2 s (u * N)) (partie (Haar3.Aire.flip s (u * N)) (noyau2 β s (u * N)) e) (u * k)) (fun j => |l j| ^ u)) :
    DeuxVidesProches β s (u * N) u q ε := by
  have k1 := R.1
  have uk : ∀ {k}, κ ≤ k → 1 ≤ u * k := fun hk => Nat.one_le_iff_ne_zero.2 (Nat.mul_ne_zero hu (by omega))
  have w : ∀ a b, W₂ β s a b = evenTrace β s false a b + evenTrace β s true a b := fun a b => by
    unfold W₂ evenTrace
    simp only [Fintype.sum_bool]
    ring
  rw [w, w] at test
  obtain ⟨ψ, φ, lam, mu, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14⟩ := two_vacua (μ := mesTranche2 s (u * N)) (noyau2_continu β s (u * N)) (noyau2_symm β s (u * N)) (noyau2_pos β s (u * N))
    (flip_continue8 s (u * N)) (flip_preserve s (u * N)) (flip_flip s (u * N)) (noyau2_flip_flip β s (u * N)) hq0 hq1
    (R := fun lam mu => (1 - ε) * lam ≤ mu ∧ (∀ a, 2 ≤ u * a → lam ^ (u * a) + mu ^ (u * a) ≤ Z8 β false false false (u * a) (u * N) s) ∧
      ∀ a, u * N ≤ u * a → Z8 β false false false (u * a) (u * N) s ≤ lam ^ (u * a) + mu ^ (u * a) + 2 * (q * lam) ^ (u * a)) fun {J J' l l'} ht ht' hp hp' => by
      have F := (fam ht (by norm_num) hp).congr (g := fun a => evenTrace β s false (u * a) (u * N)) fun k hk => by
        rw [trace_part β s (u * N) (by norm_num) (uk hk)]
        unfold evenTrace
        ring
      have G := (fam ht' (by norm_num) hp').congr (g := fun a => oddTrace β s (u * a) (u * N)) fun k hk => by
        rw [trace_part β s (u * N) (by norm_num) (uk hk)]
        unfold oddTrace
        ring
      have tot : ∀ a, evenTrace β s false (u * a) (u * N) + oddTrace β s (u * a) (u * N) = Z8 β false false false (u * a) (u * N) s := fun a => by
        unfold evenTrace oddTrace
        ring
      obtain ⟨i, i', p1, p2, p3, p4, p5, ⟨n, n1, n2⟩, p6⟩ := (sectors_four R).two_phases odd_four hm (even_four_pos β s _ _) test hN (Q := q ^ u) (pow_nonneg hq0 u)
        (by rw [← pow_mul]; exact hq.symm) F G
      have p0 : 0 < |l i| := by
        rcases (abs_nonneg (l i)).eq_or_lt with e | e
        · rw [← e, zero_pow hu] at p1
          exact absurd p1 (lt_irrefl _)
        · exact e
      have p4' : |l' i'| ≤ |l i| := le_of_pow_le_pow_left₀ hu (abs_nonneg _) p4
      refine ⟨i, i', fun j hj => ?_, ?_, p4', fun j hj => ratio_root hu hq0 (p5 j hj), ?_, fun a ha => ?_, fun a ha => ?_⟩
      · rw [mul_comm]
        exact ratio_root hu hq0 (p2 j hj)
      · refine lt_of_pow_lt_pow_left₀ u (abs_nonneg _) ?_
        rw [mul_pow]
        exact p3
      · -- the relative distance of the two eigenvalues
        have a1 : |l' i'| ^ u ≤ |l' i'| * |l i| ^ (u - 1) := by
          calc |l' i'| ^ u = |l' i'| * |l' i'| ^ (u - 1) := by rw [← pow_succ']; congr 1; omega
            _ ≤ _ := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (abs_nonneg _) p4' _) (abs_nonneg _)
        have a2 : |l i| ^ u = |l i| * |l i| ^ (u - 1) := by rw [← pow_succ']; congr 1; omega
        have a3 := (mul_le_mul_of_nonneg_right (sub_le_sub_left (hε n n1) 1) (pow_nonneg p0.le u)).trans (n2.trans a1)
        rw [a2, ← mul_assoc] at a3
        exact le_of_mul_le_mul_right a3 (pow_pos p0 _)
      · rw [← tot, pow_mul, pow_mul]
        exact add_le_add (F.term_le k1 (hκ a ha) i) (G.term_le k1 (hκ a ha) i')
      · have := p6 a (Nat.le_of_mul_le_mul_left ha (Nat.pos_of_ne_zero hu))
        rw [← mul_pow, ← pow_mul, ← pow_mul, ← pow_mul, tot] at this
        exact this
  refine ⟨ψ, φ, lam, mu, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13.1, h13.2, fun hβ => h14 ?_⟩
  exact PosForm.part (noyau2_borne β s (u * N)) (posForm_kernel hβ false s (u * N)) (flip_preserve s (u * N)) (flip_flip s (u * N)) (noyau2_flip_flip β s (u * N)) (by norm_num)

theorem vacua_rate {l : ℕ} (hl : 0 < l) : exp (-(3 / (16 * l))) ^ (8 * l) = exp (-(3 / 2)) := by
  have hl' : (l : ℝ) ≠ 0 := by exact_mod_cast hl.ne'
  rw [← exp_nat_mul]
  congr 1
  push_cast
  field_simp
  norm_num

theorem vacua_rate_lt {l : ℕ} (hl : 0 < l) : exp (-(3 / (16 * (l : ℝ)))) < 1 := by
  have hl' : (0 : ℝ) < l := by exact_mod_cast hl
  rw [exp_lt_one_iff]
  exact neg_lt_zero.2 (by positivity)

theorem vacua_distance {l L n : ℕ} (hl : 0 < l) (h : L ≤ 2 ^ n * (16 * l)) : exp (-(3 / 2)) ^ 2 ^ n ≤ exp (-(3 * L / (32 * l))) := by
  have hl' : (0 : ℝ) < l := by exact_mod_cast hl
  have h' : (L : ℝ) ≤ 2 ^ n * (16 * l) := by exact_mod_cast h
  rw [← exp_nat_mul]
  refine exp_le_exp.2 ?_
  push_cast
  rw [mul_neg, neg_le_neg_iff, div_le_iff₀ (by positivity)]
  nlinarith

/-- **Criterion 1**, every real `β`, even widths, with the distance of the two eigenvalues: `|mu| ≥ (1 - e^{-3L/(32 l)}) lam`. -/
theorem critere_deux_phases_proches {β : ℝ} {s l L : ℕ} (hl : 0 < l) (test : W₂ β s (6 * l) (8 * l) ^ 4 ≤ 1.094 * W₂ β s (8 * l) (8 * l) ^ 3) (hLe : Even L) (hL : 8 * l ≤ L) :
    DeuxVidesProches β s L 2 (exp (-(3 / (16 * l)))) (exp (-(3 * L / (32 * l)))) := by
  obtain ⟨N, rfl⟩ := hLe.two_dvd
  rw [show 6 * l = 2 * (3 * l) by ring, show 8 * l = 2 * (4 * l) by ring] at test
  exact two_vacua_of_box (reading_even β s) two_ne_zero (fun a ha => by omega) (m := l) hl test (by omega) (exp_pos _).le (vacua_rate_lt hl) (by rw [show 2 * (4 * l) = 8 * l by ring]; exact vacua_rate hl)
    (fun n hn => vacua_distance hl (by linarith)) fun ht _ _ => by
      simp only [sq_abs]
      exact Family.of_traces ht

/-- **Criterion 1.** -/
theorem critereDeuxPhases : CritereDeuxPhases := fun _ _ _ _ hl test _ hLe hL => (critere_deux_phases_proches hl test hLe hL).deuxVides

/-- **Criterion 1 for `β ≥ 0`**: every integer width `L ≥ 8 l`. The two eigenvalues are positive. -/
theorem critere_deux_phases_positif {β : ℝ} (hβ : 0 ≤ β) {s l L : ℕ} (hl : 0 < l) (test : W₂ β s (6 * l) (8 * l) ^ 4 ≤ 1.094 * W₂ β s (8 * l) (8 * l) ^ 3) (hL : 8 * l ≤ L) :
    DeuxVidesProches β s L 1 (exp (-(3 / (16 * l)))) (exp (-(3 * L / (32 * l)))) := by
  rw [show 6 * l = 1 * (3 * (2 * l)) by ring, show 8 * l = 1 * (4 * (2 * l)) by ring] at test
  have a := two_vacua_of_box (reading_pos hβ s) one_ne_zero (fun a ha => by omega) (m := 2 * l) (N := L) (by omega) test (by omega) (exp_pos _).le (vacua_rate_lt hl)
    (by rw [show 1 * (4 * (2 * l)) = 8 * l by ring]; exact vacua_rate hl) (fun n hn => vacua_distance hl (by linarith)) fun {J l' e} ht he hp => by
      have p := hp (PosForm.part (noyau2_borne β s (1 * L)) (posForm_kernel hβ false s (1 * L)) (flip_preserve s (1 * L)) (flip_flip s (1 * L)) (noyau2_flip_flip β s (1 * L)) he)
      have c : (fun j => |l' j| ^ 1) = l' := funext fun j => by rw [pow_one, abs_of_nonneg (p j)]
      rw [c]
      exact Family.of_traces_pos ht p
  rwa [one_mul] at a

end TwoPhase

#print axioms TwoPhase.critereCinqQuarts
#print axioms TwoPhase.critereAvecTaux
#print axioms TwoPhase.critere_positif
#print axioms TwoPhase.critereDeuxPhases
#print axioms TwoPhase.critere_deux_phases_proches
#print axioms TwoPhase.critere_deux_phases_positif
