import KC_Mur1
import KC_Mur2

/-! # Elastic walls at width one (Theorem 6 of the article), for `S³` spins on any finite graph

A spin of `S³` is written `(r e^{iθ}, √(1-r²) e^{iφ})`, `r ∈ [0,1]`; the Haar measure of `S³` is
`r dr dθ dφ` up to a constant (this identification with the quaternion Haar measure stays on paper,
and the constant cancels in the ratio `R`). -/

open MeasureTheory Real Filter Topology Finset Set

namespace YM.Mur

instance : Fact (0 < 2 * π) := ⟨by positivity⟩

variable {I E F P : Type*} [Fintype I] [DecidableEq I] [Fintype E] [Fintype F] [Fintype P]

/-- Couplings `J_e ≥ 0`, fields `h_j ≥ 0` at `s j`, attachments `a_p ≥ 0` at `t p`. -/
structure Data (I E F P : Type*) where
  src : E → I
  tgt : E → I
  J : E → ℝ
  s : F → I
  h : F → ℝ
  t : P → I
  a : P → ℝ
  J0 : ∀ e, 0 ≤ J e
  h0 : ∀ j, 0 ≤ h j
  a0 : ∀ p, 0 ≤ a p

variable (d : Data I E F P)

/-- The complementary radius `√(1-r²)`. -/
noncomputable def rb (r : I → ℝ) (x : I) : ℝ := √(1 - r x ^ 2)

/-- The exponent at radii `r` and phases `θ`, `φ`; `f` are the field angles, `g` the angles of the
attachments, `lam` their strength. -/
noncomputable def expo (lam : ℝ) (f : F → ℝ) (g : P → ℝ) (r : I → ℝ) (θ φ : I → T) : ℝ :=
  (∑ e, d.J e * (r (d.src e) * r (d.tgt e) * cosT (θ (d.src e) - θ (d.tgt e))
      + rb r (d.src e) * rb r (d.tgt e) * cosT (φ (d.src e) - φ (d.tgt e))))
  + (∑ j, d.h j * r (d.s j) * cosT (θ (d.s j) - (f j : T)))
  + lam * ∑ p, d.a p * r (d.t p) * cosT (θ (d.t p) - (g p : T))

/-- Haar probability on the phases. -/
noncomputable abbrev hm (I : Type*) [Fintype I] : Measure (I → T) :=
  Measure.pi fun _ => AddCircle.haarAddCircle

instance : (hm I).IsNegInvariant := by
  refine ⟨?_⟩
  have h := (negAddMonoidHom : (I → T) →+ (I → T)).measurePreserving (μ := hm I) (ν := hm I)
    continuous_neg neg_surjective rfl
  exact h.map_eq

/-- The partition function of the `S³` model. -/
noncomputable def Zs (lam : ℝ) (f : F → ℝ) (g : P → ℝ) : ℝ :=
  ∫ r, (∏ x, r x) * (∫ θ, ∫ φ, Real.exp (expo d lam f g r θ φ) ∂hm I ∂hm I) ∂cube I

/-! ### Reduction to two circle models -/

/-- Characters of the `θ` model. -/
noncomputable def A1 : E ⊕ (F ⊕ P) → (I → T) →+ T
  | .inl e => Pi.evalAddMonoidHom (fun _ => T) (d.src e) - Pi.evalAddMonoidHom _ (d.tgt e)
  | .inr (.inl j) => Pi.evalAddMonoidHom (fun _ => T) (d.s j)
  | .inr (.inr p) => Pi.evalAddMonoidHom (fun _ => T) (d.t p)

/-- Characters of the `φ` model. -/
noncomputable def A2 (e : E) : (I → T) →+ T :=
  Pi.evalAddMonoidHom (fun _ => T) (d.src e) - Pi.evalAddMonoidHom _ (d.tgt e)

noncomputable def K1 (lam : ℝ) (r : I → ℝ) : E ⊕ (F ⊕ P) → ℝ
  | .inl e => d.J e * (r (d.src e) * r (d.tgt e))
  | .inr (.inl j) => d.h j * r (d.s j)
  | .inr (.inr p) => lam * (d.a p * r (d.t p))

noncomputable def K2 (x : I → ℝ) (e : E) : ℝ := d.J e * (x (d.src e) * x (d.tgt e))

def ph (f : F → ℝ) (g : P → ℝ) : E ⊕ (F ⊕ P) → ℝ
  | .inl _ => 0
  | .inr (.inl j) => -f j
  | .inr (.inr p) => -g p

