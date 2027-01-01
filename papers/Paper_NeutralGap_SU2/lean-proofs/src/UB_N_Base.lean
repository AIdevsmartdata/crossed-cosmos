import Mathlib

/-! A finite reversible transition kernel and its stationary two-point law. -/
noncomputable section

namespace Neutral

structure Chain (X : Type) [Fintype X] where
  w : X → ℝ
  p : X → X → ℝ
  w0 : ∀ x, 0 ≤ w x
  p0 : ∀ x y, 0 ≤ p x y
  total : ∑ x, w x = 1
  row : ∀ x, ∑ y, p x y = 1
  db : ∀ x y, w x * p x y = w y * p y x

namespace Chain
variable {X : Type} [Fintype X] (M : Chain X)

def E (u : X → ℝ) : ℝ := ∑ x, M.w x * u x
def P (u : X → ℝ) (x : X) : ℝ := ∑ y, M.p x y * u y
def J (F : X → X → ℝ) : ℝ := ∑ x, M.w x * ∑ y, M.p x y * F x y

theorem E_congr {f g : X → ℝ} (h : ∀ x, f x = g x) : M.E f = M.E g :=
  congrArg M.E (funext h)

theorem E_mono {f g : X → ℝ} (h : ∀ x, f x ≤ g x) : M.E f ≤ M.E g :=
  Finset.sum_le_sum (fun x _ => mul_le_mul_of_nonneg_left (h x) (M.w0 x))

theorem E_add (f g : X → ℝ) :
    M.E (fun x => f x + g x) = M.E f + M.E g := by
  simp only [E, mul_add, Finset.sum_add_distrib]

theorem E_sub (f g : X → ℝ) :
    M.E (fun x => f x - g x) = M.E f - M.E g := by
  simp only [E, mul_sub, Finset.sum_sub_distrib]

theorem E_smul (c : ℝ) (f : X → ℝ) :
    M.E (fun x => c * f x) = c * M.E f := by
  unfold E
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ => mul_left_comm _ _ _

theorem E_const (c : ℝ) : M.E (fun _ => c) = c := by
  rw [E, ← Finset.sum_mul, M.total, one_mul]

theorem E_cs (f g : X → ℝ) :
    (M.E fun x => f x * g x)^2 ≤ M.E (fun x => (f x)^2) * M.E (fun x => (g x)^2) := by
  exact Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul (R := ℝ)
    (s := Finset.univ) (r := fun x => M.w x * (f x * g x))
    (f := fun x => M.w x * f x ^ 2) (g := fun x => M.w x * g x ^ 2)
    (fun x _ => mul_nonneg (M.w0 x) (sq_nonneg _))
    (fun x _ => mul_nonneg (M.w0 x) (sq_nonneg _))
    (fun x _ => le_of_eq (by ring))

theorem P_mono {f g : X → ℝ} (h : ∀ x, f x ≤ g x) (x : X) :
    M.P f x ≤ M.P g x :=
  Finset.sum_le_sum (fun y _ => mul_le_mul_of_nonneg_left (h y) (M.p0 x y))

theorem abs_P (f : X → ℝ) (x : X) :
    |M.P f x| ≤ M.P (fun y => |f y|) x := by
  unfold P
  refine (Finset.abs_sum_le_sum_abs _ _).trans_eq ?_
  exact Finset.sum_congr rfl fun y _ => by rw [abs_mul, abs_of_nonneg (M.p0 x y)]

theorem P_const (c : ℝ) (x : X) : M.P (fun _ => c) x = c := by
  rw [P, ← Finset.sum_mul, M.row, one_mul]

theorem P_smul (c : ℝ) (f : X → ℝ) (x : X) :
    M.P (fun y => c * f y) x = c * M.P f x := by
  unfold P
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ => mul_left_comm _ _ _

theorem P_sub (f g : X → ℝ) (x : X) :
    M.P (fun y => f y - g y) x = M.P f x - M.P g x := by
  simp only [P, mul_sub, Finset.sum_sub_distrib]

