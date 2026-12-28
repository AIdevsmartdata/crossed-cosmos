/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Grand.Memoire034
import Grand.Matrices

/-!
# Test (M) of the statement, in matrices of SU(2)

`Grand/Memoire034.lean` proves the test on the mutual information of two sections for fields of unit quaternions. This file carries it to the matrices of `StatementGrand.lean`.

* `wilsonMeasure_eq`       : the Wilson measure of the statement is the image of the Wilson measure in quaternions;
* `sectionsLaw_eq`         : the joint law of the two sections of the statement is the image of the joint law in quaternions, section by section;
* `sectionsInformation_eq` : the two mutual informations are equal; `sectionsInformation_ne_top`: they are finite, for every `β`;
* `sectionsLaw_density`    : in the words of the statement, `sectionsLaw β n` has the density `K_{n/2}(U, U')² / Z`, where `K_{n/2}` is the kernel of `n / 2` steps of `transferKernel`;
* `memoryTest`             : **`OneSmallBox.MemoryTest`**, the statement of `StatementGrand.lean`.
-/

open MeasureTheory
open D4 D4.BoiteWilson D4.ChaineHaar D4.ChaineHaar.Haar
open scoped ENNReal

noncomputable section

namespace OneSmallBox

namespace Bridge

/-- **The Wilson measure in matrices and in quaternions.** -/
theorem wilsonMeasure_eq (β : ℝ) (a b c d : ℕ) : wilsonMeasure β a b c d = (Grand.mesWilson β a b c d).map (lift (Link a b c d)) := by
  have hm : Measurable fun U : Link a b c d → SU2 => ENNReal.ofReal (Real.exp (-β * action a b c d U)) :=
    (Real.continuous_exp.comp (continuous_const.mul (action_continuous a b c d))).measurable.ennreal_ofReal
  have hp : Measurable fun x : Link a b c d → Q => ENNReal.ofReal (poids4 (D4.WilsonQuat.wilsonW β) a b c d x) :=
    (show Continuous (poids4 (D4.WilsonQuat.wilsonW β) a b c d) from continuous_poidsGen (pas4 a b c d) β).measurable.ennreal_ofReal
  have hc := cst_pos β a b c d
  have hc0 : ENNReal.ofReal (cst β a b c d) ≠ 0 := (ENNReal.ofReal_pos.2 hc).ne'
  ext S hS
  have hS' : MeasurableSet (lift (Link a b c d) ⁻¹' S) := (lift (Link a b c d)).measurable hS
  have h1 : ∫⁻ U in S, ENNReal.ofReal (Real.exp (-β * action a b c d U)) ∂(Measure.pi fun _ => haar) =
      ENNReal.ofReal (cst β a b c d) * ∫⁻ x in lift (Link a b c d) ⁻¹' S, ENNReal.ofReal (poids4 (D4.WilsonQuat.wilsonW β) a b c d x) ∂(Measure.pi fun _ => haarSU2) := by
    rw [← (lift_preserving (Link a b c d)).setLIntegral_comp_preimage hS hm, ← lintegral_const_mul _ hp]
    refine lintegral_congr fun x => ?_
    rw [lift_apply, weight_lift, ENNReal.ofReal_mul hc.le]
  rw [Measure.map_apply (lift (Link a b c d)).measurable hS]
  unfold wilsonMeasure Grand.mesWilson
  rw [Measure.smul_apply, Measure.smul_apply, withDensity_apply _ hS, withDensity_apply _ hS', h1, Z_eq, ENNReal.ofReal_mul hc.le, smul_eq_mul, smul_eq_mul,
    ENNReal.mul_inv (Or.inl hc0) (Or.inl ENNReal.ofReal_ne_top), mul_mul_mul_comm, ENNReal.inv_mul_cancel hc0 ENNReal.ofReal_ne_top, one_mul]

/-! ## The two sections -/

/-- The section of the statement at the time `t` and the section of `Grand/Memoire.lean` at the time `t` modulo `d` are the same links. -/
theorem atTime_lift (a b c : ℕ) {d : ℕ} (t : ℕ) (h : 0 < d) (x : Link a b c d → Q) :
    atTime a b c d t (lift (Link a b c d) x) = lift (Lien3 a b c) (Grand.coupe (⟨t % d, Nat.mod_lt _ h⟩ : Fin d) x) := by
  funext e
  simp only [atTime, dite_eq_left h]
  rfl

theorem atTime_measurable (a b c d t : ℕ) : Measurable (atTime a b c d t) := by
  refine measurable_pi_iff.2 fun e => ?_
  unfold atTime
  by_cases h : 0 < d
  · simp only [dite_eq_left h]
    exact measurable_pi_apply _
  · simp only [dite_eq_right h]
    exact measurable_const