lemma ph_zero : ph (E := E) (0 : F → ℝ) (0 : P → ℝ) = 0 := by
  funext k
  rcases k with e | j | p <;> simp [ph]

lemma cA1 (k : E ⊕ (F ⊕ P)) : Continuous (A1 d k) := by
  rcases k with e | j | p
  · exact (continuous_apply (d.src e)).sub (continuous_apply (d.tgt e))
  · exact continuous_apply (d.s j)
  · exact continuous_apply (d.t p)

lemma cA2 (e : E) : Continuous (A2 d e) :=
  (continuous_apply (d.src e)).sub (continuous_apply (d.tgt e))

omit [DecidableEq I] in
lemma surj : Function.Surjective fun p : (I → T) × (I → T) => (p.1 + p.2, p.1 - p.2) := by
  rintro ⟨x, y⟩
  have hx : ∀ i, ∃ u : ℝ, (u : T) = x i := fun i => QuotientAddGroup.mk_surjective (x i)
  have hy : ∀ i, ∃ u : ℝ, (u : T) = y i := fun i => QuotientAddGroup.mk_surjective (y i)
  choose a ha using hx
  choose b hb using hy
  refine ⟨(fun i => (((a i + b i) / 2 : ℝ) : T), fun i => (((a i - b i) / 2 : ℝ) : T)), ?_⟩
  refine Prod.ext (funext fun i => ?_) (funext fun i => ?_)
  · show (((a i + b i) / 2 : ℝ) : T) + (((a i - b i) / 2 : ℝ) : T) = x i
    rw [← AddCircle.coe_add, ← ha i]; congr 1; ring
  · show (((a i + b i) / 2 : ℝ) : T) - (((a i - b i) / 2 : ℝ) : T) = y i
    rw [← AddCircle.coe_sub, ← hb i]; congr 1; ring

lemma expo_split (lam : ℝ) (f : F → ℝ) (g : P → ℝ) (r : I → ℝ) (θ φ : I → T) :
    expo d lam f g r θ φ
      = H (A1 d) (K1 d lam r) (ph f g) θ + H (A2 d) (K2 d (rb r)) 0 φ := by
  have e0 : ∀ e, A1 d (.inl e) θ = θ (d.src e) - θ (d.tgt e) := fun e => rfl
  have e1 : ∀ j, A1 d (.inr (.inl j)) θ = θ (d.s j) := fun j => rfl
  have e2 : ∀ p, A1 d (.inr (.inr p)) θ = θ (d.t p) := fun p => rfl
  have e3 : ∀ e, A2 d e φ = φ (d.src e) - φ (d.tgt e) := fun e => rfl
  unfold expo H
  rw [Fintype.sum_sum_type, Fintype.sum_sum_type]
  simp only [K1, K2, ph, e0, e1, e2, e3, Pi.zero_apply, AddCircle.coe_zero, add_zero,
    AddCircle.coe_neg, ← sub_eq_add_neg]
  have s1 : ∑ e, d.J e * (r (d.src e) * r (d.tgt e) * cosT (θ (d.src e) - θ (d.tgt e))
        + rb r (d.src e) * rb r (d.tgt e) * cosT (φ (d.src e) - φ (d.tgt e)))
      = (∑ e, d.J e * (r (d.src e) * r (d.tgt e)) * cosT (θ (d.src e) - θ (d.tgt e)))
        + ∑ e, d.J e * (rb r (d.src e) * rb r (d.tgt e)) * cosT (φ (d.src e) - φ (d.tgt e)) := by
    rw [← sum_add_distrib]
    exact sum_congr rfl fun e _ => by ring
  have s2 : lam * ∑ p, d.a p * r (d.t p) * cosT (θ (d.t p) - (g p : T))
      = ∑ p, lam * (d.a p * r (d.t p)) * cosT (θ (d.t p) - (g p : T)) := by
    rw [mul_sum]; exact sum_congr rfl fun p _ => by ring
  rw [s1, s2]; ring

/-- The `θ` partition function at radii `r`. -/
noncomputable def Z1 (lam : ℝ) (f : F → ℝ) (g : P → ℝ) (r : I → ℝ) : ℝ :=
  Z (hm I) (A1 d) (K1 d lam r) (ph f g)
/-- The `φ` partition function at radii `r`. -/
noncomputable def Z2 (r : I → ℝ) : ℝ := Z (hm I) (A2 d) (K2 d (rb r)) 0

