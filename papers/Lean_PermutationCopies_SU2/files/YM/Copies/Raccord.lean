import YM.Copies.Rectangles
import StatementGrand

/-!
# NEW FILE. The two ways of writing the SU(2) partition function of a periodic box agree

`boxW β L` (public group `SU(2)`, sites `∏ ZMod (L i)`) is `OneSmallBox.Z β (L 0) (L 1) (L 2) (L 3)` (matrices of the
special unitary group, sites `Fin a × Fin b × Fin c × Fin d`) of the elementary statement file `StatementGrand.lean`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open MeasureTheory PlanLean2
open scoped BigOperators Matrix.Norms.Frobenius

/-! ### The group -/

lemma su2_mem (u : S.El) : (u.val.val : Matrix (Fin 2) (Fin 2) ℂ) ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ :=
  Matrix.mem_specialUnitaryGroup_iff.mpr ⟨u.val.property, u.property⟩

/-- The public SU(2) and the special unitary group of Mathlib. -/
def isoSU2 : S.El ≃* OneSmallBox.SU2 where
  toFun u := ⟨u.val.val, su2_mem u⟩
  invFun g := ⟨⟨g.val, (Matrix.mem_specialUnitaryGroup_iff.mp g.property).1⟩, (Matrix.mem_specialUnitaryGroup_iff.mp g.property).2⟩
  left_inv _ := rfl
  right_inv _ := rfl
  map_mul' _ _ := rfl

lemma isoSU2_cont : Continuous isoSU2 :=
  Continuous.subtype_mk (continuous_subtype_val.comp continuous_subtype_val) _
lemma isoSU2_symm_cont : Continuous isoSU2.symm :=
  Continuous.subtype_mk (Continuous.subtype_mk continuous_subtype_val _) _

def homeoSU2 : S.El ≃ₜ OneSmallBox.SU2 := ⟨isoSU2.toEquiv, isoSU2_cont, isoSU2_symm_cont⟩

lemma haar_iso : MeasurePreserving isoSU2 (haarP S.El) OneSmallBox.haar := by
  haveI h1 : (haarP S.El).IsHaarMeasure := by unfold haarP; infer_instance
  haveI h2 : OneSmallBox.haar.IsHaarMeasure := by unfold OneSmallBox.haar; infer_instance
  haveI h3 : IsProbabilityMeasure OneSmallBox.haar :=
    ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts OneSmallBox.SU2))⟩
  have hm : Measurable isoSU2 := isoSU2_cont.measurable
  haveI h4 : ((haarP S.El).map isoSU2).IsHaarMeasure :=
    Measure.isHaarMeasure_map_of_isFiniteMeasure (haarP S.El) isoSU2.toMonoidHom isoSU2_cont isoSU2.surjective
  haveI h5 : IsProbabilityMeasure ((haarP S.El).map isoSU2) := Measure.isProbabilityMeasure_map hm.aemeasurable
  exact ⟨hm, Measure.isHaarMeasure_eq_of_isProbabilityMeasure _ _⟩

lemma price_half (u : S.El) : S.price u = 1 - OneSmallBox.halfTrace (isoSU2 u) := by
  rw [← priceZ_one]; unfold priceZ OneSmallBox.halfTrace; rw [Int.cast_one, one_mul]; rfl

/-! ### The sites -/

variable {a b c d : ℕ} [NeZero a] [NeZero b] [NeZero c] [NeZero d]

instance four_ne (i : Fin 4) : NeZero ((![a,b,c,d] : Fin 4 → ℕ) i) := by
  fin_cases i <;> (dsimp; infer_instance)

/-- `ZMod a` and `Fin a`. -/
def cyc (a : ℕ) [NeZero a] : ZMod a ≃ Fin a := (ZMod.finEquiv a).toEquiv.symm

