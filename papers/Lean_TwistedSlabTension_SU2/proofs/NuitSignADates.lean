import NuitSignADatesPas
import NuitSignDLaw

/-! The Wilson vacuum sign experiment, with each absolute observation
date rounded once. The leading mode comparison costs the same per word. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph
open Markov MeasureTheory Area.Wilson Detect
open scoped InnerProductSpace
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

namespace Dates

variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
variable {P U : E →L[ℝ] E} {ψ φ : E} {d η a : ℝ}

private lemma evolve (s : System P U ψ φ d η) (hd : 0 < d) (x : Bool)
    (ha : 0 ≤ a) {t b : ℝ} (ht : 0 ≤ t) (hb : b ∈ Set.Icc (0:ℝ) 1) :
    ‖(P ^ steps d a (a+t)) ((b/2) • (ψ + val x • φ)) -
      lift ψ φ (fun y => step t y x * b)‖ ≤ d/2 := by
  rw [evolve_ideal,map_smul,map_add,map_smul,vacuum_power s,power_mode P φ d s.next,
      ← smul_sub,add_sub_add_left_eq_sub,←smul_sub,←sub_smul,
      norm_smul,norm_smul,norm_smul,s.first,mul_one,
      Real.norm_eq_abs, Real.norm_eq_abs, Real.norm_eq_abs, abs_val,one_mul,
      abs_of_nonneg (div_nonneg hb.1 (by norm_num))]
  exact (mul_le_mul (by linarith only [hb.2] : b/2 ≤ 1/2)
    (price hd ha ht) (abs_nonneg _) (by norm_num)).trans (by linarith)

lemma cost (s : System P U ψ φ d η) (hd : 0 < d) (ha : 0 ≤ a)
    (ts : List ℝ) (ht : ∀ t ∈ ts, 0 ≤ t) (p : Path ts.length) :
    ‖vec P U ψ d a ts p - lift ψ φ (fun y => given ts y p)‖ ≤
      ts.length * ((η + d)/2) := by
  induction ts generalizing a with
  | nil => simp [vec,lift,given]
  | cons t ts ih =>
    obtain ⟨ht,hp⟩ := List.forall_mem_cons.mp ht
    let x := p 0
    let f := fun y => given ts y (tail p)
    have hf : ∀ y, f y ∈ Set.Icc (0:ℝ) 1 := sum_bound ts hp (tail p)
    have h₁ := (pick_lipschitz s x _ _).trans (ih (add_nonneg ha ht) hp (tail p))
    have h₂ := pick_lift s f x hf
    have h₃ := evolve s hd x ha ht (hf x)
    have h₄ := (norm_sub_le_norm_sub_add_norm_sub _ _ _).trans (add_le_add h₁ h₂)
    have hh := (cascade P s.transfer (steps d a (a+t)) _).trans h₄
    rw [map_sub] at hh
    rw [vec]
    conv_rhs => rw [List.length_cons,Nat.cast_succ]
    exact (norm_sub_le_norm_sub_add_norm_sub _ _ _).trans ((add_le_add hh h₃).trans
      (by linarith))

theorem approx (s : System P U ψ φ d η) (hd : 0 < d) (ha : 0 ≤ a)
    (ts : List ℝ) (ht : ∀ t ∈ ts, 0 ≤ t) (p : Path ts.length) :
    |weight P U ψ d a ts p - law ts p| ≤ (ts.length:ℝ) * ((η + d)/2) := by
  have hl := vacuum_lift s (fun y => given ts y p)
  rw [weight,law,←hl,←inner_sub_right]
  refine (abs_real_inner_le_norm _ _).trans ?_
  rw [s.vacuum,one_mul]
  exact cost s hd ha ts ht p

/-- Conversion from absolute dates to the delays used in the Markov law. -/
def delays : ℝ → List ℝ → List ℝ
  | _, [] => []
  | a, b :: bs => (b-a) :: delays b bs

