/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No review by a mathematician.
-/
import Grand.Coutures

/-!
# Test (C) via three Wilson integrals over matrix fields

The two modified layers start at times 0 and n / 2. At each seam the
temporal plaquettes receive the new coupling and all spatial plaquettes
retain the old one. A positive multiple of four gives two disjoint layers
and two paths each containing at least one ordinary step.
-/

open MeasureTheory
set_option maxHeartbeats 300000
noncomputable section

namespace OneSmallBox

/-- The temporal plaquettes between t and its successor. -/
def seamLayer {a b c d : ℕ} (t : Fin d) (U : Link a b c d → SU2) : ℝ :=
  layerAction (fun e : Site3 a b c × Fin 3 => U ((e.1.1,e.1.2.1,e.1.2.2,t), e.2.castSucc))
    (fun v => U ((v.1,v.2.1,v.2.2,t), 3))
    (fun e => U ((e.1.1,e.1.2.1,e.1.2.2,next t), e.2.castSucc))

/-- The ordinary action with the two indicated temporal couplings changed. -/
def seamIntegral (β u v : ℝ) (a b c : ℕ) {d : ℕ} (t t' : Fin d) : ℝ :=
  ∫ U : Link a b c d → SU2, Real.exp (-(β * action a b c d U +
    (u - β) * seamLayer t U + (v - β) * seamLayer t' U)) ∂(Measure.pi fun _ => haar)

/-- Each spatial link on section `t` indexes exactly one plaquette of this layer. -/
theorem seamLayer_eq_sum {a b c d : ℕ} (t : Fin d) (U : Link a b c d → SU2) :
    seamLayer t U = ∑ p : Site a b c d × Plane,
      if p.2.val.2 = 3 ∧ p.1.2.2.2 = t then 1 - halfTrace (plaquette a b c d U p) else 0 := by
  unfold seamLayer layerAction
  rw [← Finset.sum_filter]
  refine Finset.sum_bij
    (fun e _ => ((e.1.1, e.1.2.1, e.1.2.2, t), ⟨(e.2.castSucc, 3), e.2.isLt⟩)) ?_ ?_ ?_ ?_
  · intro e _
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, rfl, rfl⟩
  · intro e _ f _ hef
    exact Prod.ext
      (congrArg (fun p : Site a b c d × Plane => (p.1.1, p.1.2.1, p.1.2.2.1)) hef)
      (Fin.ext (congrArg (fun p : Site a b c d × Plane => p.2.val.1.val) hef))
  · rintro ⟨⟨x, y, z, s⟩, ⟨⟨i, j⟩, hij⟩⟩ hp
    obtain ⟨_, hj, hs⟩ := Finset.mem_filter.mp hp
    change j = 3 at hj
    change s = t at hs
    subst j s
    exact ⟨((x, y, z), ⟨i.val, hij⟩), Finset.mem_univ _, rfl⟩
  · rintro ⟨⟨x, y, z⟩, i⟩ _
    fin_cases i <;> rfl

/-- Only the temporal plaquettes starting at the two specified times change coupling. -/
theorem seamAction_eq_sum {a b c d : ℕ} (β u v : ℝ) {t t' : Fin d} (hne : t ≠ t')
    (U : Link a b c d → SU2) :
    β * action a b c d U + (u - β) * seamLayer t U + (v - β) * seamLayer t' U =
      ∑ p : Site a b c d × Plane,
        (if p.2.val.2 = 3 ∧ p.1.2.2.2 = t then u
         else if p.2.val.2 = 3 ∧ p.1.2.2.2 = t' then v else β) *
          (1 - halfTrace (plaquette a b c d U p)) := by
  simp only [action, seamLayer_eq_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun p _ => ?_
  by_cases h : p.2.val.2 = 3 ∧ p.1.2.2.2 = t
  · have h' : ¬ (p.2.val.2 = 3 ∧ p.1.2.2.2 = t') := fun hp => hne (h.2.symm.trans hp.2)
    simp only [ite_eq_left h, ite_eq_right h']
    ring
  · simp only [ite_eq_right h]
    split <;> ring

end OneSmallBox

open D4 D4.BoiteWilson D4.ChaineHaar D4.ChaineHaar.Haar D4.NuitHaarTordu D4.AubeFlux
open D4.Limite4D.Cylindre

namespace Grand

section
open D4.ChaineHaar.Noyau
variable {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
  {n : ℕ} {ρ : Measure Y} [IsProbabilityMeasure ρ]
  {w : X × Y → X → ℝ} {k : X → X → ℝ}

/-- Two insertions on the two halves of the cycle. -/
theorem cycle_deux_insertions (μ : Measure X) [IsProbabilityMeasure μ] (hw : Pas ρ w k)
    {F F' : Cyl X Y (n+1)}
    {G : Trajet X Y (n+1+(n+1)) → ℝ} (hG : MB G)
    (hloc : ∀ p q : Trajet X Y (n+1),
      G (Fin.append p q) = F p (premier q) * F' q (premier p)) :
    cyclique μ ρ w G =
      ∫ x, conv μ (noyau μ ρ w F) (noyau μ ρ w F') x x ∂μ := by
  let H := fun v => G v * chemin w v (premier v)
  have hH : MB H := hG.mul (chemin_mb hw.mb measurable_id (premier_mes measurable_id))
  have hpq : MB (fun r : Trajet X Y (n+1) × Trajet X Y (n+1) =>
      H (Fin.append r.1 r.2)) := mb_pull hH (append_mes measurable_fst measurable_snd)
  unfold cyclique
  refine (pi_append (μ.prod ρ) (n := n+1) (m := n+1) hH).trans ?_
  rw [deux_arcs μ ρ (U := fun p q => H (Fin.append p q)) hpq]
  congr 1
  funext x
  unfold conv
  congr 1
  funext z
  rw [noyau, noyau, ← integral_mul_const]
  congr 1
  funext a
  rw [← integral_const_mul]
  congr 1
  funext b
  have hp : premier (n := n+1+n) (Fin.append (m := n+1) (n := n+1) (arc (n := n) x a) (arc (n := n) z b)) = x := by
    change (Fin.append (m := n+1) (n := n+1) (arc x a) (arc z b) ((0 : Fin (n+1)).castAdd (n+1))).1 = x
    rw [Fin.append_left]
    exact premier_arc x a
  unfold H
  rw [hloc, hp, chemin_append, premier_arc, premier_arc]
  ring

end

variable {a b c d : ℕ}

def seamFactor (r : ℝ) (p : Etat a b c × Temps a b c) (y : Etat a b c) :=
  temporel r p.1 p.2 y

theorem seamFactor_mb (r : ℝ) (a b c : ℕ) :
    MB (Function.uncurry (seamFactor (a:=a) (b:=b) (c:=c) r)) := by
  have hc : Continuous (Function.uncurry (seamFactor (a:=a) (b:=b) (c:=c) r)) :=
    tw_cyc_continuous_temporal r a b c continuous_fst.fst continuous_fst.snd continuous_snd
  obtain ⟨B,hB⟩ := (isCompact_range hc.norm).bddAbove
  exact ⟨hc.measurable,B,fun p => by rw [← Real.norm_eq_abs]; exact hB (Set.mem_range_self p)⟩

theorem seamStep (β u : ℝ) (a b c : ℕ) :
    (fun x y : Etat a b c => ∫ h, seamFactor (u - β) (x,h) y * poidsPas β (x,h) y ∂mesTemps a b c) =
    couture β a b c u := by
  funext x y
  unfold couture face
  rw [← integral_const_mul, ← integral_mul_const]
  refine integral_congr_ae (Filter.Eventually.of_forall fun h => ?_)
  have hm : temporel (u-β) x h y * temporel β x h y = temporel u x h y := by
    unfold temporel TransfertFini.temporal WilsonQuat.wilsonW
    rw [← Finset.prod_mul_distrib]
    apply Finset.prod_congr rfl
    intro e _
    rw [← Real.exp_add]
    congr 1
    ring
  change temporel (u-β) x h y * (Real.sqrt (spatial β x) * temporel β x h y * Real.sqrt (spatial β y)) = _
  dsimp only
  rw [← hm]
  ring

def seamAt (r : ℝ) (t : Fin d) (U : Champ a b c d) : ℝ :=
  seamFactor r ((fun e => U (lienSpatial e t)), (fun z => U (lienTemporel z t)))
    (fun e => U (lienSpatial e (suivant t)))

theorem seamAt_mb (r : ℝ) (a b c : ℕ) (t : Fin d) :
    MB (seamAt (a:=a) (b:=b) (c:=c) r t) := by
  have hs (j : Fin d) : Measurable (fun U : Champ a b c d => fun e : Lien3 a b c => U (lienSpatial e j)) :=
    measurable_pi_iff.2 fun e => measurable_pi_apply (lienSpatial e j)
  have ht : Measurable (fun U : Champ a b c d => fun z : D4.BoiteWilson.Site3 a b c => U (lienTemporel z t)) :=
    measurable_pi_iff.2 fun z => measurable_pi_apply (lienTemporel z t)
  have hc := mb_pull (seamFactor_mb r a b c) (((hs t).prodMk ht).prodMk (hs (suivant t)))
  exact hc

theorem seamAt_champ (r : ℝ) (t : Fin d) (p : Chemin a b c d) :
    seamAt r t (champ p) = seamFactor r (p t) (p (suivant t)).1 := by
  unfold seamAt champ
  simp only [configDe_spatial, configDe_temporel]

end Grand

namespace OneSmallBox.Bridge

open Grand

/-- Conversion constant between the two action conventions, including both seams. -/
def seamScale (β u v : ℝ) (a b c d : ℕ) :=
  cst β a b c d * Real.exp (-(3 * (u-β) * ((a : ℝ)*b*c))) *
    Real.exp (-(3 * (v-β) * ((a : ℝ)*b*c)))

theorem seamIntegral_quat (β u v : ℝ) (a b c : ℕ) {d : ℕ} (t t' : Fin d) :
    seamIntegral β u v a b c t t' =
    seamScale β u v a b c d * numerateur β
      (fun U : Champ a b c d => seamAt (u-β) t U * seamAt (v-β) t' U) := by
  unfold seamIntegral numerateur seamScale
  rw [integral_lift, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x => ?_)
  have h (r : ℝ) (j : Fin d) :
      Real.exp (-r * seamLayer j (fun l => versSU2 (x l))) =
      Real.exp (-(3 * r * ((a : ℝ)*b*c))) * seamAt r j x :=
    layer_weight r (fun e => x (lienSpatial e j))
      (fun e => x (lienSpatial e (suivant j))) (fun z => x (lienTemporel z j))
  have e (i j k : ℝ) : -(β * i + (u - β)*j + (v - β)*k) = -β * i + -(u-β)*j + -(v-β)*k := by ring
  dsimp only
  rw [e, Real.exp_add, Real.exp_add,
    weight_lift, h, h]
  ring

end OneSmallBox.Bridge

namespace Grand

open MeasureTheory D4.Limite4D D4.Limite4D.Cylindre D4.ChaineHaar.Noyau D4.NuitHaarTordu

variable {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
  {ρ : Measure Y} [IsProbabilityMeasure ρ]
  {w : X × Y → X → ℝ} {k : X → X → ℝ}

set_option maxHeartbeats 1300000 in
/-- Weighting the first step of an arc leaves the remaining `i + 1` steps unchanged. -/
theorem noyau_premier_modifie (μ : Measure X) [IsProbabilityMeasure μ]
    (hw : Pas ρ w k) {F : X × Y → X → ℝ} (hF : MB (Function.uncurry F)) (i : ℕ) :
    noyau μ ρ w (n := i+1) (fun p _ => F (p 0) (p 1).1) =
      conv μ (fun x y => ∫ h, F (x,h) y * w (x,h) y ∂ρ) (iter μ k i) := by
  funext x z
  have h0 (a : IntArc X Y (i+1)) :
      F (arc x a 0) (arc x a 1).1 = F (x,a.1) (premier a.2) := by
    have h1 : arc x a 1 = a.2 0 := suite (x,a.1) a.2 0
    rw [h1, arc, debut]
    rfl
  have hc : MB (fun p : IntArc X Y (i+1) =>
      F (x,p.1) (premier p.2) * chemin w (arc x p) z) :=
    (mb_pull hF ((measurable_const.prodMk measurable_fst).prodMk
      (premier_mes measurable_snd))).mul
      (chemin_mb hw.mb (arc_mes measurable_const measurable_id) measurable_const)
  unfold noyau
  simp_rw [h0]
  rw [tranche, integral_prod _ (hc.int _)]
  have h1 (h : Y) :
      (∫ p, F (x,h) (premier p) * chemin w (arc x (h,p)) z ∂piN (μ.prod ρ) (i+1)) =
      ∫ u, F (x,h) u * w (x,h) u * puissance μ k (i+1) u z ∂μ := by
    have hh : MB (fun p : Trajet X Y (i+1) =>
        F (x,h) (premier p) * chemin w (arc x (h,p)) z) :=
      mb_pull hc (measurable_const.prodMk measurable_id)
    rw [pi_arc μ ρ hh]
    congr 1
    funext u
    rw [← chemin_int μ hw i u z, ← integral_const_mul]
    congr 1
    funext p
    change F (x,h) (premier (arc u p)) * chemin w (cons (x,h) (arc u p)) z = _
    rw [chemin_cons, premier_arc, mul_assoc]
  have hk : MB (fun u => puissance μ k (i+1) u z) := by
    simp_rw [← chemin_int μ hw i]
    exact mb_int _ (f := fun u p => chemin w (arc u p) z)
      (chemin_mb hw.mb (arc_mes measurable_fst measurable_snd) measurable_const)
  have h2 : MB (fun b : Y × X =>
      F (x,b.1) b.2 * w (x,b.1) b.2 * puissance μ k (i+1) b.2 z) :=
    (mb_pull (hF.mul hw.mb) ((measurable_const.prodMk measurable_fst).prodMk measurable_snd)).mul
      (mb_pull hk measurable_snd)
  simp_rw [h1]
  rw [swap ρ μ (f := fun h u => F (x,h) u * w (x,h) u * puissance μ k (i+1) u z) h2]
  simp_rw [integral_mul_const]
  rfl

end Grand

namespace Grand

open D4.Limite4D D4.ChaineHaar.Noyau

/-- Each half of the box has one modified step and i+1 ordinary steps. -/
theorem seamCylinder (β u v : ℝ) (a b c i : ℕ) :
    numerateur β (fun U : Champ a b c (i+2+(i+2)) =>
      seamAt (u-β) (Fin.castAdd (i+2) (0 : Fin (i+2))) U *
      seamAt (v-β) (Fin.natAdd (i+2) (0 : Fin (i+2))) U) =
    doubleSeam (mesTranche a b c) (noyauT β a b c) i
      (couture β a b c u) (couture β a b c v) := by
  let t := Fin.castAdd (i+2) (0 : Fin (i+2))
  let t' := Fin.natAdd (i+2) (0 : Fin (i+2))
  have h1 : suivant t = Fin.castAdd (i+2) (1 : Fin (i+2)) := by
    apply Fin.ext
    change (0+1) % (i+2+(i+2)) = 1 % (i+2)
    rw [Nat.mod_eq_of_lt (by omega), Nat.mod_eq_of_lt (by omega)]
  have h2 : suivant t' = Fin.natAdd (i+2) (1 : Fin (i+2)) := by
    apply Fin.ext
    change (i+2+0+1) % (i+2+(i+2)) = i+2 + 1 % (i+2)
    rw [Nat.mod_eq_of_lt (by omega), Nat.mod_eq_of_lt (by omega)]
  let A := fun U : Champ a b c (i+2+(i+2)) => seamAt (u-β) t U * seamAt (v-β) t' U
  have ha : MB A := (seamAt_mb (u-β) a b c t).mul (seamAt_mb (v-β) a b c t')
  let F : ℝ → Local a b c (i+2) := fun r p _ => seamFactor r (p 0) (p 1).1
  have hl (p q : Chemin a b c (i+2)) :
      A (champ (Fin.append p q)) = F (u-β) p (premier q) * F (v-β) q (premier p) := by
    unfold A
    rw [seamAt_champ, seamAt_champ, h1, h2]
    unfold t t'
    rw [Fin.append_left, Fin.append_left, Fin.append_right, Fin.append_right]
  refine (numerateur_cycle β ha.mes).trans ?_
  refine (cycle_deux_insertions (mesTranche a b c) (pas_haar β a b c)
    (n:=i+1) (F:=F (u-β)) (F':=F (v-β))
    (mb_pull ha (champ_mp _ _ _ _).measurable) hl).trans ?_
  have h (r : ℝ) : noyau (mesTranche a b c) (mesTemps a b c) (poidsPas β) (F (r-β)) =
      conv (mesTranche a b c) (couture β a b c r) (iter (mesTranche a b c) (noyauT β a b c) i) := by
    rw [← seamStep β r a b c]
    exact noyau_premier_modifie _ (pas_haar β a b c) (seamFactor_mb (r-β) a b c) i
  simp only [h, doubleSeam]

end Grand

namespace OneSmallBox

/-- Agreement between the plaquette sum and the two changes of layer action. -/
theorem seamZ_layers (β u v : ℝ) {n : ℕ} (hn : 0 < n) (h2 : 2 ≤ n) :
    seamZ β n u v = seamIntegral β u v (2*n) (2*n) (2*n)
      (⟨0, hn⟩ : Fin n) ⟨n/2, Nat.div_lt_self hn one_lt_two⟩ := by
  let t : Fin n := ⟨0,hn⟩
  let t' : Fin n := ⟨n/2, Nat.div_lt_self hn one_lt_two⟩
  have ht : t ≠ t' := by
    intro he
    have hh : 0 = n/2 := congrArg Fin.val he
    omega
  unfold seamZ seamIntegral
  refine integral_congr_ae (Filter.Eventually.of_forall fun U => ?_)
  dsimp only
  rw [seamAction_eq_sum β u v ht U]
  simp only [Fin.ext_iff, t, t']

namespace Bridge

/-- Cut a time circle of length n = 2(i+2) at the two designated layers. -/
theorem seamIntegral_split (β u v : ℝ) (a b c : ℕ) {n i : ℕ} (he : n = i+2+(i+2)) (hn : 0 < n) :
    seamIntegral β u v a b c (⟨0, hn⟩ : Fin n) ⟨n/2, Nat.div_lt_self hn one_lt_two⟩ =
      seamScale β u v a b c n * Grand.doubleSeam (mesTranche a b c) (noyauT β a b c) i
        (Grand.couture β a b c u) (Grand.couture β a b c v) := by
  subst n
  have h : (⟨(i+2+(i+2))/2, Nat.div_lt_self hn one_lt_two⟩ : Fin (i+2+(i+2))) =
      Fin.natAdd (i+2) (0 : Fin (i+2)) := by
    apply Fin.ext
    change (i+2+(i+2))/2 = i+2+0
    omega
  rw [h, seamIntegral_quat, ← Grand.seamCylinder]
  rfl

/-- Direct matrix integral versus the trace formula. -/
theorem seamZ_eq (β u v : ℝ) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) :
    seamZ β n u v = seamScale β u v (2*n) (2*n) (2*n) n * Grand.Hcout β n u v := by
  have h2 : 2 ≤ n := by omega
  rw [seamZ_layers β u v hn h2]
  exact seamIntegral_split β u v _ _ _ (i:=n/2-2) (by omega) hn

/-- The extra constants on the two sides of the test agree. -/
theorem seamScale_cancel (β : ℝ) (a b c d : ℕ) :
    seamScale β 0 β a b c d ^ 2 = seamScale β 0 0 a b c d * seamScale β β β a b c d := by
  unfold seamScale
  ring

theorem oneBoxSeams_iff (β : ℝ) {n : ℕ} (hn : 0 < n) (h4 : 4 ∣ n) :
    OneBoxSeams β n ↔ Grand.Hcout β n 0 β ^ 2 ≥
      (40/41 : ℝ) * Grand.Hcout β n 0 0 * Grand.Hcout β n β β := by
  have hp : 0 < seamScale β 0 β (2*n) (2*n) (2*n) n ^ 2 :=
    pow_pos (mul_pos (mul_pos (cst_pos _ _ _ _ _) (Real.exp_pos _)) (Real.exp_pos _)) _
  unfold OneBoxSeams
  rw [seamZ_eq β 0 β hn h4, seamZ_eq β 0 0 hn h4, seamZ_eq β β β hn h4, mul_pow]
  let S := fun u v => seamScale β u v (2*n) (2*n) (2*n) n
  let H := Grand.Hcout β n
  have hc : (40/41 : ℝ) * (S 0 0 * H 0 0) * (S β β * H β β) =
      S 0 β ^ 2 * (40/41 * H 0 0 * H β β) := by
    have hm : S 0 β ^ 2 = S 0 0 * S β β := seamScale_cancel _ _ _ _ _
    rw [hm]
    ring
  rw [hc]
  exact mul_le_mul_iff_right₀ hp

end Bridge

/-- Test (C) in matrix variables alone. -/
theorem seamsTest : SeamsTest := by
  intro β hβ n hn h4 hC
  have h := Grand.une_boite_coutures hβ hn h4 ((Bridge.oneBoxSeams_iff β hn h4).mp hC)
  exact Bridge.conclusions_of_quat hn h.gap h.limit h.area

end OneSmallBox
end

#print axioms OneSmallBox.seamAction_eq_sum
#print axioms Grand.seamCylinder
#print axioms OneSmallBox.Bridge.seamZ_eq
#print axioms OneSmallBox.Bridge.oneBoxSeams_iff
#print axioms OneSmallBox.seamsTest
