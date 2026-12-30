import NuitDisqueQuaternion
import YM.Copies.L7.Vide.Vides

/-!
Quantitative simultaneous conjugacy of an almost anticommuting pair.
The average of two almost commuting involutions has trace four, so
one of the four standard basis vectors has image of norm at least one.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion Vide
set_option maxHeartbeats 900000
set_option maxRecDepth 8192
variable {p q : ℍ[ℝ]} {δ : ℝ}

lemma sq_err (hp : ‖p‖ = 1) (hq : ‖q‖ = 1)
    (h : ‖p*q+q*p‖ ≤ δ) : ‖p*p+1‖ ≤ δ := by
  have he : ‖p+q*p*star q‖ ≤ δ := by
    have hu : p+q*p*star q = (p*q+q*p)*star q := by
      rw [add_mul,mul_assoc p,mul_star_of_unit hq,mul_one]
    rw [hu,norm_mul,norm_star,hq,mul_one]
    exact h
  have hr := (Vide.abs_re_le _).trans he
  rw [Quaternion.re_add,re_conj hq,← two_mul] at hr
  have hz : p*p+1 = p * ((2*p.re:ℝ) : ℍ[ℝ]) := by
    have hu : ((2*p.re:ℝ) : ℍ[ℝ]) = p + star p := by ext <;> simp [two_mul]
    rw [hu,mul_add,mul_star_of_unit hp]
  rw [hz,norm_mul,hp,one_mul,Quaternion.norm_coe,Real.norm_eq_abs]
  exact hr

def op (i p : ℍ[ℝ]) : Module.End ℝ ℍ[ℝ] where
  toFun X := -(i * X * p)
  map_add' X Y := by simp [mul_add,add_mul,add_comm]
  map_smul' t X := by simp

lemma op_isometry {i : ℍ[ℝ]} (hi : ‖i‖ = 1) (hp : ‖p‖ = 1) (X : ℍ[ℝ]) :
    ‖op i p X‖ = ‖X‖ := by
  change ‖-(i*X*p)‖ = _
  rw [norm_neg,norm_mul,norm_mul,hi,hp,mul_one,one_mul]

lemma op_sq {i : ℍ[ℝ]} (hii : i*i = -1) (h : ‖p*p+1‖ ≤ δ) (X : ℍ[ℝ]) :
    ‖op i p (op i p X) - X‖ ≤ ‖X‖ * δ := by
  have he : op i p (op i p X) - X = -(X * (p*p+1)) := by
    change -(i * -(i * X * p) * p) - X = _
    rw [mul_neg,neg_mul,neg_neg,← mul_assoc,← mul_assoc,hii]
    noncomm_ring
  rw [he,norm_neg,norm_mul]
  exact mul_le_mul_of_nonneg_left h (norm_nonneg _)

lemma op_comm (h : ‖p*q+q*p‖ ≤ δ) (X : ℍ[ℝ]) :
    ‖op qJ q (op qI p X) - op qI p (op qJ q X)‖ ≤ ‖X‖ * δ := by
  have he : op qJ q (op qI p X) - op qI p (op qJ q X) = -((qI*qJ)*X*(p*q+q*p)) := by
    change -(qJ * -(qI * X * p) * q) - -(qI * -(qJ * X * q) * p) = _
    rw [mul_neg,neg_mul,neg_neg,← mul_assoc,← mul_assoc,qJI,← qIJ]
    noncomm_ring
  rw [he,norm_neg,norm_mul,norm_mul,norm_mul,norm_qI,norm_qJ,one_mul,one_mul]
  exact mul_le_mul_of_nonneg_left h (norm_nonneg _)

def avg (p q X : ℍ[ℝ]) := X + op qJ q X + op qI p (X + op qJ q X)

lemma large (p q : ℍ[ℝ]) : ∃ X : ℍ[ℝ], ‖X‖ = 1 ∧ 1 ≤ ‖avg p q X‖ := by
  by_contra! h
  have h₀ := h 1 norm_one
  have h₁ := h qI norm_qI
  have h₂ := h qJ norm_qJ
  have h₃ := h qK (by rw [← qIJ,norm_mul,norm_qI,norm_qJ,mul_one])
  have ht : (avg p q 1).re + (avg p q qI).imI + (avg p q qJ).imJ +
      (avg p q qK).imK = 4 := by
    simp [avg,op,qI,qJ,qK]
    ring
  have hcoord (x : ℍ[ℝ]) (hx : ‖x‖ < 1) :
      x.re < 1 ∧ x.imI < 1 ∧ x.imJ < 1 ∧ x.imK < 1 := by
    have he := norm_decomp x
    have hh := pow_lt_pow_left₀ hx (norm_nonneg x) (show (2:ℕ) ≠ 0 by decide)
    refine ⟨?_,?_,?_,?_⟩ <;> nlinarith only [he,hh,sq_nonneg x.re,sq_nonneg x.imI,
      sq_nonneg x.imJ,sq_nonneg x.imK]
  linarith only [ht,(hcoord _ h₀).1,(hcoord _ h₁).2.1,(hcoord _ h₂).2.2.1,
    (hcoord _ h₃).2.2.2]
