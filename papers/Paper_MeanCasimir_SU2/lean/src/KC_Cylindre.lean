import KC_Ring

/-! # The first doubling: the cylinder `[0,2] × [0,b] × 𝕋` of the article

At each transverse position `s ∈ 𝕋 = ℤ/ℓ₂ × ℤ/ℓ₃` the free links of the rectangle are:
* the `2b` rays, numbered cyclically by `c : ZMod (2b)`: `c = 0` is the ray from the inner site
  `(1,1)` down to `(1,0)`; `c = 1, …, b-1` the rays `(1,c) → (2,c)`; `c = b` the ray
  `(1,b-1) → (1,b)`; `c = b+1, …, 2b-1` the rays `(1,2b-c) → (0,2b-c)`;
* the `b-2` links `(1,y) – (1,y+1)` (variables `ω.1`);
* the transverse links at the `b-1` inner sites (variables `ω.2`).
The `2b` plaquettes of the rectangle are the loops `q_c* · m · q_{c+1}`; each carries the flux
`Θ/(2b)`. The wall links are frozen (the holonomy has been spread by a wall gauge transformation,
which is part of the definition here). The weight is `exp(β Σ Re U_p)`; the constant factor
`exp(-β·#plaquettes)` of the article does not change the logarithmic derivatives. -/

open MeasureTheory Finset

namespace YM.Ring

open YM.MK

/-! ### Mixtures: the interior links are integrated outside -/

