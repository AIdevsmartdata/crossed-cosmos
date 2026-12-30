import KC_HopfSU2
import KP_Moyenne

/-! # Two coupled integrated links (Lemma `pair` of the pinning note) -/

open MeasureTheory Real Filter Topology Finset

namespace YM.Mur

open YM.MK (G Q qI haarG UnitIm)

/-! ### The planar model: two-component fields -/

section Planar
variable {I E : Type*} [Fintype I] [DecidableEq I] [Fintype E] (src tgt : E → I) (J : E → ℝ)
  (hJ : ∀ e, 0 ≤ J e)

noncomputable def dat {P : Type*} [Fintype P] (h : I → ℝ) (h0 : ∀ x, 0 ≤ h x) (t : P → I)
    (a : P → ℝ) (a0 : ∀ p, 0 ≤ a p) : Data I E I P where
  src := src
  tgt := tgt
  J := J
  s := id
  h := h
  t := t
  a := a
  J0 := hJ
  h0 := h0
  a0 := a0

/-- The exponent: couplings and fields `h x` in the direction `α x` of the first circle. -/
noncomputable def ex (h α : I → ℝ) (r : I → ℝ) (θ φ : I → T) : ℝ :=
  (∑ e, J e * (r (src e) * r (tgt e) * cosT (θ (src e) - θ (tgt e))
      + rb r (src e) * rb r (tgt e) * cosT (φ (src e) - φ (tgt e))))
  + ∑ x, h x * r x * cosT (θ x - (α x : T))

noncomputable def Zp (h α : I → ℝ) : ℝ :=
  ∫ r, (∏ x, r x) * (∫ θ, ∫ φ, Real.exp (ex src tgt J h α r θ φ) ∂hm I ∂hm I) ∂cube I

/-- Unnormalized mean of `r_i cos(θ_i - γ)`. -/
noncomputable def Mp (i : I) (γ : ℝ) (h α : I → ℝ) : ℝ :=
  ∫ r, (∏ x, r x) * (r i * ∫ θ, ∫ φ, cosT (θ i - (γ : T))
    * Real.exp (ex src tgt J h α r θ φ) ∂hm I ∂hm I) ∂cube I

variable {P : Type*} [Fintype P] (h : I → ℝ) (h0 : ∀ x, 0 ≤ h x) (t : P → I) (a : P → ℝ)
  (a0 : ∀ p, 0 ≤ a p)

omit [DecidableEq I] in
lemma ex_eq (α : I → ℝ) (g : P → ℝ) (r : I → ℝ) (θ φ : I → T) :
    expo (dat src tgt J hJ h h0 t a a0) 0 α g r θ φ = ex src tgt J h α r θ φ := by
  unfold expo ex dat
  simp only [zero_mul, add_zero, id]

lemma Zp_eq (α : I → ℝ) (g : P → ℝ) :
    Zs (dat src tgt J hJ h h0 t a a0) 0 α g = Zp src tgt J h α := by
  unfold Zs Zp
  simp only [ex_eq]

include hJ h0 in
lemma Zp_pos (α : I → ℝ) : 0 < Zp src tgt J h α := by
  rw [← Zp_eq src tgt J hJ h h0 (Empty.elim : Empty → I) Empty.elim (fun p => p.elim) α
    Empty.elim]
  exact Zs_pos _ _ _ _

/-- Factorization of an observable of the `θ` phases. -/
lemma obs_factor (d : Data I E I P) (lam : ℝ) (f : I → ℝ) (g : P → ℝ) (r : I → ℝ)
    (w : (I → T) → ℝ) :
    ∫ θ, ∫ φ, w θ * Real.exp (expo d lam f g r θ φ) ∂hm I ∂hm I
      = (∫ θ, w θ * Real.exp (H (A1 d) (K1 d lam r) (ph f g) θ) ∂hm I) * Z2 d r := by
  unfold Z2 Z
  simp only [expo_split, Real.exp_add, ← mul_assoc, integral_const_mul, integral_mul_const]

