import KC_Mur4
import KC_Doux

/-! # Theorem 6 of the article: slabs of width one, joined in series

`V` is a finite transverse graph with edges `p e — q e` (the torus of the article, or any graph).
The slab of length `a = m+1` has the interior layers `x₀ = 1, …, m`; a spin of `S³` is
`(r, θ, φ)`, i.e. `(r e^{iθ}, √(1-r²) e^{iφ})`, with measure `r dr dθ dφ`. The spins at `x₀ = 0`
are `(1, 0)` and those at `x₀ = m+1` are `(e^{iΘ}, 0)`. For `a = 1` only the direct boundary
terms `β cos Θ` remain. -/

open MeasureTheory Real Filter Topology Finset

namespace YM.Mur

/-- Coordinates of one spin. -/
abbrev S := ℝ × T × T

instance : BorelSpace (T × T) := Prod.borelSpace
instance : BorelSpace S := Prod.borelSpace

/-- Haar measure of `S³` in these coordinates (up to the weight `r`). -/
noncomputable abbrev muS : Measure S :=
  (volume.restrict (Set.Icc (0:ℝ) 1)).prod
    ((AddCircle.haarAddCircle : Measure T).prod (AddCircle.haarAddCircle : Measure T))

noncomputable abbrev ms (I : Type*) [Fintype I] : Measure (I → S) := Measure.pi fun _ => muS

/-- The scalar product of two spins. -/
noncomputable def dot (u w : S) : ℝ :=
  u.1 * w.1 * cosT (u.2.1 - w.2.1) + √(1 - u.1 ^ 2) * √(1 - w.1 ^ 2) * cosT (u.2.2 - w.2.2)

/-- The rotation of the boundary colour. -/
noncomputable def rot (Θ : ℝ) (u : S) : S := (u.1, u.2.1 + (Θ : T), u.2.2)

lemma dot_rot (Θ : ℝ) (u w : S) : dot (rot Θ u) (rot Θ w) = dot u w := by
  unfold dot rot; simp only [add_sub_add_right_eq_sub]

/-- A spin with `r = 1` has no second component. -/
lemma dot_one_left (t p p' : T) (w : S) : dot (1, t, p) w = dot (1, t, p') w := by
  unfold dot; simp

lemma dot_one_right (t p p' : T) (u : S) : dot u (1, t, p) = dot u (1, t, p') := by
  unfold dot; simp

variable {V Et : Type*} [Fintype V] [DecidableEq V] [Fintype Et] (p q : Et → V)

/-- The layers of the slab of length `m+1`. -/
noncomputable def Ul (m : ℕ) (Θ : ℝ) (z : Fin m × V → S) (k : ℕ) (v : V) : S :=
  if k = 0 then (1, 0, 0) else if h : k - 1 < m then z (⟨k - 1, h⟩, v) else (1, (Θ : T), 0)

/-- `β` times the sum of the scalar products over the links of `m+2` layers. -/
noncomputable def Act (β : ℝ) (m : ℕ) (W : ℕ → V → S) : ℝ :=
  β * (∑ k ∈ range (m + 1), ∑ v, dot (W k v) (W (k + 1) v))
  + β * ∑ k ∈ range m, ∑ e, dot (W (k + 1) (p e)) (W (k + 1) (q e))

/-- **The slab partition function** `Z_a(Θ)`, `a = m+1`. -/
noncomputable def Zsl (β : ℝ) (m : ℕ) (Θ : ℝ) : ℝ :=
  ∫ z, (∏ x, (z x).1) * Real.exp (Act p q β m (Ul m Θ z)) ∂ms (Fin m × V)

/-! ### The measure -/

section Meas
variable {I : Type*} [Fintype I] [DecidableEq I]

def Ks (I : Type*) : Set (I → S) := Set.pi Set.univ fun _ => Set.Icc (0:ℝ) 1 ×ˢ Set.univ

lemma Ks_compact : IsCompact (Ks I) :=
  isCompact_univ_pi fun _ => isCompact_Icc.prod isCompact_univ

lemma ae_Ks : ∀ᵐ z ∂ms I, z ∈ Ks I := by
  have h : ∀ᵐ u ∂muS, u ∈ Set.Icc (0:ℝ) 1 ×ˢ (Set.univ : Set (T × T)) :=
    (Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem measurableSet_Icc)).mono
      fun u hu => ⟨hu, Set.mem_univ _⟩
  have : ∀ x : I, ∀ᵐ z ∂ms I, z x ∈ Set.Icc (0:ℝ) 1 ×ˢ (Set.univ : Set (T × T)) := fun x =>
    (Measure.quasiMeasurePreserving_eval (μ := fun _ : I => muS) x).ae h
  filter_upwards [ae_all_iff.2 this] with z hz
  exact fun x _ => hz x

lemma integ_s {h : (I → S) → ℝ} (ch : Continuous h) : Integrable h (ms I) := by
  obtain ⟨C, hC⟩ := (Ks_compact (I := I)).exists_bound_of_continuousOn ch.continuousOn
  exact Integrable.of_bound ch.aestronglyMeasurable C (ae_Ks.mono fun z hz => hC z hz)

/-- `∫ dr ∫ dθ ∫ dφ = ∫ d(r,θ,φ)`. -/
lemma integral_s {h : (I → S) → ℝ} (ch : Continuous h) :
    ∫ z, h z ∂ms I = ∫ r, ∫ θ, ∫ φ, h (fun x => (r x, θ x, φ x)) ∂hm I ∂hm I ∂cube I := by
  have m1 := measurePreserving_arrowProdEquivProdArrow ℝ (T × T) I
    (fun _ => volume.restrict (Set.Icc (0:ℝ) 1))
    (fun _ => (AddCircle.haarAddCircle : Measure T).prod AddCircle.haarAddCircle)
  have m2 := measurePreserving_arrowProdEquivProdArrow T T I
    (fun _ => AddCircle.haarAddCircle) (fun _ => AddCircle.haarAddCircle)
  have e := (m1.symm _).integral_comp' h
  rw [← e]
  have c : Continuous (fun w : (I → ℝ) × (I → T × T) => h (fun x => (w.1 x, w.2 x))) :=
    ch.comp (continuous_pi fun x => ((continuous_apply x).comp continuous_fst).prodMk
      ((continuous_apply x).comp continuous_snd))
  have i : Integrable (fun w : (I → ℝ) × (I → T × T) => h (fun x => (w.1 x, w.2 x)))
      ((cube I).prod (Measure.pi fun _ : I =>
        (AddCircle.haarAddCircle : Measure T).prod AddCircle.haarAddCircle)) := by
    obtain ⟨C, hC⟩ := ((cube_compact (I := I)).prod
      (isCompact_univ (X := I → T × T))).exists_bound_of_continuousOn c.continuousOn
    refine Integrable.of_bound c.aestronglyMeasurable C ?_
    exact (Measure.quasiMeasurePreserving_fst.ae ae_cube).mono
      fun w hw => hC w ⟨hw, Set.mem_univ _⟩
  refine (integral_prod _ i).trans (integral_congr_ae (Eventually.of_forall fun r => ?_))
  have e2 := (m2.symm _).integral_comp' (fun w : I → T × T => h (fun x => (r x, w x)))
  show ∫ w : I → T × T, h (fun x => (r x, w x)) ∂_ = _
  rw [← e2]
  have c2 : Continuous (fun w : (I → T) × (I → T) => h (fun x => (r x, w.1 x, w.2 x))) :=
    ch.comp (continuous_pi fun x => continuous_const.prodMk
      (((continuous_apply x).comp continuous_fst).prodMk
        ((continuous_apply x).comp continuous_snd)))
  exact integral_prod _ (integrable_cont ((hm I).prod (hm I)) c2)