/-- **The joint law of the two sections in matrices and in quaternions.** The law of the statement (`sectionsLaw`: the image of the Wilson measure by the two sections at the times `0` and `n / 2`) is the image, by
the isomorphism on each link of each section, of the law `loiSections` of `Grand/Memoire.lean`. -/
theorem sectionsLaw_eq (β : ℝ) {n : ℕ} (hn : 0 < n) :
    sectionsLaw β n = (Grand.loiSections β (2 * n) (2 * n) (2 * n) (⟨0, hn⟩ : Fin n) ⟨n / 2, Nat.div_lt_self hn one_lt_two⟩).map
      (Prod.map (lift (Lien3 (2 * n) (2 * n) (2 * n))) (lift (Lien3 (2 * n) (2 * n) (2 * n)))) := by
  have e0 : (⟨0 % n, Nat.mod_lt _ hn⟩ : Fin n) = ⟨0, hn⟩ := Fin.ext (Nat.zero_mod n)
  have e1 : (⟨n / 2 % n, Nat.mod_lt _ hn⟩ : Fin n) = ⟨n / 2, Nat.div_lt_self hn one_lt_two⟩ := Fin.ext (Nat.mod_eq_of_lt (Nat.div_lt_self hn one_lt_two))
  unfold sectionsLaw Grand.loiSections
  rw [wilsonMeasure_eq, Measure.map_map ((atTime_measurable _ _ _ _ _).prodMk (atTime_measurable _ _ _ _ _)) (lift _).measurable,
    Measure.map_map ((lift _).measurable.prodMap (lift _).measurable) ((Grand.coupe_measurable _).prodMk (Grand.coupe_measurable _))]
  congr 1
  funext x
  change (atTime (2 * n) (2 * n) (2 * n) n 0 (lift _ x), atTime (2 * n) (2 * n) (2 * n) n (n / 2) (lift _ x)) = (lift _ (Grand.coupe _ x), lift _ (Grand.coupe _ x))
  rw [atTime_lift _ _ _ _ hn, atTime_lift _ _ _ _ hn, e0, e1]

/-- **The two mutual informations are equal.** -/
theorem sectionsInformation_eq (β : ℝ) {n : ℕ} (hn : 0 < n) :
    sectionsInformation β n = Grand.information (Grand.loiSections β (2 * n) (2 * n) (2 * n) (⟨0, hn⟩ : Fin n) ⟨n / 2, Nat.div_lt_self hn one_lt_two⟩) := by
  change Grand.information (sectionsLaw β n) = _
  rw [sectionsLaw_eq β hn]
  exact Grand.information_map_equiv _ _ _

/-- The mutual information of the statement is finite for every real `β` and every even `n > 0`: test (M) is an inequality between two real numbers. -/
theorem sectionsInformation_ne_top (β : ℝ) {n : ℕ} (hn : 0 < n) (h2 : Even n) : sectionsInformation β n ≠ ∞ := by
  obtain ⟨C, hC0, hkb, φ, c, hφ, -⟩ := existe_estPropre_norme (mesTranche (2 * n) (2 * n) (2 * n)) (noyauT_continu β _ _ _) (noyauT_symm β _ _ _) (noyauT_pos β _ _ _)
  rw [sectionsInformation_eq β hn]
  exact (Grand.ZHaar_le_exp_information β _ _ _ h2 hn hφ).1

/-! ## The density of the joint law, in the words of the statement -/

/-- The kernel of `l + 1` steps in matrices and in quaternions. -/
theorem iter_transferKernel (β : ℝ) {a b c : ℕ} (l : ℕ) (x y : Lien3 a b c → Q) :
    Noyau.iter (sliceMeasure a b c) (transferKernel β a b c) l (lift _ x) (lift _ y) = cst β a b c 1 ^ (l + 1) * Noyau.iter (mesTranche a b c) (noyauT β a b c) l x y := by
  induction l generalizing x with
  | zero =>
    rw [zero_add, pow_one]
    exact transferKernel_eq β x y
  | succ l ih =>
    change ∫ t, transferKernel β a b c (lift _ x) t * Noyau.iter (sliceMeasure a b c) (transferKernel β a b c) l t (lift _ y) ∂(Measure.pi fun _ => haar) =
      _ * ∫ t, noyauT β a b c x t * Noyau.iter (mesTranche a b c) (noyauT β a b c) l t y ∂(Measure.pi fun _ => haarSU2)
    rw [integral_lift, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun t => ?_)
    have h1 := transferKernel_eq β x t
    have h2 := ih t
    change transferKernel β a b c (fun l => versSU2 (x l)) (fun l => versSU2 (t l)) * Noyau.iter (sliceMeasure a b c) (transferKernel β a b c) l (lift _ t) (lift _ y) = _
    rw [h1, h2]
    ring

