import YM.Copies.L7.Vide.Quat
import YM.Copies.L7.Vide.Sobolev

/-!
# Covariant differences on a finite commutative group, and the Weitzenböck formula

`G` is a finite commutative group (the lattice). A field `W : G → ℍ` of unit quaternions and a step
`a : G` give the covariant shift `(tau W a f) x = W x * f (x + a) * star (W x)`.
The only property of `G` which is used is that a sum over `G` is invariant under translations.

`triple` is the part of the Weitzenböck formula which belongs to one cube, and `weitzenbock` is the sum
over the four cubes, for a curvature whose covariant divergence is zero.
-/

open Quaternion Finset

noncomputable section
namespace Vide

variable {G : Type*} [AddCommGroup G]

/-- Covariant shift. -/
def tau (W : G → ℍ[ℝ]) (a : G) (f : G → ℍ[ℝ]) : G → ℍ[ℝ] := fun x => W x * f (x + a) * star (W x)

/-- The inverse of the covariant shift. -/
def tauInv (W : G → ℍ[ℝ]) (a : G) (f : G → ℍ[ℝ]) : G → ℍ[ℝ] :=
  fun x => star (W (x - a)) * f (x - a) * W (x - a)

/-- Covariant difference. -/
def nab (W : G → ℍ[ℝ]) (a : G) (f : G → ℍ[ℝ]) : G → ℍ[ℝ] := tau W a f - f

/-- The adjoint of the covariant difference. -/
def nabInv (W : G → ℍ[ℝ]) (a : G) (f : G → ℍ[ℝ]) : G → ℍ[ℝ] := tauInv W a f - f

lemma tau_tauInv {W : G → ℍ[ℝ]} (hW : ∀ x, ‖W x‖ = 1) (a : G) (f : G → ℍ[ℝ]) :
    tau W a (tauInv W a f) = f := by
  funext x
  simp only [tau, tauInv, add_sub_cancel_right, mul_assoc, mul_star_cancel_left (hW x),
    mul_star_of_unit (hW x), mul_one]

lemma tauInv_tau {W : G → ℍ[ℝ]} (hW : ∀ x, ‖W x‖ = 1) (a : G) (f : G → ℍ[ℝ]) :
    tauInv W a (tau W a f) = f := by
  funext x
  simp only [tau, tauInv, sub_add_cancel, mul_assoc, star_mul_cancel_left (hW (x - a)),
    star_mul_of_unit (hW (x - a)), mul_one]

variable [Fintype G]

/-- The scalar product of `ℓ²`. -/
noncomputable def ip (f g : G → ℍ[ℝ]) : ℝ := ∑ x, inner ℝ (f x) (g x)

/-- The square of the norm of `ℓ²`. -/
noncomputable def nsq (f : G → ℍ[ℝ]) : ℝ := ∑ x, ‖f x‖ ^ 2

/-- The cube of the norm of `ℓ³`. -/
noncomputable def cub (f : G → ℍ[ℝ]) : ℝ := ∑ x, ‖f x‖ ^ 3

omit [AddCommGroup G] in
lemma nsq_nonneg (f : G → ℍ[ℝ]) : 0 ≤ nsq f := sum_nonneg fun _ _ => sq_nonneg _

omit [AddCommGroup G] in
lemma ip_self (f : G → ℍ[ℝ]) : ip f f = nsq f :=
  sum_congr rfl fun _ _ => real_inner_self_eq_norm_sq _

omit [AddCommGroup G] in
lemma ip_comm (f g : G → ℍ[ℝ]) : ip f g = ip g f := sum_congr rfl fun _ _ => real_inner_comm _ _

omit [AddCommGroup G] in
lemma ip_add_left (f g h : G → ℍ[ℝ]) : ip (f + g) h = ip f h + ip g h := by
  simp only [ip, Pi.add_apply, inner_add_left, sum_add_distrib]

