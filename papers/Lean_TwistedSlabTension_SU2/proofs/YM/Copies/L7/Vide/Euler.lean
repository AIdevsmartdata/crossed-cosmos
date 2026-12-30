import YM.Copies.L7.Vide.Jauge

/-!
# The minimum of the gauge functional is in the Landau gauge

`B` is a background field, `U` a field and `g` a gauge transformation. `rel B g U` is the gauge
transform of `U` relative to `B`, and `phi B g U` is the sum of the squares of its distances to `1`.

* `exists_min_gauge`: the functional has a minimum.
* `landau_of_min`: at a minimum the imaginary part of `rel B g U` has no divergence.
* `act_gauge`: the action is gauge invariant.
-/

open Quaternion Finset

noncomputable section
namespace Vide.Data

variable {G : Type*} [AddCommGroup G] {B : Data G}

/-- The gauge transform `g U` relative to the background: `g(x) U_i(x) g(x + e_i)⁻¹ B_i(x)⁻¹`. -/
noncomputable def rel (B : Data G) (g : G → ℍ[ℝ]) (U : G → Fin 4 → ℍ[ℝ]) (i : Fin 4) (x : G) :
    ℍ[ℝ] := g x * U x i * star (g (x + B.e i)) * star (B.U x i)

lemma norm_rel {g : G → ℍ[ℝ]} (hg : ∀ x, ‖g x‖ = 1) {U : G → Fin 4 → ℍ[ℝ]}
    (hU : ∀ x i, ‖U x i‖ = 1) (i : Fin 4) (x : G) : ‖B.rel g U i x‖ = 1 := by
  rw [rel, norm_mul, norm_mul, norm_mul, Quaternion.norm_star, Quaternion.norm_star, hg, hU, hg,
    B.unit]
  norm_num

variable [Fintype G]

/-- The gauge functional. -/
noncomputable def phi (B : Data G) (g : G → ℍ[ℝ]) (U : G → Fin 4 → ℍ[ℝ]) : ℝ :=
  ∑ i, ∑ x, ‖B.rel g U i x - 1‖ ^ 2

omit [Fintype G] in
lemma continuous_rel (B : Data G) {X : Type*} [TopologicalSpace X] {γ : X → G → ℍ[ℝ]}
    {υ : X → G → Fin 4 → ℍ[ℝ]} (hγ : Continuous γ) (hυ : Continuous υ) (i : Fin 4) (x : G) :
    Continuous fun t => B.rel (γ t) (υ t) i x := by
  unfold rel; fun_prop

lemma continuous_phi (B : Data G) {X : Type*} [TopologicalSpace X] {γ : X → G → ℍ[ℝ]}
    {υ : X → G → Fin 4 → ℍ[ℝ]} (hγ : Continuous γ) (hυ : Continuous υ) :
    Continuous fun t => B.phi (γ t) (υ t) := by
  have h : ∀ (i : Fin 4) (x : G), Continuous fun t => ‖B.rel (γ t) (υ t) i x - 1‖ ^ 2 := by
    intro i x
    have := B.continuous_rel hγ hυ i x
    fun_prop
  unfold phi
  exact continuous_finsetSum univ fun i _ => continuous_finsetSum univ fun x _ => h i x

omit [AddCommGroup G] [Fintype G] in
/-- The unit gauge transformations are a compact set. -/
lemma isCompact_unit : IsCompact {g : G → ℍ[ℝ] | ∀ x, ‖g x‖ = 1} := by
  have : {g : G → ℍ[ℝ] | ∀ x, ‖g x‖ = 1} =
      Set.pi Set.univ fun _ => Metric.sphere (0 : ℍ[ℝ]) 1 := by
    ext g; simp [Set.mem_pi]
  rw [this]
  exact isCompact_univ_pi fun _ => isCompact_sphere _ _