lemma Zs_eq (lam : ℝ) (f : F → ℝ) (g : P → ℝ) :
    Zs d lam f g = ∫ r, (∏ x, r x) * (Z1 d lam f g r * Z2 d r) ∂cube I := by
  unfold Zs Z1 Z2 Z
  refine integral_congr_ae (Eventually.of_forall fun r => ?_)
  show _ * _ = _ * _
  congr 1
  simp only [expo_split, Real.exp_add, integral_const_mul, integral_mul_const]

/-! ### Continuity and positivity -/

section Cont
variable {κ : Type*} [Fintype κ] (A : κ → (I → T) →+ T) (cA : ∀ k, Continuous (A k))
  {α : Type*} [TopologicalSpace α] [FirstCountableTopology α] [LocallyCompactSpace α]

include cA in
lemma cont_weighted {K : α → κ → ℝ} (cK : Continuous K) (a : κ → ℝ) {w : (I → T) → ℝ}
    (cw : Continuous w) :
    Continuous (fun x => ∫ θ, w θ * Real.exp (H A (K x) a θ) ∂hm I) := by
  have c : Continuous (Function.uncurry fun (x : α) (θ : I → T) =>
      w θ * Real.exp (H A (K x) a θ)) := by
    refine (cw.comp continuous_snd).mul (Continuous.rexp ?_)
    exact continuous_finset_sum _ fun k _ =>
      ((continuous_apply k).comp (cK.comp continuous_fst)).mul
        (cont_cosT.comp (((cA k).comp continuous_snd).add continuous_const))
  have h := continuous_parametric_integral_of_continuous (μ := hm I) c isCompact_univ
  simp only [Measure.restrict_univ] at h
  exact h

include cA in
lemma cont_Z {K : α → κ → ℝ} (cK : Continuous K) (a : κ → ℝ) :
    Continuous (fun x => Z (hm I) A (K x) a) := by
  have h := cont_weighted A cA cK a (w := fun _ => 1) continuous_const
  simp only [one_mul] at h
  exact h

include cA in
lemma cont_N {K : α → κ → ℝ} (cK : Continuous K) (a : κ → ℝ) {B : (I → T) →+ T}
    (cB : Continuous B) (b : ℝ) : Continuous (fun x => N (hm I) A (K x) a B b) :=
  cont_weighted A cA cK a (cont_shift cB b)

end Cont

omit [DecidableEq I] in
lemma cont_rb (x : I) : Continuous (fun r : I → ℝ => rb r x) :=
  Real.continuous_sqrt.comp (continuous_const.sub ((continuous_apply x).pow 2))

lemma cont_K1 {α : Type*} [TopologicalSpace α] {lam : α → ℝ} {r : α → I → ℝ}
    (cl : Continuous lam) (cr : Continuous r) : Continuous (fun x => K1 d (lam x) (r x)) := by
  have c : ∀ i, Continuous (fun x => r x i) := fun i => (continuous_apply i).comp cr
  refine continuous_pi fun k => ?_
  rcases k with e | j | p
  · exact continuous_const.mul ((c _).mul (c _))
  · exact continuous_const.mul (c _)
  · exact cl.mul (continuous_const.mul (c _))

lemma cont_K2 : Continuous (fun r : I → ℝ => K2 d (rb r)) :=
  continuous_pi fun _ => continuous_const.mul ((cont_rb _).mul (cont_rb _))

lemma cont_Z2 : Continuous (Z2 d) := cont_Z (A2 d) (cA2 d) (cont_K2 d) 0

lemma Z1_pos (lam : ℝ) (f : F → ℝ) (g : P → ℝ) (r : I → ℝ) : 0 < Z1 d lam f g r :=
  Z_pos (hm I) (A1 d) (cA1 d) _ _

lemma Z2_pos (r : I → ℝ) : 0 < Z2 d r := Z_pos (hm I) (A2 d) (cA2 d) _ _

/-! ### Monotonicity and the lattice condition on the cube -/

lemma K1_nonneg {lam : ℝ} (hl : 0 ≤ lam) {r : I → ℝ} (hr : r ∈ Cube I) (k) :
    0 ≤ K1 d lam r k := by
  have p : ∀ x, 0 ≤ r x := fun x => (hr x).1
  rcases k with e | j | q
  · exact mul_nonneg (d.J0 e) (mul_nonneg (p _) (p _))
  · exact mul_nonneg (d.h0 j) (p _)
  · exact mul_nonneg hl (mul_nonneg (d.a0 q) (p _))

