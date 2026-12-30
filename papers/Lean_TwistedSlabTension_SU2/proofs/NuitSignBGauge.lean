import NuitLargeBWilson

/-! Invariance under arbitrary spatial gauge transformations of the left
argument of the Wilson kernel. The rising links are changed by Haar translation. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Detect
open MeasureTheory PlanLean2 YM.Copies Area.Wilson
open Haar3.Aire.Flux
set_option maxHeartbeats 150000

private lemma loop {G : Type} [Group G] (a b c d p q r s : G) :
    (a*p*b⁻¹)*(b*q*c⁻¹)*(d*r*c⁻¹)⁻¹*(a*s*d⁻¹)⁻¹ = a*(p*q*r⁻¹*s⁻¹)*a⁻¹ := by group

private lemma halfloop {G : Type} [Group G] (a b p q r s : G) :
    (a*p)*q*(b*r)⁻¹*(a*s*b⁻¹)⁻¹ = a*(p*q*r⁻¹*s⁻¹)*a⁻¹ := by group

variable {N M : ℕ}

def gauge (g : Up N M) (X : Slice N M) : Slice N M :=
  fun l => g l.1 * X l * (g (l.1 + Pi.single l.2 1))⁻¹

lemma plaq_gauge (g : Up N M) (X : Slice N M) (y : Site (layout N M)) (i j : Fin 3) :
    plaq (gauge g X) y i j = g y * plaq X y i j * (g y)⁻¹ := by
  unfold plaq gauge
  dsimp only
  rw [show y + Pi.single j 1 + Pi.single i 1 = y + Pi.single i 1 + Pi.single j 1 by abel]
  exact loop _ _ _ _ _ _ _ _

variable [NeZero N] [NeZero M]

lemma dens_gauge (β : ℝ) (g : Up N M) (X : Slice N M) :
    dens (wt β) negOne wall (gauge g X) = dens (wt β) negOne wall X := by
  refine Finset.prod_congr rfl fun y _ => Finset.prod_congr rfl fun i _ =>
    Finset.prod_congr rfl fun j _ => ?_
  split_ifs with hij hm
  · rw [plaq_gauge,←mul_assoc,←mul_assoc,negOne_comm,mul_assoc (g y),
      (wt_poids β).centrale]
  · rw [one_mul,one_mul,plaq_gauge,(wt_poids β).centrale]
  · rfl

lemma step_gauge (β : ℝ) (g H : Up N M) (X Y : Slice N M) :
    step β (gauge g X) (g * H) Y = step β X H Y := by
  unfold step pas
  rw [dens_gauge]
  refine congrArg (Real.sqrt (dens (wt β) negOne wall X) * Real.sqrt (dens (wt β) negOne wall Y) * ·) ?_
  refine Finset.prod_congr rfl fun y _ => Finset.prod_congr rfl fun i _ => ?_
  refine Eq.trans ?_ ((wt_poids β).centrale _ (g y))
  exact congrArg (wt β) (halfloop (g y) (g (y + Pi.single i 1)) (H y) _ _ _)

lemma plain_gauge (β : ℝ) (g : Up N M) (X Y : Slice N M) :
    plain β (gauge g X) Y = plain β X Y := by
  haveI : (haarP S.El).IsHaarMeasure := by unfold haarP; infer_instance
  have hm : MeasurePreserving (fun H : Up N M => g * H) (ν N M) (ν N M) :=
    measurePreserving_pi (fun _ => haarP S.El) (fun _ => haarP S.El)
      fun i => measurePreserving_mul_left (haarP S.El) (g i)
  have he : MeasurableEmbedding (fun H : Up N M => g * H) :=
    (MeasurableEquiv.mulLeft g).measurableEmbedding
  refine (hm.integral_comp he (fun H => step β (gauge g X) H Y)).symm.trans ?_
  exact integral_congr_ae (ae_of_all _ fun H => step_gauge β g H X Y)

lemma projected_gauge (β s : ℝ) (g : Up N M) (X Y : Slice N M) :
    partie T (plain β) s (gauge g X) Y = partie T (plain β) s X Y := by
  have hm (W : Slice N M) : plain β (T W) Y = plain β W (T Y) := by
    have h := noyau_torsion (wt β) negOne_comm twist wall W (T Y)
    change plain β (T W) (T (T Y)) = _ at h
    rw [TT] at h
    exact h
  rw [partie,partie,hm,hm,plain_gauge,plain_gauge]

#print axioms projected_gauge
end Tension.Detect
