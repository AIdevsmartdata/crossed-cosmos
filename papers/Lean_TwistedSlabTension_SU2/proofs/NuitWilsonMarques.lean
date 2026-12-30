import NuitDisqueBoite
import Sectors

/-! Marked observables on Wilson rectangles. The reading is fixed before
either length changes. All products use the same insertion at reflected sites. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory PlanLean2 YM.Copies Tension TwistedSlab Filter
set_option maxHeartbeats 1300000

variable {N M t k : ℕ} {β B : ℝ} {S : Sectors}

def insertion {L : Shape} [∀ i, NeZero (L i)] (β : ℝ) (f : View N k → ℝ)
    (i : Tile) (U : Field L k) : ℝ :=
  stack β (tileCenter N L i) U * f (project N i U) - 1

def marked (β : ℝ) (f : View N k → ℝ) (E : Mark) (M t : ℕ) : ℝ :=
  if h : 0 < N ∧ 0 < M ∧ 0 < t then
    letI := sides_pos h.1 h.2.1 h.2.2
    (∫ U, prodOn (insertion β f) E U ∂law (sides N M t) β k) *
      boxZ β N false M t ^ k
  else 0

lemma raw (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) (f : View N k → ℝ)
    (E : Mark) (β : ℝ) :
    letI := sides_pos hN hM ht
    marked β f E M t =
    ∫ U, density β false U * prodOn (insertion β f) E U ∂du (sides N M t) k := by
  letI := sides_pos hN hM ht
  rw [marked,dif_pos ⟨hN,hM,ht⟩]
  rw [normalized_integral,partition_eq β hN hM ht]
  have h := pow_pos (boxZ_pos β hN hM ht false) k
  field_simp

lemma norm_square (hN : 0 < N) (β : ℝ) (f : View N k → ℝ) (S : Sectors)
    (hs : WilsonTraces N β S) :
    letI := sides_pos hN hN hN
    marked β f Finset.univ N N =
      (trial (Square N) β k).four f * S.Z N N ^ k := by
  rw [marked,dif_pos ⟨hN,hN,hN⟩, (hs N N hN hN).1]
  rfl

lemma cost (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) (f : View N k → ℝ)
    (hm : Measurable f) (hcap : ∀ x, 0 ≤ f x ∧ f x ≤ B)
    (hs : WilsonTraces N β S) :
    1 + marked β f {0} M t / S.Z M t ^ k ≤ B * S.R M t ^ k := by
  let L := sides N M t
  letI : ∀ i, NeZero (L i) := sides_pos hN hM ht
  let p := tileCenter N L 0
  let ν := law L β k
  let w : Field L k → ℝ := stack β p
  let g : Field L k → ℝ := fun U => w U * f (project N 0 U)
  have hg : Integrable g ν := by
    have H := project_product_int β N {0} hm hcap ν
    have hg' : g = prodOn (fun i (U : Field L k) =>
        stack β (tileCenter N L i) U * f (project N i U)) {0} := by
      funext U
      rw [prodOn,Finset.prod_singleton]
    rw [hg']
    exact H
  have hw : Integrable w ν :=
    (stack_cont β p).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hz : boxZ β N false M t = S.Z M t := (hs M t hM ht).1
  have hzp := pow_pos (boxZ_pos β hN hM ht false) k
  have hr : S.R M t = boxZ β N true M t / boxZ β N false M t := by
    rw [hz,(hs M t hM ht).2]; rfl
  have hi : marked β f {0} M t =
      (∫ U, g U - 1 ∂ν) * (boxZ β N false M t)^k := by
    rw [marked, dif_pos ⟨hN,hM,ht⟩]
    simp only [prodOn,Finset.prod_singleton]
    rfl
  have hw' : ∫ U, w U ∂ν = (boxZ β N true M t / boxZ β N false M t)^k :=
    stack_mean β hN hM ht p k
  rw [hi, ← hz, mul_div_cancel_right₀ _ hzp.ne',hr,← hw',
    integral_sub hg (integrable_const _),integral_const,probReal_univ,one_smul,
    add_sub_cancel,← integral_const_mul]
  exact integral_mono hg (hw.const_mul B) (fun U => by
    change w U * f (project N 0 U) ≤ B * w U
    rw [mul_comm B]
    exact mul_le_mul_of_nonneg_left (hcap _).2 (stack_pos _ _ _).le)

#print axioms cost
#print axioms norm_square
end Disk.Wilson