lemma K1_mono {lam : ℝ} (hl : 0 ≤ lam) {r s : I → ℝ} (hr : r ∈ Cube I) (le : r ≤ s) (k) :
    K1 d lam r k ≤ K1 d lam s k := by
  have p : ∀ x, 0 ≤ r x := fun x => (hr x).1
  rcases k with e | j | q
  · exact mul_le_mul_of_nonneg_left (mul_le_mul (le _) (le _) (p _) ((p _).trans (le _))) (d.J0 e)
  · exact mul_le_mul_of_nonneg_left (le _) (d.h0 j)
  · exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (le _) (d.a0 q)) hl

lemma mul_supermod {a b c e : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (he : 0 ≤ e) :
    a * b + c * e ≤ max a c * max b e + min a c * min b e := by
  rcases le_total a c with h | h <;> rcases le_total b e with k | k <;>
    simp only [max_eq_left, max_eq_right, min_eq_left, min_eq_right, h, k] <;>
    nlinarith [mul_nonneg (sub_nonneg.2 h) (sub_nonneg.2 k)]

/-- Supermodularity plus monotonicity of `Z` give the lattice inequality. -/
lemma lattice_Z {κ : Type*} [Fintype κ] (A : κ → (I → T) →+ T) (cA : ∀ k, Continuous (A k))
    {W Kr Ks U : κ → ℝ} (w0 : ∀ k, 0 ≤ W k) (wr : ∀ k, W k ≤ Kr k) (ws : ∀ k, W k ≤ Ks k)
    (sm : ∀ k, Kr k + Ks k ≤ U k + W k) :
    Z (hm I) A Kr 0 * Z (hm I) A Ks 0 ≤ Z (hm I) A W 0 * Z (hm I) A U 0 := by
  have h := Z_supermodular (hm I) A cA surj (K0 := W) (a := Kr - W) (b := Ks - W) w0
    (fun k => sub_nonneg.2 (wr k)) (fun k => sub_nonneg.2 (ws k))
  have e1 : W + (Kr - W) = Kr := by abel
  have e2 : W + (Ks - W) = Ks := by abel
  rw [e1, e2] at h
  have m : Z (hm I) A (Kr + (Ks - W)) 0 ≤ Z (hm I) A U 0 := by
    refine Z_monotone (hm I) A cA surj (fun k => ?_) (fun k => ?_)
    · simp only [Pi.add_apply, Pi.sub_apply]
      linarith [w0 k, wr k, ws k]
    · simp only [Pi.add_apply, Pi.sub_apply]
      linarith [sm k]
  refine h.trans ?_
  rw [mul_comm (Z (hm I) A W 0)]
  exact mul_le_mul_of_nonneg_right m (Z_pos (hm I) A cA _ _).le

lemma lattice_Z1 {lam : ℝ} (hl : 0 ≤ lam) {r s : I → ℝ} (hr : r ∈ Cube I) (hs : s ∈ Cube I) :
    Z1 d lam 0 0 r * Z1 d lam 0 0 s ≤ Z1 d lam 0 0 (r ⊓ s) * Z1 d lam 0 0 (r ⊔ s) := by
  unfold Z1
  rw [ph_zero]
  have hi : r ⊓ s ∈ Cube I := fun x => ⟨le_min (hr x).1 (hs x).1, (min_le_left _ _).trans (hr x).2⟩
  refine lattice_Z (A1 d) (cA1 d) (K1_nonneg d hl hi) (K1_mono d hl hi inf_le_left)
    (K1_mono d hl hi inf_le_right) (fun k => ?_)
  have p : ∀ x, 0 ≤ r x := fun x => (hr x).1
  have q : ∀ x, 0 ≤ s x := fun x => (hs x).1
  rcases k with e | j | a
  · have h := mul_le_mul_of_nonneg_left
      (mul_supermod (p (d.src e)) (p (d.tgt e)) (q (d.src e)) (q (d.tgt e))) (d.J0 e)
    simp only [K1, Pi.sup_apply, Pi.inf_apply]
    linarith
  · apply le_of_eq
    simp only [K1, Pi.sup_apply, Pi.inf_apply]
    rw [← mul_add, ← mul_add, max_add_min]
  · apply le_of_eq
    simp only [K1, Pi.sup_apply, Pi.inf_apply]
    rw [← mul_add, ← mul_add, ← mul_add, ← mul_add, max_add_min]

lemma lattice_Z2 {r s : I → ℝ} (hr : r ∈ Cube I) (hs : s ∈ Cube I) :
    Z2 d r * Z2 d s ≤ Z2 d (r ⊓ s) * Z2 d (r ⊔ s) := by
  have anti : ∀ {a b : ℝ}, 0 ≤ a → a ≤ b → √(1 - b ^ 2) ≤ √(1 - a ^ 2) := by
    intro a b ha h
    exact Real.sqrt_le_sqrt (by nlinarith)
  have mn : ∀ x, rb (r ⊔ s) x = min (rb r x) (rb s x) := by
    intro x
    unfold rb
    rcases le_total (r x) (s x) with h | h
    · rw [Pi.sup_apply, max_eq_right h, min_eq_right (anti (hr x).1 h)]
    · rw [Pi.sup_apply, max_eq_left h, min_eq_left (anti (hs x).1 h)]
  have mx : ∀ x, rb (r ⊓ s) x = max (rb r x) (rb s x) := by
    intro x
    unfold rb
    rcases le_total (r x) (s x) with h | h
    · rw [Pi.inf_apply, min_eq_left h, max_eq_left (anti (hr x).1 h)]
    · rw [Pi.inf_apply, min_eq_right h, max_eq_right (anti (hs x).1 h)]
  have p : ∀ (t : I → ℝ) x, 0 ≤ rb t x := fun t x => Real.sqrt_nonneg _
  unfold Z2
  set W := K2 d (fun x => min (rb r x) (rb s x)) with hW
  have e1 : K2 d (rb (r ⊔ s)) = W := by rw [hW]; congr 1; funext x; exact mn x
  have e2 : K2 d (rb (r ⊓ s)) = K2 d (fun x => max (rb r x) (rb s x)) := by
    congr 1; funext x; exact mx x
  rw [e1, e2, mul_comm (Z (hm I) (A2 d) (K2 d fun x => max (rb r x) (rb s x)) 0)]
  refine lattice_Z (A2 d) (cA2 d) (fun e => ?_) (fun e => ?_) (fun e => ?_) (fun e => ?_)
  · exact mul_nonneg (d.J0 e) (mul_nonneg (le_min (p _ _) (p _ _)) (le_min (p _ _) (p _ _)))
  · exact mul_le_mul_of_nonneg_left (mul_le_mul (min_le_left _ _) (min_le_left _ _)
      (le_min (p _ _) (p _ _)) (p _ _)) (d.J0 e)
  · exact mul_le_mul_of_nonneg_left (mul_le_mul (min_le_right _ _) (min_le_right _ _)
      (le_min (p _ _) (p _ _)) (p _ _)) (d.J0 e)
  · have h := mul_le_mul_of_nonneg_left (mul_supermod (p r (d.src e)) (p r (d.tgt e))
      (p s (d.src e)) (p s (d.tgt e))) (d.J0 e)
    simp only [hW, K2]
    linarith

/-! ### The derivative in `lam` -/

lemma hasDerivAt_cube {f f' : ℝ → (I → ℝ) → ℝ} (cf : Continuous (Function.uncurry f))
    (cf' : Continuous (Function.uncurry f')) (h : ∀ t r, HasDerivAt (fun t => f t r) (f' t r) t)
    (t : ℝ) : HasDerivAt (fun t => ∫ r, f t r ∂cube I) (∫ r, f' t r ∂cube I) t := by
  have slice : ∀ {g : ℝ → (I → ℝ) → ℝ}, Continuous (Function.uncurry g) → ∀ s, Continuous (g s) :=
    fun hg s => hg.comp (Continuous.prodMk_right s)
  obtain ⟨C, hC⟩ := ((isCompact_closedBall t (1:ℝ)).prod
    (cube_compact (I := I))).exists_bound_of_continuousOn cf'.continuousOn
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := cube I) (F := f) (F' := f')
    (x₀ := t) (s := Metric.ball t 1) (bound := fun _ => C) (Metric.ball_mem_nhds _ one_pos)
    (Eventually.of_forall fun s => (slice cf s).aestronglyMeasurable)
    (integrable_cube (slice cf t)) (slice cf' t).aestronglyMeasurable
    (ae_cube.mono fun r hr s hs => hC (s, r) ⟨Metric.ball_subset_closedBall hs, hr⟩)
    (integrable_const C) (Eventually.of_forall fun r s _ => h s r)).2

/-- `M = Σ a_p r_{t p} ∫ cos(θ_{t p} - g_p) e^{...}`, the derivative of `Z1` in `lam`. -/
noncomputable def MZ (lam : ℝ) (f : F → ℝ) (g : P → ℝ) (r : I → ℝ) : ℝ :=
  ∑ p, d.a p * r (d.t p) * N (hm I) (A1 d) (K1 d lam r) (ph f g) (A1 d (.inr (.inr p))) (-g p)

lemma hasDerivAt_Z1 (f : F → ℝ) (g : P → ℝ) (r : I → ℝ) (lam : ℝ) :
    HasDerivAt (fun t => Z1 d t f g r) (MZ d lam f g r) lam := by
  set Δ : E ⊕ (F ⊕ P) → ℝ := fun k => match k with
    | .inr (.inr p) => d.a p * r (d.t p)
    | _ => 0 with hΔ
  have eK : ∀ t : ℝ, K1 d t r = K1 d 0 r + t • Δ := by
    intro t; funext k
    rcases k with e | j | p <;> simp [K1, hΔ]
  have h := deriv_Z (hm I) (A1 d) (cA1 d) (K1 d 0 r) Δ (ph f g) lam
  simp only [← eK] at h
  refine h.congr_deriv ?_
  unfold MZ
  rw [Fintype.sum_sum_type, Fintype.sum_sum_type]
  simp [hΔ, ph]

lemma cont_MZ {α : Type*} [TopologicalSpace α] [FirstCountableTopology α] [LocallyCompactSpace α]
    {lam : α → ℝ} {r : α → I → ℝ} (cl : Continuous lam) (cr : Continuous r) (f : F → ℝ)
    (g : P → ℝ) : Continuous (fun x => MZ d (lam x) f g (r x)) := by
  refine continuous_finset_sum _ fun p _ => ?_
  refine (continuous_const.mul ((continuous_apply _).comp cr)).mul ?_
  exact cont_N (A1 d) (cA1 d) (cont_K1 d cl cr) (ph f g) (cA1 d _) _

/-- The numerator or denominator of `R`. -/
lemma hasDerivAt_Zs (f : F → ℝ) (g : P → ℝ) (lam : ℝ) :
    HasDerivAt (fun t => Zs d t f g)
      (∫ r, (∏ x, r x) * (MZ d lam f g r * Z2 d r) ∂cube I) lam := by
  simp only [Zs_eq]
  have cp : Continuous (fun x : ℝ × (I → ℝ) => ∏ i, x.2 i) :=
    continuous_finset_prod _ fun i _ => (continuous_apply i).comp continuous_snd
  have c2 : Continuous (fun x : ℝ × (I → ℝ) => Z2 d x.2) := (cont_Z2 d).comp continuous_snd
  refine hasDerivAt_cube (f := fun t r => (∏ x, r x) * (Z1 d t f g r * Z2 d r))
    (f' := fun t r => (∏ x, r x) * (MZ d t f g r * Z2 d r)) ?_ ?_ (fun t r => ?_) lam
  · exact cp.mul ((cont_Z (A1 d) (cA1 d) (cont_K1 d continuous_fst continuous_snd) (ph f g)).mul c2)
  · exact cp.mul ((cont_MZ d continuous_fst continuous_snd f g).mul c2)
  · exact ((hasDerivAt_Z1 d f g r t).mul_const _).const_mul _

lemma Zs_pos (lam : ℝ) (f : F → ℝ) (g : P → ℝ) : 0 < Zs d lam f g := by
  rw [Zs_eq]
  have c : Continuous (fun r => (∏ x, r x) * (Z1 d lam f g r * Z2 d r)) :=
    (continuous_finset_prod _ fun i _ => continuous_apply i).mul
      ((cont_Z (A1 d) (cA1 d) (cont_K1 d continuous_const continuous_id) (ph f g)).mul (cont_Z2 d))
  refine (integral_pos_iff_support_of_nonneg_ae (ae_cube.mono fun r hr => ?_)
    (integrable_cube c)).2 ?_
  · exact mul_nonneg (prod_nonneg fun x _ => (hr x).1)
      (mul_pos (Z1_pos d lam f g r) (Z2_pos d r)).le
  · have sub : Set.pi Set.univ (fun _ : I => Ioc (0:ℝ) 1)
        ⊆ Function.support (fun r => (∏ x, r x) * (Z1 d lam f g r * Z2 d r)) := by
      intro r hr
      exact (mul_pos (prod_pos fun x _ => (hr x (Set.mem_univ _)).1)
        (mul_pos (Z1_pos d lam f g r) (Z2_pos d r))).ne'
    refine lt_of_lt_of_le ?_ (measure_mono sub)
    unfold cube
    rw [Measure.pi_pi]
    have one : (volume.restrict (Icc (0:ℝ) 1)) (Ioc 0 1) = 1 := by
      rw [Measure.restrict_apply measurableSet_Ioc,
        Set.inter_eq_left.2 Set.Ioc_subset_Icc_self, Real.volume_Ioc]
      simp
    simp [one]

/-- **Theorem 6, elastic form.** `R(λ) = Z_λ(f,g) / Z_λ(0,0)` is nonincreasing on `[0,∞)`:
attaching the wall more strongly never lowers the cost `-log R` of the twist. -/
theorem R_antitone (f : F → ℝ) (g : P → ℝ) :
    AntitoneOn (fun lam => Zs d lam f g / Zs d lam 0 0) (Ici 0) := by
  have der := fun lam => (hasDerivAt_Zs d f g lam).fun_div (hasDerivAt_Zs d 0 0 lam)
    (Zs_pos d lam 0 0).ne'
  refine antitoneOn_of_hasDerivWithinAt_nonpos (convex_Ici 0)
    (continuous_iff_continuousAt.2 fun t => (der t).continuousAt).continuousOn
    (fun t _ => (der t).hasDerivWithinAt) (fun lam hl => ?_)
  rw [interior_Ici] at hl
  have l0 : 0 ≤ lam := le_of_lt hl
  refine div_nonpos_of_nonpos_of_nonneg ?_ (sq_nonneg _)
  rw [sub_nonpos]
  set ρ := fun r : I → ℝ => (∏ x, r x) * (Z1 d lam 0 0 r * Z2 d r) with hρ
  set q := fun r => Z1 d lam f g r / Z1 d lam 0 0 r with hq
  set M := fun r => MZ d lam 0 0 r / Z1 d lam 0 0 r with hM
  have cid : Continuous (fun r : I → ℝ => r) := continuous_id
  have cZ1 : ∀ (f : F → ℝ) (g : P → ℝ), Continuous (Z1 d lam f g) := fun f g =>
    cont_Z (A1 d) (cA1 d) (cont_K1 d continuous_const cid) (ph f g)
  have cprod : Continuous (fun r : I → ℝ => ∏ x, r x) :=
    continuous_finset_prod _ fun i _ => continuous_apply i
  have cρ : Continuous ρ := cprod.mul ((cZ1 0 0).mul (cont_Z2 d))
  have cq : Continuous q := (cZ1 f g).div (cZ1 0 0) fun r => (Z1_pos d lam 0 0 r).ne'
  have cM : Continuous M := (cont_MZ d continuous_const cid 0 0).div (cZ1 0 0)
    fun r => (Z1_pos d lam 0 0 r).ne'
  have ρ0 : ∀ r ∈ Cube I, 0 ≤ ρ r := fun r hr => mul_nonneg (prod_nonneg fun x _ => (hr x).1)
    (mul_pos (Z1_pos d lam 0 0 r) (Z2_pos d r)).le
  -- the lattice condition
  have lat : ∀ r ∈ Cube I, ∀ s ∈ Cube I, ρ r * ρ s ≤ ρ (r ⊓ s) * ρ (r ⊔ s) := by
    intro r hr s hs
    have P0 : ∀ t ∈ Cube I, 0 ≤ ∏ x, t x := fun t ht => prod_nonneg fun x _ => (ht x).1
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
  -- monotonicity
  have Aeval : ∀ p, Continuous (A1 d (.inr (.inr p))) := fun p => cA1 d _
  have eM : ∀ r, M r = ∑ p, d.a p * r (d.t p)
      * (N (hm I) (A1 d) (K1 d lam r) 0 (A1 d (.inr (.inr p))) 0
        / Z (hm I) (A1 d) (K1 d lam r) 0) := by
    intro r
    simp only [hM, MZ, Z1, ph_zero, Pi.zero_apply, neg_zero, Finset.sum_div, mul_div_assoc]
  have mM : MonotoneOn M (Cube I) := by
    intro r hr s hs le
    rw [eM, eM]
    refine sum_le_sum fun p _ => mul_le_mul
      (mul_le_mul_of_nonneg_left (le _) (d.a0 p))
      (mean_monotone (hm I) (A1 d) (cA1 d) surj (K1_nonneg d l0 hr) (K1_mono d l0 hr le)
        (Aeval p))
      (div_nonneg (griffiths_one (hm I) (A1 d) (cA1 d) surj (K1_nonneg d l0 hr) (Aeval p))
        (Z_pos (hm I) (A1 d) (cA1 d) _ _).le)
      (mul_nonneg (d.a0 p) (hs _).1)
  have mq : MonotoneOn (fun r => -q r) (Cube I) := by
    intro r hr s _ le
    have h := ratio_antitone (hm I) (A1 d) (cA1 d) surj (K1_nonneg d l0 hr)
      (K1_mono d l0 hr le) (ph f g)
    simp only [hq, Z1, ph_zero]
    exact neg_le_neg h
  have fk := fkg_cube cρ cM cq.neg ρ0 lat mM mq
  -- Ginibre: the twisted magnetization is below the flat one
  have gin : ∫ r, (∏ x, r x) * (MZ d lam f g r * Z2 d r) ∂cube I
      ≤ ∫ r, ρ r * (M r * q r) ∂cube I := by
    have c1 : Continuous (fun r => (∏ x, r x) * (MZ d lam f g r * Z2 d r)) :=
      cprod.mul ((cont_MZ d continuous_const cid f g).mul (cont_Z2 d))
    have c2 : Continuous (fun r => ρ r * (M r * q r)) := cρ.mul (cM.mul cq)
    refine integral_mono_ae (integrable_cube c1) (integrable_cube c2) (ae_cube.mono fun r hr => ?_)
    have z0 := Z1_pos d lam 0 0 r
    have e : ρ r * (M r * q r)
        = (∏ x, r x) * ((MZ d lam 0 0 r * Z1 d lam f g r / Z1 d lam 0 0 r) * Z2 d r) := by
      simp only [hρ, hM, hq]
      field_simp
    show _ ≤ ρ r * (M r * q r)
    rw [e]
    refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right ?_ (Z2_pos d r).le)
      (prod_nonneg fun x _ => (hr x).1)
    rw [le_div_iff₀ z0]
    unfold MZ
    rw [sum_mul, sum_mul]
    refine sum_le_sum fun p _ => ?_
    have g1 := ginibre_phase (hm I) (A1 d) (cA1 d) surj (K1_nonneg d l0 hr) (ph f g)
      (Aeval p) (-g p)
    have c0 : 0 ≤ d.a p * r (d.t p) := mul_nonneg (d.a0 p) (hr _).1
    have := mul_le_mul_of_nonneg_left g1 c0
    simp only [Z1, ph_zero, Pi.zero_apply, neg_zero]
    linarith
  -- assembly
  have eN : Zs d lam f g = ∫ r, ρ r * q r ∂cube I := by
    rw [Zs_eq]
    refine integral_congr_ae (Eventually.of_forall fun r => ?_)
    have z0 := (Z1_pos d lam 0 0 r).ne'
    simp only [hρ, hq]
    field_simp
  have eD : Zs d lam 0 0 = ∫ r, ρ r ∂cube I := by rw [Zs_eq]
  have eD' : ∫ r, (∏ x, r x) * (MZ d lam 0 0 r * Z2 d r) ∂cube I = ∫ r, ρ r * M r ∂cube I := by
    refine integral_congr_ae (Eventually.of_forall fun r => ?_)
    have z0 := (Z1_pos d lam 0 0 r).ne'
    simp only [hρ, hM]
    field_simp
  have en1 : ∫ r, ρ r * -q r ∂cube I = -∫ r, ρ r * q r ∂cube I := by
    rw [← integral_neg]; simp only [mul_neg]
  have en2 : ∫ r, ρ r * (M r * -q r) ∂cube I = -∫ r, ρ r * (M r * q r) ∂cube I := by
    rw [← integral_neg]; simp only [mul_neg]
  simp only [Pi.neg_apply] at fk
  rw [en1, en2, mul_neg, mul_neg, neg_le_neg_iff] at fk
  rw [eN, eD, eD']
  have D0 : 0 ≤ ∫ r, ρ r ∂cube I := by rw [← eD]; exact (Zs_pos d lam 0 0).le
  refine (mul_le_mul_of_nonneg_right gin D0).trans ?_
  rw [mul_comm (∫ r, ρ r * (M r * q r) ∂cube I), mul_comm (∫ r, ρ r * q r ∂cube I)]
  exact fk

/-- In particular the cost of the twist with the attachments is at least the cost without. -/
theorem R_le_R_zero (f : F → ℝ) (g : P → ℝ) {lam : ℝ} (hl : 0 ≤ lam) :
    Zs d lam f g / Zs d lam 0 0 ≤ Zs d 0 f g / Zs d 0 0 0 :=
  R_antitone d f g Set.self_mem_Ici hl hl

#print axioms R_antitone
#print axioms R_le_R_zero

end YM.Mur