theorem P_add (f g : X → ℝ) (x : X) :
    M.P (fun y => f y + g y) x = M.P f x + M.P g x := by
  simp only [P, mul_add, Finset.sum_add_distrib]

theorem J_congr {F G : X → X → ℝ} (h : ∀ x y, F x y = G x y) :
    M.J F = M.J G := congrArg M.J (funext fun x => funext (h x))

theorem J_mono {F G : X → X → ℝ} (h : ∀ x y, F x y ≤ G x y) :
    M.J F ≤ M.J G := by
  exact M.E_mono (f := fun x => M.P (F x) x) (g := fun x => M.P (G x) x)
    (fun x => M.P_mono (h x) x)

theorem J_add (F G : X → X → ℝ) :
    M.J (fun x y => F x y + G x y) = M.J F + M.J G := by
  simp only [J, mul_add, Finset.sum_add_distrib]

theorem J_sub (F G : X → X → ℝ) :
    M.J (fun x y => F x y - G x y) = M.J F - M.J G := by
  simp only [J, mul_sub, Finset.sum_sub_distrib]

theorem J_smul (c : ℝ) (F : X → X → ℝ) :
    M.J (fun x y => c * F x y) = c * M.J F := by
  change M.E (fun x => M.P (fun y => c * F x y) x) = c * M.E (fun x => M.P (F x) x)
  simp only [P_smul, E_smul]

theorem J_swap (F : X → X → ℝ) : M.J (fun x y => F y x) = M.J F := by
  simp only [J, Finset.mul_sum, ← mul_assoc]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun y _ =>
    congrArg (fun r => r * F x y) (M.db y x)

theorem J_fst (f : X → ℝ) : M.J (fun x _ => f x) = M.E f := by
  change M.E (fun x => M.P (fun _ => f x) x) = M.E f
  exact M.E_congr fun x => M.P_const (f x) x

theorem J_snd (f : X → ℝ) : M.J (fun _ y => f y) = M.E f :=
  (M.J_swap (fun x _ => f x)).trans (M.J_fst f)

theorem J_const (c : ℝ) : M.J (fun _ _ => c) = c :=
  (M.J_fst (fun _ => c)).trans (M.E_const c)

theorem J_pair (f g : X → ℝ) :
    M.J (fun x y => f x * g y) = M.E (fun x => f x * M.P g x) := by
  change M.E (fun x => M.P (fun y => f x * g y) x) = _
  exact M.E_congr fun x => M.P_smul (f x) g x

theorem E_P (f : X → ℝ) : M.E (M.P f) = M.E f :=
  M.J_snd f

theorem E_sq_nonneg (f : X → ℝ) : 0 ≤ M.E (fun x => f x ^ 2) :=
  Finset.sum_nonneg fun x _ => mul_nonneg (M.w0 x) (sq_nonneg _)

theorem E_mean_sq (f : X → ℝ) : (M.E f)^2 ≤ M.E (fun x => f x ^ 2) := by
  simpa only [one_mul, one_pow, M.E_const] using M.E_cs (fun _ => 1) f

theorem E_mul_P (f g : X → ℝ) :
    M.E (fun x => f x * M.P g x) = M.E (fun x => g x * M.P f x) := by
  rw [← M.J_pair, ← M.J_pair, ← M.J_swap (fun x y => f x * g y)]
  exact M.J_congr fun _ _ => mul_comm _ _

theorem E_P_mul (f g : X → ℝ) :
    M.E (fun x => M.P f x * g x) = M.E (fun x => M.P g x * f x) := by
  calc
    _ = M.E (fun x => g x * M.P f x) := M.E_congr fun _ => mul_comm _ _
    _ = M.E (fun x => f x * M.P g x) := M.E_mul_P _ _
    _ = _ := M.E_congr fun _ => mul_comm _ _

end Chain
end Neutral