end Disk.Quat.Frame

namespace Disk.Quat.Frame
open Quaternion Vide
set_option maxHeartbeats 900000
set_option maxRecDepth 8192
variable {p q : ℍ[ℝ]} {δ : ℝ}

lemma mov_i (hp : ‖p‖ = 1) (hq : ‖q‖ = 1) (h : ‖p*q+q*p‖ ≤ δ)
    {X : ℍ[ℝ]} (hx : ‖X‖ = 1) : ‖op qI p (avg p q X) - avg p q X‖ ≤ 2*δ := by
  let Y := X + op qJ q X
  have hy : ‖Y‖ ≤ 2 := by
    refine (norm_add_le _ _).trans ?_
    rw [op_isometry norm_qJ hq,hx]
    norm_num
  change ‖op qI p (Y + op qI p Y) - (Y + op qI p Y)‖ ≤ _
  rw [map_add,add_comm Y,add_sub_add_left_eq_sub]
  exact (op_sq qII (sq_err hp hq h) Y).trans
    (mul_le_mul_of_nonneg_right hy ((norm_nonneg _).trans h))

lemma mov_j (hp : ‖p‖ = 1) (hq : ‖q‖ = 1) (h : ‖p*q+q*p‖ ≤ δ)
    {X : ℍ[ℝ]} (hx : ‖X‖ = 1) : ‖op qJ q (avg p q X) - avg p q X‖ ≤ 4*δ := by
  let Y := X + op qJ q X
  let A := op qI p
  let B := op qJ q
  have hy : ‖Y‖ ≤ 2 := by
    refine (norm_add_le _ _).trans ?_
    rw [op_isometry norm_qJ hq,hx]
    norm_num
  have hby : ‖B Y - Y‖ ≤ δ := by
    change ‖B (X+B X) - (X+B X)‖ ≤ _
    rw [map_add,add_comm X,add_sub_add_left_eq_sub]
    simpa only [hx,one_mul] using op_sq qJJ (sq_err hq hp (by rwa [add_comm])) X
  have hu : ‖B (A Y) - A (B Y)‖ ≤ 2*δ := (op_comm h Y).trans
    (mul_le_mul_of_nonneg_right hy ((norm_nonneg _).trans h))
  have he : B (Y + A Y) - (Y + A Y) =
      (B (A Y) - A (B Y)) + ((B Y - Y) + A (B Y - Y)) := by
    rw [map_add,map_sub]
    abel
  change ‖B (Y + A Y) - (Y + A Y)‖ ≤ _
  rw [he]
  have hw : ‖A (B Y - Y)‖ ≤ δ := (op_isometry norm_qI hp _).le.trans hby
  exact (norm_add_le _ _).trans ((add_le_add hu ((norm_add_le _ _).trans
    (add_le_add hby hw))).trans (by linarith))

lemma strip {i X : ℍ[ℝ]} (hi : ‖i‖ = 1) (hii : i*i = -1) (hx : 1 ≤ ‖X‖)
    (h : ‖op i p X - X‖ ≤ δ) : ‖(unit X : ℍ[ℝ])*p - i*(unit X : ℍ[ℝ])‖ ≤ δ := by
  have he : i * (op i p X - X) = X*p - i*X := by
    change i * (-(i * X * p) - X) = _
    rw [mul_sub,mul_neg,← mul_assoc,← mul_assoc,hii]
    simp
  have ht : ‖X*p-i*X‖ ≤ δ := by rw [← he,norm_mul,hi,one_mul]; exact h
  have hf : X*p - i*X = ‖X‖ • ((unit X : ℍ[ℝ])*p - i*(unit X : ℍ[ℝ])) := by
    rw [smul_sub,← smul_mul_assoc,← mul_smul_comm,reconstruct]
  rw [hf,norm_smul,norm_norm] at ht
  exact (le_mul_of_one_le_left (norm_nonneg _) hx).trans ht

theorem near_conj (hp : ‖p‖ = 1) (hq : ‖q‖ = 1) (h : ‖p*q+q*p‖ ≤ δ) :
    ∃ H : U, ‖(H:ℍ[ℝ])*p - qI*(H:ℍ[ℝ])‖ ≤ 2*δ ∧
      ‖(H:ℍ[ℝ])*q - qJ*(H:ℍ[ℝ])‖ ≤ 4*δ := by
  obtain ⟨X,hx,he⟩ := large p q
  exact ⟨unit (avg p q X),strip norm_qI qII he (mov_i hp hq h hx),
    strip norm_qJ qJJ he (mov_j hp hq h hx)⟩

#print axioms near_conj
end Disk.Quat.Frame
