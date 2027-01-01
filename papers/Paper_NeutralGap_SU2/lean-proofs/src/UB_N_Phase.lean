import UB_N_Gap

/-!
The real phase, taken to be zero on the zero set. The invariant
quadratic bound controls its distance to a normalized eigenfunction.
Reversibility and Cauchy--Schwarz then bound its one-step variation.
-/
noncomputable section
namespace Neutral

variable {X : Type} [Fintype X]

theorem phase_abs (f : X → ℝ) (x : X) : |phase f x| ≤ 1 := by
  unfold phase
  split_ifs <;> norm_num

theorem phase_sq (f : X → ℝ) (x : X) : (phase f x)^2 ≤ 1 := by
  unfold phase
  split_ifs <;> norm_num

theorem phase_mul (f : X → ℝ) (x : X) : phase f x * f x = |f x| := by
  unfold phase
  split_ifs with h0 hp
  · simp [h0]
  · simp [abs_of_pos hp]
  · simp [abs_of_nonpos (le_of_not_gt hp)]

private theorem phase_pair_abs (f : X → ℝ) (x y : X) :
    |phase f x * phase f y| ≤ 1 := by
  rw [abs_mul]
  exact (mul_le_of_le_one_right (abs_nonneg _) (phase_abs f y)).trans (phase_abs f x)

theorem delta_nonneg (f : X → ℝ) (x y : X) : 0 ≤ 1 - phase f x * phase f y :=
  sub_nonneg.mpr (abs_le.mp (phase_pair_abs f x y)).2

theorem delta_le (f : X → ℝ) (x y : X) : 1 - phase f x * phase f y ≤ 2 := by
  linarith only [(abs_le.mp (phase_pair_abs f x y)).1]

variable (M : Chain X) {r : X → X → Prop} {a lam d : ℝ}

private theorem eigen_pair (f : X → ℝ) (he : ∀ x, M.P f x = lam*f x)
    (hn : M.E (fun x => f x ^ 2) = 1) : M.J (fun x y => f x * f y) = lam := by
  rw [M.J_pair]
  calc
    _ = M.E (fun x => lam * (f x)^2) := M.E_congr fun x => by rw [he x]; ring
    _ = lam := by rw [M.E_smul, hn, mul_one]

theorem phase_dist (f : X → ℝ) (h : Gap M r a) (hi : Fixed r (fun x => |f x|))
    (he : ∀ x, M.P f x = lam*f x) (hn : M.E (fun x => f x ^ 2) = 1)
    (_hd : 0 ≤ d) (hd2 : d^2 = 2*(1-lam)/(1-a)) :
    M.E (fun x => (phase f x - f x)^2) ≤ d^2 := by
  have hl : lam ≤ a + (1-a)*(M.E (fun x => |f x|))^2 := by
    calc
      lam = M.J (fun x y => f x * f y) := (eigen_pair M f he hn).symm
      _ ≤ M.J (fun x y => |f x| * |f y|) :=
        M.J_mono fun x y => by rw [← abs_mul]; exact le_abs_self _
      _ ≤ _ := by
        rw [M.J_pair]
        simpa only [sq_abs, hn, mul_one] using h.quad (fun x => |f x|) hi
  have hm0 : 0 ≤ M.E (fun x => |f x|) :=
    (M.E_const 0).symm.le.trans (M.E_mono fun x => abs_nonneg (f x))
  have hm1 : M.E (fun x => |f x|) ≤ 1 := by
    have hc := M.E_cs (fun x => |f x|) (fun _ => 1)
    simp only [mul_one, sq_abs, one_pow, M.E_const, hn] at hc
    nlinarith only [hc]
  have hm2 : (M.E (fun x => |f x|))^2 ≤ M.E (fun x => |f x|) := by
    rw [sq]
    exact mul_le_of_le_one_right hm0 hm1
  calc
    _ ≤ M.E (fun x => 1 + f x ^ 2 - 2*|f x|) := M.E_mono fun x => by
      nlinarith only [phase_sq f x, phase_mul f x]
    _ = 2*(1-M.E (fun x => |f x|)) := by
      rw [M.E_sub, M.E_add, M.E_smul, M.E_const, hn]
      ring
    _ ≤ d^2 := by
      rw [hd2, le_div_iff₀ (sub_pos.mpr h.lt)]
      linarith only [hl, mul_le_mul_of_nonneg_left hm2 (sub_pos.mpr h.lt).le]

private theorem mean_square (v : X → ℝ) :
    M.E (fun x => (M.P v x)^2) ≤ M.E (fun x => v x^2) := by
  rw [← M.E_P (fun x => v x^2)]
  refine M.E_mono fun x => ?_
  have h := M.P_mono (f := fun y => 2 * M.P v x * v y - (M.P v x)^2)
    (g := fun y => v y^2) (fun y => by nlinarith only [sq_nonneg (v y - M.P v x)]) x
  rw [M.P_sub, M.P_smul, M.P_const] at h
  linarith only [h]

private theorem pair_upper (u v : X → ℝ) (hd : 0 ≤ d)
    (hu : M.E (fun x => u x^2) ≤ d^2) (hv : M.E (fun x => v x^2) ≤ 1) :
    M.J (fun x y => u x * v y) ≤ d := by
  have h0 : 0 ≤ M.E (fun x => u x^2) :=
    (M.E_const 0).symm.le.trans (M.E_mono fun x => sq_nonneg (u x))
  have h := (M.E_cs u (M.P v)).trans
    ((mul_le_of_le_one_right h0 ((mean_square M v).trans hv)).trans hu)
  rw [M.J_pair]
  exact le_of_sq_le_sq h hd

theorem eigen_le_one (f : X → ℝ) (he : ∀ x, M.P f x = lam*f x)
    (hn : M.E (fun x => f x ^ 2) = 1) : lam ≤ 1 := by
  rw [← eigen_pair M f he hn]
  exact pair_upper M f f zero_le_one (by rw [one_pow]; exact hn.le) hn.le

theorem phase_delta (f : X → ℝ) (h : Gap M r a) (hi : Fixed r (fun x => |f x|))
    (he : ∀ x, M.P f x = lam*f x) (hn : M.E (fun x => f x ^ 2) = 1)
    (hd : 0 ≤ d) (hd2 : d^2 = 2*(1-lam)/(1-a)) :
    M.J (fun x y => 1 - phase f x * phase f y) ≤ 1 - lam + 2*d := by
  let u := fun x => f x - phase f x
  have hu : M.E (fun x => u x ^ 2) ≤ d^2 := by
    refine le_trans (le_of_eq (M.E_congr ?_)) (phase_dist M f h hi he hn hd hd2)
    intro x
    exact sub_sq_comm _ _
  have hs : M.E (fun x => phase f x ^ 2) ≤ 1 :=
    (M.E_mono (phase_sq f)).trans_eq (M.E_const 1)
  have heq : M.J (fun x y => phase f x * phase f y) =
      lam - M.J (fun x y => u x * f y) - M.J (fun x y => u x * phase f y) := by
    rw [← eigen_pair M f he hn, ← M.J_swap (fun x y => u x * phase f y),
      ← M.J_sub, ← M.J_sub]
    apply M.J_congr
    intro x y
    dsimp [u]
    ring
  rw [M.J_sub, M.J_const, heq]
  linarith only [pair_upper M u f hd hu hn.le, pair_upper M u (phase f) hd hu hs]

#print axioms phase_dist
#print axioms phase_delta
#print axioms eigen_le_one
end Neutral