/-- The gauge functional has a minimum. -/
lemma exists_min_gauge (B : Data G) (U : G → Fin 4 → ℍ[ℝ]) :
    ∃ g : G → ℍ[ℝ], (∀ x, ‖g x‖ = 1) ∧
      ∀ g' : G → ℍ[ℝ], (∀ x, ‖g' x‖ = 1) → B.phi g U ≤ B.phi g' U := by
  have hne : {g : G → ℍ[ℝ] | ∀ x, ‖g x‖ = 1}.Nonempty := ⟨fun _ => 1, fun _ => norm_one⟩
  have hc : Continuous fun g : G → ℍ[ℝ] => B.phi g U :=
    B.continuous_phi (γ := fun g => g) (υ := fun _ => U) continuous_id continuous_const
  obtain ⟨g, hg, hmin⟩ := isCompact_unit.exists_isMinOn hne hc.continuousOn
  exact ⟨g, hg, fun g' h => isMinOn_iff.1 hmin g' h⟩

/-- **Euler-Lagrange equation.** At a minimum of the gauge functional the imaginary part of the relative
field has no divergence. -/
theorem landau_of_min {g : G → ℍ[ℝ]} (hg : ∀ x, ‖g x‖ = 1) {U : G → Fin 4 → ℍ[ℝ]}
    (hU : ∀ x i, ‖U x i‖ = 1)
    (hmin : ∀ g' : G → ℍ[ℝ], (∀ x, ‖g' x‖ = 1) → B.phi g U ≤ B.phi g' U) :
    B.dv (fun i x => (B.rel g U i x).im) = 0 := by
  obtain ⟨ω, hω⟩ : ∃ ω, ω = B.dv (fun i x => (B.rel g U i x).im) := ⟨_, rfl⟩
  have im : ∀ x, (ω x).re = 0 := by
    intro x
    have h : ∀ i, (B.D₂ i (fun x => (B.rel g U i x).im) x).re = 0 := fun i =>
      B.re_D₂ i (fun x => by simp) x
    rw [hω]
    simp only [dv, Pi.add_apply, Quaternion.re_add, h]
    norm_num
  -- the variation of the gauge transformation
  have hvar : ∀ (t : ℝ) (x : G), ‖NormedSpace.exp (t • ω x) * g x‖ = 1 := by
    intro t x; rw [norm_mul, norm_exp_im (im x), hg, one_mul]
  have hder : HasDerivAt (fun t : ℝ => ∑ i, ∑ x,
      (B.rel (fun x => NormedSpace.exp (t • ω x) * g x) U i x).re)
      (∑ i, ∑ x, inner ℝ (B.rel g U i x).im (B.D₁ i ω x)) 0 := by
    refine HasDerivAt.fun_sum fun i _ => HasDerivAt.fun_sum fun x _ => ?_
    have h := hasDerivAt_plaq (a := g x * U x i) (b := 1) (c := g (x + B.e i)) (d := B.U x i)
      (α := ω x) (β := 0) (γ := ω (x + B.e i)) (η := 0) (by rw [norm_mul, hg, hU, one_mul])
      (B.unit x i) (im x) (by simp) (im _) (by simp)
    have h2 := h.congr_of_eventuallyEq (f₁ := fun t : ℝ =>
      (B.rel (fun x => NormedSpace.exp (t • ω x) * g x) U i x).re)
      (Filter.Eventually.of_forall fun t => by
        simp only [rel, smul_zero, NormedSpace.exp_zero, one_mul, mul_one, mul_assoc])
    refine h2.congr_deriv ?_
    have e1 : g x * U x i * 1 * star (g (x + B.e i)) * star (B.U x i) = B.rel g U i x := by
      rw [mul_one]; rfl
    have e2 : g x * U x i * 0 * star (g x * U x i) - 0 - (B.U x i * ω (x + B.e i) *
        star (B.U x i) - ω x) = -(B.D₁ i ω x) := by
      have : B.D₁ i ω x = B.U x i * ω (x + B.e i) * star (B.U x i) - ω x := rfl
      rw [this, mul_zero, zero_mul, sub_zero, zero_sub]
    rw [e1, e2, inner_neg_right, neg_neg]
  have hloc : IsLocalMax (fun t : ℝ => ∑ i, ∑ x,
      (B.rel (fun x => NormedSpace.exp (t • ω x) * g x) U i x).re) 0 := by
    refine Filter.Eventually.of_forall fun t => ?_
    have h := hmin _ (hvar t)
    have e : ∀ g' : G → ℍ[ℝ], (∀ x, ‖g' x‖ = 1) → B.phi g' U =
        ∑ _i : Fin 4, ∑ _x : G, (2 : ℝ) - 2 * ∑ i, ∑ x, (B.rel g' U i x).re := by
      intro g' hg'
      rw [mul_sum, ← sum_sub_distrib]
      refine sum_congr rfl fun i _ => ?_
      rw [mul_sum, ← sum_sub_distrib]
      refine sum_congr rfl fun x _ => ?_
      rw [dist_one_sq (norm_rel hg' hU i x)]
      ring
    rw [e g hg, e _ (hvar t)] at h
    have z : (fun x => NormedSpace.exp ((0 : ℝ) • ω x) * g x) = g := by
      funext x; simp
    change _ ≤ ∑ i, ∑ x, (B.rel (fun x => NormedSpace.exp ((0 : ℝ) • ω x) * g x) U i x).re
    rw [z]
    linarith
  have h0 := hloc.hasDerivAt_eq_zero hder
  have h1 : ∑ i, ∑ x, inner ℝ (B.rel g U i x).im (B.D₁ i ω x) = nsq ω := by
    rw [Fin.sum_univ_four, ← ip_self]
    nth_rw 5 [hω]
    rw [dv, ip_add_left, ip_add_left, ip_add_left, ← ip_D₁, ← ip_D₁, ← ip_D₁, ← ip_D₁]
    rfl
  rw [h1] at h0
  rw [← hω]
  funext x
  have := (sum_eq_zero_iff_of_nonneg (fun x _ => sq_nonneg ‖ω x‖)).1 h0 x (mem_univ x)
  exact norm_eq_zero.1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 this)

/-! ### Gauge invariance of the action -/

/-- The gauge transform of a field. -/
noncomputable def gt (e : Fin 4 → G) (g : G → ℍ[ℝ]) (U : G → Fin 4 → ℍ[ℝ]) : G → Fin 4 → ℍ[ℝ] :=
  fun x i => g x * U x i * star (g (x + e i))

/-- The action is gauge invariant. -/
lemma act_gauge (e : Fin 4 → G) (ζ : Fin 4 → Fin 4 → G → ℝ) {g : G → ℍ[ℝ]}
    (hg : ∀ x, ‖g x‖ = 1) (U : G → Fin 4 → ℍ[ℝ]) : act e ζ (gt e g U) = act e ζ U := by
  have key : ∀ (i j : Fin 4) (x : G), (ζ i j x • (gt e g U x i * gt e g U (x + e i) j *
      star (gt e g U (x + e j) i) * star (gt e g U x j))).re =
      (ζ i j x • (U x i * U (x + e i) j * star (U (x + e j) i) * star (U x j))).re := by
    intro i j x
    have a : x + e j + e i = x + e i + e j := add_right_comm _ _ _
    have h : gt e g U x i * gt e g U (x + e i) j * star (gt e g U (x + e j) i) *
        star (gt e g U x j) =
        g x * (U x i * U (x + e i) j * star (U (x + e j) i) * star (U x j)) * star (g x) := by
      simp only [gt, star_mul, star_star, mul_assoc, a, star_mul_cancel_left (hg _)]
    rw [h, Quaternion.re_smul, Quaternion.re_smul, re_conj (hg x)]
  simp only [act, key]

omit [Fintype G] in
/-- The gauge transform is the relative field times the background. -/
lemma rel_mul (g : G → ℍ[ℝ]) (U : G → Fin 4 → ℍ[ℝ]) :
    (fun x i => B.rel g U i x * B.U x i) = gt B.e g U := by
  funext x i
  rw [rel, gt, mul_assoc _ (star (B.U x i)), star_mul_of_unit (B.unit x i), mul_one]

end Vide.Data