lemma length_delays (a : ℝ) (bs : List ℝ) : (delays a bs).length = bs.length := by
  induction bs generalizing a with
  | nil => rfl
  | cons b bs ih => rw [delays,List.length_cons,ih,List.length_cons]

lemma delays_nonneg (a : ℝ) (bs : List ℝ) (h : (a::bs).Pairwise (· ≤ ·)) :
    ∀ t ∈ delays a bs, 0 ≤ t := by
  induction bs generalizing a with
  | nil => simp [delays]
  | cons b bs ih =>
    obtain ⟨hb,ht⟩ := List.pairwise_cons.mp h
    rw [delays,List.forall_mem_cons]
    exact ⟨sub_nonneg.mpr (hb _ List.mem_cons_self),ih b ht⟩

lemma vec_at (P U : E →L[ℝ] E) (ψ : E) (d a b : ℝ) (bs : List ℝ)
    (p : Path ((delays b bs).length+1)) :
    vec P U ψ d a (delays a (b::bs)) p =
      (P^steps d a b) (pick U (p 0) (vec P U ψ d b (delays b bs) (tail p))) := by
  change vec P U ψ d a ((b-a)::delays b bs) p = _
  rw [vec,add_sub_cancel]

theorem erase (P U : E →L[ℝ] E) (ψ : E) (hd : 0 < d) {b c : ℝ}
    (hab : a ≤ b) (hbc : b ≤ c) (bs : List ℝ) (p : Path ((delays c bs).length+1)) :
    ∑ y, vec P U ψ d a (delays a (b::c::bs)) (push y p) =
      vec P U ψ d a (delays a (c::bs)) p := by
  change ∑ y, vec P U ψ d a ((b-a)::(c-b)::delays c bs) (push y p) =
      vec P U ψ d a ((c-a)::delays c bs) p
  have h := marginal P U ψ hd a (sub_nonneg.mpr hab) (sub_nonneg.mpr hbc) (delays c bs) p
  rw [show (b-a)+(c-b)=c-a by ring] at h
  exact h

end Dates

variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}

/-- The sign and its two Wilson eigenvectors are fixed before all dates. -/
theorem Measured.absolute (h : Measured β N M S) (hg : 0 < S.gap M) :
    ∃ (ψ φ : Lp ℝ 2 (μ N M)) (u : Observable (Slice N M)),
      Detected β S N M ψ φ u ∧
      (∀ X, u.val X ∈ ({-1,0,1} : Set ℝ)) ∧
      (∀ᵐ X ∂μ N M, u.val X = Detect.phase (φ X * ψ X)) ∧
      weight ψ u 0 ≤ 2 * (N:ℝ) * S.gap M ∧
      weight ψ u (-1) = weight ψ u 1 ∧ weight ψ u 1 = (1 - weight ψ u 0)/2 ∧
      let d := S.gap M
      let P := transfer β S N M
      let U := u.act (μ N M)
      ∀ (a : ℝ), 0 ≤ a → ∀ (bs : List ℝ), (a::bs).Pairwise (· ≤ ·) →
        let ts := Dates.delays a bs
        (∑ p, Dates.weight P U ψ d a ts p) = 1 ∧
        (∀ p, 0 ≤ Dates.weight P U ψ d a ts p) ∧
        (∀ p, |Dates.weight P U ψ d a ts p - law ts p| ≤
          bs.length * ((loss N d + d)/2)) := by
  obtain ⟨ψ,φ,u,h,hu,hv,hz,he,hp,hs,_,_⟩ := h
  refine ⟨ψ,φ,u,h,hu,hv,hz,he,hp,fun a ha bs hb => ?_⟩
  refine ⟨Dates.normalized hs _ _, Dates.nonneg hg (fun ts p => h.path_nonneg ts p) a _,?_⟩
  intro p
  simpa only [Dates.length_delays] using
    Dates.approx hs hg ha (Dates.delays a bs) (Dates.delays_nonneg a bs hb) p

#print axioms Dates.erase
#print axioms Dates.approx
#print axioms Measured.absolute
end Tension.Telegraph