omit [AddCommGroup G] in
lemma ip_sub_left (f g h : G → ℍ[ℝ]) : ip (f - g) h = ip f h - ip g h := by
  simp only [ip, Pi.sub_apply, inner_sub_left, sum_sub_distrib]

omit [AddCommGroup G] in
lemma ip_add_right (f g h : G → ℍ[ℝ]) : ip f (g + h) = ip f g + ip f h := by
  simp only [ip, Pi.add_apply, inner_add_right, sum_add_distrib]

omit [AddCommGroup G] in
lemma ip_sub_right (f g h : G → ℍ[ℝ]) : ip f (g - h) = ip f g - ip f h := by
  simp only [ip, Pi.sub_apply, inner_sub_right, sum_sub_distrib]

/-- `tauInv` is the adjoint of `tau`. -/
lemma ip_tau_left (W : G → ℍ[ℝ]) (a : G) (f g : G → ℍ[ℝ]) :
    ip (tau W a f) g = ip f (tauInv W a g) := by
  calc ip (tau W a f) g
      = ∑ x, (fun y => inner ℝ (f y) (star (W (y - a)) * g (y - a) * W (y - a))) (x + a) := by
        refine sum_congr rfl fun x _ => ?_
        simp only [tau, add_sub_cancel_right]
        exact inner_conj _ _ _
    _ = _ := sum_shift (fun y => inner ℝ (f y) (star (W (y - a)) * g (y - a) * W (y - a))) a

lemma ip_tau_tau {W : G → ℍ[ℝ]} (hW : ∀ x, ‖W x‖ = 1) (a : G) (f g : G → ℍ[ℝ]) :
    ip (tau W a f) (tau W a g) = ip f g := by
  rw [ip_tau_left, tauInv_tau hW]

lemma ip_tauInv_tauInv {W : G → ℍ[ℝ]} (hW : ∀ x, ‖W x‖ = 1) (a : G) (f g : G → ℍ[ℝ]) :
    ip (tauInv W a f) (tauInv W a g) = ip f g := by
  rw [← ip_tau_left, tau_tauInv hW]

lemma nsq_nabInv {W : G → ℍ[ℝ]} (hW : ∀ x, ‖W x‖ = 1) (a : G) (f : G → ℍ[ℝ]) :
    nsq (nabInv W a f) = nsq (nab W a f) := by
  rw [← ip_self, ← ip_self]
  simp only [nab, nabInv, ip_sub_left, ip_sub_right, ip_tau_tau hW, ip_tauInv_tauInv hW]
  rw [ip_tau_left W a f f, ip_comm f (tau W a f), ip_tau_left W a f f,
    ip_comm (tauInv W a f) f]

/-- One cross term of the Weitzenböck formula. -/
lemma cross {W V : G → ℍ[ℝ]} (a b : G) (u v : G → ℍ[ℝ]) :
    ip (nab W a u) (nab V b v) - ip (nabInv W a v) (nabInv V b u) =
      ip v (tauInv V b (tau W a u) - tau W a (tauInv V b u)) := by
  have h1 : ip (tau W a u) (tau V b v) = ip v (tauInv V b (tau W a u)) := by
    rw [ip_comm, ip_tau_left]
  have h2 : ip (tau W a u) v = ip (tauInv W a v) u := by rw [ip_tau_left, ip_comm]
  have h3 : ip u (tau V b v) = ip v (tauInv V b u) := by rw [ip_comm, ip_tau_left]
  have h4 : ip (tauInv W a v) (tauInv V b u) = ip v (tau W a (tauInv V b u)) := by
    rw [ip_comm, ← ip_tau_left, ip_comm]
  have h5 : ip u v = ip v u := ip_comm _ _
  simp only [nab, nabInv, ip_sub_left, ip_sub_right]
  linarith

