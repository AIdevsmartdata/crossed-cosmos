import NuitSignATransfert
import NuitSignDWalk

/-! Spectral positivity of the actual transfer with the short twist.
Every power minus q times the identity is a contraction for 0 ≤ q ≤ 1. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.TV
open MeasureTheory Area.Wilson TwistedSlab Detect
open scoped InnerProductSpace
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  {P : E →L[ℝ] E} {φ : E} {q l d : ℝ} {n : ℕ}

lemma coord (hs : P.IsSymmetric) (he : P φ = l • φ) (n : ℕ) (v : E) :
    ⟪φ,(P^n) v⟫_ℝ = l^n * ⟪φ,v⟫_ℝ := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ']
    change ⟪φ,P ((P^n) v)⟫_ℝ = _
    have hsym : ⟪φ,P ((P^n) v)⟫_ℝ = ⟪P φ,(P^n) v⟫_ℝ := (hs _ _).symm
    rw [hsym,he,real_inner_smul_left,ih,pow_succ',mul_assoc]

lemma shifted {I : Type} (b : HilbertBasis I ℝ E) (hs : P.IsSymmetric)
    (hc : ∀ z, ‖P z‖ ≤ ‖z‖) {l : I → ℝ} (hl : ∀ i, 0 ≤ l i)
    (he : ∀ i, P (b i) = l i • b i) (n : ℕ) (hq : q ∈ Set.Icc (0:ℝ) 1) (v : E) :
    ‖(P^n) v - q • v‖^2 ≤ ‖v‖^2 := by
  have h (i : I) : ⟪b i,(P^n) v - q • v⟫_ℝ^2 ≤ ⟪b i,v⟫_ℝ^2 := by
    have hu := hc (b i)
    rw [he i,norm_smul,Real.norm_eq_abs,abs_of_nonneg (hl i),b.orthonormal.1 i,mul_one] at hu
    have h₀ := pow_nonneg (hl i) n
    have h₁ := pow_le_one₀ (hl i) hu (n:=n)
    have hq' : |l i ^ n - q| ≤ 1 := abs_le.mpr
      ⟨by linarith only [h₀,hq.2],by linarith only [h₁,hq.1]⟩
    rw [inner_sub_right,coord hs (he i),real_inner_smul_right,← sub_mul,mul_pow]
    refine mul_le_of_le_one_left (sq_nonneg _) ?_
    simpa only [sq_abs,one_pow] using pow_le_pow_left₀ (abs_nonneg _) hq' 2
  have hu := hasSum_le h (Mercer.parseval b _) (Mercer.parseval b _)
  rw [real_inner_self_eq_norm_sq,real_inner_self_eq_norm_sq] at hu
  exact hu

lemma variance (hs : P.IsSymmetric) (hφ : ‖φ‖ = 1) (he : P φ = Real.exp (-d) • φ)
    (hq : q ∈ Set.Icc (0:ℝ) 1) (hn : |factor d n - q| ≤ d)
    (h : ∀ z, ‖(P^n) z - q • z‖^2 ≤ ‖z‖^2)
    (v : E) (hv : ‖v‖ ≤ 1) :
    ‖(P^n) v - q • v‖^2 + q^2 * (1-‖v‖^2) ≤ d^2 + (1-⟪φ,v⟫_ℝ^2) := by
  let a := ⟪φ,v⟫_ℝ
  let e := factor d n - q
  let z := (P^n) v - q • v
  have h₁ : ⟪φ,z⟫_ℝ = e * a := by
    unfold z; rw [inner_sub_right,coord hs he,real_inner_smul_right]
    change Real.exp (-d) ^ n * a - q * a = (factor d n - q) * a
    rw [factor,mul_comm (-d),Real.exp_nat_mul]; ring
  have h₂ : (P^n) (v - a • φ) - q • (v - a • φ) = z - (a*e) • φ := by
    simp only [map_sub,map_smul,power_mode P φ d he,z,e]
    module
  have hx := h (v - a • φ)
  rw [h₂,norm_sub_sq_real z ((a*e) • φ),norm_sub_sq_real v (a • φ),
    real_inner_smul_right,real_inner_smul_right,real_inner_comm φ z,h₁,
    real_inner_comm φ v,norm_smul,norm_smul,hφ,Real.norm_eq_abs,
    Real.norm_eq_abs,mul_one,mul_one,sq_abs,sq_abs] at hx
  have ha : a^2 ≤ 1 := by
    have hi := abs_real_inner_le_norm φ v
    rw [hφ,one_mul] at hi
    simpa only [sq_abs,one_pow] using pow_le_pow_left₀ (abs_nonneg _) (hi.trans hv) 2
  have hd : e^2 ≤ d^2 := by
    simpa only [sq_abs] using pow_le_pow_left₀ (abs_nonneg _) hn 2
  have hc := (mul_le_of_le_one_right (sq_nonneg e) ha).trans hd
  have hh : q^2 * (1-‖v‖^2) ≤ (1-‖v‖^2) :=
    mul_le_of_le_one_left (sub_nonneg.mpr (pow_le_one₀ (norm_nonneg _) hv)) (pow_le_one₀ hq.1 hq.2)
  change ‖z‖^2 + _ ≤ d^2 + (1-a^2)
  change ‖z‖^2 - 2 * ((a * e) * (e * a)) + (a * e)^2 ≤ ‖v‖^2 - 2 * (a*a) + a^2 at hx
  linarith only [hx,hc,hh]

variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}

lemma symmetric (β : ℝ) (S : Sectors) : (transfer β S N M).IsSymmetric := by
  intro v w
  change ⟪(S.even.top M)⁻¹ • bare β N M v,w⟫_ℝ = ⟪v,(S.even.top M)⁻¹ • bare β N M w⟫_ℝ
  rw [real_inner_smul_left,real_inner_smul_right]
  exact congrArg ((S.even.top M)⁻¹ * ·) (bare_sym β N M v w)

theorem actual (hb : 0 < β) (hw : WilsonTraces N β S)
    (n : ℕ) (hq : q ∈ Set.Icc (0:ℝ) 1) (v : Lp ℝ 2 (μ N M)) :
    ‖(transfer β S N M ^ n) v - q • v‖^2 ≤ ‖v‖^2 := by
  obtain ⟨I,b,l,hl,he,_⟩ := Mercer.spectrum (μ N M) (plain_cont β) (plain_sym β)
    (YM.Copies.noyau_nnKernel hb.le wall)
  have hc (z : Lp ℝ 2 (μ N M)) : ‖transfer β S N M z‖ ≤ ‖z‖ :=
    ((transfer β S N M).le_opNorm z).trans (mul_le_of_le_one_left
      (norm_nonneg z) (transfer_norm hb hw))
  have hp := S.even.top_pos M (NeZero.pos M)
  apply shifted b (symmetric β S) hc
    (l:=fun i => (S.even.top M)⁻¹ * l i)
    (fun i => mul_nonneg (inv_nonneg.mpr hp.le) (hl i)) _ n hq v
  intro i
  rw [transfer,smul_apply,bare_eigen (he i),smul_smul]

#print axioms actual
#print axioms variance
end Tension.Telegraph.TV