/-- Fubini for a decomposition of the sites into three families. -/
lemma integral_three {α β γ : Type*} [Fintype α] [Fintype β] [Fintype γ]
    [DecidableEq α] [DecidableEq β] [DecidableEq γ] (e : α ⊕ (β ⊕ γ) ≃ I)
    (G : (α → S) → (β → S) → (γ → S) → (I → S))
    (hG : ∀ a b c i, G a b c (e i) = Sum.elim a (Sum.elim b c) i)
    {g : (I → S) → ℝ} (cg : Continuous g) :
    ∫ z, g z ∂ms I = ∫ a, ∫ b, ∫ c, g (G a b c) ∂ms γ ∂ms β ∂ms α := by
  have cG : Continuous (fun w : (α → S) × ((β → S) × (γ → S)) => G w.1 w.2.1 w.2.2) := by
    refine continuous_pi fun x => ?_
    obtain ⟨i, rfl⟩ := e.surjective x
    simp only [hG]
    rcases i with i | i | i
    · exact (continuous_apply i).comp continuous_fst
    · exact (continuous_apply i).comp (continuous_fst.comp continuous_snd)
    · exact (continuous_apply i).comp (continuous_snd.comp continuous_snd)
  have m1 := measurePreserving_piCongrLeft (fun _ : I => muS) e
  have m2 := measurePreserving_sumPiEquivProdPi_symm (fun _ : α ⊕ (β ⊕ γ) => muS)
  have m3 := measurePreserving_sumPiEquivProdPi_symm (fun _ : β ⊕ γ => muS)
  have m := (m1.comp m2).comp ((MeasurePreserving.id (ms α)).prod m3)
  set Φ := ((MeasurableEquiv.prodCongr (MeasurableEquiv.refl (α → S))
      (MeasurableEquiv.sumPiEquivProdPi (fun _ : β ⊕ γ => S)).symm).trans
    ((MeasurableEquiv.sumPiEquivProdPi (fun _ : α ⊕ (β ⊕ γ) => S)).symm.trans
      (MeasurableEquiv.piCongrLeft (fun _ => S) e))) with hΦ
  have mΦ : MeasurePreserving Φ ((ms α).prod ((ms β).prod (ms γ))) (ms I) := m
  have eΦ : ∀ w, Φ w = G w.1 w.2.1 w.2.2 := by
    intro w
    funext x
    obtain ⟨i, rfl⟩ := e.surjective x
    rw [hG]
    show (MeasurableEquiv.piCongrLeft (fun _ => S) e)
      ((MeasurableEquiv.sumPiEquivProdPi (fun _ : α ⊕ (β ⊕ γ) => S)).symm
        (w.1, (MeasurableEquiv.sumPiEquivProdPi (fun _ : β ⊕ γ => S)).symm w.2)) (e i) = _
    rw [MeasurableEquiv.piCongrLeft_apply_apply]
    rcases i with i | i | i <;> rfl
  rw [← mΦ.integral_comp' g]
  simp only [eΦ]
  have i1 : Integrable (fun w : (α → S) × ((β → S) × (γ → S)) => g (G w.1 w.2.1 w.2.2))
      ((ms α).prod ((ms β).prod (ms γ))) := by
    have c := cg.comp cG
    haveI : BorelSpace ((β → S) × (γ → S)) := Prod.borelSpace
    haveI : BorelSpace ((α → S) × ((β → S) × (γ → S))) := Prod.borelSpace
    obtain ⟨C, hC⟩ := ((Ks_compact (I := α)).prod ((Ks_compact (I := β)).prod
      (Ks_compact (I := γ)))).exists_bound_of_continuousOn c.continuousOn
    refine Integrable.of_bound c.aestronglyMeasurable C ?_
    have h1 : ∀ᵐ w ∂((ms α).prod ((ms β).prod (ms γ))), w.1 ∈ Ks α :=
      Measure.quasiMeasurePreserving_fst.ae ae_Ks
    have h23 : ∀ᵐ w ∂((ms β).prod (ms γ)), w.1 ∈ Ks β ∧ w.2 ∈ Ks γ :=
      (Measure.quasiMeasurePreserving_fst.ae ae_Ks).and
        (Measure.quasiMeasurePreserving_snd.ae ae_Ks)
    have h2 : ∀ᵐ w ∂((ms α).prod ((ms β).prod (ms γ))), w.2.1 ∈ Ks β ∧ w.2.2 ∈ Ks γ :=
      Measure.quasiMeasurePreserving_snd.ae h23
    filter_upwards [h1, h2] with w a b
    exact hC w ⟨a, b⟩
  rw [integral_prod _ i1]
  refine integral_congr_ae (Eventually.of_forall fun a => ?_)
  have c' : Continuous (fun w : (β → S) × (γ → S) => g (G a w.1 w.2)) :=
    cg.comp (cG.comp (continuous_const.prodMk continuous_id))
  have i2 : Integrable (fun w : (β → S) × (γ → S) => g (G a w.1 w.2)) ((ms β).prod (ms γ)) := by
    obtain ⟨C, hC⟩ := ((Ks_compact (I := β)).prod
      (Ks_compact (I := γ))).exists_bound_of_continuousOn c'.continuousOn
    refine Integrable.of_bound c'.aestronglyMeasurable C ?_
    filter_upwards [(Measure.quasiMeasurePreserving_fst (μ := ms β) (ν := ms γ)).ae ae_Ks,
      (Measure.quasiMeasurePreserving_snd (μ := ms β) (ν := ms γ)).ae ae_Ks] with w a b
    exact hC w ⟨a, b⟩
  exact integral_prod _ i2

/-- A transformation of the single spins preserves the product measure. -/
lemma integral_site (f : S ≃ᵐ S) (mf : MeasurePreserving f muS muS) (g : (I → S) → ℝ) :
    ∫ z, g (fun x => f (z x)) ∂ms I = ∫ z, g z ∂ms I := by
  have mp : MeasurePreserving (MeasurableEquiv.piCongrRight fun _ : I => f) (ms I) (ms I) :=
    measurePreserving_pi _ _ (fun _ => mf)
  exact mp.integral_comp' g

end Meas

noncomputable def rotE (Θ : ℝ) : S ≃ᵐ S :=
  MeasurableEquiv.prodCongr (MeasurableEquiv.refl ℝ)
    (MeasurableEquiv.prodCongr (MeasurableEquiv.addRight (Θ : T)) (MeasurableEquiv.refl T))

lemma mp_rot (Θ : ℝ) : MeasurePreserving (rotE Θ) muS muS :=
  (MeasurePreserving.id _).prod
    ((measurePreserving_add_right AddCircle.haarAddCircle (Θ : T)).prod (MeasurePreserving.id _))

noncomputable def negE : S ≃ᵐ S :=
  MeasurableEquiv.prodCongr (MeasurableEquiv.refl ℝ)
    (MeasurableEquiv.prodCongr (MeasurableEquiv.neg T) (MeasurableEquiv.refl T))

lemma mp_neg : MeasurePreserving negE muS muS :=
  (MeasurePreserving.id _).prod
    ((Measure.measurePreserving_neg AddCircle.haarAddCircle).prod (MeasurePreserving.id _))

/-! ### Continuity, parity and regularity of `Z_a` -/

lemma cosT_neg (x : T) : cosT (-x) = cosT x := by
  induction x using QuotientAddGroup.induction_on with | _ x => exact Real.cos_neg x

lemma cont_dot {α : Type*} [TopologicalSpace α] {f g : α → S} (cf : Continuous f)
    (cg : Continuous g) : Continuous (fun a => dot (f a) (g a)) := by
  have r : ∀ {h : α → S}, Continuous h → Continuous (fun a => (h a).1) :=
    fun ch => continuous_fst.comp ch
  have t : ∀ {h : α → S}, Continuous h → Continuous (fun a => (h a).2.1) :=
    fun ch => continuous_fst.comp (continuous_snd.comp ch)
  have s : ∀ {h : α → S}, Continuous h → Continuous (fun a => (h a).2.2) :=
    fun ch => continuous_snd.comp (continuous_snd.comp ch)
  have rb : ∀ {h : α → S}, Continuous h → Continuous (fun a => √(1 - (h a).1 ^ 2)) :=
    fun ch => Real.continuous_sqrt.comp (continuous_const.sub ((r ch).pow 2))
  unfold dot
  exact (((r cf).mul (r cg)).mul (cont_cosT.comp ((t cf).sub (t cg)))).add
    (((rb cf).mul (rb cg)).mul (cont_cosT.comp ((s cf).sub (s cg))))

lemma cont_Ul {α : Type*} [TopologicalSpace α] {m : ℕ} {Θ : α → ℝ} {z : α → Fin m × V → S}
    (cΘ : Continuous Θ) (cz : Continuous z) (k : ℕ) (v : V) :
    Continuous (fun a => Ul m (Θ a) (z a) k v) := by
  unfold Ul
  split_ifs
  · exact continuous_const
  · exact (continuous_apply _).comp cz
  · exact continuous_const.prodMk (((AddCircle.continuous_mk' (2 * π)).comp cΘ).prodMk
      continuous_const)

lemma cont_Act {α : Type*} [TopologicalSpace α] (β : ℝ) (m : ℕ) {W : α → ℕ → V → S}
    (cW : ∀ k v, Continuous (fun a => W a k v)) : Continuous (fun a => Act p q β m (W a)) := by
  unfold Act
  exact (continuous_const.mul (continuous_finset_sum _ fun k _ =>
    continuous_finset_sum _ fun v _ => cont_dot (cW _ _) (cW _ _))).add
    (continuous_const.mul (continuous_finset_sum _ fun k _ =>
      continuous_finset_sum _ fun e _ => cont_dot (cW _ _) (cW _ _)))

lemma cont_weight {I : Type*} [Fintype I] : Continuous (fun z : I → S => ∏ x, (z x).1) :=
  continuous_finset_prod _ fun x _ => continuous_fst.comp (continuous_apply x)

lemma Zsl_pos (β : ℝ) (m : ℕ) (Θ : ℝ) : 0 < Zsl p q β m Θ := by
  have c : Continuous (fun z : Fin m × V → S =>
      (∏ x, (z x).1) * Real.exp (Act p q β m (Ul m Θ z))) :=
    cont_weight.mul (cont_Act p q β m fun k v => cont_Ul continuous_const continuous_id k v).rexp
  refine (integral_pos_iff_support_of_nonneg_ae (ae_Ks.mono fun z hz => ?_) (integ_s c)).2 ?_
  · exact mul_nonneg (prod_nonneg fun x _ => (hz x (Set.mem_univ _)).1.1) (Real.exp_pos _).le
  · have sub : Set.pi Set.univ (fun _ : Fin m × V => Set.Ioc (0:ℝ) 1 ×ˢ (Set.univ : Set (T × T)))
        ⊆ Function.support (fun z => (∏ x, (z x).1) * Real.exp (Act p q β m (Ul m Θ z))) := by
      intro z hz
      exact (mul_pos (prod_pos fun x _ => (hz x (Set.mem_univ _)).1.1) (Real.exp_pos _)).ne'
    refine lt_of_lt_of_le ?_ (measure_mono sub)
    rw [Measure.pi_pi]
    have one : muS (Set.Ioc (0:ℝ) 1 ×ˢ (Set.univ : Set (T × T))) = 1 := by
      rw [Measure.prod_prod, Measure.restrict_apply measurableSet_Ioc,
        Set.inter_eq_left.2 Set.Ioc_subset_Icc_self, Real.volume_Ioc, measure_univ]
      simp
    simp [one]

/-- `Z_a(-Θ) = Z_a(Θ)`. -/
lemma Zsl_even (β : ℝ) (m : ℕ) (Θ : ℝ) : Zsl p q β m (-Θ) = Zsl p q β m Θ := by
  unfold Zsl
  rw [← integral_site negE mp_neg
    (fun z => (∏ x, (z x).1) * Real.exp (Act p q β m (Ul m Θ z)))]
  refine integral_congr_ae (Eventually.of_forall fun z => ?_)
  set ν : S → S := fun u => (u.1, -u.2.1, u.2.2) with hν
  have ed : ∀ u w, dot (ν u) (ν w) = dot u w := by
    intro u w
    unfold dot
    simp only [hν]
    rw [show -u.2.1 - -w.2.1 = -(u.2.1 - w.2.1) by abel, cosT_neg]
  have eU : ∀ k v, Ul m (-Θ) z k v = ν (Ul m Θ (fun x => negE (z x)) k v) := by
    intro k v
    unfold Ul
    split_ifs
    · simp [hν]
    · show _ = ν (negE (z _))
      simp only [hν]
      show _ = ((z _).1, - -(z _).2.1, (z _).2.2)
      rw [neg_neg]
    · simp only [hν, AddCircle.coe_neg]
  show _ * _ = (∏ x, (negE (z x)).1) * _
  congr 2
  unfold Act
  simp only [eU, ed]

/-- Affine in `(cos t, sin t)`. -/
def Aff (h : ℝ → ℝ) : Prop := ∃ a b c : ℝ, ∀ t, h t = a + b * Real.cos t + c * Real.sin t

lemma Aff.add {f g : ℝ → ℝ} (hf : Aff f) (hg : Aff g) : Aff (fun t => f t + g t) := by
  obtain ⟨a, b, c, hf⟩ := hf
  obtain ⟨a', b', c', hg⟩ := hg
  exact ⟨a + a', b + b', c + c', fun t => by simp only [hf, hg]; ring⟩

lemma Aff.const (a : ℝ) : Aff (fun _ => a) := ⟨a, 0, 0, fun t => by ring⟩

lemma Aff.mul (k : ℝ) {f : ℝ → ℝ} (hf : Aff f) : Aff (fun t => k * f t) := by
  obtain ⟨a, b, c, hf⟩ := hf
  exact ⟨k * a, k * b, k * c, fun t => by simp only [hf]; ring⟩

lemma Aff.sum {ι : Type*} (s : Finset ι) {f : ι → ℝ → ℝ} (h : ∀ i ∈ s, Aff (f i)) :
    Aff (fun t => ∑ i ∈ s, f i t) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using Aff.const 0
  | insert i s hi ih =>
    simp only [Finset.sum_insert hi]
    exact Aff.add (h i (mem_insert_self _ _)) (ih fun j hj => h j (mem_insert_of_mem hj))

/-- The action is `C + A cos Θ + B sin Θ`. -/
lemma Act_trig (β : ℝ) (m : ℕ) (z : Fin m × V → S) (Θ : ℝ) :
    Act p q β m (Ul m Θ z)
      = (Act p q β m (Ul m (π / 2) z) + Act p q β m (Ul m (-(π / 2)) z)) / 2
        + (Act p q β m (Ul m 0 z) - (Act p q β m (Ul m (π / 2) z)
            + Act p q β m (Ul m (-(π / 2)) z)) / 2) * Real.cos Θ
        + (Act p q β m (Ul m (π / 2) z) - Act p q β m (Ul m (-(π / 2)) z)) / 2 * Real.sin Θ := by
  -- every term is affine in `(cos Θ, sin Θ)`
  have cs : ∀ (x : T), Aff (fun t => cosT (x - (t : T))) ∧ Aff (fun t => cosT ((t : T) - x)) := by
    intro x
    induction x using QuotientAddGroup.induction_on with | _ x => ?_
    constructor
    · refine ⟨0, Real.cos x, Real.sin x, fun t => ?_⟩
      show Real.cos (x - t) = _
      rw [Real.cos_sub]; ring
    · refine ⟨0, Real.cos x, Real.sin x, fun t => ?_⟩
      show Real.cos (t - x) = _
      rw [Real.cos_sub]; ring
  have cT : Aff (fun t => cosT ((t : T) - (t : T))) := by
    simp only [sub_self]; exact Aff.const _
  have pair : ∀ (k k' : ℕ) (v v' : V), Aff (fun t => dot (Ul m t z k v) (Ul m t z k' v')) := by
    intro k k' v v'
    have form : ∀ (k : ℕ) (v : V), (∃ u : S, ∀ t, Ul m t z k v = u) ∨
        (∀ t : ℝ, Ul m t z k v = (1, (t : T), 0)) := by
      intro k v
      unfold Ul
      split_ifs
      · exact Or.inl ⟨_, fun _ => rfl⟩
      · exact Or.inl ⟨_, fun _ => rfl⟩
      · exact Or.inr fun _ => rfl
    rcases form k v with ⟨u, hu⟩ | hu <;> rcases form k' v' with ⟨w, hw⟩ | hw <;>
      simp only [hu, hw]
    · exact Aff.const _
    · show Aff (fun t => u.1 * 1 * cosT (u.2.1 - (t : T))
        + √(1 - u.1 ^ 2) * √(1 - 1 ^ 2) * cosT (u.2.2 - 0))
      exact Aff.add (Aff.mul _ (cs u.2.1).1) (Aff.const _)
    · show Aff (fun t => 1 * w.1 * cosT ((t : T) - w.2.1)
        + √(1 - 1 ^ 2) * √(1 - w.1 ^ 2) * cosT (0 - w.2.2))
      exact Aff.add (Aff.mul _ (cs w.2.1).2) (Aff.const _)
    · show Aff (fun t => 1 * 1 * cosT ((t : T) - (t : T))
        + √(1 - 1 ^ 2) * √(1 - 1 ^ 2) * cosT (0 - 0))
      exact Aff.add (Aff.mul _ cT) (Aff.const _)
  have all : Aff (fun t => Act p q β m (Ul m t z)) := by
    unfold Act
    exact Aff.add (Aff.mul _ (Aff.sum _ fun k _ => Aff.sum _ fun v _ => pair _ _ _ _))
      (Aff.mul _ (Aff.sum _ fun k _ => Aff.sum _ fun e _ => pair _ _ _ _))
  obtain ⟨a, b, c, h⟩ := all
  simp only [h, Real.cos_pi_div_two, Real.sin_pi_div_two, Real.cos_neg, Real.sin_neg,
    Real.cos_zero, Real.sin_zero]
  ring

/-- `log Z_a` is twice differentiable. -/
lemma Zsl_regular (β : ℝ) (m : ℕ) :
    Differentiable ℝ (fun Θ => Real.log (Zsl p q β m Θ)) ∧
    Differentiable ℝ (deriv (fun Θ => Real.log (Zsl p q β m Θ))) := by
  set μ := ms (Fin m × V)
  set w := fun z : Fin m × V → S => ∏ x, (z x).1 with hw
  set A0 := fun (t : ℝ) (z : Fin m × V → S) => Act p q β m (Ul m t z) with hA0
  set C := fun z => (A0 (π / 2) z + A0 (-(π / 2)) z) / 2 with hC
  set A := fun z => A0 0 z - C z with hA
  set B := fun z => (A0 (π / 2) z - A0 (-(π / 2)) z) / 2 with hB
  set S0 := fun (t : ℝ) z => C z + A z * Real.cos t + B z * Real.sin t with hS0
  set S1 := fun (t : ℝ) z => A z * (-Real.sin t) + B z * Real.cos t with hS1
  set S2 := fun (t : ℝ) z => A z * (-Real.cos t) + B z * (-Real.sin t) with hS2
  have cA0 : ∀ t, Continuous (A0 t) := fun t =>
    cont_Act p q β m fun k v => cont_Ul continuous_const continuous_id k v
  have cC : Continuous C := ((cA0 _).add (cA0 _)).div_const _
  have cA : Continuous A := (cA0 _).sub cC
  have cB : Continuous B := ((cA0 _).sub (cA0 _)).div_const _
  have cw : Continuous w := cont_weight
  have snd : ∀ {f : (Fin m × V → S) → ℝ}, Continuous f →
      Continuous (fun x : ℝ × (Fin m × V → S) => f x.2) := fun cf => cf.comp continuous_snd
  have c0 : Continuous (Function.uncurry S0) :=
    ((snd cC).add ((snd cA).mul (Real.continuous_cos.comp continuous_fst))).add
      ((snd cB).mul (Real.continuous_sin.comp continuous_fst))
  have c1 : Continuous (Function.uncurry S1) :=
    ((snd cA).mul (Real.continuous_sin.comp continuous_fst).neg).add
      ((snd cB).mul (Real.continuous_cos.comp continuous_fst))
  have c2 : Continuous (Function.uncurry S2) :=
    ((snd cA).mul (Real.continuous_cos.comp continuous_fst).neg).add
      ((snd cB).mul (Real.continuous_sin.comp continuous_fst).neg)
  have d0 : ∀ t z, HasDerivAt (fun s => S0 s z) (S1 t z) t := fun t z =>
    (((Real.hasDerivAt_cos t).const_mul (A z)).const_add (C z)).add
      ((Real.hasDerivAt_sin t).const_mul (B z))
  have d1 : ∀ t z, HasDerivAt (fun s => S1 s z) (S2 t z) t := fun t z =>
    (((Real.hasDerivAt_sin t).neg).const_mul (A z)).add ((Real.hasDerivAt_cos t).const_mul (B z))
  have der : ∀ (f f' : ℝ → (Fin m × V → S) → ℝ), Continuous (Function.uncurry f) →
      Continuous (Function.uncurry f') → (∀ t z, HasDerivAt (fun s => f s z) (f' t z) t) →
      ∀ t, HasDerivAt (fun s => ∫ z, f s z ∂μ) (∫ z, f' t z ∂μ) t := by
    intro f f' cf cf' d t
    have slice : ∀ {g : ℝ → (Fin m × V → S) → ℝ}, Continuous (Function.uncurry g) →
        ∀ s, Continuous (g s) := fun hg s => hg.comp (Continuous.prodMk_right s)
    obtain ⟨K, hK⟩ := ((isCompact_closedBall t (1:ℝ)).prod
      (Ks_compact (I := Fin m × V))).exists_bound_of_continuousOn cf'.continuousOn
    exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := μ) (F := f) (F' := f')
      (x₀ := t) (s := Metric.ball t 1) (bound := fun _ => K) (Metric.ball_mem_nhds _ one_pos)
      (Eventually.of_forall fun s => (slice cf s).aestronglyMeasurable)
      (integ_s (slice cf t)) (slice cf' t).aestronglyMeasurable
      (ae_Ks.mono fun z hz s hs => hK (s, z) ⟨Metric.ball_subset_closedBall hs, hz⟩)
      (integrable_const K) (Eventually.of_forall fun z s _ => d s z)).2
  have ww : Continuous (Function.uncurry fun (_ : ℝ) z => w z) := snd cw
  have D0 := der (fun t z => w z * Real.exp (S0 t z))
    (fun t z => w z * (Real.exp (S0 t z) * S1 t z)) (ww.mul c0.rexp) (ww.mul (c0.rexp.mul c1))
    (fun t z => (d0 t z).exp.const_mul _)
  have D1 := der (fun t z => w z * (Real.exp (S0 t z) * S1 t z))
    (fun t z => w z * (Real.exp (S0 t z) * S1 t z * S1 t z + Real.exp (S0 t z) * S2 t z))
    (ww.mul (c0.rexp.mul c1)) (ww.mul (((c0.rexp.mul c1).mul c1).add (c0.rexp.mul c2)))
    (fun t z => ((d0 t z).exp.mul (d1 t z)).const_mul _)
  have eZ : ∀ t, Zsl p q β m t = ∫ z, w z * Real.exp (S0 t z) ∂μ := by
    intro t
    unfold Zsl
    refine integral_congr_ae (Eventually.of_forall fun z => ?_)
    show w z * Real.exp (A0 t z) = w z * Real.exp (S0 t z)
    congr 2
    exact Act_trig p q β m z t
  have pos : ∀ t, 0 < ∫ z, w z * Real.exp (S0 t z) ∂μ := fun t => eZ t ▸ Zsl_pos p q β m t
  have eF : (fun Θ => Real.log (Zsl p q β m Θ))
      = fun t => Real.log (∫ z, w z * Real.exp (S0 t z) ∂μ) := funext fun t => by rw [eZ]
  rw [eF]
  have dl := fun t => (D0 t).log (pos t).ne'
  refine ⟨fun t => (dl t).differentiableAt, ?_⟩
  rw [show deriv (fun t => Real.log (∫ z, w z * Real.exp (S0 t z) ∂μ))
    = fun t => (∫ z, w z * (Real.exp (S0 t z) * S1 t z) ∂μ) / ∫ z, w z * Real.exp (S0 t z) ∂μ
    from funext fun t => (dl t).deriv]
  exact fun t => ((D1 t).div (D0 t) (pos t).ne').differentiableAt

/-! ### Cutting the long slab at a frozen layer -/

variable (β : ℝ) (hβ : 0 ≤ β) (m m' : ℕ)

/-- Sites, links, boundary fields and the attachments of the layer `x₀ = m+1` of the slab of
length `m+m'+2`. -/
def big : Data (Fin (m + m' + 1) × V) ((Fin (m + m' + 1) × Et) ⊕ (Fin (m + m') × V)) (V ⊕ V) V where
  src := Sum.elim (fun x => (x.1, p x.2)) (fun x => (x.1.castSucc, x.2))
  tgt := Sum.elim (fun x => (x.1, q x.2)) (fun x => (x.1.succ, x.2))
  J := fun _ => β
  s := Sum.elim (fun v => (0, v)) (fun v => (Fin.last _, v))
  h := fun _ => β
  t := fun v => (⟨m, by omega⟩, v)
  a := fun _ => 1
  J0 := fun _ => hβ
  h0 := fun _ => hβ
  a0 := fun _ => zero_le_one

/-- The field angles: `0` at the bottom, `Θt` at the top. -/
def fld (Θt : ℝ) : V ⊕ V → ℝ := Sum.elim (fun _ => 0) (fun _ => Θt)

lemma expo_big (Θt : ℝ) (g : V → ℝ) (r : Fin (m + m' + 1) × V → ℝ)
    (θ φ : Fin (m + m' + 1) × V → T) :
    expo (big p q β hβ m m') 0 (fld Θt) g r θ φ
      = Act p q β (m + m' + 1) (Ul (m + m' + 1) Θt (fun x => (r x, θ x, φ x))) := by
  set z : Fin (m + m' + 1) × V → S := fun x => (r x, θ x, φ x) with hz
  set W := Ul (m + m' + 1) Θt z with hW
  have inner : ∀ (k : Fin (m + m' + 1)) v, W (k.val + 1) v = z (k, v) := by
    intro k v
    have hk : k.val + 1 - 1 < m + m' + 1 := by have := k.isLt; omega
    simp only [hW, Ul, if_neg (Nat.succ_ne_zero _), dif_pos hk]
    congr 1
  have bot : ∀ v, W 0 v = (1, 0, 0) := fun v => by simp [hW, Ul]
  have top : ∀ v, W (m + m' + 2) v = (1, (Θt : T), 0) := by
    intro v
    simp only [hW, Ul]
    rw [if_neg (by omega), dif_neg (by omega)]
  have e1 : ∀ e : (Fin (m + m' + 1) × Et) ⊕ (Fin (m + m') × V),
      r ((big p q β hβ m m').src e) * r ((big p q β hβ m m').tgt e)
          * cosT (θ ((big p q β hβ m m').src e) - θ ((big p q β hβ m m').tgt e))
        + rb r ((big p q β hβ m m').src e) * rb r ((big p q β hβ m m').tgt e)
          * cosT (φ ((big p q β hβ m m').src e) - φ ((big p q β hβ m m').tgt e))
      = dot (z ((big p q β hβ m m').src e)) (z ((big p q β hβ m m').tgt e)) := fun e => rfl
  have f0 : ∀ u : S, dot (1, 0, 0) u = u.1 * cosT (u.2.1 - ((0:ℝ) : T)) := by
    intro u
    unfold dot
    simp only [one_pow, sub_self, Real.sqrt_zero, zero_mul, add_zero, one_mul,
      AddCircle.coe_zero, sub_zero, zero_sub, cosT_neg]
  have f1 : ∀ u : S, dot u (1, (Θt : T), 0) = u.1 * cosT (u.2.1 - (Θt : T)) := by
    intro u
    unfold dot
    simp only [one_pow, sub_self, Real.sqrt_zero, mul_zero, zero_mul, add_zero, mul_one]
  have vert : ∑ k ∈ range (m + m' + 1 + 1), ∑ v, dot (W k v) (W (k + 1) v)
      = (∑ v, dot (1, 0, 0) (z (0, v)))
        + (∑ k : Fin (m + m'), ∑ v, dot (z (k.castSucc, v)) (z (k.succ, v)))
        + ∑ v, dot (z (Fin.last _, v)) (1, (Θt : T), 0) := by
    rw [sum_range_succ, sum_range_succ']
    have a : ∑ v, dot (W 0 v) (W (0 + 1) v) = ∑ v, dot (1, 0, 0) (z (0, v)) :=
      sum_congr rfl fun v _ => congrArg₂ dot (bot v) (inner 0 v)
    have b : ∑ k ∈ range (m + m'), ∑ v, dot (W (k + 1) v) (W (k + 1 + 1) v)
        = ∑ k : Fin (m + m'), ∑ v, dot (z (k.castSucc, v)) (z (k.succ, v)) := by
      rw [← Fin.sum_univ_eq_sum_range (fun k => ∑ v, dot (W (k + 1) v) (W (k + 1 + 1) v))]
      refine sum_congr rfl fun k _ => sum_congr rfl fun v _ => ?_
      exact congrArg₂ dot (inner k.castSucc v) (inner k.succ v)
    have c : ∑ v, dot (W (m + m' + 1) v) (W (m + m' + 1 + 1) v)
        = ∑ v, dot (z (Fin.last _, v)) (1, (Θt : T), 0) := by
      exact sum_congr rfl fun v _ => congrArg₂ dot (inner (Fin.last _) v) (top v)
    rw [a, b, c]; ring
  have hor : ∑ k ∈ range (m + m' + 1), ∑ e, dot (W (k + 1) (p e)) (W (k + 1) (q e))
      = ∑ k : Fin (m + m' + 1), ∑ e, dot (z (k, p e)) (z (k, q e)) := by
    rw [← Fin.sum_univ_eq_sum_range (fun k => ∑ e, dot (W (k + 1) (p e)) (W (k + 1) (q e)))]
    exact sum_congr rfl fun k _ => sum_congr rfl fun e _ => by rw [inner, inner]
  unfold Act
  rw [vert, hor]
  unfold expo
  rw [zero_mul, add_zero]
  simp only [e1]
  rw [Fintype.sum_sum_type, Fintype.sum_sum_type]
  have hb : ∑ v, (big p q β hβ m m').h (.inl v) * r ((big p q β hβ m m').s (.inl v))
        * cosT (θ ((big p q β hβ m m').s (.inl v)) - (fld (V := V) Θt (.inl v) : T))
      = β * ∑ v, dot (1, 0, 0) (z (0, v)) := by
    rw [mul_sum]
    refine sum_congr rfl fun v _ => ?_
    rw [f0]
    show β * r (0, v) * cosT (θ (0, v) - ((0:ℝ) : T)) = β * (r (0, v) * _)
    rw [mul_assoc]
  have ht : ∑ v, (big p q β hβ m m').h (.inr v) * r ((big p q β hβ m m').s (.inr v))
        * cosT (θ ((big p q β hβ m m').s (.inr v)) - (fld (V := V) Θt (.inr v) : T))
      = β * ∑ v, dot (z (Fin.last _, v)) (1, (Θt : T), 0) := by
    rw [mul_sum]
    refine sum_congr rfl fun v _ => ?_
    rw [f1]
    show β * r (Fin.last _, v) * cosT (θ (Fin.last _, v) - (Θt : T))
      = β * (r (Fin.last _, v) * _)
    rw [mul_assoc]
  rw [hb, ht]
  have l1 : ∑ x : Fin (m + m' + 1) × Et, (big p q β hβ m m').J (.inl x)
        * dot (z ((big p q β hβ m m').src (.inl x))) (z ((big p q β hβ m m').tgt (.inl x)))
      = β * ∑ k : Fin (m + m' + 1), ∑ e, dot (z (k, p e)) (z (k, q e)) := by
    rw [Fintype.sum_prod_type, mul_sum]
    exact sum_congr rfl fun k _ => by rw [mul_sum]; rfl
  have l2 : ∑ x : Fin (m + m') × V, (big p q β hβ m m').J (.inr x)
        * dot (z ((big p q β hβ m m').src (.inr x))) (z ((big p q β hβ m m').tgt (.inr x)))
      = β * ∑ k : Fin (m + m'), ∑ v, dot (z (k.castSucc, v)) (z (k.succ, v)) := by
    rw [Fintype.sum_prod_type, mul_sum]
    exact sum_congr rfl fun k _ => by rw [mul_sum]; rfl
  rw [l1, l2]
  ring

/-- Sites of the long slab: before, on, and after the frozen layer. -/
def toSite : (Fin m × V) ⊕ (V ⊕ (Fin m' × V)) → Fin (m + m' + 1) × V
  | .inl x => (⟨x.1.val, by have := x.1.isLt; omega⟩, x.2)
  | .inr (.inl v) => (⟨m, by omega⟩, v)
  | .inr (.inr x) => (⟨m + 1 + x.1.val, by have := x.1.isLt; omega⟩, x.2)

lemma toSite_bij : Function.Bijective (toSite (V := V) m m') := by
  rw [Fintype.bijective_iff_injective_and_card]
  constructor
  · rintro (⟨i, v⟩ | v | ⟨i, v⟩) (⟨j, w⟩ | w | ⟨j, w⟩) h <;>
      simp only [toSite, Prod.mk.injEq, Fin.mk.injEq] at h <;> obtain ⟨h1, h2⟩ := h <;> subst h2
    · rw [Fin.ext h1]
    · have := i.isLt; omega
    · have := i.isLt; omega
    · have := j.isLt; omega
    · rfl
    · omega
    · have := j.isLt; omega
    · omega
    · have : i = j := Fin.ext (by omega)
      rw [this]
  · simp only [Fintype.card_sum, Fintype.card_prod, Fintype.card_fin]
    ring

noncomputable def eS : (Fin m × V) ⊕ (V ⊕ (Fin m' × V)) ≃ Fin (m + m' + 1) × V :=
  Equiv.ofBijective _ (toSite_bij m m')

noncomputable def gl (a : Fin m × V → S) (b : V → S) (c : Fin m' × V → S) :
    Fin (m + m' + 1) × V → S :=
  fun x => Sum.elim a (Sum.elim b c) ((eS m m').symm x)

lemma gl_site (a : Fin m × V → S) (b : V → S) (c : Fin m' × V → S) (i) :
    gl m m' a b c (toSite m m' i) = Sum.elim a (Sum.elim b c) i := by
  have : (eS (V := V) m m').symm (toSite m m' i) = i := (eS m m').symm_apply_apply i
  unfold gl; rw [this]

lemma gl_eS (a : Fin m × V → S) (b : V → S) (c : Fin m' × V → S) (i) :
    gl m m' a b c (eS m m' i) = Sum.elim a (Sum.elim b c) i := gl_site m m' a b c i

/-- The frozen layer: `r = 1`, angle `Θ`. -/
noncomputable def fz (Θ : ℝ) (z : Fin (m + m' + 1) × V → S) : Fin (m + m' + 1) × V → S :=
  fun x => if x.1.val = m then (1, (Θ : T), (z x).2.2) else z x

/-- **The action splits** into the two slabs, the second one rotated by `Θ`. -/
lemma Act_cut (Θ Θ' : ℝ) (a : Fin m × V → S) (b : V → S) (c : Fin m' × V → S) :
    Act p q β (m + m' + 1) (Ul (m + m' + 1) (Θ + Θ') (fz m m' Θ (gl m m' a b c)))
      = Act p q β m (Ul m Θ a) + Act p q β m' (Ul m' Θ' (fun x => rot (-Θ) (c x)))
        + β * (Fintype.card Et : ℝ) := by
  set W := Ul (m + m' + 1) (Θ + Θ') (fz m m' Θ (gl m m' a b c)) with hW
  set W1 := Ul m Θ a with hW1
  set W2 := Ul m' Θ' (fun x => rot (-Θ) (c x)) with hW2
  have rr : ∀ u : S, rot Θ (rot (-Θ) u) = u := by
    intro u
    unfold rot
    simp only [AddCircle.coe_neg, neg_add_cancel_right]
  -- the layers
  have low : ∀ k ≤ m, ∀ v, W k v = W1 k v := by
    intro k hk v
    by_cases h0 : k = 0
    · simp [hW, hW1, Ul, h0]
    have h1 : k - 1 < m + m' + 1 := by omega
    have h2 : k - 1 < m := by omega
    simp only [hW, hW1, Ul, if_neg h0, dif_pos h1, dif_pos h2]
    have s : ((⟨k - 1, h1⟩ : Fin (m + m' + 1)), v) = toSite m m' (.inl (⟨k - 1, h2⟩, v)) := rfl
    unfold fz
    rw [if_neg (show k - 1 ≠ m by omega), s, gl_site]; rfl
  have mid : ∀ v, W (m + 1) v = (1, (Θ : T), (b v).2.2) := by
    intro v
    have h1 : m + 1 - 1 < m + m' + 1 := by omega
    simp only [hW, Ul, if_neg (Nat.succ_ne_zero _), dif_pos h1]
    have s : ((⟨m + 1 - 1, h1⟩ : Fin (m + m' + 1)), v) = toSite m m' (.inr (.inl v)) := by
      simp [toSite]
    unfold fz
    rw [if_pos (show m + 1 - 1 = m by omega), s, gl_site]; rfl
  have mid1 : ∀ v, W1 (m + 1) v = (1, (Θ : T), 0) := by
    intro v
    simp only [hW1, Ul]
    rw [if_neg (Nat.succ_ne_zero _), dif_neg (by omega)]
  have mid2 : ∀ v, rot Θ (W2 0 v) = (1, (Θ : T), 0) := by
    intro v
    simp [hW2, Ul, rot]
  have high : ∀ j, 1 ≤ j → j ≤ m' + 1 → ∀ v, W (m + 1 + j) v = rot Θ (W2 j v) := by
    intro j j1 j2 v
    have j0 : j ≠ 0 := by omega
    by_cases hj : j - 1 < m'
    · have h1 : m + 1 + j - 1 < m + m' + 1 := by omega
      simp only [hW, hW2, Ul, if_neg (show m + 1 + j ≠ 0 by omega), if_neg j0, dif_pos h1,
        dif_pos hj]
      have s : ((⟨m + 1 + j - 1, h1⟩ : Fin (m + m' + 1)), v)
          = toSite m m' (.inr (.inr (⟨j - 1, hj⟩, v))) := by
        simp only [toSite, Prod.mk.injEq, Fin.mk.injEq, and_true]
        omega
      unfold fz
      rw [if_neg (show m + 1 + j - 1 ≠ m by omega), s, gl_site, rr]; rfl
    · have h1 : ¬ m + 1 + j - 1 < m + m' + 1 := by omega
      simp only [hW, hW2, Ul, if_neg (show m + 1 + j ≠ 0 by omega), if_neg j0, dif_neg h1,
        dif_neg hj]
      unfold rot
      simp only [AddCircle.coe_add, add_comm (Θ : T)]
  -- vertical links
  have v1 : ∀ k ∈ range (m + 1), ∑ v, dot (W k v) (W (k + 1) v)
      = ∑ v, dot (W1 k v) (W1 (k + 1) v) := by
    intro k hk
    have km := mem_range.1 hk
    refine sum_congr rfl fun v _ => ?_
    by_cases h : k = m
    · subst h
      rw [low k le_rfl, mid, mid1]
      exact dot_one_right _ _ _ _
    · rw [low k (by omega), low (k + 1) (by omega)]
  have v2 : ∀ j ∈ range (m' + 1), ∑ v, dot (W (m + 1 + j) v) (W (m + 1 + j + 1) v)
      = ∑ v, dot (W2 j v) (W2 (j + 1) v) := by
    intro j hj
    have jm := mem_range.1 hj
    refine sum_congr rfl fun v _ => ?_
    rw [show m + 1 + j + 1 = m + 1 + (j + 1) by ring, high (j + 1) (by omega) (by omega),
      ← dot_rot Θ (W2 j v)]
    by_cases h : j = 0
    · subst h
      rw [add_zero, mid, mid2]
      exact dot_one_left _ _ _ _
    · rw [high j (by omega) (by omega)]
  have vert : ∑ k ∈ range (m + m' + 1 + 1), ∑ v, dot (W k v) (W (k + 1) v)
      = (∑ k ∈ range (m + 1), ∑ v, dot (W1 k v) (W1 (k + 1) v))
        + ∑ j ∈ range (m' + 1), ∑ v, dot (W2 j v) (W2 (j + 1) v) := by
    rw [show m + m' + 1 + 1 = (m + 1) + (m' + 1) by ring, sum_range_add]
    exact congrArg₂ (· + ·) (sum_congr rfl v1) (sum_congr rfl v2)
  -- horizontal links
  have h1 : ∀ k ∈ range m, ∑ e, dot (W (k + 1) (p e)) (W (k + 1) (q e))
      = ∑ e, dot (W1 (k + 1) (p e)) (W1 (k + 1) (q e)) := by
    intro k hk
    have km := mem_range.1 hk
    exact sum_congr rfl fun e _ => by rw [low (k + 1) (by omega), low (k + 1) (by omega)]
  have h2 : ∀ j ∈ range m', ∑ e, dot (W (m + 1 + j + 1) (p e)) (W (m + 1 + j + 1) (q e))
      = ∑ e, dot (W2 (j + 1) (p e)) (W2 (j + 1) (q e)) := by
    intro j hj
    have jm := mem_range.1 hj
    refine sum_congr rfl fun e _ => ?_
    rw [show m + 1 + j + 1 = m + 1 + (j + 1) by ring, high (j + 1) (by omega) (by omega),
      high (j + 1) (by omega) (by omega), dot_rot]
  have hm1 : ∑ e, dot (W (m + 1) (p e)) (W (m + 1) (q e)) = (Fintype.card Et : ℝ) := by
    have one : ∀ t s s' : T, dot (1, t, s) (1, t, s') = 1 := by
      intro t s s'
      unfold dot
      have c0 : cosT 0 = 1 := by rw [← AddCircle.coe_zero, cosT_coe, Real.cos_zero]
      simp [c0]
    rw [sum_congr rfl fun e _ => by rw [mid, mid, one]]
    simp
  have hor : ∑ k ∈ range (m + m' + 1), ∑ e, dot (W (k + 1) (p e)) (W (k + 1) (q e))
      = (∑ k ∈ range m, ∑ e, dot (W1 (k + 1) (p e)) (W1 (k + 1) (q e)))
        + (Fintype.card Et : ℝ)
        + ∑ j ∈ range m', ∑ e, dot (W2 (j + 1) (p e)) (W2 (j + 1) (q e)) := by
    rw [show m + m' + 1 = (m + 1) + m' by ring, sum_range_add, sum_range_succ, hm1]
    exact congrArg₂ (· + ·) (congrArg (· + _) (sum_congr rfl h1)) (sum_congr rfl h2)
  unfold Act
  rw [vert, hor]
  ring

/-- The frozen partition function of the long slab is the product of the two short ones. -/
lemma Zfr_cut (Θ Θ' : ℝ) :
    Zfr (big p q β hβ m m') (fld (Θ + Θ')) (fun _ => Θ)
      = Real.exp (β * (Fintype.card Et : ℝ)) * (Zsl p q β m Θ * Zsl p q β m' Θ') := by
  set d := big p q β hβ m m' with hd
  have inj : Function.Injective d.t := fun v w h => (Prod.mk.inj h).2
  have att_iff : ∀ x : Fin (m + m' + 1) × V, x ∈ att d ↔ x.1.val = m := by
    intro x
    unfold att
    rw [mem_image]
    constructor
    · rintro ⟨v, -, rfl⟩; rfl
    · intro h
      exact ⟨x.2, mem_univ _, Prod.ext (Fin.ext h.symm) rfl⟩
  set G := fun z : Fin (m + m' + 1) × V → S => (∏ x ∈ (att d)ᶜ, (z x).1)
    * Real.exp (Act p q β (m + m' + 1) (Ul (m + m' + 1) (Θ + Θ') (fz m m' Θ z))) with hG
  have cfz : Continuous (fz (V := V) m m' Θ) := by
    refine continuous_pi fun x => ?_
    unfold fz
    split_ifs
    · exact continuous_const.prodMk (continuous_const.prodMk
        (continuous_snd.comp (continuous_snd.comp (continuous_apply x))))
    · exact continuous_apply x
  have cG : Continuous G := by
    refine (continuous_finset_prod _ fun x _ => continuous_fst.comp (continuous_apply x)).mul
      (cont_Act p q β _ fun k v => cont_Ul continuous_const cfz k v).rexp
  have step1 : Zfr d (fld (Θ + Θ')) (fun _ => Θ) = ∫ z, G z ∂ms (Fin (m + m' + 1) × V) := by
    rw [integral_s cG]
    unfold Zfr
    refine integral_congr_ae (Eventually.of_forall fun r => ?_)
    refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
    refine integral_congr_ae (Eventually.of_forall fun φ => ?_)
    set r' := fun x => if x ∈ att d then (1:ℝ) else r x with hr'
    set θ' := fun x => if x ∈ att d then sig d (fun _ => Θ) x else θ x with hθ'
    have ez : (fun x => (r' x, θ' x, φ x)) = fz m m' Θ (fun x => (r x, θ x, φ x)) := by
      funext x
      unfold fz
      by_cases h : x.1.val = m
      · have hx := (att_iff x).2 h
        obtain ⟨v, -, rfl⟩ := mem_image.1 hx
        rw [if_pos h]
        simp only [hr', hθ', if_pos hx, sig_att d inj]
      · have hx : x ∉ att d := fun c => h ((att_iff x).1 c)
        rw [if_neg h]
        simp only [hr', hθ', if_neg hx]
    have ep : ∏ x ∈ (att d)ᶜ, r x = ∏ x ∈ (att d)ᶜ, ((r x, θ x, φ x) : S).1 := rfl
    show (∏ x ∈ (att d)ᶜ, r x) * Real.exp (expo d 0 (fld (Θ + Θ')) (fun _ => Θ) r' θ' φ)
      = G (fun x => (r x, θ x, φ x))
    rw [hd, expo_big, ← hd, ez]
  have wsplit : ∀ (a : Fin m × V → S) (b : V → S) (c : Fin m' × V → S),
      ∏ x ∈ (att d)ᶜ, (gl m m' a b c x).1 = (∏ x, (a x).1) * ∏ x, (c x).1 := by
    intro a b c
    have e1 : ∏ x ∈ (att d)ᶜ, (gl m m' a b c x).1
        = ∏ x, if x.1.val = m then 1 else (gl m m' a b c x).1 := by
      rw [prod_ite, prod_const_one, one_mul]
      refine prod_congr ?_ fun _ _ => rfl
      ext x
      rw [mem_compl, att_iff, mem_filter]
      simp
    rw [e1, ← Equiv.prod_comp (eS m m'), Fintype.prod_sum_type, Fintype.prod_sum_type]
    have pa : ∏ x : Fin m × V, (if ((eS m m') (.inl x)).1.val = m then 1
        else (gl m m' a b c ((eS m m') (.inl x))).1) = ∏ x, (a x).1 := by
      refine prod_congr rfl fun x _ => ?_
      have : ((eS (V := V) m m') (.inl x)).1.val ≠ m := by
        show x.1.val ≠ m
        have := x.1.isLt; omega
      rw [if_neg this, gl_eS]; rfl
    have pb : ∏ v : V, (if ((eS m m') (.inr (.inl v))).1.val = m then 1
        else (gl m m' a b c ((eS m m') (.inr (.inl v)))).1) = 1 :=
      prod_eq_one fun v _ => if_pos rfl
    have pc : ∏ x : Fin m' × V, (if ((eS m m') (.inr (.inr x))).1.val = m then 1
        else (gl m m' a b c ((eS m m') (.inr (.inr x)))).1) = ∏ x, (c x).1 := by
      refine prod_congr rfl fun x _ => ?_
      have : ((eS (V := V) m m') (.inr (.inr x))).1.val ≠ m := by
        show m + 1 + x.1.val ≠ m
        omega
      rw [if_neg this, gl_eS]; rfl
    rw [pa, pb, pc, one_mul]
  have step2 : ∀ (a : Fin m × V → S) (b : V → S) (c : Fin m' × V → S),
      G (gl m m' a b c) = Real.exp (β * (Fintype.card Et : ℝ))
        * (((∏ x, (a x).1) * Real.exp (Act p q β m (Ul m Θ a)))
          * ((∏ x, (rot (-Θ) (c x)).1)
            * Real.exp (Act p q β m' (Ul m' Θ' (fun x => rot (-Θ) (c x)))))) := by
    intro a b c
    have r1 : ∏ x, (rot (-Θ) (c x)).1 = ∏ x, (c x).1 := rfl
    simp only [hG]
    rw [wsplit, Act_cut, r1, Real.exp_add, Real.exp_add]
    ring
  rw [step1, integral_three (eS m m') (gl m m') (gl_eS m m') cG]
  simp only [step2]
  set fa := fun a : Fin m × V → S => (∏ x, (a x).1) * Real.exp (Act p q β m (Ul m Θ a)) with hfa
  set fc := fun c : Fin m' × V → S => (∏ x, (c x).1) * Real.exp (Act p q β m' (Ul m' Θ' c))
    with hfc
  have rotc : ∫ c : Fin m' × V → S, fc (fun x => rot (-Θ) (c x)) ∂ms (Fin m' × V)
      = Zsl p q β m' Θ' := by
    exact integral_site (rotE (-Θ)) (mp_rot (-Θ)) fc
  have inner : ∀ a : Fin m × V → S,
      (∫ _b : V → S, ∫ c : Fin m' × V → S, Real.exp (β * (Fintype.card Et : ℝ))
        * (fa a * fc (fun x => rot (-Θ) (c x))) ∂ms (Fin m' × V) ∂ms V)
      = (Real.exp (β * (Fintype.card Et : ℝ)) * Zsl p q β m' Θ') * fa a := by
    intro a
    have e : ∫ c : Fin m' × V → S, Real.exp (β * (Fintype.card Et : ℝ))
          * (fa a * fc (fun x => rot (-Θ) (c x))) ∂ms (Fin m' × V)
        = (Real.exp (β * (Fintype.card Et : ℝ)) * Zsl p q β m' Θ') * fa a := by
      rw [integral_const_mul, integral_const_mul, rotc]; ring
    rw [e]
    simp
  show ∫ a, (∫ _b : V → S, ∫ c : Fin m' × V → S, Real.exp (β * (Fintype.card Et : ℝ))
      * (fa a * fc (fun x => rot (-Θ) (c x))) ∂ms (Fin m' × V) ∂ms V) ∂ms (Fin m × V) = _
  simp only [inner]
  rw [integral_const_mul]
  show _ * Zsl p q β m Θ = _
  ring

/-- The free partition function of the long slab. -/
lemma Zs_big (Θt : ℝ) (g : V → ℝ) :
    Zs (big p q β hβ m m') 0 (fld Θt) g = Zsl p q β (m + m' + 1) Θt := by
  have c : Continuous (fun z : Fin (m + m' + 1) × V → S =>
      (∏ x, (z x).1) * Real.exp (Act p q β (m + m' + 1) (Ul (m + m' + 1) Θt z))) :=
    cont_weight.mul (cont_Act p q β _ fun k v => cont_Ul continuous_const continuous_id k v).rexp
  unfold Zs Zsl
  rw [integral_s c]
  refine integral_congr_ae (Eventually.of_forall fun r => ?_)
  show (∏ x, r x) * ∫ θ, ∫ φ, _ ∂hm _ ∂hm _ = ∫ θ, ∫ φ, _ ∂hm _ ∂hm _
  rw [← integral_const_mul]
  refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
  show (∏ x, r x) * ∫ φ, _ ∂hm _ = ∫ φ, _ ∂hm _
  rw [← integral_const_mul]
  refine integral_congr_ae (Eventually.of_forall fun φ => ?_)
  show (∏ x, r x) * Real.exp _ = (∏ x, r x) * Real.exp _
  rw [expo_big]

include hβ in
/-- **Theorem 6 of the article**, product form, with `a = m+1`, `a' = m'+1`:
`Z_a(Θ) Z_{a'}(Θ') Z_{a+a'}(0) ≤ Z_{a+a'}(Θ+Θ') Z_a(0) Z_{a'}(0)`. -/
theorem slab_product (Θ Θ' : ℝ) :
    Zsl p q β m Θ * Zsl p q β m' Θ' * Zsl p q β (m + m' + 1) 0
      ≤ Zsl p q β (m + m' + 1) (Θ + Θ') * Zsl p q β m 0 * Zsl p q β m' 0 := by
  set d := big p q β hβ m m' with hd
  have inj : Function.Injective d.t := fun v w h => (Prod.mk.inj h).2
  have h := frozen_le_free d inj (fun _ => one_pos) (fld (Θ + Θ')) (fun _ => Θ)
  have f0 : (0 : V ⊕ V → ℝ) = fld 0 := by
    funext x; rcases x with v | v <;> rfl
  have g0 : (0 : V → ℝ) = fun _ => 0 := rfl
  rw [f0, g0, hd, Zfr_cut, Zs_big, Zs_big] at h
  have e : Zfr (big p q β hβ m m') (fld 0) (fun _ => 0)
      = Real.exp (β * (Fintype.card Et : ℝ)) * (Zsl p q β m 0 * Zsl p q β m' 0) := by
    have := Zfr_cut p q β hβ m m' 0 0
    rwa [add_zero] at this
  rw [e, mul_div_mul_left _ _ (Real.exp_pos _).ne', div_le_div_iff₀
    (mul_pos (Zsl_pos p q β m 0) (Zsl_pos p q β m' 0)) (Zsl_pos p q β _ 0)] at h
  linarith

/-- `F_a(Θ) = -log Z_a(Θ)`, `a = m+1`. -/
noncomputable def Fsl (β : ℝ) (m : ℕ) (Θ : ℝ) : ℝ := -Real.log (Zsl p q β m Θ)

include hβ in
/-- **Theorem 6 of the article**:
`F_{a+a'}(Θ+Θ') − F_{a+a'}(0) ≤ (F_a(Θ) − F_a(0)) + (F_{a'}(Θ') − F_{a'}(0))`. -/
theorem slab_series (Θ Θ' : ℝ) :
    Fsl p q β (m + m' + 1) (Θ + Θ') - Fsl p q β (m + m' + 1) 0
      ≤ (Fsl p q β m Θ - Fsl p q β m 0) + (Fsl p q β m' Θ' - Fsl p q β m' 0) := by
  have P := Zsl_pos p q β
  have h := Real.log_le_log (mul_pos (mul_pos (P m Θ) (P m' Θ')) (P _ 0))
    (slab_product p q β hβ m m' Θ Θ')
  rw [Real.log_mul (mul_pos (P m Θ) (P m' Θ')).ne' (P _ 0).ne',
    Real.log_mul (P m Θ).ne' (P m' Θ').ne',
    Real.log_mul (mul_pos (P _ (Θ + Θ')) (P m 0)).ne' (P m' 0).ne',
    Real.log_mul (P _ (Θ + Θ')).ne' (P m 0).ne'] at h
  unfold Fsl
  linarith

/-! ### Second derivatives -/

/-- `K_a = -(log Z_a)''(0)`, `a = m+1`. -/
noncomputable def Ksl (β : ℝ) (m : ℕ) : ℝ :=
  -deriv (deriv (fun Θ => Real.log (Zsl p q β m Θ))) 0

lemma Fsl_taylor (β : ℝ) (m : ℕ) (x : ℝ) :
    Tendsto (fun t => (Fsl p q β m (t * x) - Fsl p q β m 0) / t ^ 2) (𝓝[≠] 0)
      (𝓝 (Ksl p q β m * x ^ 2 / 2)) := by
  set g := fun Θ => Real.log (Zsl p q β m Θ) with hg
  have ev : ∀ t, g (-t) = g t := fun t => by simp only [hg, Zsl_even]
  have r := Zsl_regular p q β m
  have T := (YM.Doux.taylor_even ev (Eventually.of_forall r.1) (r.2 0)).tendsto_div_nhds_zero
  have lin : Tendsto (fun t : ℝ => t * x) (𝓝[≠] 0) (𝓝 0) := by
    have h : Tendsto (fun t : ℝ => t * x) (𝓝 0) (𝓝 (0 * x)) := tendsto_id.mul_const x
    rw [zero_mul] at h
    exact h.mono_left nhdsWithin_le_nhds
  have h := ((T.comp lin).mul_const (-(x ^ 2))).add_const (Ksl p q β m * x ^ 2 / 2)
  rw [zero_mul, zero_add] at h
  refine h.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with t (ht : t ≠ 0)
  have K : Ksl p q β m = -deriv (deriv g) 0 := rfl
  simp only [Function.comp_apply, Fsl, K]
  by_cases hx : x = 0
  · subst hx; simp [hg]
  have e : Real.log (Zsl p q β m (t * x)) = g (t * x) := rfl
  have e0 : Real.log (Zsl p q β m 0) = g 0 := rfl
  rw [e, e0]
  field_simp
  ring

include hβ in
/-- `K_{a+a'} (x+y)² ≤ K_a x² + K_{a'} y²` for all `x, y`. -/
theorem curvature_series (x y : ℝ) :
    Ksl p q β (m + m' + 1) * (x + y) ^ 2 ≤ Ksl p q β m * x ^ 2 + Ksl p q β m' * y ^ 2 := by
  have h := le_of_tendsto_of_tendsto (Fsl_taylor p q β (m + m' + 1) (x + y))
    ((Fsl_taylor p q β m x).add (Fsl_taylor p q β m' y)) (Eventually.of_forall fun t => by
      have s := slab_series p q β hβ m m' (t * x) (t * y)
      rw [← mul_add] at s
      have := div_le_div_of_nonneg_right s (sq_nonneg t)
      rwa [add_div] at this)
  linarith

include hβ in
/-- **Conductances add in series**: `1/K_{a+a'} ≥ 1/K_a + 1/K_{a'}`. -/
theorem one_div_series (h1 : 0 < Ksl p q β m) (h2 : 0 < Ksl p q β m')
    (h3 : 0 < Ksl p q β (m + m' + 1)) :
    1 / Ksl p q β m + 1 / Ksl p q β m' ≤ 1 / Ksl p q β (m + m' + 1) := by
  have h := curvature_series p q β hβ m m' (1 / Ksl p q β m) (1 / Ksl p q β m')
  have e : Ksl p q β m * (1 / Ksl p q β m) ^ 2 + Ksl p q β m' * (1 / Ksl p q β m') ^ 2
      = 1 / Ksl p q β m + 1 / Ksl p q β m' := by
    have := h1.ne'
    have := h2.ne'
    field_simp
  rw [e] at h
  have s : 0 < 1 / Ksl p q β m + 1 / Ksl p q β m' := add_pos (one_div_pos.2 h1) (one_div_pos.2 h2)
  rw [le_div_iff₀ h3]
  refine le_of_mul_le_mul_right ?_ s
  rw [one_mul]
  refine le_trans (le_of_eq ?_) h
  ring

include hβ in
/-- `K̃_{2a} ≤ K̃_a`, where `K̃_a = a K_a / |V|` (`2a = 2m+2`). -/
theorem Ktilde_double :
    ((2 * m + 1 : ℕ) + 1 : ℝ) * Ksl p q β (2 * m + 1) / (Fintype.card V : ℝ)
      ≤ ((m : ℝ) + 1) * Ksl p q β m / (Fintype.card V : ℝ) := by
  have h := curvature_series p q β hβ m m 1 1
  rw [show m + m + 1 = 2 * m + 1 by ring] at h
  refine div_le_div_of_nonneg_right ?_ (Nat.cast_nonneg _)
  push_cast
  have := mul_le_mul_of_nonneg_left h (by positivity : (0:ℝ) ≤ (m : ℝ) + 1)
  nlinarith

#print axioms slab_product
#print axioms slab_series
#print axioms curvature_series
#print axioms one_div_series
#print axioms Ktilde_double

end YM.Mur
