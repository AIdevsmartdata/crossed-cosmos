import NuitCoupeDoublet
import NuitDisquePaireCube

/-! A bound for the full multiplicity in either parity at width pN.
It is uniform in the aspect ratio once the time length is at least 3N.
All powers come from the trace comparison at 3N and 9N. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Sectors
set_option maxHeartbeats 650000

variable {N p t : ℕ}

theorem Separated.uniform {T : Sector} (hs : Separated T N)
    (hn : 1 ≤ N) (hp : 9 ≤ p) (ht : 3*N ≤ t) :
    1 + T.r (p*N) t ≤ (2:ℝ)^p := by
  have h3 : 1 ≤ 3*N := by omega
  have h9 : 1 ≤ 9*N := by omega
  have hw : 9*N ≤ p*N := Nat.mul_le_mul_right _ hp
  have hm := h9.trans hw
  have hx := (hs (9*N) le_rfl).2 (3*N) (by omega)
  have he : Real.exp (-(1.51/(N:ℝ))*((3*N:ℕ):ℝ)) ≤ 1 :=
    Real.exp_le_one_iff.mpr (mul_nonpos_of_nonpos_of_nonneg
      (neg_nonpos.mpr (by positivity)) (by positivity))
  have hz : 1 + T.r (9*N) (3*N) ≤ 2 := by linarith only [hx,he]
  have h0 := T.r_nonneg h9 h3
  have hb : 1 + T.r (9*N) (3*N) ≥ 0 := by linarith only [h0]
  have hk := T.pair_transport (d := p) (M := p*N) h3 (by omega)
    (Nat.mul_le_mul_left p (show N ≤ 3*N by omega))
  rw [show 3*(3*N) = 9*N by omega] at hk
  have hq : (1 + T.r (p*N) (3*N))^3 ≤
      (1 + T.r (9*N) (3*N))^p * (1 + T.r (p*N) (9*N)) := by
    rw [T.form _ _ hm h3,T.form _ _ hm h9,mul_pow,← pow_mul,
      show 3*N*3 = 9*N by omega,mul_left_comm ((1 + T.r (9*N) (3*N))^p)] at hk
    exact le_of_mul_le_mul_left hk (pow_pos (T.top_pos _ hm) _)
  have ha := T.anti hm h3 (show 3*N ≤ 9*N by omega)
  have hu := hq.trans (mul_le_mul_of_nonneg_left (add_le_add le_rfl ha)
    (pow_nonneg hb p))
  rw [pow_succ] at hu
  have hr := T.r_nonneg hm h3
  have hv := le_of_mul_le_mul_right hu (by linarith : 0 < 1 + T.r (p*N) (3*N))
  refine (add_le_add le_rfl (T.anti hm h3 ht)).trans ?_
  exact (show 1 + T.r (p*N) (3*N) ≤ (1 + T.r (p*N) (3*N))^2 by
    nlinarith only [hr,sq_nonneg (T.r (p*N) (3*N))]).trans
      (hv.trans (pow_le_pow_left₀ hb hz p))

variable {S : Sectors} {σ : ℝ}

theorem Doublet.uniform_r (hd : S.Doublet N σ) (hn : 1 ≤ N)
    (hp : 9 ≤ p) (ht : 3*N ≤ t) :
    (1 + S.even.r (p*N) t ≤ (2:ℝ)^p) ∧ (1 + S.odd.r (p*N) t ≤ (2:ℝ)^p) :=
  ⟨hd.1.uniform hn hp ht,hd.2.1.uniform hn hp ht⟩

theorem Doublet.uniform_Z (hd : S.Doublet N σ) (hn : 1 ≤ N)
    (hp : 9 ≤ p) (ht : 3*N ≤ t) :
    S.Z (p*N) t / S.even.top (p*N)^t ≤ 2 * (2:ℝ)^p := by
  have hm : 1 ≤ p*N := Nat.mul_pos (by omega) hn
  have ht' : 1 ≤ t := by omega
  have htop := pow_pos (S.even.top_pos _ hm) t
  apply (div_le_iff₀ htop).mpr
  calc
    S.Z (p*N) t ≤ 2 * S.even.Y (p*N) t := by
      unfold Z
      linarith only [S.lt (p*N) t hm ht']
    _ ≤ 2 * (2:ℝ)^p * S.even.top (p*N)^t := by
      rw [S.even.form _ _ hm ht',mul_assoc,mul_comm ((2:ℝ)^p)]
      exact mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_left (hd.uniform_r hn hp ht).1 htop.le) (by norm_num)

#print axioms Doublet.uniform_r
#print axioms Doublet.uniform_Z
end Tension.Sectors