include hJ h0 in
/-- **First step (Ginibre and FKG)**: turning the fields to angle `0` and measuring along `0`
can only increase the mean. -/
theorem planar_angle (α : I → ℝ) (i : I) (γ : ℝ) :
    Mp src tgt J i γ h α / Zp src tgt J h α ≤ Mp src tgt J i 0 h 0 / Zp src tgt J h 0 := by
  set d := dat (P := Unit) src tgt J hJ h h0 (fun _ => i) (fun _ => 1) (fun _ => zero_le_one)
    with hd
  have anti := R_antitone d α (fun _ => γ)
  have der := (hasDerivAt_Zs d α (fun _ => γ) 0).fun_div (hasDerivAt_Zs d 0 0 0)
    (Zs_pos d 0 0 0).ne'
  have le := anti.derivWithin_nonpos (x := 0)
  rw [der.hasDerivWithinAt.derivWithin (uniqueDiffOn_Ici 0 0 Set.self_mem_Ici)] at le
  have z0 := Zs_pos d 0 0 0
  have num := (div_le_iff₀ (pow_pos z0 2)).1 le
  rw [zero_mul, sub_nonpos] at num
  have eM : ∀ (f : I → ℝ) (g : Unit → ℝ),
      ∫ r, (∏ x, r x) * (MZ d 0 f g r * Z2 d r) ∂cube I
        = Mp src tgt J i (g ()) h f := by
    intro f g
    unfold Mp
    refine integral_congr_ae (Eventually.of_forall fun r => ?_)
    show _ * _ = _ * _
    congr 1
    have e := obs_factor d 0 f g r (fun θ => cosT (θ i - (g () : T)))
    have e' : ∀ θ φ, expo d 0 f g r θ φ = ex src tgt J h f r θ φ := fun θ φ => by
      rw [hd, ex_eq]
    simp only [e'] at e
    rw [e]
    unfold MZ
    simp only [univ_unique, sum_singleton]
    have n : N (hm I) (A1 d) (K1 d 0 r) (ph f g) (A1 d (.inr (.inr default))) (-g default)
        = ∫ θ, cosT (θ i - (g () : T))
          * Real.exp (H (A1 d) (K1 d 0 r) (ph f g) θ) ∂hm I := by
      unfold N
      refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
      show cosT (θ i + ((-g () : ℝ) : T)) * _ = _
      rw [AddCircle.coe_neg, ← sub_eq_add_neg]
    rw [n, show d.a default = 1 from rfl, show d.t default = i from rfl, one_mul, mul_assoc]
  rw [eM, eM] at num
  simp only [hd, Zp_eq, Pi.zero_apply] at num
  rw [div_le_div_iff₀ (Zp_pos src tgt J hJ h h0 α) (Zp_pos src tgt J hJ h h0 0)]
  exact num.trans_eq (mul_comm _ _)

include hJ h0 in
lemma Mp_nonneg (i : I) : 0 ≤ Mp src tgt J i 0 h 0 := by
  unfold Mp
  refine integral_nonneg_of_ae (ae_cube.mono fun r hr => ?_)
  set d := dat (P := Empty) src tgt J hJ h h0 Empty.elim Empty.elim (fun p => p.elim)
    with hd
  have e := obs_factor d 0 0 Empty.elim r (fun θ => cosT (θ i - ((0:ℝ) : T)))
  have e' : ∀ θ φ, expo d 0 0 Empty.elim r θ φ = ex src tgt J h 0 r θ φ := fun θ φ => by
    rw [hd, ex_eq]
  simp only [e'] at e
  show 0 ≤ _ * _
  rw [e]
  refine mul_nonneg (prod_nonneg fun x _ => (hr x).1) (mul_nonneg (hr i).1
    (mul_nonneg ?_ (Z2_pos d r).le))
  have g := griffiths_one (hm I) (A1 d) (cA1 d) surj (K1_nonneg d le_rfl hr)
    (B := Pi.evalAddMonoidHom (fun _ => T) i) (continuous_apply i)
  have eg : ph (E := E) (0 : I → ℝ) (Empty.elim : Empty → ℝ) = 0 := by
    funext k
    rcases k with e | j | p
    · rfl
    · simp [ph]
    · exact p.elim
  rw [eg]
  refine g.trans_eq ?_
  unfold N
  refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
  show cosT (θ i + ((0:ℝ) : T)) * _ = cosT (θ i - ((0:ℝ) : T)) * _
  rw [AddCircle.coe_zero, add_zero, sub_zero]

include hJ h0 in
/-- **Second step (FKG)**: the mean along `0` increases with the fields at angle `0`. -/
theorem planar_field (h' : I → ℝ) (le : ∀ x, h x ≤ h' x) (i : I) :
    Mp src tgt J i 0 h 0 / Zp src tgt J h 0 ≤ Mp src tgt J i 0 h' 0 / Zp src tgt J h' 0 := by
  set d := dat (P := I) src tgt J hJ h h0 id (fun x => h' x - h x) (fun x => sub_nonneg.2 (le x))
    with hd
  set B : (I → T) →+ T := Pi.evalAddMonoidHom (fun _ => T) i with hB
  have cB : Continuous B := continuous_apply i
  set cb := fun θ : I → T => cosT (θ i) with hcb
  have ccb : Continuous cb := cont_cosT.comp cB
  have p0 : ph (E := E) (0 : I → ℝ) (0 : I → ℝ) = 0 := ph_zero
  set N1 := fun (lam : ℝ) (r : I → ℝ) =>
    ∫ θ, cb θ * Real.exp (H (A1 d) (K1 d lam r) 0 θ) ∂hm I with hN1
  set Δ := fun (r : I → ℝ) (k : E ⊕ (I ⊕ I)) => match k with
    | .inr (.inr p) => d.a p * r (d.t p)
    | _ => 0 with hΔ
  have eK : ∀ (t : ℝ) r, K1 d t r = K1 d 0 r + t • Δ r := by
    intro t r; funext k
    rcases k with e | j | p <;> simp [K1, hΔ]
  set D1 := fun (lam : ℝ) (r : I → ℝ) => ∑ p, d.a p * r (d.t p)
    * ∫ θ, cosT (A1 d (.inr (.inr p)) θ) * cb θ * Real.exp (H (A1 d) (K1 d lam r) 0 θ) ∂hm I
    with hD1
  have dN : ∀ (r : I → ℝ) (lam : ℝ), HasDerivAt (fun t => N1 t r) (D1 lam r) lam := by
    intro r lam
    have h := deriv_weighted (hm I) (A1 d) (cA1 d) ccb (K1 d 0 r) (Δ r) 0 lam
    simp only [← eK] at h
    refine h.congr_deriv ?_
    simp only [hD1]
    rw [Fintype.sum_sum_type, Fintype.sum_sum_type]
    simp [hΔ]
  set F := fun (lam : ℝ) (r : I → ℝ) => (∏ x, r x) * (r i * N1 lam r * Z2 d r) with hF
  set F' := fun (lam : ℝ) (r : I → ℝ) => (∏ x, r x) * (r i * D1 lam r * Z2 d r) with hF'
  have cprod : Continuous (fun x : ℝ × (I → ℝ) => ∏ j, x.2 j) :=
    continuous_finset_prod _ fun j _ => (continuous_apply j).comp continuous_snd
  have cri : Continuous (fun x : ℝ × (I → ℝ) => x.2 i) := (continuous_apply i).comp continuous_snd
  have cZ2 : Continuous (fun x : ℝ × (I → ℝ) => Z2 d x.2) := (cont_Z2 d).comp continuous_snd
  have cK : Continuous (fun x : ℝ × (I → ℝ) => K1 d x.1 x.2) :=
    cont_K1 d continuous_fst continuous_snd
  have cN1 : Continuous (fun x : ℝ × (I → ℝ) => N1 x.1 x.2) :=
    cont_weighted (A1 d) (cA1 d) cK 0 ccb
  have cD1 : Continuous (fun x : ℝ × (I → ℝ) => D1 x.1 x.2) := by
    refine continuous_finset_sum _ fun p _ => (continuous_const.mul
      ((continuous_apply _).comp continuous_snd)).mul ?_
    exact cont_weighted (A1 d) (cA1 d) cK 0
      ((cont_cosT.comp (cA1 d (.inr (.inr p)))).mul ccb)
  have dF := fun lam => hasDerivAt_cube (f := F) (f' := F')
    (cprod.mul ((cri.mul cN1).mul cZ2)) (cprod.mul ((cri.mul cD1).mul cZ2))
    (fun t r => (((dN r t).const_mul (r i)).mul_const _).const_mul _) lam
  have dZ := fun lam => hasDerivAt_Zs d 0 0 lam
  have mono : MonotoneOn (fun t => (∫ r, F t r ∂cube I) / Zs d t 0 0) (Set.Icc 0 1) := by
    have der := fun t => (dF t).fun_div (dZ t) (Zs_pos d t 0 0).ne'
    refine monotoneOn_of_hasDerivWithinAt_nonneg (convex_Icc 0 1)
      (continuous_iff_continuousAt.2 fun t => (der t).continuousAt).continuousOn
      (fun t _ => (der t).hasDerivWithinAt) (fun lam hl => ?_)
    rw [interior_Icc] at hl
    have l0 : 0 ≤ lam := hl.1.le
    refine div_nonneg (sub_nonneg.2 ?_) (sq_nonneg _)
    set ρ := fun r : I → ℝ => (∏ x, r x) * (Z1 d lam 0 0 r * Z2 d r) with hρ
    set U := fun r => r i * (N1 lam r / Z1 d lam 0 0 r) with hU
    set W := fun r => MZ d lam 0 0 r / Z1 d lam 0 0 r with hW
    have cid : Continuous (fun r : I → ℝ => r) := continuous_id
    have cZ1 : Continuous (Z1 d lam 0 0) :=
      cont_Z (A1 d) (cA1 d) (cont_K1 d continuous_const cid) (ph 0 0)
    have cp : Continuous (fun r : I → ℝ => ∏ x, r x) :=
      continuous_finset_prod _ fun j _ => continuous_apply j
    have cN : Continuous (N1 lam) := cN1.comp (continuous_const.prodMk continuous_id)
    have cρ : Continuous ρ := cp.mul (cZ1.mul (cont_Z2 d))
    have cU : Continuous U := (continuous_apply i).mul
      (cN.div cZ1 fun r => (Z1_pos d lam 0 0 r).ne')
    have cW : Continuous W := (cont_MZ d continuous_const cid 0 0).div cZ1
      fun r => (Z1_pos d lam 0 0 r).ne'
    have ρ0 : ∀ r ∈ Cube I, 0 ≤ ρ r := fun r hr => mul_nonneg (prod_nonneg fun x _ => (hr x).1)
      (mul_pos (Z1_pos d lam 0 0 r) (Z2_pos d r)).le
    have lat : ∀ r ∈ Cube I, ∀ s ∈ Cube I, ρ r * ρ s ≤ ρ (r ⊓ s) * ρ (r ⊔ s) := by
      intro r hr s hs
      have P0 : ∀ u ∈ Cube I, 0 ≤ ∏ x, u x := fun u hu => prod_nonneg fun x _ => (hu x).1
      have eP : (∏ x, (r ⊓ s) x) * ∏ x, (r ⊔ s) x = (∏ x, r x) * ∏ x, s x := by
        rw [← prod_mul_distrib, ← prod_mul_distrib]
        refine prod_congr rfl fun x _ => ?_
        rw [Pi.inf_apply, Pi.sup_apply, mul_comm]
        exact max_mul_min _ _ |>.trans rfl
      have a := lattice_Z1 d l0 hr hs
      have b := lattice_Z2 d hr hs
      have ab := mul_le_mul a b (mul_pos (Z2_pos d r) (Z2_pos d s)).le
        (mul_pos (Z1_pos d lam 0 0 (r ⊓ s)) (Z1_pos d lam 0 0 (r ⊔ s))).le
      have := mul_le_mul_of_nonneg_left ab (mul_nonneg (P0 r hr) (P0 s hs))
      simp only [hρ]
      calc _ = ((∏ x, r x) * ∏ x, s x)
            * ((Z1 d lam 0 0 r * Z1 d lam 0 0 s) * (Z2 d r * Z2 d s)) := by ring
        _ ≤ ((∏ x, r x) * ∏ x, s x) * ((Z1 d lam 0 0 (r ⊓ s) * Z1 d lam 0 0 (r ⊔ s))
            * (Z2 d (r ⊓ s) * Z2 d (r ⊔ s))) := this
        _ = _ := by rw [← eP]; ring
    have mm : ∀ (B' : (I → T) →+ T), Continuous B' → ∀ r ∈ Cube I, ∀ s ∈ Cube I, r ≤ s →
        0 ≤ N (hm I) (A1 d) (K1 d lam r) 0 B' 0 / Z (hm I) (A1 d) (K1 d lam r) 0 ∧
        N (hm I) (A1 d) (K1 d lam r) 0 B' 0 / Z (hm I) (A1 d) (K1 d lam r) 0
          ≤ N (hm I) (A1 d) (K1 d lam s) 0 B' 0 / Z (hm I) (A1 d) (K1 d lam s) 0 := by
      intro B' cB' r hr s _ rs
      exact ⟨div_nonneg (griffiths_one (hm I) (A1 d) (cA1 d) surj (K1_nonneg d l0 hr) cB')
        (Z_pos (hm I) (A1 d) (cA1 d) _ _).le,
        mean_monotone (hm I) (A1 d) (cA1 d) surj (K1_nonneg d l0 hr) (K1_mono d l0 hr rs) cB'⟩
    have eN : ∀ (B' : (I → T) →+ T) r, N (hm I) (A1 d) (K1 d lam r) 0 B' 0
        = ∫ θ, cosT (B' θ) * Real.exp (H (A1 d) (K1 d lam r) 0 θ) ∂hm I := by
      intro B' r; unfold N; simp only [AddCircle.coe_zero, add_zero]
    have eZ1 : ∀ r, Z1 d lam 0 0 r = Z (hm I) (A1 d) (K1 d lam r) 0 := fun r => by
      unfold Z1; rw [p0]
    have mU : MonotoneOn U (Cube I) := by
      intro r hr s hs rs
      have a := mm B cB r hr s hs rs
      simp only [hU, eZ1]
      have e : ∀ r, N1 lam r = N (hm I) (A1 d) (K1 d lam r) 0 B 0 := fun r => by
        rw [eN]; rfl
      rw [e, e]
      exact mul_le_mul (rs i) a.2 a.1 (hs i).1
    have eW : ∀ r, W r = ∑ p, d.a p * r (d.t p)
        * (N (hm I) (A1 d) (K1 d lam r) 0 (A1 d (.inr (.inr p))) 0
          / Z (hm I) (A1 d) (K1 d lam r) 0) := by
      intro r
      simp only [hW, MZ, Z1, p0, Pi.zero_apply, neg_zero, Finset.sum_div, mul_div_assoc]
    have mW : MonotoneOn W (Cube I) := by
      intro r hr s hs rs
      rw [eW, eW]
      refine sum_le_sum fun p _ => ?_
      have a := mm (A1 d (.inr (.inr p))) (cA1 d _) r hr s hs rs
      exact mul_le_mul (mul_le_mul_of_nonneg_left (rs _) (d.a0 p)) a.2 a.1
        (mul_nonneg (d.a0 p) (hs _).1)
    have fk := fkg_cube cρ cU cW ρ0 lat mU mW
    have i1 : ∫ r, F lam r ∂cube I = ∫ r, ρ r * U r ∂cube I := by
      refine integral_congr_ae (Eventually.of_forall fun r => ?_)
      have z := (Z1_pos d lam 0 0 r).ne'
      simp only [hF, hρ, hU]; field_simp
    have i2 : ∫ r, (∏ x, r x) * (MZ d lam 0 0 r * Z2 d r) ∂cube I = ∫ r, ρ r * W r ∂cube I := by
      refine integral_congr_ae (Eventually.of_forall fun r => ?_)
      have z := (Z1_pos d lam 0 0 r).ne'
      simp only [hρ, hW]; field_simp
    have i3 : Zs d lam 0 0 = ∫ r, ρ r ∂cube I := by rw [Zs_eq]
    have key : ∫ r, ρ r * (U r * W r) ∂cube I ≤ ∫ r, F' lam r ∂cube I := by
      have cD : Continuous (D1 lam) := cD1.comp (continuous_const.prodMk continuous_id)
      have c1 : Continuous (fun r => ρ r * (U r * W r)) := cρ.mul (cU.mul cW)
      have c2 : Continuous (F' lam) := cp.mul (((continuous_apply i).mul cD).mul (cont_Z2 d))
      refine integral_mono_ae (integrable_cube c1) (integrable_cube c2) (ae_cube.mono fun r hr => ?_)
      have z := Z1_pos d lam 0 0 r
      have e : ρ r * (U r * W r) = (∏ x, r x) * (r i
          * (N1 lam r * MZ d lam 0 0 r / Z1 d lam 0 0 r) * Z2 d r) := by
        simp only [hρ, hU, hW]
        field_simp
      show ρ r * (U r * W r) ≤ F' lam r
      rw [e]
      simp only [hF']
      refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_left ?_ (hr i).1) (Z2_pos d r).le)
        (prod_nonneg fun x _ => (hr x).1)
      rw [div_le_iff₀ z]
      simp only [hD1, MZ, p0, Pi.zero_apply, neg_zero]
      rw [mul_sum, sum_mul]
      refine sum_le_sum fun p _ => ?_
      have g := ginibre_cov (hm I) (A1 d) (cA1 d) surj (K1_nonneg d l0 hr)
        (B := A1 d (.inr (.inr p))) (C := B) (cA1 d _) cB
      have c0 : 0 ≤ d.a p * r (d.t p) := mul_nonneg (d.a0 p) (hr _).1
      have := mul_le_mul_of_nonneg_left g c0
      have e1 : N1 lam r = N (hm I) (A1 d) (K1 d lam r) 0 B 0 := by rw [eN]; rfl
      have e2 : ∫ θ, cosT (A1 d (.inr (.inr p)) θ) * cosT (B θ)
            * Real.exp (H (A1 d) (K1 d lam r) 0 θ) ∂hm I
          = ∫ θ, cosT (A1 d (.inr (.inr p)) θ) * cb θ
            * Real.exp (H (A1 d) (K1 d lam r) 0 θ) ∂hm I := rfl
      rw [e2, ← eZ1, ← e1] at this
      linarith
    rw [i1, i2, i3]
    exact fk.trans (mul_le_mul_of_nonneg_left key
      (integral_nonneg_of_ae (ae_cube.mono ρ0)) |>.trans_eq (mul_comm _ _))
  have m := mono (Set.left_mem_Icc.2 zero_le_one) (Set.right_mem_Icc.2 zero_le_one) zero_le_one
  simp only [] at m
  -- identify the two ends
  have ends : ∀ (lam : ℝ) (k : I → ℝ) (k0 : ∀ x, 0 ≤ k x),
      (∀ r θ φ, expo d lam 0 0 r θ φ = ex src tgt J k 0 r θ φ) →
      (∫ r, F lam r ∂cube I) = Mp src tgt J i 0 k 0 ∧ Zs d lam 0 0 = Zp src tgt J k 0 := by
    intro lam k _ hk
    refine ⟨?_, by unfold Zs Zp; simp only [hk]⟩
    unfold Mp
    refine integral_congr_ae (Eventually.of_forall fun r => ?_)
    have e := obs_factor d lam 0 0 r cb
    simp only [hk, p0] at e
    have c : ∀ θ : I → T, cosT (θ i - ((0:ℝ) : T)) = cb θ := fun θ => by
      rw [AddCircle.coe_zero, sub_zero]
    show _ * (r i * N1 lam r * Z2 d r) = _ * (r i * _)
    simp only [c]
    rw [e, mul_assoc]
  have e0 := ends 0 h h0 (fun r θ φ => by rw [hd, ex_eq])
  have e1 := ends 1 h' (fun x => (h0 x).trans (le x)) (fun r θ φ => by
    unfold expo ex
    simp only [hd, dat, id, Pi.zero_apply, one_mul]
    rw [add_assoc, ← sum_add_distrib]
    congr 1
    exact sum_congr rfl fun x _ => by ring)
  rw [e0.1, e0.2, e1.1, e1.2] at m
  exact m

end Planar

/-! ### Two SU(2) spins -/

section Pair
variable (e : ℝ)

/-- `g₁·a₁ + g₂·a₂ + e g₁·g₂`. -/
noncomputable def Wt (a : Fin 2 → Q) (g : Fin 2 → G) : ℝ :=
  (∑ j, (star (g j : Q) * a j).re) + e * (star (g 0 : Q) * (g 1 : Q)).re

noncomputable abbrev μ2 : Measure (Fin 2 → G) := Measure.pi fun _ => haarG

/-- The Gibbs mean. -/
noncomputable def Ev (a : Fin 2 → Q) (w : (Fin 2 → G) → ℝ) : ℝ :=
  (∫ g, w g * Real.exp (Wt e a g) ∂μ2) / ∫ g, Real.exp (Wt e a g) ∂μ2

lemma cont_g (j : Fin 2) : Continuous (fun g : Fin 2 → G => (g j : Q)) :=
  continuous_subtype_val.comp (continuous_apply j)

lemma cont_dotg (j : Fin 2) (x : Q) : Continuous (fun g : Fin 2 → G => (star (g j : Q) * x).re) :=
  Quaternion.continuous_re.comp ((cont_g j).star.mul continuous_const)

lemma cont_Wt (a : Fin 2 → Q) : Continuous (Wt e a) :=
  (continuous_finset_sum _ fun j _ => cont_dotg j (a j)).add (continuous_const.mul
    (Quaternion.continuous_re.comp ((cont_g 0).star.mul (cont_g 1))))

lemma Zw_pos (a : Fin 2 → Q) : 0 < ∫ g, Real.exp (Wt e a g) ∂μ2 := by
  have c := (cont_Wt e a).rexp
  apply (integral_pos_iff_support_of_nonneg (fun _ => (Real.exp_pos _).le)
    (integrable_cont μ2 c)).2
  rw [show Function.support (fun g => Real.exp (Wt e a g)) = Set.univ from
    Set.eq_univ_of_forall (fun _ => (Real.exp_pos _).ne'), measure_univ]
  exact zero_lt_one

/-- `x ↦ u x v`. -/
lemma re_star_two (u v : G) (x y : Q) :
    (star ((u : Q) * x * (v : Q)) * ((u : Q) * y * (v : Q))).re = (star x * y).re := by
  have su : star (u : Q) * (u : Q) = 1 := by
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, YM.MK.norm_coe, one_mul,
      Quaternion.coe_one]
  have vs : (v : Q) * star (v : Q) = 1 := by
    rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, YM.MK.norm_coe, one_mul,
      Quaternion.coe_one]
  have comm : ∀ x y : Q, (x * y).re = (y * x).re := by
    intro x y; simp [Quaternion.re_mul]; ring
  have e : star ((u : Q) * x * (v : Q)) * ((u : Q) * y * (v : Q))
      = star (v : Q) * (star x * y) * (v : Q) := by
    simp only [star_mul, mul_assoc]
    rw [← mul_assoc (star (u : Q)) (u : Q), su, one_mul]
  rw [e, comm, ← mul_assoc, vs, one_mul]

/-- The substitution `g_j → u g_j v` preserves Haar measure. -/
lemma Ev_move (u v : G) (a : Fin 2 → Q) (i : Fin 2) (q : Q) :
    Ev e a (fun g => (star (g i : Q) * q).re)
      = Ev e (fun j => (u : Q) * a j * (v : Q))
          (fun g => (star (g i : Q) * ((u : Q) * q * (v : Q))).re) := by
  set c : G → G := fun x => u * x * v with hc
  have mpc : MeasurePreserving c haarG haarG :=
    (measurePreserving_mul_right haarG v).comp (measurePreserving_mul_left haarG u)
  have mp : MeasurePreserving (fun (g : Fin 2 → G) j => c (g j)) μ2 μ2 :=
    measurePreserving_pi _ _ (fun _ => mpc)
  have emb : MeasurableEmbedding (fun (g : Fin 2 → G) j => c (g j)) :=
    (MeasurableEquiv.piCongrRight fun _ : Fin 2 =>
      (MeasurableEquiv.mulLeft u).trans (MeasurableEquiv.mulRight v)).measurableEmbedding
  have co : ∀ x : G, (c x : Q) = (u : Q) * (x : Q) * (v : Q) := fun _ => rfl
  have W : ∀ g : Fin 2 → G, Wt e (fun j => (u : Q) * a j * (v : Q)) (fun j => c (g j))
      = Wt e a g := by
    intro g
    unfold Wt
    simp only [co, re_star_two]
  unfold Ev
  congr 1
  · rw [← mp.integral_comp emb (fun g => (star (g i : Q) * ((u : Q) * q * (v : Q))).re
      * Real.exp (Wt e (fun j => (u : Q) * a j * (v : Q)) g))]
    refine integral_congr_ae (Eventually.of_forall fun g => ?_)
    simp only [W, co, re_star_two]
  · rw [← mp.integral_comp emb (fun g => Real.exp (Wt e (fun j => (u : Q) * a j * (v : Q)) g))]
    simp only [W]

/-- `h (cos α + sin α i)`. -/
noncomputable def pl (h α : ℝ) : Q := h • YM.MK.rot qI α

/-- Both fields can be brought to the plane of `1` and `i`. -/
lemma to_plane (a : Fin 2 → Q) : ∃ u v : G, ∃ α : Fin 2 → ℝ,
    ∀ j, (u : Q) * a j * (v : Q) = pl ‖a j‖ (α j) := by
  have unit : ∀ x : Q, x ≠ 0 → ‖(‖x‖⁻¹ : ℝ) • x‖ = 1 := fun x hx => by
    rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 hx)]
  -- first make `a 0` real
  obtain ⟨w, hw⟩ : ∃ w : G, (w : Q) * a 0 = ((‖a 0‖ : ℝ) : Q) := by
    by_cases h : a 0 = 0
    · exact ⟨1, by simp [h]⟩
    have n : ‖(‖a 0‖⁻¹ : ℝ) • star (a 0)‖ = 1 := by
      rw [norm_smul, norm_inv, norm_norm, norm_star, inv_mul_cancel₀ (norm_ne_zero_iff.2 h)]
    refine ⟨⟨(‖a 0‖⁻¹ : ℝ) • star (a 0), by simpa using n⟩, ?_⟩
    show ((‖a 0‖⁻¹ : ℝ) • star (a 0)) * a 0 = _
    rw [smul_mul_assoc, Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self]
    have n0 : ‖a 0‖ ≠ 0 := norm_ne_zero_iff.2 h
    apply QuaternionAlgebra.ext <;> simp [n0]
  set b := (w : Q) * a 1 with hb
  set im := b - (b.re : Q) with him
  obtain ⟨X, hX, hXim⟩ : ∃ X : Q, UnitIm X ∧ im = ‖im‖ • X := by
    by_cases h : im = 0
    · exact ⟨qI, YM.MK.unitIm_qI, by simp [h]⟩
    have n0 : ‖im‖ ≠ 0 := norm_ne_zero_iff.2 h
    refine ⟨(‖im‖⁻¹ : ℝ) • im, ⟨?_, unit _ h⟩, ?_⟩
    · have : im.re = 0 := by rw [him]; simp
      rw [Quaternion.re_smul, this, smul_zero]
    · rw [smul_smul, mul_inv_cancel₀ n0, one_smul]
  obtain ⟨g, hg⟩ := exists_conj hX
  have gs : (g : Q) * star (g : Q) = 1 := by
    rw [Quaternion.self_mul_star, Quaternion.normSq_eq_norm_mul_self, YM.MK.norm_coe, one_mul,
      Quaternion.coe_one]
  set gi : G := ⟨star (g : Q), by simp⟩ with hgi
  have conjX : (g : Q) * X * star (g : Q) = qI := by
    rw [← hg, mul_assoc, gs, mul_one]
  have conjR : ∀ t : ℝ, (g : Q) * (t : Q) * star (g : Q) = (t : Q) := by
    intro t
    rw [← Quaternion.coe_commutes, mul_assoc, gs, mul_one]
  set z : ℂ := ⟨b.re, ‖im‖⟩ with hz
  have nz : ‖z‖ = ‖a 1‖ := by
    have nb : ‖b‖ = ‖a 1‖ := by rw [hb, norm_mul, YM.MK.norm_coe, one_mul]
    have s : ‖z‖ ^ 2 = ‖b‖ ^ 2 := by
      have e1 := YM.MK.sum_sq b
      have e2 := YM.MK.sum_sq im
      have r : im.re = 0 ∧ im.imI = b.imI ∧ im.imJ = b.imJ ∧ im.imK = b.imK := by
        rw [him]; simp
      rw [r.1, r.2.1, r.2.2.1, r.2.2.2] at e2
      rw [Complex.sq_norm, Complex.normSq_apply]
      show b.re * b.re + ‖im‖ * ‖im‖ = _
      nlinarith
    rw [← nb]
    exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).1 s
  refine ⟨g * w, gi, ![0, Complex.arg z], fun j => ?_⟩
  have co : ((g * w : G) : Q) = (g : Q) * (w : Q) := rfl
  have cg : (gi : Q) = star (g : Q) := rfl
  fin_cases j
  · show ((g * w : G) : Q) * a 0 * (gi : Q) = pl ‖a 0‖ 0
    rw [co, cg, mul_assoc (g : Q), hw, conjR]
    unfold pl
    rw [YM.MK.rot_zero, ← Quaternion.coe_mul_eq_smul, mul_one]
  · show ((g * w : G) : Q) * a 1 * (gi : Q) = pl ‖a 1‖ (Complex.arg z)
    have eb : b = (b.re : Q) + ‖im‖ • X := by
      rw [← hXim, him]; abel
    rw [co, cg, mul_assoc (g : Q), ← hb]
    conv_lhs => rw [eb]
    rw [mul_add, add_mul, conjR, mul_smul_comm, smul_mul_assoc, conjX]
    unfold pl YM.MK.rot
    rw [← nz]
    have c := Complex.norm_mul_cos_arg z
    have s := Complex.norm_mul_sin_arg z
    change ‖z‖ * Real.cos (Complex.arg z) = b.re at c
    change ‖z‖ * Real.sin (Complex.arg z) = ‖im‖ at s
    apply QuaternionAlgebra.ext <;> simp [qI, c, s]

/-- The planar weight, in Hopf coordinates. -/
lemma pl_transfer (he : 0 ≤ e) (h α : Fin 2 → ℝ) (i : Fin 2) (γ : ℝ) :
    Ev e (fun j => pl (h j) (α j)) (fun g => (star (g i : Q) * YM.MK.rot qI γ).re)
      = Mp (fun _ : Unit => (0 : Fin 2)) (fun _ => 1) (fun _ => e) i γ h α
        / Zp (fun _ : Unit => (0 : Fin 2)) (fun _ => 1) (fun _ => e) h α := by
  set W := fun g => Wt e (fun j => pl (h j) (α j)) g with hW
  set w := fun g : Fin 2 → G => (star (g i : Q) * YM.MK.rot qI γ).re with hw
  have cW : Continuous W := cont_Wt e _
  have cw : Continuous w := cont_dotg i _
  have key : ∀ z ∈ Ks (Fin 2), W (fun x => hopf (z x))
        = ex (fun _ : Unit => (0 : Fin 2)) (fun _ => 1) (fun _ => e) h α (fun x => (z x).1)
          (fun x => (z x).2.1) (fun x => (z x).2.2)
      ∧ w (fun x => hopf (z x)) = (z i).1 * cosT ((z i).2.1 - (γ : T)) := by
    intro z hz
    have one : (1:ℝ) ∈ Set.Icc (0:ℝ) 1 := ⟨zero_le_one, le_rfl⟩
    have r : ∀ x, (z x).1 ∈ Set.Icc (0:ℝ) 1 := fun x => (hz x (Set.mem_univ _)).1
    have dir : ∀ (x : Fin 2) (β : ℝ), (star (hopf (z x) : Q) * YM.MK.rot qI β).re
        = (z x).1 * cosT ((z x).2.1 - (β : T)) := by
      intro x β
      have h1 := dot_hopf (u := z x) (w := (1, (β : T), 0)) (r x) one
      have h2 : (hopfQ (1, (β : T), 0)) = YM.MK.rot qI β := congrArg (fun g : G => (g : Q))
        (hopf_rot β)
      rw [h2] at h1
      show (star (hopfQ (z x)) * _).re = _
      rw [← h1]
      unfold dot
      simp
    refine ⟨?_, dir i γ⟩
    unfold Wt ex at *
    simp only [hW, Wt, univ_unique, sum_singleton]
    have d01 := dot_hopf (u := z 0) (w := z 1) (r 0) (r 1)
    have c : (star (hopf (z 0) : Q) * (hopf (z 1) : Q)).re = dot (z 0) (z 1) := d01.symm
    rw [c, add_comm]
    congr 1
    refine sum_congr rfl fun x _ => ?_
    unfold pl
    rw [mul_smul_comm, Quaternion.re_smul, smul_eq_mul, dir, mul_assoc]
  have zed : ∀ (F : (Fin 2 → G) → ℝ), Continuous F →
      ∫ g, F g ∂μ2 = 4 * ∫ z, (∏ x, (z x).1) * F (fun x => hopf (z x)) ∂ms (Fin 2) := by
    intro F cF
    rw [hopf_haar_pi cF, Fintype.card_fin]
    ring
  have cr : Continuous (fun z : Fin 2 → S => fun x => (z x).1) :=
    continuous_pi fun x => continuous_fst.comp (continuous_apply x)
  have ct : Continuous (fun z : Fin 2 → S => fun x => (z x).2.1) :=
    continuous_pi fun x => continuous_fst.comp (continuous_snd.comp (continuous_apply x))
  have cp : Continuous (fun z : Fin 2 → S => fun x => (z x).2.2) :=
    continuous_pi fun x => continuous_snd.comp (continuous_snd.comp (continuous_apply x))
  have ch : Continuous (fun z : Fin 2 → S => fun x => hopf (z x)) :=
    continuous_pi fun x => cont_hopf.comp (continuous_apply x)
  have den : ∫ g, Real.exp (W g) ∂μ2
      = 4 * Zp (fun _ : Unit => (0 : Fin 2)) (fun _ => 1) (fun _ => e) h α := by
    rw [zed _ cW.rexp]
    congr 1
    have c1 : Continuous (fun z : Fin 2 → S => (∏ x, (z x).1)
        * Real.exp (W (fun x => hopf (z x)))) := cont_weight.mul (cW.rexp.comp ch)
    rw [integral_s c1]
    unfold Zp
    refine integral_congr_ae (ae_cube.mono fun r hr => ?_)
    show _ = _ * _
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
    show _ = _ * ∫ φ, _ ∂hm _
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun φ => ?_)
    have k := key (fun x => (r x, θ x, φ x)) (fun x _ => ⟨hr x, Set.mem_univ _⟩)
    show (∏ x, r x) * Real.exp (W (fun x => hopf (r x, θ x, φ x))) = _
    rw [k.1]
  have num : ∫ g, w g * Real.exp (W g) ∂μ2
      = 4 * Mp (fun _ : Unit => (0 : Fin 2)) (fun _ => 1) (fun _ => e) i γ h α := by
    have c : Continuous (fun g => w g * Real.exp (W g)) := cw.mul cW.rexp
    rw [zed _ c]
    congr 1
    have c1 : Continuous (fun z : Fin 2 → S => (∏ x, (z x).1)
        * (w (fun x => hopf (z x)) * Real.exp (W (fun x => hopf (z x))))) :=
      cont_weight.mul (c.comp ch)
    rw [integral_s c1]
    unfold Mp
    refine integral_congr_ae (ae_cube.mono fun r hr => ?_)
    show _ = _ * (_ * _)
    rw [← mul_assoc, ← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
    show _ = _ * ∫ φ, _ ∂hm _
    rw [← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun φ => ?_)
    have k := key (fun x => (r x, θ x, φ x)) (fun x _ => ⟨hr x, Set.mem_univ _⟩)
    show (∏ x, r x) * (w (fun x => hopf (r x, θ x, φ x))
      * Real.exp (W (fun x => hopf (r x, θ x, φ x)))) = _
    rw [k.1, k.2]
    ring
  unfold Ev
  rw [num, den, mul_div_mul_left _ _ (by norm_num : (4:ℝ) ≠ 0)]

/-- **The core inequality**: `⟨g_i·q⟩_a ≤ ⟨g_i·1⟩_f` whenever `‖a_j‖ ≤ f_j`. -/
theorem pair_core (he : 0 ≤ e) (a : Fin 2 → Q) (f : Fin 2 → ℝ) (hf : ∀ j, ‖a j‖ ≤ f j)
    (i : Fin 2) (q : Q) (hq : ‖q‖ ≤ 1) :
    Ev e a (fun g => (star (g i : Q) * q).re)
      ≤ Ev e (fun j => (f j : Q)) (fun g => (g i : Q).re) := by
  obtain ⟨u, v, α, hα⟩ := to_plane a
  set h : Fin 2 → ℝ := fun j => ‖a j‖ with hh
  have h0 : ∀ j, 0 ≤ h j := fun j => norm_nonneg _
  set q' := (u : Q) * q * (v : Q) with hq'
  have nq' : ‖q'‖ ≤ 1 := by
    rw [hq', norm_mul, norm_mul, YM.MK.norm_coe, YM.MK.norm_coe, one_mul, mul_one]; exact hq
  have ea : (fun j => (u : Q) * a j * (v : Q)) = fun j => pl (h j) (α j) := funext hα
  rw [Ev_move e u v a i q, ea, ← hq']
  -- reflection: only the part of `q'` in the plane counts
  set k : G := ⟨qI, by simpa using YM.MK.unitIm_qI.norm⟩ with hk
  set ki : G := ⟨star qI, by simpa using YM.MK.unitIm_qI.norm⟩ with hki
  have fix : ∀ j, (k : Q) * pl (h j) (α j) * (ki : Q) = pl (h j) (α j) := by
    intro j
    show qI * pl (h j) (α j) * star qI = _
    unfold pl YM.MK.rot
    apply QuaternionAlgebra.ext <;> simp [qI]
  set z : ℂ := ⟨q'.re, q'.imI⟩ with hz
  set γ := Complex.arg z with hγ
  have refl : q' + (k : Q) * q' * (ki : Q) = (2 * ‖z‖) • YM.MK.rot qI γ := by
    have c := Complex.norm_mul_cos_arg z
    have s := Complex.norm_mul_sin_arg z
    change ‖z‖ * Real.cos γ = q'.re at c
    change ‖z‖ * Real.sin γ = q'.imI at s
    show q' + qI * q' * star qI = _
    unfold YM.MK.rot
    apply QuaternionAlgebra.ext <;> simp [qI, mul_assoc, c, s] <;> ring
  have nz : ‖z‖ ≤ 1 := by
    have s := YM.MK.sum_sq q'
    have zz : ‖z‖ ^ 2 ≤ ‖q'‖ ^ 2 := by
      rw [Complex.sq_norm, Complex.normSq_apply]
      show q'.re * q'.re + q'.imI * q'.imI ≤ _
      nlinarith [sq_nonneg q'.imJ, sq_nonneg q'.imK]
    exact ((sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).1 zz).trans nq'
  have r1 : Ev e (fun j => pl (h j) (α j)) (fun g => (star (g i : Q) * q').re)
      = Ev e (fun j => pl (h j) (α j)) (fun g => (star (g i : Q) * ((k : Q) * q' * (ki : Q))).re) := by
    have m := Ev_move e k ki (fun j => pl (h j) (α j)) i q'
    simp only [fix] at m
    exact m
  have avg : Ev e (fun j => pl (h j) (α j)) (fun g => (star (g i : Q) * q').re)
      = ‖z‖ * Ev e (fun j => pl (h j) (α j)) (fun g => (star (g i : Q) * YM.MK.rot qI γ).re) := by
    have add : Ev e (fun j => pl (h j) (α j)) (fun g => (star (g i : Q) * q').re)
        + Ev e (fun j => pl (h j) (α j)) (fun g => (star (g i : Q) * ((k : Q) * q' * (ki : Q))).re)
        = (2 * ‖z‖) * Ev e (fun j => pl (h j) (α j))
            (fun g => (star (g i : Q) * YM.MK.rot qI γ).re) := by
      unfold Ev
      have cE := (cont_Wt e (fun j => pl (h j) (α j))).rexp
      have i1 : Integrable (fun g => (star (g i : Q) * q').re
          * Real.exp (Wt e (fun j => pl (h j) (α j)) g)) μ2 :=
        integrable_cont μ2 ((cont_dotg i _).mul cE)
      have i2 : Integrable (fun g => (star (g i : Q) * ((k : Q) * q' * (ki : Q))).re
          * Real.exp (Wt e (fun j => pl (h j) (α j)) g)) μ2 :=
        integrable_cont μ2 ((cont_dotg i _).mul cE)
      rw [← add_div, ← integral_add i1 i2, ← mul_div_assoc, ← integral_const_mul]
      congr 1
      refine integral_congr_ae (Eventually.of_forall fun g => ?_)
      simp only []
      rw [← add_mul, ← Quaternion.re_add, ← mul_add, refl, mul_smul_comm, Quaternion.re_smul,
        smul_eq_mul]
      ring
    rw [← r1] at add
    linarith
  -- the two planar inequalities
  set src : Unit → Fin 2 := fun _ => 0 with hsrc
  set tgt : Unit → Fin 2 := fun _ => 1 with htgt
  have hJ : ∀ _ : Unit, (0:ℝ) ≤ e := fun _ => he
  have f0 : ∀ j, 0 ≤ f j := fun j => (h0 j).trans (hf j)
  have A := planar_angle src tgt (fun _ => e) hJ h h0 α i γ
  have B := planar_field src tgt (fun _ => e) hJ h h0 f hf i
  have P : 0 ≤ Mp src tgt (fun _ => e) i 0 h 0 / Zp src tgt (fun _ => e) h 0 :=
    div_nonneg (Mp_nonneg src tgt _ hJ h h0 i) (Zp_pos src tgt _ hJ h h0 0).le
  have rhs : Ev e (fun j => (f j : Q)) (fun g => (g i : Q).re)
      = Mp src tgt (fun _ => e) i 0 f 0 / Zp src tgt (fun _ => e) f 0 := by
    have t := pl_transfer e he f 0 i 0
    have p : ∀ j, pl (f j) ((0 : Fin 2 → ℝ) j) = (f j : Q) := by
      intro j
      unfold pl
      rw [Pi.zero_apply, YM.MK.rot_zero, ← Quaternion.coe_mul_eq_smul, mul_one]
    have w : ∀ g : Fin 2 → G, (star (g i : Q) * YM.MK.rot qI 0).re = (g i : Q).re := by
      intro g
      rw [YM.MK.rot_zero, mul_one, Quaternion.re_star]
    simp only [p, w] at t
    exact t
  rw [avg, pl_transfer e he h α i γ, rhs]
  refine le_trans ?_ B
  exact (mul_le_mul_of_nonneg_left A (norm_nonneg _)).trans (mul_le_of_le_one_left P nz)

end Pair

#print axioms planar_angle
#print axioms planar_field
#print axioms pair_core

end YM.Mur