lemma cyc_next (x : ZMod a) : cyc a (x + 1) = OneSmallBox.next (cyc a x) := by
  obtain ⟨m, rfl⟩ : ∃ m, a = m + 1 := ⟨a - 1, by have := NeZero.ne a; omega⟩
  have h : ∀ y : Fin (m+1), y + 1 = OneSmallBox.next y := fun y => by
    apply Fin.ext
    change (y + 1).val = (y.val + 1) % (m+1)
    rw [Fin.val_add, Fin.val_one', Nat.add_mod_mod]
  exact h x

def siteE : PlanLean2.Site (![a,b,c,d] : Fin 4 → ℕ) ≃ OneSmallBox.Site a b c d where
  toFun x := (cyc a (x 0), cyc b (x 1), cyc c (x 2), cyc d (x 3))
  invFun y := fun i => match i with
    | 0 => (cyc a).symm y.1
    | 1 => (cyc b).symm y.2.1
    | 2 => (cyc c).symm y.2.2.1
    | 3 => (cyc d).symm y.2.2.2
  left_inv x := by funext i; fin_cases i <;> exact Equiv.symm_apply_apply _ _
  right_inv y := by
    obtain ⟨y0,y1,y2,y3⟩ := y
    exact Prod.ext (Equiv.apply_symm_apply _ _) (Prod.ext (Equiv.apply_symm_apply _ _)
      (Prod.ext (Equiv.apply_symm_apply _ _) (Equiv.apply_symm_apply _ _)))

lemma siteE_step (x : PlanLean2.Site (![a,b,c,d] : Fin 4 → ℕ)) (i : Fin 4) :
    siteE (x + Pi.single i 1) = OneSmallBox.step a b c d (siteE x) i := by
  have hs (j : Fin 4) : (x + Pi.single i 1 : PlanLean2.Site (![a,b,c,d] : Fin 4 → ℕ)) j = if j = i then x j + 1 else x j := by
    by_cases h : j = i
    · subst h; simp
    · simp [h]
  unfold siteE OneSmallBox.step
  dsimp only [Equiv.coe_fn_mk]
  rw [hs, hs, hs, hs]
  fin_cases i
  · exact Prod.ext (cyc_next _) rfl
  · exact Prod.ext rfl (Prod.ext (cyc_next _) rfl)
  · exact Prod.ext rfl (Prod.ext rfl (Prod.ext (cyc_next _) rfl))
  · exact Prod.ext rfl (Prod.ext rfl (Prod.ext rfl (cyc_next _)))

def linkEq : Lien (![a,b,c,d] : Fin 4 → ℕ) ≃ OneSmallBox.Link a b c d := siteE.prodCongr (Equiv.refl _)

/-- The public variables from the matrices. -/
def lire (V : OneSmallBox.Link a b c d → OneSmallBox.SU2) : Lien (![a,b,c,d] : Fin 4 → ℕ) → S.El :=
  fun l => isoSU2.symm (V (linkEq l))

lemma lire_preserving : MeasurePreserving (lire (a := a) (b := b) (c := c) (d := d))
    (Measure.pi fun _ => OneSmallBox.haar) (Measure.pi fun _ => haarP S.El) := by
  haveI h3 : IsProbabilityMeasure OneSmallBox.haar :=
    ⟨Measure.haarMeasure_self (K₀ := (⊤ : TopologicalSpace.PositiveCompacts OneSmallBox.SU2))⟩
  have h1 := (measurePreserving_piCongrLeft (α := fun _ : OneSmallBox.Link a b c d => OneSmallBox.SU2)
    (fun _ => OneSmallBox.haar) (linkEq (a := a) (b := b) (c := c) (d := d))).symm
  have h2 : MeasurePreserving isoSU2.symm OneSmallBox.haar (haarP S.El) :=
    MeasurePreserving.symm homeoSU2.toMeasurableEquiv haar_iso
  have h4 : MeasurePreserving (fun (U : Lien (![a,b,c,d] : Fin 4 → ℕ) → OneSmallBox.SU2) l => isoSU2.symm (U l))
      (Measure.pi fun _ => OneSmallBox.haar) (Measure.pi fun _ => haarP S.El) :=
    measurePreserving_pi _ _ fun _ => h2
  exact h4.comp h1

lemma plaq_lire (V : OneSmallBox.Link a b c d → OneSmallBox.SU2) (x : PlanLean2.Site (![a,b,c,d] : Fin 4 → ℕ)) (q : OneSmallBox.Plane) :
    plaq (lire V) x q.val.1 q.val.2 = isoSU2.symm (OneSmallBox.plaquette a b c d V (siteE x, q)) := by
  unfold OneSmallBox.plaquette
  dsimp only
  rw [← siteE_step, ← siteE_step, map_mul, map_mul, map_mul, map_inv, map_inv]
  rfl

/-- **The two partition functions agree.** -/
theorem boxW_eq (β : ℝ) : boxW β (![a,b,c,d] : Fin 4 → ℕ) = OneSmallBox.Z β a b c d := by
  unfold boxW Zt OneSmallBox.Z
  have hp := lire_preserving (a := a) (b := b) (c := c) (d := d)
  have hcont : Continuous (dens (L := (![a,b,c,d] : Fin 4 → ℕ)) (wt β) (1 : S.El) (fun _ _ => false)) :=
    dens_continue (wt_poids β).cont 1 _
  rw [← hp.map_eq, integral_map hp.measurable.aemeasurable hcont.aestronglyMeasurable]
  refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
  change dens (wt β) 1 (fun _ _ => false) (lire V) = Real.exp (-β * OneSmallBox.action a b c d V)
  unfold dens OneSmallBox.action
  simp only [prod_planes']
  rw [Finset.mul_sum, Real.exp_sum, Fintype.prod_prod_type, ← siteE.prod_comp]
  refine Finset.prod_congr rfl fun x _ => Finset.prod_congr rfl fun q _ => ?_
  have h1 := plaq_lire V x q
  rw [h1, ite_self, one_mul]
  unfold wt
  rw [price_half, MulEquiv.apply_symm_apply]
end YM.Copies