lemma amgm_cube {a b c : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    a * b * c ≤ (a ^ 3 + b ^ 3 + c ^ 3) / 3 := by
  nlinarith [mul_nonneg (add_nonneg (add_nonneg ha hb) hc) (sq_nonneg (a - b)),
    mul_nonneg (add_nonneg (add_nonneg ha hb) hc) (sq_nonneg (b - c)),
    mul_nonneg (add_nonneg (add_nonneg ha hb) hc) (sq_nonneg (a - c))]

/-- The commutator of `tauInv V b` and `tau W a` is bounded by the curvature `k` of the two fields. -/
lemma commutator_bound {W V : G → ℍ[ℝ]} (hW : ∀ x, ‖W x‖ = 1) (hV : ∀ x, ‖V x‖ = 1) (a b : G)
    {k : G → ℍ[ℝ]}
    (hk : ∀ y, ‖k y‖ = ‖(W y * V (y + a) * star (W (y + b)) * star (V y)).im‖) (u v : G → ℍ[ℝ]) :
    |ip v (tauInv V b (tau W a u) - tau W a (tauInv V b u))| ≤
      2 / 3 * (cub v + cub k + cub u) := by
  have pt : ∀ x, ‖(tauInv V b (tau W a u) - tau W a (tauInv V b u)) x‖ ≤
      2 * ‖k (x - b)‖ * ‖u (x - b + a)‖ := by
    intro x
    have h := comm4 (hW (x - b)) (hV (x - b + a)) (hW x) (hV (x - b)) (u (x - b + a))
    have e : x + a - b = x - b + a := by abel
    have hk' := hk (x - b)
    rw [sub_add_cancel] at hk'
    rw [hk']
    simpa only [Pi.sub_apply, tau, tauInv, e] using h
  have s1 : ∑ x, ‖k (x - b)‖ ^ 3 = cub k := by
    simp only [sub_eq_add_neg]
    exact sum_shift (fun x => ‖k x‖ ^ 3) (-b)
  have s2 : ∑ x, ‖u (x - b + a)‖ ^ 3 = cub u := by
    simp only [sub_eq_add_neg, add_assoc]
    exact sum_shift (fun x => ‖u x‖ ^ 3) (-b + a)
  calc |ip v (tauInv V b (tau W a u) - tau W a (tauInv V b u))|
      ≤ ∑ x, |inner ℝ (v x) ((tauInv V b (tau W a u) - tau W a (tauInv V b u)) x)| :=
        abs_sum_le_sum_abs _ _
    _ ≤ ∑ x, 2 / 3 * (‖v x‖ ^ 3 + ‖k (x - b)‖ ^ 3 + ‖u (x - b + a)‖ ^ 3) := by
        refine sum_le_sum fun x _ => ?_
        have h1 := abs_real_inner_le_norm (v x)
          ((tauInv V b (tau W a u) - tau W a (tauInv V b u)) x)
        have h2 := mul_le_mul_of_nonneg_left (pt x) (norm_nonneg (v x))
        have h3 := amgm_cube (norm_nonneg (v x)) (norm_nonneg (k (x - b)))
          (norm_nonneg (u (x - b + a)))
        nlinarith
    _ = 2 / 3 * (cub v + cub k + cub u) := by
        rw [← mul_sum, sum_add_distrib, sum_add_distrib, s1, s2]; rfl

/-- The curvature of two fields, up to a sign: the norm of `k` is the norm of the imaginary part of the
plaquette. -/
def IsCurv (W V : G → ℍ[ℝ]) (a b : G) (k : G → ℍ[ℝ]) : Prop :=
  ∀ y, ‖k y‖ = ‖(W y * V (y + a) * star (W (y + b)) * star (V y)).im‖

/-- **One cube.** The fields `U V W` belong to the directions `i < j < k` with the steps `a b c`. The
functions `A B C` are the curvatures of the planes `jk`, `ik`, `ij`. -/
lemma triple {U V W : G → ℍ[ℝ]} (hU : ∀ x, ‖U x‖ = 1) (hV : ∀ x, ‖V x‖ = 1) (hW : ∀ x, ‖W x‖ = 1)
    (a b c : G) {A B C : G → ℍ[ℝ]} (hA : IsCurv V W b c A) (hB : IsCurv U W a c B)
    (hC : IsCurv U V a b C) :
    nsq (nab U a A) + nsq (nab V b B) + nsq (nab W c C) ≤
      nsq (nab U a A - nab V b B + nab W c C) +
      2 * (ip (nabInv U a B) (nabInv V b A) - ip (nabInv U a C) (nabInv W c A) +
        ip (nabInv V b C) (nabInv W c B)) + 4 * (cub A + cub B + cub C) := by
  have c1 := cross (W := U) (V := V) a b A B
  have c2 := cross (W := U) (V := W) a c A C
  have c3 := cross (W := V) (V := W) b c B C
  have b1 := commutator_bound hU hV a b hC A B
  have b2 := commutator_bound hU hW a c hB A C
  have b3 := commutator_bound hV hW b c hA B C
  rw [← c1] at b1
  rw [← c2] at b2
  rw [← c3] at b3
  have d1 := (abs_le.1 b1).2
  have d2 := (abs_le.1 b2).1
  have d3 := (abs_le.1 b3).2
  have e : nsq (nab U a A - nab V b B + nab W c C) =
      nsq (nab U a A) + nsq (nab V b B) + nsq (nab W c C) -
        2 * ip (nab U a A) (nab V b B) + 2 * ip (nab U a A) (nab W c C) -
        2 * ip (nab V b B) (nab W c C) := by
    simp only [← ip_self, ip_add_left, ip_add_right, ip_sub_left, ip_sub_right]
    rw [ip_comm (nab V b B) (nab U a A), ip_comm (nab W c C) (nab U a A),
      ip_comm (nab W c C) (nab V b B)]
    ring
  rw [e]
  linarith

/-- If the divergence `± ∇₁* f ± ∇₂* g ± ∇₃* h` is zero, then its square is zero. The signs of the three
terms are `1, s, t`. -/
lemma div_zero {U V W : G → ℍ[ℝ]} (hU : ∀ x, ‖U x‖ = 1) (hV : ∀ x, ‖V x‖ = 1)
    (hW : ∀ x, ‖W x‖ = 1) (a b c : G) {f g h : G → ℍ[ℝ]} :
    (nabInv U a f + nabInv V b g + nabInv W c h = 0 →
      nsq (nab U a f) + nsq (nab V b g) + nsq (nab W c h) + 2 * (ip (nabInv U a f) (nabInv V b g) +
        ip (nabInv U a f) (nabInv W c h) + ip (nabInv V b g) (nabInv W c h)) = 0) ∧
    (nabInv U a f + nabInv V b g - nabInv W c h = 0 →
      nsq (nab U a f) + nsq (nab V b g) + nsq (nab W c h) + 2 * (ip (nabInv U a f) (nabInv V b g) -
        ip (nabInv U a f) (nabInv W c h) - ip (nabInv V b g) (nabInv W c h)) = 0) ∧
    (nabInv U a f - nabInv V b g - nabInv W c h = 0 →
      nsq (nab U a f) + nsq (nab V b g) + nsq (nab W c h) + 2 * (-ip (nabInv U a f) (nabInv V b g) -
        ip (nabInv U a f) (nabInv W c h) + ip (nabInv V b g) (nabInv W c h)) = 0) := by
  have z : ip (0 : G → ℍ[ℝ]) 0 = 0 := by simp [ip]
  refine ⟨fun hz => ?_, fun hz => ?_, fun hz => ?_⟩ <;>
  · have key := z
    nth_rw 1 [← hz] at key
    rw [← hz] at key
    simp only [ip_add_left, ip_add_right, ip_sub_left, ip_sub_right] at key
    rw [ip_comm (nabInv V b g) (nabInv U a f), ip_comm (nabInv W c h) (nabInv U a f),
      ip_comm (nabInv W c h) (nabInv V b g), ip_self, ip_self, ip_self, nsq_nabInv hU,
      nsq_nabInv hV, nsq_nabInv hW] at key
    linarith

end Vide
