/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import ProjectionOS

/-! A single prescribed lag on a dense test space. The density of the
specific small open cell, and the bound there, are separate obligations. -/
noncomputable section
namespace YM.OSGap.Cell
open Boundary.Probe MeasureTheory Filter Set OS Spectral Boundary Next.BOUNDARY Spec
open scoped NNReal Topology InnerProductSpace
variable {G : Gauge} {L : Register G} {S : Table L}
  {C : Family G} {f : Extraction.Order} {Z : Table C.book}
set_option autoImplicit false
set_option maxHeartbeats 450000
variable (V : Chamber S timeAxis)

def off (x : V.GNS.H) := x - inner ℂ V.omega x • V.omega

def Pass (D : Set V.GNS.H) (m : ℝ) :=
  ∀ x ∈ D, ‖V.flow.E 1 (off V x)‖ ≤ Real.exp (-m) * ‖off V x‖

lemma propagate {m : ℝ} {D : Set V.GNS.H} (hd : Dense D)
    (test : Pass V D m) (x : V.GNS.H) (n : ℕ) :
    ‖V.flow.E n (off V x)‖ ≤ Real.exp (-m)^n * ‖off V x‖ := by
  have ha (y : V.GNS.H) : ‖V.flow.E 1 (off V y)‖ ≤ Real.exp (-m) * ‖off V y‖ := by
    have hc : Continuous (off V) := by
      unfold off
      exact continuous_id.sub ((continuous_const.inner continuous_id).smul continuous_const)
    apply closure_minimal (t := {z | ‖V.flow.E 1 (off V z)‖ ≤ Real.exp (-m) * ‖off V z‖})
      (s := D) (fun z hz => test z hz)
      (isClosed_le ((V.flow.E 1).continuous.comp hc).norm (continuous_const.mul hc.norm)) (hd y)
  induction n with
  | zero => simp [V.flow.eZero]
  | succ n ih =>
    have h := ha (V.flow.E n x)
    have hcomm : off V (V.flow.E n x) = V.flow.E n (off V x) := by
      unfold off
      rw [map_sub,map_smul,← V.flow.swing,(V.flow.fixed V.omega).mp V.omega0.property]
    rw [hcomm] at h
    rw [Nat.cast_succ,add_comm, V.flow.time, ContinuousLinearMap.comp_apply, pow_succ',
      mul_assoc]
    exact h.trans (mul_le_mul_of_nonneg_left ih (Real.exp_pos _).le)

theorem decay (hS : S.Hierarchy) {m : ℝ} {D : Set V.GNS.H}
    (hd : Dense D) (test : Pass V D m) : Decay S m := by
  intro w
  let x := V.GNS.plant w
  refine ⟨‖off V x‖^2, fun n => ?_⟩
  have hx : inner ℂ V.omega x = S.expect w.val := by
    unfold x Chamber.omega
    rw [V.GNS.measure]
    rfl
  have h : (inner ℂ (off V x) (V.flow.E n (off V x))).re ≤
      ‖off V x‖^2 * Real.exp (-(n:ℝ)*m) := by
    refine (Complex.re_le_norm _).trans ((norm_inner_le_norm _ _).trans ?_)
    apply (mul_le_mul_of_nonneg_left (propagate V hd test x n) (norm_nonneg _)).trans
    rw [←Real.exp_nat_mul, mul_neg,neg_mul]
    exact le_of_eq (by ring)
  change (inner ℂ (x - inner ℂ V.omega x • V.omega)
    (V.flow.E n (x - inner ℂ V.omega x • V.omega))).re ≤ _ at h
  have e' := centered V.flow (Ω:=V.omega) (nil_norm V.GNS hS.laws) V.omega0.property x n
  rw [e',hx] at h
  have eq : inner ℂ x (V.flow.E n x) = S.gram timeAxis w.val (travel w n).val := by
    unfold x
    rw [←V.atBirth,V.GNS.measure]
  rwa [eq] at h

theorem spectrum (F : Final C f Z) (V : Chamber Z timeAxis)
    {m : ℝ} (hm : 0 < m) {D : Set V.GNS.H} (hd : Dense D) (test : Pass V D m) :
    (∀ x : F.action.operators.H, F.action.momentum.region zero x =
      inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
    F.action.momentum.region (band m) = 0 :=
  spectral F hm (decay V F.room.kernel hd test)
#print axioms propagate
#print axioms decay
#print axioms spectrum
end YM.OSGap.Cell
