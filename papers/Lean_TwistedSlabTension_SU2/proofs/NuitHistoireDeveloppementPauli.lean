/- Adapted from YM.Copies.L7.DeveloppementPauli for the pair of last periods (m*b, m*b) and (m*b, 3*m*b).
   Shared L7 source notices and licences apply. -/
import YM.Copies.L7.DeveloppementCarte
import NuitHistoireChampCarte

/-!
The corner lies at zero. After translation by offsetT, conjugation by the Pauli background acts by the signs in signT. Central factors in the lift disappear in the adjoint representation.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Carre.Dev
open YM.Copies.L7.Dev

open YM.Lattice YM.Wilson YM.RG
open scoped Matrix.Norms.Frobenius Quaternion
open PlanLean2 hiding Site
open ChartRepresentation

theorem adjoint_central (z : ℤ) (c : S.Color) : S.adjoint (el z) c = c := by
  apply S.colorMat_injective
  rw [S.mat_adjoint,Gauge.conjugate]
  unfold el
  split
  · rw [mat_negOne,star_neg,star_one,neg_one_mul,mul_neg_one,neg_neg]
  · rw [S.mat_one,star_one,one_mul,mul_one]

theorem adjoint_colour (u : ChartGroup) (v w : ChartVec)
    (hu : (u : ℍ[ℝ]) * imVec v * star (u : ℍ[ℝ]) = imVec w) :
    S.adjoint (su u) (colour v) = colour w := by
  apply S.colorMat_injective
  rw [S.mat_adjoint,Gauge.conjugate,colour_mat,colour_mat,← hu,mat_mul,mat_mul,mat_star]
  rfl

variable {T : Box} {b m : ℕ} [∀ i, NeZero (side T b m i)]

theorem magnetic_background (x : SiteT T b m) (i : Dir) :
    background (side T b m) (offsetT T b m x,i) = su (magneticT T b m (x,i)) := by
  fin_cases i <;> simp [background,vacuum,magneticT,offsetT_corner,quatI,quatJ,magneticIT,magneticJT,
    apply_ite] <;> split <;> simp_all

theorem matrixT_magnetic :
    matrixT (magneticT T b m) = background (side T b m) := by
  funext e
  rcases e with ⟨y,i⟩
  obtain ⟨x,rfl⟩ := (offsetT T b m).surjective y
  rw [magnetic_background,matrixT_apply]
  rfl

omit [∀ i, NeZero (side T b m i)] in
theorem magnetic_colour (x : SiteT T b m) (i : Dir) (v : ChartVec) :
    S.adjoint (su (magneticT T b m (x,i))) (colour v) =
      colour (WithLp.toLp 2 (fun a => signT i x a * v a)) := by
  apply adjoint_colour
  by_cases h : (x i).val + 1 = side T b m i
  · by_cases hi : i = 0 ∨ i = 1
    · rcases hi with rfl | rfl <;> ext <;>
        norm_num [magneticT,h,magneticIT,magneticJT,imVec,signT,halfShift,
          show (2 : Colour) ≠ 0 by decide, show (2 : Colour) ≠ 1 by decide]
    push Not at hi
    have hh (c : Colour) : halfShift c i = 0 := by
      fin_cases i <;> first | rfl | exact False.elim (hi.1 rfl) | exact False.elim (hi.2 rfl)
    ext <;> simp [magneticT,hi.1,hi.2,imVec,signT,hh]
  · ext <;> simp [magneticT,h,imVec,signT]

theorem background_adjoint (T : Box) (b m : ℕ) [∀ i, NeZero (side T b m i)]
    (z : Cover) (i : Dir) (v : ChartVec) :
    S.adjoint (YM.Copies.L7.Dev.twist (side T b m) (z + step i)) (colour v) =
      S.adjoint (YM.Copies.L7.Dev.twist (side T b m) z)
        (colour (WithLp.toLp 2 (fun a =>
          signT i ((offsetT T b m).symm (modulo (side T b m) z)) a * v a))) := by
  rw [YM.Copies.L7.Dev.twist,frame_step pauli,S.adjoint_mul,relief,S.adjoint_mul,adjoint_central]
  change S.adjoint (YM.Copies.L7.Dev.twist (side T b m) z)
    (S.adjoint (background (side T b m) (modulo (side T b m) z,i)) (colour v)) = _
  obtain ⟨x,hx⟩ := (offsetT T b m).surjective (modulo (side T b m) z)
  rw [← hx,Equiv.symm_apply_apply,magnetic_background,magnetic_colour]
  rfl

#print axioms background_adjoint
end YM.Copies.L7.Carre.Dev
