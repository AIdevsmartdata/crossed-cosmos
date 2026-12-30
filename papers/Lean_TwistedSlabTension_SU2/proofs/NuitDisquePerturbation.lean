import NuitDisqueLigne
import NuitCoupeCinetique

/-!
Variation of the retained kinetic energy. Only the centre of the
tube has to have all masks active. At the nearby configuration the
linear branch and any deactivated rows can only lower this upper bound.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Collar
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 650000

variable {G : Gauge} {n : Side} {σ C Λ r : ℝ} {c : Clip} {R : PathData G}

def freeBase (R : PathData G) (c : Clip) (m : ℕ) (X : Config G n) (p : Face (Per n)) :=
  c.direct * G.price (faceValue X p) + ‖shortRow R m X p‖^2 / 2

lemma clipped_upper (c : Clip) (t : ℝ) (u : G.El) :
    clipped c t (G.chord u) ≤ c.direct * G.price u := by
  have he : c.direct * G.price u = c.direct * (G.chord u)^2 / 2 := by
    rw [G.chord_price]; ring
  rw [he]
  unfold clipped
  split
  · exact le_rfl
  · rename_i h
    have hu := G.chord_nonneg u
    have hl := c.tail_pos
    have hd := c.quadratic_pos
    have h₁ := mul_le_mul_of_nonneg_left (not_le.mp h).le hl.le
    have h₂ : c.linear ≤ c.direct/2 := by linarith only [c.kink,hd]
    exact (mul_le_mul_of_nonneg_right (h₁.trans (mul_le_mul_of_nonneg_right h₂ hu))
      hu).trans_eq (by ring)

lemma base_upper (R : PathData G) (c : Clip) (p : BudgetPoint)
    (m : ℕ) (X : Config G n) (e : Face (Per n)) :
    shortBase R c p m X e ≤ freeBase R c m X e := by
  unfold shortBase freeBase
  refine add_le_add (clipped_upper _ _ _) ?_
  split
  · exact le_rfl
  · positivity

lemma base_eq (R : PathData G) (c : Clip) (p : BudgetPoint)
    (m : ℕ) (X : Config G n) (e : Face (Per n)) (hk : kept c p.threshold e.1 X) :
    shortBase R c p m X e = freeBase R c m X e := by
  classical
  have h : G.chord (faceValue X e) ≤ p.threshold := by
    simpa [separation,pdist,Lattice.lift] using hk e
  unfold shortBase freeBase clipped
  rw [if_pos hk,if_pos h,G.chord_price]
  ring

lemma base_change (hr : R.Bounds c σ C Λ) (m : ℕ) {X Y : Config G n}
    (h : ∀ e, step G (X e) (Y e) ≤ r) (hr' : 0 ≤ r) (p : BudgetPoint)
    (e : Face (Per n)) (hk : kept c p.threshold e.1 Y) :
    shortBase R c p m X e - shortBase R c p m Y e ≤ (8*c.direct + 4*C^2*m)*r := by
  rw [base_eq R c p m Y e hk]
  have hp := (price_change G (faceValue X e) (faceValue Y e)).trans
    (mul_le_mul_of_nonneg_left (change_face h e) (by norm_num : (0:ℝ) ≤ 2))
  have hd := mul_le_mul_of_nonneg_left hp c.quadratic_pos.le
  have hy := row_price hr m h hr' e
  have hb := base_upper R c p m X e
  unfold freeBase at *
  linarith only [hd,hy,hb]

def Active (Q : Rep G n) (mask : Finset (Site n)) (Y : Config G n) : Prop :=
  ∀ x ∈ mask, ∀ s : Signed, kept Q.clip Q.p.threshold ((s⁻¹).act x) (pull s 0 Y)

def bill (Q : Rep G n) (C : ℝ) (m : ℕ) (mask : Finset (Site n)) (r : ℝ) :=
  mask.card * Q.beta * Fintype.card PlaqAxes * ((8 * Q.clip.direct + 4*C^2*m)*r)

lemma kinetic_change (Q : Rep G n) (hb : 0 ≤ Q.beta)
    (hq : Q.path.Bounds Q.clip σ C Λ) (m : ℕ) (mask : Finset (Site n))
    {X Y : Config G n} (h : ∀ e, step G (X e) (Y e) ≤ r)
    (hr : 0 ≤ r) (hk : Active Q mask Y) :
    kinetic Q m mask X - kinetic Q m mask Y ≤ bill Q C m mask r := by
  let a := (8 * Q.clip.direct + 4*C^2*m)*r
  have hh (x : Site n) (hx : x ∈ mask) :
      mainSite Q m x X - mainSite Q m x Y ≤ Q.beta * Fintype.card PlaqAxes * a := by
    have ha (s : Signed) : Q.beta *
        (∑ i : PlaqAxes, shortBase Q.path Q.clip Q.p m (pull s 0 X) ((s⁻¹).act x,i)) -
        Q.beta * (∑ i : PlaqAxes, shortBase Q.path Q.clip Q.p m (pull s 0 Y)
          ((s⁻¹).act x,i)) ≤ Q.beta * Fintype.card PlaqAxes * a := by
      rw [← mul_sub,← Finset.sum_sub_distrib,mul_assoc]
      apply mul_le_mul_of_nonneg_left _ hb
      exact (Finset.sum_le_sum (fun i _ =>
        base_change hq m (change_pull h s 0) hr Q.p ((s⁻¹).act x,i) (hk x hx s))).trans_eq
        (by simp [a])
    unfold mainSite
    rw [← mul_sub,← Finset.sum_sub_distrib]
    apply (mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun i _ => ha i)
      (by positivity : 0 ≤ (Fintype.card Signed : ℝ)⁻¹)).trans_eq
    have hc : (Fintype.card Signed : ℝ) ≠ 0 := by positivity
    simp [hc]
  unfold kinetic
  rw [← Finset.sum_sub_distrib]
  exact (Finset.sum_le_sum hh).trans_eq (by simp [bill,a]; ring)

#print axioms kinetic_change
end Disk.Collar