/-- **The density of the joint law of the two sections, in the words of the statement.** For an even time `n = 2 (l + 1)`, the law `sectionsLaw β n` has the density `K_{l+1}(U, U')² / Z` with respect to the product
of the Haar measures of the two sections, where `K_{l+1}` is the kernel of `l + 1` steps of `transferKernel` and `Z` the partition function of the box `(2n)³ × n`. The time circle is cut in two arcs of the same
length: this is the reason for the square. -/
theorem sectionsLaw_density (β : ℝ) {n l : ℕ} (hl : n = l + 1 + (l + 1)) :
    sectionsLaw β n = ((sliceMeasure (2 * n) (2 * n) (2 * n)).prod (sliceMeasure (2 * n) (2 * n) (2 * n))).withDensity fun z =>
      ENNReal.ofReal (Noyau.iter (sliceMeasure (2 * n) (2 * n) (2 * n)) (transferKernel β (2 * n) (2 * n) (2 * n)) l z.1 z.2 ^ 2 / Z β (2 * n) (2 * n) (2 * n) n) := by
  have hn : 0 < n := by omega
  rw [sectionsLaw_eq β hn, Grand.loiSections_moitie β _ _ _ hl hn]
  generalize 2 * n = N
  set e := lift (Lien3 N N N) with he
  set R := Noyau.iter (mesTranche N N N) (noyauT β N N N) l with hR
  set R' := Noyau.iter (sliceMeasure N N N) (transferKernel β N N N) l with hR'
  have hRb : D4.MassGap.KernelPower.Bdd R := by rw [hR, iter_eq_kernelPower]; exact (bdd_of_borne (noyauT_borne β N N N)).iter l
  have hZ : ZHaar β N N N n = Noyau.hs (mesTranche N N N) R := by
    rw [ZHaar_cyc, hl, ← two_mul, Noyau.cyc_pair _ (noyauT_borne β N N N) (noyauT_symm β N N N) (l + 1) (by omega), Nat.add_sub_cancel]
  have hc : cst β N N N n = (cst β N N N 1 ^ (l + 1)) ^ 2 := by
    unfold cst
    rw [← pow_mul, ← Real.exp_nat_mul, hl]
    congr 1
    push_cast
    ring
  have hk : ∀ x y, R' (e x) (e y) = cst β N N N 1 ^ (l + 1) * R x y := fun x y => iter_transferKernel β l x y
  have hm' : Measurable fun z : Slice N N N × Slice N N N => ENNReal.ofReal (R' z.1 z.2 ^ 2 / Z β N N N n) := by
    have h1 : ∀ z : Slice N N N × Slice N N N, R' z.1 z.2 = cst β N N N 1 ^ (l + 1) * R (e.symm z.1) (e.symm z.2) := fun z => by
      rw [← hk, e.apply_symm_apply, e.apply_symm_apply]
    simp only [h1]
    exact (((measurable_const.mul (hRb.meas.comp ((e.symm.measurable.comp measurable_fst).prodMk (e.symm.measurable.comp measurable_snd)))).pow_const 2).div_const _).ennreal_ofReal
  have hp : MeasurePreserving (Prod.map e e) ((mesTranche N N N).prod (mesTranche N N N)) ((sliceMeasure N N N).prod (sliceMeasure N N N)) :=
    (lift_preserving (Lien3 N N N)).prod (lift_preserving (Lien3 N N N))
  ext S hS
  unfold Grand.loiCarre
  rw [Measure.map_apply hp.measurable hS, withDensity_apply _ (hp.measurable hS), withDensity_apply _ hS, ← hp.setLIntegral_comp_preimage hS hm']
  refine lintegral_congr fun z => ?_
  change _ = ENNReal.ofReal (R' (e z.1) (e z.2) ^ 2 / Z β N N N n)
  rw [hk, Z_eq, hZ, hc, mul_pow, mul_div_mul_left _ _ (pow_pos (pow_pos (cst_pos _ _ _ _ _) _) 2).ne']

end Bridge

/-- **Test (M) decides the rest**: the statement `OneSmallBox.MemoryTest`. For `β ≥ 0` and a positive multiple `n` of 4: if the mutual information of the two sections at the times `0` and `n / 2` of the periodic box
`(2n)³ × n`, under the Wilson measure, is at most `0.034` nat, then the three conclusions hold at the same `β`. -/
theorem memoryTest : MemoryTest := by
  intro β hβ n hn h4 hM
  unfold OneBoxMemory at hM
  rw [Bridge.sectionsInformation_eq β hn] at hM
  have c := Grand.Memory034.une_boite_memoire034 hβ hn h4 hM
  exact Bridge.conclusions_of_quat hn c.gap c.limit c.area

/-- Test (M) with the numerical hypothesis written out explicitly. -/
theorem memoryTest034 : ∀ β : ℝ, 0 ≤ β → ∀ n : ℕ, 0 < n → 4 ∣ n →
    sectionsInformation β n ≤ ENNReal.ofReal 0.034 → Conclusions β n := memoryTest

end OneSmallBox

#print axioms OneSmallBox.Bridge.wilsonMeasure_eq
#print axioms OneSmallBox.Bridge.sectionsLaw_eq
#print axioms OneSmallBox.Bridge.sectionsInformation_eq
#print axioms OneSmallBox.Bridge.sectionsInformation_ne_top
#print axioms OneSmallBox.Bridge.sectionsLaw_density
#print axioms OneSmallBox.memoryTest
