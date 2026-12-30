import NuitDisqueQuaternion
import NuitDisqueMoyenne
import NuitDisqueTransport
import YM.Copies.L7.Carte
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open YM YM.Lattice YM.RG YM.Copies YM.Copies.L7 Disk.Collar
open scoped Matrix.Norms.Frobenius Quaternion
set_option maxHeartbeats 1000000
set_option maxRecDepth 8192

def liftS : U →* S.El := ChartRepresentation.isoSU2.toMonoidHom

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

def diagonal : U →* (groupe Ω).El where
  toFun u := emb Ω (fun _ => liftS u)
  map_one' := by
    change emb Ω (fun _ => liftS 1) = _
    rw [map_one liftS]
    exact map_one (emb Ω)
  map_mul' u v := by
    simp only [map_mul]
    exact map_mul (emb Ω) (fun _ => liftS u) (fun _ => liftS v)

lemma price_lift (u : U) : S.price (liftS u) = 1 - (u : ℍ[ℝ]).re := by
  have he : (S.mat (liftS u)).trace.re / 2 = (u : ℍ[ℝ]).re :=
    ChartRepresentation.chartToSU2_trace u
  unfold Gauge.price
  rw [← he]
  norm_num [show S.repDim = 2 from rfl]

lemma norm_one (u : U) :
    ‖(u : ℍ[ℝ]) - 1‖^2 = 2 * (1-(u : ℍ[ℝ]).re) := by
  have ht := unit_norm u
  rw [sq, ← Quaternion.normSq_eq_norm_mul_self, Quaternion.normSq_def']
  have he : Quaternion.normSq (u : ℍ[ℝ]) = 1 := by
    rw [Quaternion.normSq_eq_norm_mul_self, ht,one_mul]
  rw [Quaternion.normSq_def'] at he
  simp
  nlinarith only [he]

lemma chord_diagonal (u : U) :
    (groupe Ω).chord (diagonal Ω u) = ‖(u : ℍ[ℝ]) - 1‖ := by
  have hc : (0:ℝ) < Fintype.card Ω := by
    haveI : Nonempty Ω := ⟨0⟩
    exact_mod_cast Fintype.card_pos
  have hh : (groupe Ω).chord (diagonal Ω u)^2 = ‖(u : ℍ[ℝ]) - 1‖^2 := by
    change (groupe Ω).chord (emb Ω (fun _ => liftS u))^2 = _
    rw [chord_emb,Finset.sum_const,Finset.card_univ,nsmul_eq_mul,inv_mul_cancel_left₀ hc.ne',
      Gauge.chord_price,price_lift,norm_one]
  exact (sq_eq_sq₀ ((groupe Ω).chord_nonneg _) (norm_nonneg _)).mp hh

lemma distance_diagonal (u v : U) :
    Collar.step (groupe Ω) (diagonal Ω u) (diagonal Ω v) = ‖(u : ℍ[ℝ]) - v‖ := by
  unfold Collar.step
  rw [← map_inv,← map_mul,chord_diagonal]
  have h : ((u*v⁻¹ : U) : ℍ[ℝ]) - 1 = ((u : ℍ[ℝ]) - v) * ((v⁻¹ : U) : ℍ[ℝ]) := by
    rw [sub_mul]
    have h1 : (v : ℍ[ℝ]) * ((v⁻¹ : U) : ℍ[ℝ]) = 1 :=
      congrArg (fun z : U => (z : ℍ[ℝ])) (mul_inv_cancel v)
    rw [h1];rfl
  rw [h,norm_mul,unit_norm,mul_one]

lemma curvature_diagonal (u v : U) :
    ‖(groupe Ω).curvature (diagonal Ω u) - (groupe Ω).curvature (diagonal Ω v)‖ ≤
      ‖(u : ℍ[ℝ]) - v‖ :=
  (curvature_step ..).trans_eq (distance_diagonal Ω u v)

#print axioms curvature_diagonal
end Disk.Quat
