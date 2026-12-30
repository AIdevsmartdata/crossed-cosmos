import NuitSignATVCore
import NuitSignATVSpectre
import NuitSignATVMesure
import NuitSignAProba

/-! The budget for the physical SU(2) transfer, including the case
where the vacuum vector was chosen with the negative sign. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Telegraph.TV
open MeasureTheory Markov Area.Wilson TwistedSlab Detect
open scoped InnerProductSpace
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192

variable {X : Type} [MeasurableSpace X] {ν : Measure X}

private lemma quad_sum (u : Observable X) {ψ : Lp ℝ 2 ν} (hψ : ‖ψ‖ = 1)
    (v : Lp ℝ 2 ν) (q : ℝ) :
    (∑ y, ⟪v - (q * val y) • ψ,pick (u.act ν) y (v - (q * val y) • ψ)⟫_ℝ) =
    ‖v - q • u.act ν ψ‖^2 + q^2*(1 - ‖u.act ν ψ‖^2) := by
  rw [Fintype.sum_bool,norm_sub_sq_real]
  simp only [pick,val,Bool.false_eq_true,if_false,if_true,map_sub,map_smul,
    inner_add_right,inner_sub_left,inner_sub_right,real_inner_smul_right,
    real_inner_smul_left,real_inner_self_eq_norm_sq,hψ,norm_smul,
    u.flip ψ v,real_inner_comm ψ v]
  simp only [Real.norm_eq_abs,mul_pow,sq_abs]
  ring

private lemma abs_le_image (A : Lp ℝ 2 ν →L[ℝ] Lp ℝ 2 ν)
    (ha : ∀ {w}, (∀ᵐ x ∂ν, 0 ≤ (w : Lp ℝ 2 ν) x) → ∀ᵐ x ∂ν, 0 ≤ A w x)
    (z : Lp ℝ 2 ν) :
    ∀ᵐ x ∂ν, modulus (A z) x ≤ A (modulus z) x := by
  have hp : ∀ᵐ x ∂ν, 0 ≤ (modulus z + z) x := by
    filter_upwards [modulus_ae z,Lp.coeFn_add (modulus z) z] with x h1 h2
    rw [h2,Pi.add_apply,h1]
    linarith only [neg_le_abs (z x)]
  have hm : ∀ᵐ x ∂ν, 0 ≤ (modulus z - z) x := by
    filter_upwards [modulus_ae z,Lp.coeFn_sub (modulus z) z] with x h1 h2
    rw [h2,Pi.sub_apply,h1]
    exact sub_nonneg.mpr (le_abs_self _)
  have hp' := ha hp
  have hm' := ha hm
  rw [map_add] at hp'
  rw [map_sub] at hm'
  filter_upwards [hp',hm',modulus_ae (A z),Lp.coeFn_add (A (modulus z)) (A z),
    Lp.coeFn_sub (A (modulus z)) (A z)] with x he hf hg hh hi
  rw [hh,Pi.add_apply] at he
  rw [hi,Pi.sub_apply] at hf
  rw [hg,abs_le]
  constructor <;> linarith

variable {N M : ℕ} [NeZero N] [NeZero M] {β : ℝ} {S : Sectors}
  {ψ φ : Lp ℝ 2 (μ N M)} {u : Observable (Slice N M)}

lemma uniform (h : Detected β S N M ψ φ u) (x : Bool) :
    ⟪ψ,pick (u.act (μ N M)) x ψ⟫_ℝ = 1/2 := by
  have he := (eigen_plain β (S.even.top_pos M (NeZero.pos M))
    (by norm_num : (1:ℝ)*1 = 1) h.even.2.1).2
  have hz : ⟪ψ,u.act (μ N M) ψ⟫_ℝ = 0 := by
    refine orthogonal_slice he ?_
    have hr := u.act_ae ψ
    filter_upwards [hr,T_measure.quasiMeasurePreserving.ae hr,he] with X hr₁ hr₂ hx
    change u.act (μ N M) ψ (T X) = u.val (T X) * ψ (T X) at hr₂
    rw [hr₁,hr₂,h.parity,hx]
    ring
  rw [pick,real_inner_smul_right,inner_add_right,real_inner_smul_right,
    real_inner_self_eq_norm_sq,h.even.1,hz]
  ring

lemma stationary (h : transfer β S N M ψ = ψ) (n : ℕ) (v : Lp ℝ 2 (μ N M)) :
    ⟪ψ,(transfer β S N M ^ n) v⟫_ℝ = ⟪ψ,v⟫_ℝ := by
  have he : transfer β S N M ψ = (1:ℝ) • ψ := by rwa [one_smul]
  rw [coord (symmetric β S) he, one_pow, one_mul]

lemma carry (h : Detected β S N M ψ φ u) (n : ℕ) (x : Bool)
    (v : Lp ℝ 2 (μ N M)) :
    ∑ y, fee u ψ y ((transfer β S N M ^ n) (pick (u.act (μ N M)) x v)) ≤ fee u ψ x v := by
  have hs : transfer β S N M (modulus ψ) = modulus ψ := by
    rcases h.modulus_eq with he|he <;> simp only [he,map_neg,h.transfer_even]
  unfold fee
  rw [← inner_sum,sum_pick]
  refine (inner_le ψ (abs_le_image _ (fun hf => transfer_pow_positive β S n hf)
    (pick (u.act (μ N M)) x v))).trans_eq ?_
  rw [stationary hs,pick_abs]

def radius (N : ℕ) (d : ℝ) : ℝ := Real.sqrt (d^2 + 2*N*d)

theorem local_step (hb : 0 < β) (hw : WilsonTraces N β S)
    (h : Detected β S N M ψ φ u) (n : ℕ) (q : ℝ)
    (hq : q ∈ Set.Icc (0:ℝ) 1) (hn : |factor (S.gap M) n - q| ≤ S.gap M) :
    ∑ y, fee u ψ y ((transfer β S N M ^ n) (u.act (μ N M) ψ) - (q * val y) • ψ)
      ≤ radius N (S.gap M) := by
  let v := u.act (μ N M) ψ
  let z := (transfer β S N M ^ n) v
  have h₁ := fee_sq u ψ h.even.1 (fun y => z - (q * val y) • ψ)
  rw [quad_sum u h.even.1] at h₁
  have hv : ‖v‖ ≤ 1 := (u.norm_act _).trans h.even.1.le
  have h₂ := variance (symmetric β S) h.odd.1 h.transfer_odd hq hn (actual hb hw n hq) v hv
  refine Real.le_sqrt_of_sq_le ((h₁.trans h₂).trans ?_)
  exact add_le_add le_rfl (by unfold v; linarith only [h.overlap])

theorem budget (hb : 0 < β) (hw : WilsonTraces N β S)
    (h : Detected β S N M ψ φ u) :
    Budget (transfer β S N M) (u.act (μ N M)) ψ (S.gap M)
      (radius N (S.gap M)) (fee u ψ) := by
  refine ⟨?_,stationary h.transfer_even,uniform h,h.even.1,fee_bound u ψ,fee_zero u ψ,
    fee_tri u ψ,fee_scale u ψ,carry h,local_step hb hw h⟩
  intro n
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ']
    change transfer β S N M ((transfer β S N M^n) ψ) = ψ
    rw [ih,h.transfer_even]

#print axioms local_step
#print axioms budget
end Tension.Telegraph.TV