lemma log_integral_exp_regular {α : Type*} [TopologicalSpace α] [CompactSpace α] [MeasurableSpace α]
    [OpensMeasurableSpace α] (μ : Measure α) [IsFiniteMeasure μ] (hμ : μ ≠ 0)
    (S0 S1 S2 : ℝ → α → ℝ) (c0 : Continuous (Function.uncurry S0))
    (c1 : Continuous (Function.uncurry S1)) (c2 : Continuous (Function.uncurry S2))
    (d0 : ∀ t q, HasDerivAt (fun s => S0 s q) (S1 t q) t)
    (d1 : ∀ t q, HasDerivAt (fun s => S1 s q) (S2 t q) t) :
    (∀ t, 0 < ∫ q, Real.exp (S0 t q) ∂μ) ∧
    Differentiable ℝ (fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μ)) ∧
    Differentiable ℝ (deriv (fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μ))) := by
  have slice : ∀ {H : ℝ → α → ℝ}, Continuous (Function.uncurry H) → ∀ t, Continuous (H t) :=
    fun h t => h.comp (Continuous.prodMk_right t)
  have cF : Continuous (Function.uncurry fun t q => Real.exp (S0 t q)) := c0.rexp
  have cF1 : Continuous (Function.uncurry fun t q => Real.exp (S0 t q) * S1 t q) := c0.rexp.mul c1
  have cF2 : Continuous (Function.uncurry fun t q =>
      Real.exp (S0 t q) * S1 t q * S1 t q + Real.exp (S0 t q) * S2 t q) :=
    ((c0.rexp.mul c1).mul c1).add (c0.rexp.mul c2)
  have D0 := hasDerivAt_integral_compact μ cF cF1 (fun t q => (d0 t q).exp)
  have D1 := hasDerivAt_integral_compact μ cF1 cF2 (fun t q => (d0 t q).exp.mul (d1 t q))
  have pos : ∀ t, 0 < ∫ q, Real.exp (S0 t q) ∂μ := fun t => integral_exp_pos μ hμ (slice c0 t)
  have e1 : deriv (fun t => Real.log (∫ q, Real.exp (S0 t q) ∂μ))
      = fun t => (∫ q, Real.exp (S0 t q) * S1 t q ∂μ) / ∫ q, Real.exp (S0 t q) ∂μ :=
    funext fun t => ((D0 t).log (pos t).ne').deriv
  refine ⟨pos, fun t => ((D0 t).log (pos t).ne').differentiableAt, ?_⟩
  rw [e1]
  exact fun t => ((D1 t).fun_div (D0 t) (pos t).ne').differentiableAt

section Mix
variable {I E : Type*} [Fintype I] [DecidableEq I] [Fintype E] [DecidableEq E]
  (src tgt : E → I) (φ : E → ℝ)
  {Ω : Type*} [TopologicalSpace Ω] [CompactSpace Ω] [MeasurableSpace Ω] [OpensMeasurableSpace Ω]
  [SecondCountableTopology Ω] (ν : Measure Ω) [IsFiniteMeasure ν]
  (m : Ω → E → Q) (w : Ω → ℝ)

/-- The partition function with the other links `ω` integrated outside with weight `w`. -/
noncomputable def Zmix (β : ℝ) (X : Q) (Θ : ℝ) : ℝ :=
  ∫ ω, w ω * Zr src tgt (m ω) φ β X Θ ∂ν

/-- **Mixture lemma for the ring.** A bound `c` on every conditional mean plaquette gives
`-(log Z)''(0) ≤ β c Σ φ²`. -/
theorem mix_curvature (hν : ν ≠ 0) (cm : ∀ e, Continuous (fun ω => m ω e)) (cw : Continuous w)
    (wpos : ∀ ω, 0 < w ω) (hm : ∀ ω e, ‖m ω e‖ = 1) {β : ℝ} (hβ : 0 ≤ β) {X : Q} (hX : UnitIm X)
    {c : ℝ} (hc : ∀ ω e, φ e ≠ 0 →
      (∫ q, (V src tgt (m ω) e q).re * Real.exp (β * ∑ f, (V src tgt (m ω) f q).re) ∂μI I) /
        (∫ q, Real.exp (β * ∑ f, (V src tgt (m ω) f q).re) ∂μI I) ≤ c) :
    (-deriv (deriv (fun Θ => Real.log (Zmix src tgt φ ν m w β X Θ))) 0 ≤ β * c * ∑ e, φ e ^ 2) ∧
    (∀ Θ, 0 < Zmix src tgt φ ν m w β X Θ) ∧
    Differentiable ℝ (fun Θ => Real.log (Zmix src tgt φ ν m w β X Θ)) ∧
    Differentiable ℝ (deriv (fun Θ => Real.log (Zmix src tgt φ ν m w β X Θ))) := by
  set μ := ν.prod (μI I) with hμdef
  have hμ : μ ≠ 0 := by
    intro h0
    have := congrArg (fun m : Measure (Ω × (I → G)) => m Set.univ) h0
    rw [← Set.univ_prod_univ] at this
    simp only [hμdef, Measure.prod_prod, measure_univ, mul_one, Measure.coe_zero,
      Pi.zero_apply] at this
    exact hν (Measure.measure_univ_eq_zero.1 this)
  let W := fun (t : ℝ) (e : E) (p : Ω × (I → G)) => V src tgt (m p.1) e p.2 * rot X (φ e * t)
  let S0 := fun (t : ℝ) (p : Ω × (I → G)) => Real.log (w p.1) + β * ∑ e, (W t e p).re
  let S1 := fun (t : ℝ) (p : Ω × (I → G)) => β * ∑ e, φ e * (W t e p * X).re
  let S2 := fun (t : ℝ) (p : Ω × (I → G)) => β * ∑ e, φ e * (φ e * (W t e p * X * X).re)
  have cV : ∀ e, Continuous (fun p : Ω × (I → G) => V src tgt (m p.1) e p.2) := by
    intro e
    have c : ∀ x : I, Continuous (fun p : Ω × (I → G) => (p.2 x : Q)) :=
      fun x => continuous_subtype_val.comp ((continuous_apply x).comp continuous_snd)
    exact ((c (src e)).star.mul ((cm e).comp continuous_fst)).mul (c (tgt e))
  have cW : ∀ e, Continuous (fun x : ℝ × (Ω × (I → G)) => W x.1 e x.2) := fun e =>
    ((cV e).comp continuous_snd).mul
      ((contDiff_rot X (n := 0)).continuous.comp (continuous_fst.const_mul _))
  have c0 : Continuous (Function.uncurry S0) :=
    ((cw.comp (continuous_fst.comp continuous_snd)).log (fun x => (wpos _).ne')).add
      (continuous_const.mul (continuous_finset_sum _ fun e _ => cont_re.comp (cW e)))
  have c1 : Continuous (Function.uncurry S1) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ =>
      continuous_const.mul (cont_re.comp ((cW e).mul continuous_const)))
  have c2 : Continuous (Function.uncurry S2) :=
    continuous_const.mul (continuous_finset_sum _ fun e _ => continuous_const.mul
      (continuous_const.mul (cont_re.comp (((cW e).mul continuous_const).mul continuous_const))))
  have dr : ∀ (e : E) t, HasDerivAt (fun s => rot X (φ e * s))
      (rot X (φ e * t) * X * (φ e : Q)) t := by
    intro e t
    have hc : HasDerivAt (fun s : ℝ => φ e * s) (φ e) t := by
      simpa using (hasDerivAt_id t).const_mul (φ e)
    have h := (hasDerivAt_rot hX (φ e * t)).scomp t hc
    refine h.congr_deriv ?_
    rw [← Quaternion.coe_mul_eq_smul, Quaternion.coe_commutes]
  have re_coe : ∀ (a : Q) (c : ℝ), (a * (c : Q)).re = c * a.re := by
    intro a c
    rw [← Quaternion.coe_commutes, Quaternion.coe_mul_eq_smul]
    simp
  have d0 : ∀ t p, HasDerivAt (fun s => S0 s p) (S1 t p) t := by
    intro t p
    refine ((HasDerivAt.fun_sum fun e _ => ?_).const_mul β).const_add _
    have h := hasDerivAt_re ((dr e t).const_mul (V src tgt (m p.1) e p.2))
    refine h.congr_deriv ?_
    rw [← re_coe]
    simp only [W, mul_assoc]
  have d1 : ∀ t p, HasDerivAt (fun s => S1 s p) (S2 t p) t := by
    intro t p
    refine (HasDerivAt.fun_sum fun e _ => ?_).const_mul β
    have h := hasDerivAt_re (((dr e t).const_mul (V src tgt (m p.1) e p.2)).mul_const X)
    refine (h.const_mul (φ e)).congr_deriv ?_
    congr 1
    rw [← re_coe]
    congr 1
    simp only [W, mul_assoc, Quaternion.coe_commutes (φ e) X]
  have cexpV : Continuous (fun p : Ω × (I → G) =>
      Real.exp (β * ∑ f, (V src tgt (m p.1) f p.2).re)) :=
    (continuous_const.mul (continuous_finset_sum _ fun f _ => cont_re.comp (cV f))).rexp
  have cwf : Continuous (fun p : Ω × (I → G) => w p.1) := cw.comp continuous_fst
  -- the partition function as an integral over all variables
  have eZ : ∀ t, Zmix src tgt φ ν m w β X t = ∫ p, Real.exp (S0 t p) ∂μ := by
    intro t
    have i : Integrable (fun p => Real.exp (S0 t p)) μ :=
      integrable_of_cont μ ((c0.comp (Continuous.prodMk_right t)).rexp)
    rw [hμdef, integral_prod _ (hμdef ▸ i)]
    unfold Zmix Zr
    refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
    show w ω * _ = _
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    simp only [S0, W, Real.exp_add, Real.exp_log (wpos ω)]
  have eF : (fun Θ => Real.log (Zmix src tgt φ ν m w β X Θ))
      = fun t => Real.log (∫ p, Real.exp (S0 t p) ∂μ) := funext fun t => by rw [eZ]
  obtain ⟨pos, r1, r2⟩ := log_integral_exp_regular μ hμ S0 S1 S2 c0 c1 c2 d0 d1
  refine ⟨?_, fun t => by rw [eZ]; exact pos t, by rw [eF]; exact r1, by rw [eF]; exact r2⟩
  rw [eF]
  refine (neg_log_integral_exp_le μ hμ S0 S1 S2 c0 c1 c2 d0 d1).trans ?_
  rw [div_le_iff₀ (pos 0)]
  have r0 : ∀ e : E, φ e * 0 = 0 := fun e => mul_zero _
  have S00 : ∀ p, Real.exp (S0 0 p) = w p.1 * Real.exp (β * ∑ f, (V src tgt (m p.1) f p.2).re) := by
    intro p
    simp only [S0, W, r0, rot_zero, mul_one, Real.exp_add, Real.exp_log (wpos _)]
  have S20 : ∀ p, S2 0 p = -(β * ∑ e, φ e ^ 2 * (V src tgt (m p.1) e p.2).re) := by
    intro p
    have h : ∀ e, φ e * (φ e * (W 0 e p * X * X).re)
        = -(φ e ^ 2 * (V src tgt (m p.1) e p.2).re) := by
      intro e
      simp only [W, r0, rot_zero, mul_one]
      rw [mul_assoc, hX.mul_self, mul_neg, mul_one, Quaternion.re_neg]
      ring
    simp only [S2, h, Finset.sum_neg_distrib, mul_neg]
  have i : ∀ e : E, Integrable (fun p => (V src tgt (m p.1) e p.2).re * Real.exp (S0 0 p)) μ := by
    intro e
    simp only [S00]
    exact integrable_of_cont μ ((cont_re.comp (cV e)).mul (cwf.mul cexpV))
  have eN : -(∫ p, Real.exp (S0 0 p) * S2 0 p ∂μ) = β * ∑ e, φ e ^ 2 *
      ∫ p, (V src tgt (m p.1) e p.2).re * Real.exp (S0 0 p) ∂μ := by
    simp_rw [← integral_const_mul]
    rw [← integral_finset_sum _ (fun e _ => (i e).const_mul _), ← integral_const_mul,
      ← integral_neg]
    refine integral_congr_ae (Filter.Eventually.of_forall fun p => ?_)
    simp only [S20]
    have e : ∑ x, φ x ^ 2 * ((V src tgt (m p.1) x p.2).re * Real.exp (S0 0 p))
        = (∑ x, φ x ^ 2 * (V src tgt (m p.1) x p.2).re) * Real.exp (S0 0 p) := by
      rw [Finset.sum_mul]
      exact Finset.sum_congr rfl fun x _ => by ring
    rw [e]; ring
  rw [eN, mul_assoc β c, mul_assoc β, Finset.mul_sum univ _ c, Finset.sum_mul]
  refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun e _ => ?_) hβ
  by_cases h : φ e = 0
  · simp [h]
  rw [mul_comm c, mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (sq_nonneg _)
  -- integrate the conditional bound over `ω`
  have i1 := i e
  have i0 : Integrable (fun p => Real.exp (S0 0 p)) μ :=
    integrable_of_cont μ ((c0.comp (Continuous.prodMk_right 0)).rexp)
  rw [hμdef, integral_prod _ (hμdef ▸ i1), integral_prod _ (hμdef ▸ i0), ← integral_const_mul]
  refine integral_mono (hμdef ▸ i1).integral_prod_left
    ((hμdef ▸ i0).integral_prod_left.const_mul c) (fun ω => ?_)
  have zpos : 0 < ∫ q, Real.exp (β * ∑ f, (V src tgt (m ω) f q).re) ∂μI I :=
    integral_exp_pos (μI I) mu_ne
      (continuous_const.mul (continuous_finset_sum _ fun f _ =>
        cont_re.comp (cont_V src tgt (m ω) f)))
  have h1 := (div_le_iff₀ zpos).1 (hc ω e h)
  have h2 := mul_le_mul_of_nonneg_left h1 (wpos ω).le
  have eL : ∫ q, (V src tgt (m ω) e q).re * Real.exp (S0 0 (ω, q)) ∂μI I
      = w ω * ∫ q, (V src tgt (m ω) e q).re *
        Real.exp (β * ∑ f, (V src tgt (m ω) f q).re) ∂μI I := by
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun q => ?_)
    simp only [S00]; ring
  have eR : ∫ q, Real.exp (S0 0 (ω, q)) ∂μI I
      = w ω * ∫ q, Real.exp (β * ∑ f, (V src tgt (m ω) f q).re) ∂μI I := by
    rw [← integral_const_mul]
    exact integral_congr_ae (Filter.Eventually.of_forall fun q => by simp only [S00])
  show ∫ q, (V src tgt (m ω) e q).re * Real.exp (S0 0 (ω, q)) ∂μI I
    ≤ c * ∫ q, Real.exp (S0 0 (ω, q)) ∂μI I
  rw [eL, eR]
  linarith

end Mix

/-! ### The lattice of the article -/

section Cyl
variable (b ℓ₂ ℓ₃ : ℕ) [NeZero b] [NeZero ℓ₂] [NeZero ℓ₃]

/-- Transverse torus. -/
abbrev Tor := ZMod ℓ₂ × ZMod ℓ₃
/-- Rays: cyclic index and transverse position. -/
abbrev Ray := ZMod (2 * b) × Tor ℓ₂ ℓ₃
/-- Plaquettes containing rays: `01` plaquettes and transverse ones. -/
abbrev Plaq := Ray b ℓ₂ ℓ₃ ⊕ (Ray b ℓ₂ ℓ₃ × Fin 2)
/-- The other free links: interior path links and interior transverse links. -/
abbrev Inner := (Fin (b - 2) × Tor ℓ₂ ℓ₃ → G) × (Fin (b - 1) × Tor ℓ₂ ℓ₃ × Fin 2 → G)

/-- Unit transverse translations. -/
def stp (μ : Fin 2) : Tor ℓ₂ ℓ₃ := if μ = 0 then (1, 0) else (0, 1)

def srcC : Plaq b ℓ₂ ℓ₃ → Ray b ℓ₂ ℓ₃
  | .inl x => x
  | .inr (x, _) => x

def tgtC : Plaq b ℓ₂ ℓ₃ → Ray b ℓ₂ ℓ₃
  | .inl (c, s) => (c + 1, s)
  | .inr ((c, s), μ) => (c, s + stp ℓ₂ ℓ₃ μ)

/-- The flux is spread uniformly on the `01` plaquettes. -/
noncomputable def phiC : Plaq b ℓ₂ ℓ₃ → ℝ
  | .inl _ => 1 / (2 * (b : ℝ))
  | .inr _ => 0

/-- Height of the inner site `(1, y)` at which the ray `c` starts. -/
def height (c : ℕ) : ℕ :=
  if c = 0 then 1 else if c ≤ b - 1 then c else if c = b then b - 1 else 2 * b - c

/-- The interior path link entering the `01` plaquette `c` (or `1`). -/
noncomputable def pathLink (ω : Inner b ℓ₂ ℓ₃) (c : ℕ) (s : Tor ℓ₂ ℓ₃) : Q :=
  if h : 1 ≤ c ∧ c ≤ b - 2 then (ω.1 (⟨c - 1, by omega⟩, s) : Q)
  else if h' : b + 1 ≤ c ∧ c ≤ 2 * b - 2 then star (ω.1 (⟨2 * b - c - 2, by omega⟩, s) : Q)
  else 1

lemma height_lt (hb : 2 ≤ b) {c : ℕ} (hc : c < 2 * b) : height b c - 1 < b - 1 := by
  unfold height
  split_ifs <;> omega

/-- The product of the non-ray links of each plaquette. -/
noncomputable def mC (hb : 2 ≤ b) (ω : Inner b ℓ₂ ℓ₃) : Plaq b ℓ₂ ℓ₃ → Q
  | .inl (c, s) => pathLink b ℓ₂ ℓ₃ ω c.val s
  | .inr ((c, s), μ) => (ω.2 (⟨height b c.val - 1, height_lt b hb (ZMod.val_lt c)⟩, s, μ) : Q)

/-- Plaquettes without rays: `1μ` plaquettes on interior path links, and `23` plaquettes. -/
noncomputable def innerAction (ω : Inner b ℓ₂ ℓ₃) : ℝ :=
  (∑ y : Fin (b - 2), ∑ s : Tor ℓ₂ ℓ₃, ∑ μ : Fin 2,
    ((ω.1 (y, s) : Q) * (ω.2 (⟨y.val + 1, by omega⟩, s, μ) : Q)
      * star (ω.1 (y, s + stp ℓ₂ ℓ₃ μ) : Q)
      * star (ω.2 (⟨y.val, by omega⟩, s, μ) : Q)).re)
  + ∑ y : Fin (b - 1), ∑ s : Tor ℓ₂ ℓ₃,
    ((ω.2 (y, s, 0) : Q) * (ω.2 (y, s + stp ℓ₂ ℓ₃ 0, 1) : Q)
      * star (ω.2 (y, s + stp ℓ₂ ℓ₃ 1, 0) : Q) * star (ω.2 (y, s, 1) : Q)).re

/-- Haar measure on the inner links. -/
noncomputable def nuC : Measure (Inner b ℓ₂ ℓ₃) :=
  (Measure.pi fun _ => haarG).prod (Measure.pi fun _ => haarG)

/-- **The cylinder partition function** `Z_{2,b,𝕋}(e^{ΘX})`. -/
noncomputable def Zcyl (hb : 2 ≤ b) (β : ℝ) (X : Q) (Θ : ℝ) : ℝ :=
  Zmix (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (phiC b ℓ₂ ℓ₃) (nuC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb)
    (fun ω => Real.exp (β * innerAction b ℓ₂ ℓ₃ ω)) β X Θ

/-- `K_{2,b}(𝕋) = -∂_Θ² log Z(e^{ΘX})` at `0`. -/
noncomputable def Kcyl (hb : 2 ≤ b) (β : ℝ) (X : Q) : ℝ :=
  -deriv (deriv (fun Θ => Real.log (Zcyl b ℓ₂ ℓ₃ hb β X Θ))) 0

lemma one_ne (hb : 2 ≤ b) : (1 : ZMod (2 * b)) ≠ 0 := by
  intro h
  have h' : ((1 : ℕ) : ZMod (2 * b)) = 0 := by simpa using h
  have := Nat.le_of_dvd one_pos ((ZMod.natCast_eq_zero_iff _ _).1 h')
  omega

lemma two_ne (hb : 2 ≤ b) : (1 : ZMod (2 * b)) + 1 ≠ 0 := by
  intro h
  have h' : ((2 : ℕ) : ZMod (2 * b)) = 0 := by
    rw [← h]; push_cast; exact one_add_one_eq_two.symm
  have := Nat.le_of_dvd two_pos ((ZMod.natCast_eq_zero_iff _ _).1 h')
  omega

lemma degC (x : Ray b ℓ₂ ℓ₃) : (star' (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) x).card ≤ 6 := by
  let l : List (Plaq b ℓ₂ ℓ₃) := [.inl x, .inl (x.1 - 1, x.2), .inr (x, 0), .inr (x, 1),
    .inr ((x.1, x.2 - stp ℓ₂ ℓ₃ 0), 0), .inr ((x.1, x.2 - stp ℓ₂ ℓ₃ 1), 1)]
  have h : star' (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) x ⊆ l.toFinset := by
    intro e he
    simp only [star', mem_filter, mem_univ, true_and] at he
    rw [List.mem_toFinset]
    rcases e with ⟨c, s⟩ | ⟨⟨c, s⟩, μ⟩
    · rcases he with h | h
      · simp only [srcC] at h; subst h; simp [l]
      · simp only [tgtC] at h; subst h; simp [l]
    · have hμ : μ = 0 ∨ μ = 1 := by omega
      rcases he with h | h
      · simp only [srcC] at h; subst h
        rcases hμ with rfl | rfl <;> simp [l]
      · simp only [tgtC] at h; subst h
        rcases hμ with rfl | rfl <;> simp [l]
  exact (card_le_card h).trans (List.toFinset_card_le l)

lemma norm_mC (hb : 2 ≤ b) (ω : Inner b ℓ₂ ℓ₃) (e : Plaq b ℓ₂ ℓ₃) :
    ‖mC b ℓ₂ ℓ₃ hb ω e‖ = 1 := by
  rcases e with ⟨c, s⟩ | ⟨⟨c, s⟩, μ⟩
  · show ‖pathLink b ℓ₂ ℓ₃ ω c.val s‖ = 1
    unfold pathLink
    split_ifs
    · exact norm_coe _
    · rw [norm_star]; exact norm_coe _
    · exact norm_one
  · exact norm_coe _

lemma cont_mC (hb : 2 ≤ b) (e : Plaq b ℓ₂ ℓ₃) : Continuous (fun ω => mC b ℓ₂ ℓ₃ hb ω e) := by
  rcases e with ⟨c, s⟩ | ⟨⟨c, s⟩, μ⟩
  · show Continuous (fun ω => pathLink b ℓ₂ ℓ₃ ω c.val s)
    unfold pathLink
    split_ifs
    · exact continuous_subtype_val.comp ((continuous_apply _).comp continuous_fst)
    · exact (continuous_subtype_val.comp ((continuous_apply _).comp continuous_fst)).star
    · exact continuous_const
  · exact continuous_subtype_val.comp ((continuous_apply _).comp continuous_snd)

lemma cont_innerAction : Continuous (innerAction b ℓ₂ ℓ₃) := by
  have c1 : ∀ x, Continuous (fun ω : Inner b ℓ₂ ℓ₃ => (ω.1 x : Q)) :=
    fun x => continuous_subtype_val.comp ((continuous_apply x).comp continuous_fst)
  have c2 : ∀ x, Continuous (fun ω : Inner b ℓ₂ ℓ₃ => (ω.2 x : Q)) :=
    fun x => continuous_subtype_val.comp ((continuous_apply x).comp continuous_snd)
  unfold innerAction
  refine Continuous.add ?_ ?_
  · refine continuous_finset_sum _ fun y _ => continuous_finset_sum _ fun s _ =>
      continuous_finset_sum _ fun μ _ => cont_re.comp ?_
    exact (((c1 _).mul (c2 _)).mul (c1 _).star).mul (c2 _).star
  · refine continuous_finset_sum _ fun y _ => continuous_finset_sum _ fun s _ => cont_re.comp ?_
    exact (((c2 _).mul (c2 _)).mul (c2 _).star).mul (c2 _).star

lemma sum_phi_sq : ∑ e, phiC b ℓ₂ ℓ₃ e ^ 2 = ((ℓ₂ : ℝ) * ℓ₃) / (2 * b) := by
  have hb0 : (b : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (NeZero.ne b)
  rw [Fintype.sum_sum_type]
  simp only [phiC, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, sum_const_zero,
    add_zero, sum_const, card_univ, Fintype.card_prod, ZMod.card, nsmul_eq_mul]
  push_cast
  field_simp

instance : IsProbabilityMeasure (nuC b ℓ₂ ℓ₃) := by unfold nuC; infer_instance

/-- **First doubling.** For every `β ≥ 0`, `b ≥ 2` and every torus,
`K̃_{2,b}(𝕋) = (2b/|𝕋|) K_{2,b}(𝕋) ≤ β √(7β/(7β+6))`. -/
theorem first_doubling (hb : 2 ≤ b) {β : ℝ} (hβ : 0 ≤ β) {X : Q} (hX : UnitIm X) :
    (2 * (b : ℝ)) / ((ℓ₂ : ℝ) * ℓ₃) * Kcyl b ℓ₂ ℓ₃ hb β X
      ≤ β * Real.sqrt (7 * β / (7 * β + 6)) := by
  have hν : nuC b ℓ₂ ℓ₃ ≠ 0 := IsProbabilityMeasure.ne_zero _
  have h := (mix_curvature (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (phiC b ℓ₂ ℓ₃) (nuC b ℓ₂ ℓ₃)
    (mC b ℓ₂ ℓ₃ hb) (fun ω => Real.exp (β * innerAction b ℓ₂ ℓ₃ ω)) hν (cont_mC b ℓ₂ ℓ₃ hb)
    (continuous_const.mul (cont_innerAction b ℓ₂ ℓ₃)).rexp (fun _ => Real.exp_pos _)
    (norm_mC b ℓ₂ ℓ₃ hb) hβ hX (c := Real.sqrt (7 * β / (7 * β + 6))) (fun ω e he => ?_)).1
  · rw [sum_phi_sq] at h
    have hb0 : (0 : ℝ) < b := Nat.cast_pos.2 (Nat.pos_of_ne_zero (NeZero.ne b))
    have h2 : (0 : ℝ) < ℓ₂ := Nat.cast_pos.2 (Nat.pos_of_ne_zero (NeZero.ne ℓ₂))
    have h3 : (0 : ℝ) < ℓ₃ := Nat.cast_pos.2 (Nat.pos_of_ne_zero (NeZero.ne ℓ₃))
    rw [div_mul_eq_mul_div, div_le_iff₀ (mul_pos h2 h3)]
    have := mul_le_mul_of_nonneg_left h (by positivity : (0 : ℝ) ≤ 2 * b)
    refine this.trans_eq ?_
    field_simp
  · rcases e with ⟨c, s⟩ | x
    swap
    · exact absurd rfl he
    have hl : srcC b ℓ₂ ℓ₃ (.inl (c, s)) ≠ tgtC b ℓ₂ ℓ₃ (.inl (c, s)) := by
      intro h
      have := congrArg Prod.fst h
      exact one_ne b hb (by simpa [srcC, tgtC] using this.symm)
    refine mean_plaquette_two _ _ _ (norm_mC b ℓ₂ ℓ₃ hb ω) hβ (degC b ℓ₂ ℓ₃) hl ?_
    intro f hf h
    rcases f with ⟨c', s'⟩ | ⟨⟨c', s'⟩, μ⟩
    · simp only [srcC, tgtC, Prod.mk.injEq] at h
      rcases h with ⟨⟨h1, h2⟩, -⟩ | ⟨⟨h1, -⟩, h3, -⟩
      · exact hf (by rw [h1, h2])
      · rw [h1, add_assoc] at h3
        exact two_ne b hb (by simpa using h3)
    · simp only [srcC, tgtC, Prod.mk.injEq] at h
      rcases h with ⟨⟨h1, -⟩, h3, -⟩ | ⟨⟨h1, -⟩, h3, -⟩
      · exact one_ne b hb (by simpa using h3.symm.trans h1)
      · exact one_ne b hb (by simpa using h1.symm.trans h3)

/-- The same, strictly below the classical value for `β > 0`. -/
theorem first_doubling_strict (hb : 2 ≤ b) {β : ℝ} (hβ : 0 < β) {X : Q} (hX : UnitIm X) :
    (2 * (b : ℝ)) / ((ℓ₂ : ℝ) * ℓ₃) * Kcyl b ℓ₂ ℓ₃ hb β X < β - 3 * β / (7 * β + 6) := by
  refine (first_doubling b ℓ₂ ℓ₃ hb hβ.le hX).trans_lt ?_
  have h := mul_lt_mul_of_pos_left (sqrt_seven_lt hβ) hβ
  refine h.trans_eq ?_
  ring

/-- The statement is not vacuous: `Z > 0` and `log Z` is twice differentiable. -/
theorem Zcyl_regular (hb : 2 ≤ b) {β : ℝ} (hβ : 0 ≤ β) {X : Q} (hX : UnitIm X) :
    (∀ Θ, 0 < Zcyl b ℓ₂ ℓ₃ hb β X Θ) ∧
    Differentiable ℝ (fun Θ => Real.log (Zcyl b ℓ₂ ℓ₃ hb β X Θ)) ∧
    Differentiable ℝ (deriv (fun Θ => Real.log (Zcyl b ℓ₂ ℓ₃ hb β X Θ))) := by
  have hν : nuC b ℓ₂ ℓ₃ ≠ 0 := IsProbabilityMeasure.ne_zero _
  refine (mix_curvature (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (phiC b ℓ₂ ℓ₃) (nuC b ℓ₂ ℓ₃)
    (mC b ℓ₂ ℓ₃ hb) (fun ω => Real.exp (β * innerAction b ℓ₂ ℓ₃ ω)) hν (cont_mC b ℓ₂ ℓ₃ hb)
    (continuous_const.mul (cont_innerAction b ℓ₂ ℓ₃)).rexp (fun _ => Real.exp_pos _)
    (norm_mC b ℓ₂ ℓ₃ hb) hβ hX (c := 1) (fun ω e _ => ?_)).2
  have c : Continuous (fun q : Ray b ℓ₂ ℓ₃ → G =>
      Real.exp (β * ∑ f, (V (srcC b ℓ₂ ℓ₃) (tgtC b ℓ₂ ℓ₃) (mC b ℓ₂ ℓ₃ hb ω) f q).re)) :=
    (continuous_const.mul (continuous_finset_sum _ fun f _ => cont_re.comp (cont_V _ _ _ f))).rexp
  refine (div_le_one (integral_exp_pos _ mu_ne
    (continuous_const.mul (continuous_finset_sum _ fun f _ => cont_re.comp (cont_V _ _ _ f))))).2 ?_
  refine integral_mono (integrable_of_cont _ ((cont_re.comp (cont_V _ _ _ e)).mul c))
    (integrable_of_cont _ c) (fun q => ?_)
  refine mul_le_of_le_one_left (Real.exp_pos _).le ?_
  exact (le_abs_self _).trans ((abs_re_le _).trans
    (norm_V _ _ _ (norm_mC b ℓ₂ ℓ₃ hb ω) e q).le)

end Cyl

#print axioms mix_curvature
#print axioms first_doubling
#print axioms first_doubling_strict
#print axioms Zcyl_regular

end YM.Ring
