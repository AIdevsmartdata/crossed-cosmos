import ZK_LogInt
import ZK_Marginal

/-! Module K: loss of stiffness in a true block, at every boundary field. -/

open MeasureTheory
namespace YM.MK

variable {ι ε κ : Type} [Fintype ι] [DecidableEq ι] [Fintype ε] [Fintype κ]

/-- Word of the face `e`: ray, interior word, ray, boundary field. -/
noncomputable def word (s t : ε → ι) (W : ε → (κ → G) → G) (B : ε → Q) (U : ι → G) (ω : κ → G) (e : ε) : Q :=
  star (U (s e) : Q) * (W e ω : Q) * (U (t e) : Q) * B e

/-- Partition function of the block with frozen boundary field `B`. -/
noncomputable def Zblock (f : Q → ℝ) (s t : ε → ι) (W : ε → (κ → G) → G) (g : (κ → G) → ℝ)
    (B : ε → Q) : ℝ :=
  ∫ ω, ∫ U, g ω * ∏ e, f (word s t W B U ω e) ∂(Measure.pi fun _ : ι => haarG)
    ∂(Measure.pi fun _ : κ => haarG)

/-- On the unit sphere a central `f` cannot see orientation or cyclic order. -/
lemma central_flip {f : Q → ℝ} (hf : Adm f) (a v b : G) :
    f ((a * v⁻¹ * b : G) : Q) = f ((v * (a⁻¹ * b⁻¹) : G) : Q) := by
  have h1 : ∀ q : G, f ((q⁻¹ : G) : Q) = f (q : Q) := by
    intro q
    rw [f3_inv_coe]
    exact hf.central _ _ (by rw [norm_star, norm_coe]) (norm_coe q) (by simp)
  have e : (a * v⁻¹ * b)⁻¹ = b⁻¹ * (v * a⁻¹) := by group
  have e' : v * (a⁻¹ * b⁻¹) = (v * a⁻¹) * b⁻¹ := by group
  rw [← h1, e, e']
  exact f3_cyclic hf (norm_coe _) (norm_coe _)

section
variable (ι κ)
/-- Product Haar measure of the interior variables. -/
noncomputable def blockMeasure : Measure ((κ → G) × (ι → G)) :=
  (Measure.pi fun _ : κ => haarG).prod (Measure.pi fun _ : ι => haarG)
end

omit [DecidableEq ι] in
instance : IsProbabilityMeasure (blockMeasure ι κ) := by
  unfold blockMeasure; infer_instance

/-- **K3.** The transverse component of one face is large on average, whatever the rest. -/
theorem face_Ft_lower {f : Q → ℝ} (hf : Adm f) {J : ℝ} (hJ : 0 ≤ J) (hs : Stiff f J)
    (s t : ε → ι) (hne : ∀ e, s e ≠ t e)
    {k : ℕ} (hk : ∀ i, (Finset.univ.filter fun e => s e = i ∨ t e = i).card ≤ k)
    (W : ε → (κ → G) → G) (hW : ∀ e, Continuous (W e))
    (g : (κ → G) → ℝ) (hg : Continuous g) (hg0 : ∀ ω, 0 < g ω)
    (B : ε → Q) (hB : ∀ e, ‖B e‖ = 1) (e0 : ε) {X : Q} (hX : UnitIm X) :
    2 / (8 + k * J) *
        ∫ x, g x.1 * ∏ e, f (word s t W B x.2 x.1 e) ∂(blockMeasure ι κ) ≤
      ∫ x, Ft X (word s t W B x.2 x.1 e0) *
        (g x.1 * ∏ e, f (word s t W B x.2 x.1 e)) ∂(blockMeasure ι κ) := by
  classical
  let Bg : ε → G := fun e => ⟨B e, by simpa using hB e⟩
  let gw : (κ → G) → (ι → G) → ε → G :=
    fun ω U e => (U (s e))⁻¹ * W e ω * U (t e) * Bg e
  have hgw : ∀ ω U e, word s t W B U ω e = (gw ω U e : Q) := by
    intro ω U e
    show _ = (((U (s e))⁻¹ : G) : Q) * (W e ω : Q) * (U (t e) : Q) * B e
    rw [f3_inv_coe]
    rfl
  set i := s e0 with hi
  set w : (κ → G) × (ι → G) → ℝ := fun x => g x.1 * ∏ e, f (word s t W B x.2 x.1 e) with hw
  set h : (κ → G) × (ι → G) → ℝ := fun x => Ft X (word s t W B x.2 x.1 e0) * w x with hh
  have cword : ∀ e, Continuous (fun x : (κ → G) × (ι → G) => word s t W B x.2 x.1 e) := by
    intro e
    have c1 : ∀ j, Continuous (fun x : (κ → G) × (ι → G) => (x.2 j : Q)) := fun j =>
      continuous_subtype_val.comp ((continuous_apply j).comp continuous_snd)
    have c2 : Continuous (fun x : (κ → G) × (ι → G) => (W e x.1 : Q)) :=
      continuous_subtype_val.comp ((hW e).comp continuous_fst)
    exact (((c1 (s e)).star.mul c2).mul (c1 (t e))).mul continuous_const
  have cw : Continuous w := (hg.comp continuous_fst).mul
    (continuous_finsetProd _ fun e _ => hf.smooth.continuous.comp (cword e))
  have ch : Continuous h :=
    ((contDiff_Ft X (n := 0)).continuous.comp (cword e0)).mul cw
  -- translation of the variable `i`
  let T : (κ → G) × (ι → G) → G → (κ → G) × (ι → G) :=
    fun x u => (x.1, x.2 * Pi.mulSingle i u)
  have cT : Continuous (fun p : ((κ → G) × (ι → G)) × G => T p.1 p.2) := by
    refine (continuous_fst.comp continuous_fst).prodMk
      ((continuous_snd.comp continuous_fst).mul ?_)
    exact (continuous_mulSingle i).comp continuous_snd
  have avg : ∀ φ : (κ → G) × (ι → G) → ℝ, Continuous φ →
      Integrable (fun x => ∫ u, φ (T x u) ∂haarG) (blockMeasure ι κ) ∧
      ∫ x, φ x ∂(blockMeasure ι κ) =
        ∫ x, (∫ u, φ (T x u) ∂haarG) ∂(blockMeasure ι κ) := by
    intro φ cφ
    have c : Continuous (Function.uncurry fun x u => φ (T x u)) := cφ.comp cT
    have ii : Integrable (Function.uncurry fun x u => φ (T x u))
        ((blockMeasure ι κ).prod haarG) := integrable_of_cont _ c
    refine ⟨ii.integral_prod_left, ?_⟩
    have inv : ∀ u : G, ∫ x, φ (T x u) ∂(blockMeasure ι κ) = ∫ x, φ x ∂(blockMeasure ι κ) := by
      intro u
      have i1 : Integrable (fun x => φ (T x u)) (blockMeasure ι κ) :=
        integrable_of_cont _ (c.comp (continuous_id.prodMk continuous_const))
      have i2 : Integrable φ (blockMeasure ι κ) := integrable_of_cont _ cφ
      unfold blockMeasure at i1 i2 ⊢
      rw [integral_prod _ i1, integral_prod _ i2]
      refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
      exact integral_mul_right_eq_self (fun U => φ (ω, U)) (Pi.mulSingle i u)
    rw [integral_integral_swap ii, integral_congr_ae (Filter.Eventually.of_forall inv)]
    simp
  obtain ⟨iw, ew⟩ := avg w cw
  obtain ⟨ih, eh⟩ := avg h ch
  change 2 / (8 + k * J) * ∫ x, w x ∂(blockMeasure ι κ) ≤ ∫ x, h x ∂(blockMeasure ι κ)
  rw [ew, eh, ← integral_const_mul]
  refine integral_mono (iw.const_mul _) ih (fun x => ?_)
  obtain ⟨ω, U⟩ := x
  show 2 / (8 + k * J) * (∫ u, w (T (ω, U) u) ∂haarG) ≤ ∫ u, h (T (ω, U) u) ∂haarG
  -- the variable `i` alone
  have upd : ∀ u : G, U * Pi.mulSingle i u = Function.update U i (U i * u) := by
    intro u
    funext j
    by_cases hj : j = i
    · subst hj; simp
    · simp [hj]
  let N : ε → G := fun e => W e ω * U (t e) * Bg e
  let N0 : G := N e0
  have change_var : ∀ φ : (κ → G) × (ι → G) → ℝ,
      ∫ u, φ (T (ω, U) u) ∂haarG
        = ∫ V, φ (ω, Function.update U i (N0 * V⁻¹)) ∂haarG := by
    intro φ
    have h1 : ∫ u, φ (T (ω, U) u) ∂haarG
        = ∫ v, φ (ω, Function.update U i v) ∂haarG := by
      simp only [T, upd]
      exact integral_mul_left_eq_self (fun v => φ (ω, Function.update U i v)) (U i)
    have h2 : ∫ V, φ (ω, Function.update U i (N0 * V⁻¹)) ∂haarG
        = ∫ v, φ (ω, Function.update U i v) ∂haarG := by
      rw [integral_inv_eq_self (fun y => φ (ω, Function.update U i (N0 * y))) haarG]
      exact integral_mul_left_eq_self (fun v => φ (ω, Function.update U i v)) N0
    rw [h1, h2]
  rw [change_var w, change_var h]
  set F := Finset.univ.filter fun e => s e = i ∨ t e = i with hF
  let M : ε → G := fun e =>
    if s e = i then N0⁻¹ * N e
    else ((U (s e))⁻¹ * W e ω * N0)⁻¹ * (Bg e)⁻¹
  set p : Q → ℝ := fun q => ∏ e ∈ F, f (q * (M e : Q)) with hp
  set c : ℝ := g ω * ∏ e ∈ Finset.univ.filter (fun e => ¬(s e = i ∨ t e = i)),
    f (gw ω U e : Q) with hc
  have c0 : 0 < c := mul_pos (hg0 ω) (Finset.prod_pos fun e _ => hf.pos _ (norm_coe _))
  have ti : t e0 ≠ i := fun h => hne e0 (hi ▸ h.symm)
  have first : ∀ V : G, gw ω (Function.update U i (N0 * V⁻¹)) e0 = V := by
    intro V
    have : gw ω (Function.update U i (N0 * V⁻¹)) e0 = (N0 * V⁻¹)⁻¹ * N0 := by
      simp only [gw, N0, N, ← hi, Function.update_self, Function.update_of_ne ti, mul_assoc]
    rw [this]
    group
  have split : ∀ V : G, w (ω, Function.update U i (N0 * V⁻¹)) = c * p V := by
    intro V
    have inF : ∀ e ∈ F, f (gw ω (Function.update U i (N0 * V⁻¹)) e : Q)
        = f ((V : Q) * (M e : Q)) := by
      intro e he
      have he' : s e = i ∨ t e = i := (Finset.mem_filter.1 he).2
      by_cases h1 : s e = i
      · have h2 : t e ≠ i := fun h => hne e (h1.trans h.symm)
        have : gw ω (Function.update U i (N0 * V⁻¹)) e = V * M e := by
          have : gw ω (Function.update U i (N0 * V⁻¹)) e = (N0 * V⁻¹)⁻¹ * N e := by
            simp only [gw, N, h1, Function.update_self, Function.update_of_ne h2, mul_assoc]
          rw [this]
          simp only [M, if_pos h1]
          group
        rw [this]
        rfl
      · have h2 : t e = i := he'.resolve_left h1
        have : gw ω (Function.update U i (N0 * V⁻¹)) e
            = ((U (s e))⁻¹ * W e ω * N0) * V⁻¹ * Bg e := by
          simp only [gw, h2, Function.update_self, Function.update_of_ne h1, mul_assoc]
        rw [this, central_flip hf]
        simp only [M, if_neg h1]
        rfl
    have outF : ∀ e ∈ Finset.univ.filter (fun e => ¬(s e = i ∨ t e = i)),
        f (gw ω (Function.update U i (N0 * V⁻¹)) e : Q) = f (gw ω U e : Q) := by
      intro e he
      have he' := not_or.1 (Finset.mem_filter.1 he).2
      simp only [gw, Function.update_of_ne he'.1, Function.update_of_ne he'.2]
    simp only [hw, hgw]
    rw [← Finset.prod_filter_mul_prod_filter_not Finset.univ (fun e => s e = i ∨ t e = i),
      ← hF, Finset.prod_congr rfl inF, Finset.prod_congr rfl outF]
    simp only [hc, hp]
    ring
  have splith : ∀ V : G, h (ω, Function.update U i (N0 * V⁻¹)) = c * (Ft X V * p V) := by
    intro V
    simp only [hh]
    rw [split, hgw, first]
    ring
  simp_rw [split, splith, integral_const_mul]
  rw [mul_left_comm]
  refine mul_le_mul_of_nonneg_left ?_ c0.le
  have pd : ContDiff ℝ 2 p :=
    contDiff_prod fun e _ => hf.smooth.comp (contDiff_id.mul contDiff_const)
  have pp : ∀ q : Q, ‖q‖ = 1 → 0 < p q := fun q hq =>
    Finset.prod_pos fun e _ => hf.pos _ (by rw [norm_mul, hq, norm_coe, one_mul])
  have pst : Stiff p (k * J) := by
    intro V Y hV hY
    refine (stiff_prod F hf hs (fun e => (M e : Q)) (fun e _ => norm_coe _) V Y hV hY).trans ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast hk i) hJ
  exact F_lower_unnorm pd pp (mul_nonneg (Nat.cast_nonneg k) hJ) pst hX

/-- **Theorem (module K).** In a block with frozen boundary field, at every boundary field and
every stiffness, the stiffness of the free energy is strictly smaller than the bare one. -/
theorem block_stiff {f : Q → ℝ} (hf : Adm f) {J : ℝ} (hJ : 0 ≤ J) (hs : Stiff f J)
    {s t : ε → ι} (hne : ∀ e, s e ≠ t e)
    {k : ℕ} (hk : ∀ i, (Finset.univ.filter fun e => s e = i ∨ t e = i).card ≤ k)
    {W : ε → (κ → G) → G} (hW : ∀ e, Continuous (W e))
    {g : (κ → G) → ℝ} (hg : Continuous g) (hg0 : ∀ ω, 0 < g ω)
    (B : ε → Q) (hB : ∀ e, ‖B e‖ = 1) (X : ε → Q) (hX : ∀ e, UnitIm (X e)) (a : ε → ℝ) :
    -deriv (deriv fun τ => Real.log
        (Zblock f s t W g (fun e => B e * rot (X e) (a e * τ)))) 0
      ≤ (J - J / (12 + (3 / 2) * k * J)) * ∑ e, a e ^ 2 := by
  set V : ε → (κ → G) × (ι → G) → Q := fun e x => word s t W B x.2 x.1 e with hV
  have nV : ∀ e x, ‖V e x‖ = 1 := by
    intro e x
    simp only [hV, word, norm_mul, norm_star, norm_coe, hB, mul_one]
  have cV : ∀ e, Continuous (V e) := by
    intro e
    have c1 : ∀ j, Continuous (fun x : (κ → G) × (ι → G) => (x.2 j : Q)) := fun j =>
      continuous_subtype_val.comp ((continuous_apply j).comp continuous_snd)
    have c2 : Continuous (fun x : (κ → G) × (ι → G) => (W e x.1 : Q)) :=
      continuous_subtype_val.comp ((hW e).comp continuous_fst)
    exact (((c1 (s e)).star.mul c2).mul (c1 (t e))).mul continuous_const
  set q : ε → ℝ → (κ → G) × (ι → G) → Q :=
    fun e τ x => V e x * rot (X e) (a e * τ) with hq
  have nq : ∀ e τ x, ‖q e τ x‖ = 1 := by
    intro e τ x
    simp only [hq]
    rw [norm_mul, nV, norm_rot (hX e), one_mul]
  have cq : ∀ e, Continuous (fun p : ℝ × ((κ → G) × (ι → G)) => q e p.1 p.2) := by
    intro e
    exact ((cV e).comp continuous_snd).mul
      ((contDiff_rot (X e) (n := 0)).continuous.comp (continuous_fst.const_mul _))
  have f0 : ∀ e τ x, f (q e τ x) ≠ 0 := fun e τ x => (hf.pos _ (nq e τ x)).ne'
  have d1f : ∀ e : ε, ContDiff ℝ 1 (Dv (X e) f) := fun e =>
    contDiff_Dv (X e) (m := 1) (by simpa [one_add_one_eq_two] using hf.smooth)
  have c2f : ∀ e : ε, Continuous (Dv (X e) (Dv (X e) f)) := fun e =>
    (contDiff_Dv (X e) (m := 0) (by simpa using d1f e)).continuous
  set S : ℝ → (κ → G) × (ι → G) → ℝ := fun τ x => ∑ e, Real.log (f (q e τ x)) with hS
  set S1 : ℝ → (κ → G) × (ι → G) → ℝ :=
    fun τ x => ∑ e, Dv (X e) f (q e τ x) / f (q e τ x) * a e with hS1
  set S2 : ℝ → (κ → G) × (ι → G) → ℝ :=
    fun τ x => ∑ e, (Dv (X e) (Dv (X e) f) (q e τ x) / f (q e τ x)
      - (Dv (X e) f (q e τ x) / f (q e τ x)) ^ 2) * a e ^ 2 with hS2
  have cf0 : ∀ e, Continuous (fun p : ℝ × ((κ → G) × (ι → G)) => f (q e p.1 p.2)) :=
    fun e => hf.smooth.continuous.comp (cq e)
  have cf1 : ∀ e, Continuous (fun p : ℝ × ((κ → G) × (ι → G)) =>
      Dv (X e) f (q e p.1 p.2) / f (q e p.1 p.2)) :=
    fun e => ((d1f e).continuous.comp (cq e)).div (cf0 e) (fun p => f0 e p.1 p.2)
  have c0 : Continuous (Function.uncurry S) :=
    continuous_finsetSum _ fun e _ => (cf0 e).log (fun p => f0 e p.1 p.2)
  have c1 : Continuous (Function.uncurry S1) :=
    continuous_finsetSum _ fun e _ => (cf1 e).mul continuous_const
  have c2 : Continuous (Function.uncurry S2) :=
    continuous_finsetSum _ fun e _ =>
      ((((c2f e).comp (cq e)).div (cf0 e) (fun p => f0 e p.1 p.2)).sub
        ((cf1 e).pow 2)).mul continuous_const
  have lin : ∀ (e : ε) (τ : ℝ), HasDerivAt (fun r => a e * r) (a e) τ := fun e τ => by
    simpa using (hasDerivAt_id' τ).const_mul (a e)
  have df : ∀ (e : ε) (φ : Q → ℝ), Differentiable ℝ φ → ∀ τ x,
      HasDerivAt (fun r => φ (q e r x)) (Dv (X e) φ (q e τ x) * a e) τ :=
    fun e φ hφ τ x =>
      (hasDerivAt_along (hX e) hφ (V e x) (a e * τ)).comp τ (lin e τ)
  have dd0 : Differentiable ℝ f := hf.smooth.differentiable (by norm_num)
  have D0 : ∀ τ x, HasDerivAt (fun r => S r x) (S1 τ x) τ := by
    intro τ x
    refine HasDerivAt.fun_sum fun e _ => ?_
    refine ((df e f dd0 τ x).log (f0 e τ x)).congr_deriv ?_
    ring
  have D1 : ∀ τ x, HasDerivAt (fun r => S1 r x) (S2 τ x) τ := by
    intro τ x
    refine HasDerivAt.fun_sum fun e _ => ?_
    refine (((df e _ ((d1f e).differentiable one_ne_zero) τ x).div
      (df e f dd0 τ x) (f0 e τ x)).mul_const (a e)).congr_deriv ?_
    have := f0 e τ x
    field_simp
  set w : (κ → G) × (ι → G) → ℝ := fun x => g x.1 * ∏ e, f (V e x) with hw
  have cw : Continuous w := (hg.comp continuous_fst).mul
    (continuous_finsetProd _ fun e _ => hf.smooth.continuous.comp (cV e))
  have wp : ∀ x, 0 < w x := fun x =>
    mul_pos (hg0 _) (Finset.prod_pos fun e _ => hf.pos _ (nV e x))
  have expS : ∀ τ x, g x.1 * Real.exp (S τ x) = g x.1 * ∏ e, f (q e τ x) := by
    intro τ x
    simp only [hS]
    rw [Real.exp_sum]
    congr 1
    exact Finset.prod_congr rfl fun e _ => Real.exp_log (hf.pos _ (nq e τ x))
  have q0 : ∀ e x, q e 0 x = V e x := by
    intro e x
    simp only [hq, mul_zero, rot_zero, mul_one]
  have w0 : ∀ x, g x.1 * Real.exp (S 0 x) = w x := by
    intro x
    rw [expS]
    simp only [q0, hw]
  have eZ : (fun τ => Real.log (Zblock f s t W g (fun e => B e * rot (X e) (a e * τ))))
      = fun τ => Real.log (∫ x, g x.1 * Real.exp (S τ x) ∂(blockMeasure ι κ)) := by
    funext τ
    congr 1
    have ew : ∀ x : (κ → G) × (ι → G),
        g x.1 * ∏ e, f (word s t W (fun e => B e * rot (X e) (a e * τ)) x.2 x.1 e)
          = g x.1 * Real.exp (S τ x) := by
      intro x
      rw [expS]
      congr 1
      refine Finset.prod_congr rfl fun e _ => ?_
      simp only [hq, hV, word, mul_assoc]
    have ci : Continuous (fun x : (κ → G) × (ι → G) => g x.1 * Real.exp (S τ x)) :=
      (hg.comp continuous_fst).mul
        (Real.continuous_exp.comp (Continuous.uncurry_left τ c0))
    unfold Zblock blockMeasure
    rw [integral_prod _ (integrable_of_cont _ ci)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun ω => ?_)
    exact integral_congr_ae (Filter.Eventually.of_forall fun U => ew (ω, U))
  have main := logExp_bound (blockMeasure ι κ) (g := fun x => g x.1) (S := S) (S1 := S1)
    (S2 := S2) (hg.comp continuous_fst) (fun x => hg0 _) c0 c1 c2 D0 D1
  rw [eZ]
  refine main.trans ?_
  simp only [w0]
  set Z := ∫ x, w x ∂(blockMeasure ι κ) with hZ
  have Z0 : 0 < Z := integral_pos_cont _ cw wp
  rw [div_le_iff₀ Z0]
  have cH : ∀ e, Continuous (fun x => Hs f (V e x) (X e)) := by
    intro e
    have e1 : (fun x => Hs f (V e x) (X e))
        = fun x => (Dv (X e) f (V e x)) ^ 2 / (f (V e x)) ^ 2
          - Dv (X e) (Dv (X e) f) (V e x) / f (V e x) :=
      funext fun x => Hs_formula hf.smooth hf.pos (nV e x) (hX e)
    have h0 : ∀ x, f (V e x) ≠ 0 := fun x => (hf.pos _ (nV e x)).ne'
    have cf : Continuous (fun x => f (V e x)) := hf.smooth.continuous.comp (cV e)
    rw [e1]
    exact ((((d1f e).continuous.comp (cV e)).pow 2).div (cf.pow 2)
      fun x => pow_ne_zero 2 (h0 x)).sub (((c2f e).comp (cV e)).div cf h0)
  have eS2 : ∀ x, (-S2 0 x) * w x = ∑ e, a e ^ 2 * (Hs f (V e x) (X e) * w x) := by
    intro x
    simp only [hS2, q0]
    rw [← Finset.sum_neg_distrib, Finset.sum_mul]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Hs_formula hf.smooth hf.pos (nV e x) (hX e)]
    have := (hf.pos _ (nV e x)).ne'
    field_simp
    ring
  have iH : ∀ e, Integrable (fun x => Hs f (V e x) (X e) * w x) (blockMeasure ι κ) :=
    fun e => integrable_of_cont _ ((cH e).mul cw)
  rw [integral_congr_ae (Filter.Eventually.of_forall eS2),
    integral_finsetSum _ (fun e _ => (iH e).const_mul _), Finset.mul_sum, Finset.sum_mul]
  refine Finset.sum_le_sum fun e _ => ?_
  rw [integral_const_mul]
  have key : ∫ x, Hs f (V e x) (X e) * w x ∂(blockMeasure ι κ)
      ≤ (J - J / (12 + (3 / 2) * k * J)) * Z := by
    have cF : Continuous (fun x => Ft (X e) (V e x)) :=
      (contDiff_Ft (X e) (n := 0)).continuous.comp (cV e)
    have iF : Integrable (fun x => Ft (X e) (V e x) * w x) (blockMeasure ι κ) :=
      integrable_of_cont _ (cF.mul cw)
    have iw : Integrable w (blockMeasure ι κ) := integrable_of_cont _ cw
    have h1 : ∫ x, Hs f (V e x) (X e) * w x ∂(blockMeasure ι κ)
        ≤ ∫ x, (J * w x - J / 3 * (Ft (X e) (V e x) * w x)) ∂(blockMeasure ι κ) := by
      refine integral_mono (iH e) ((iw.const_mul J).sub (iF.const_mul _)) (fun x => ?_)
      have := mul_le_mul_of_nonneg_right (Hs_le_sub hf hs hJ (nV e x) (hX e)) (wp x).le
      refine this.trans_eq ?_
      ring
    rw [integral_sub (iw.const_mul J) (iF.const_mul _), integral_const_mul,
      integral_const_mul, ← hZ] at h1
    have low : 2 / (8 + k * J) * Z
        ≤ ∫ x, Ft (X e) (V e x) * w x ∂(blockMeasure ι κ) :=
      face_Ft_lower hf hJ hs s t hne hk W hW g hg hg0 B hB e (hX e)
    have h2 := mul_le_mul_of_nonneg_left low (show 0 ≤ J / 3 by linarith)
    have hkJ : 0 ≤ (k : ℝ) * J := mul_nonneg (Nat.cast_nonneg k) hJ
    have e3 : (J - J / (12 + (3 / 2) * k * J)) * Z
        = J * Z - J / 3 * (2 / (8 + k * J) * Z) := by
      have a1 : (8 : ℝ) + k * J ≠ 0 := by positivity
      have a2 : (12 : ℝ) + (3 / 2) * k * J = (3 / 2) * (8 + k * J) := by ring
      rw [a2]
      field_simp
    rw [e3]
    linarith
  have := mul_le_mul_of_nonneg_left key (sq_nonneg (a e))
  refine this.trans_eq ?_
  ring

/-! ### The hypercubic block of side 2 in dimension 4 -/

/-- The eight rays from the single interior site. -/
abbrev Ray := Fin 4 × Bool

/-- The 24 faces through the interior site: pairs of rays along two different axes. -/
abbrev Face := {p : Ray × Ray // p.1.1 < p.2.1}

theorem block24_stiff {f : Q → ℝ} (hf : Adm f) {J : ℝ} (hJ : 0 ≤ J) (hs : Stiff f J)
    (B : Face → Q) (hB : ∀ e, ‖B e‖ = 1) (X : Face → Q) (hX : ∀ e, UnitIm (X e))
    (a : Face → ℝ) :
    -deriv (deriv fun τ => Real.log
        (Zblock (κ := Empty) f (fun e : Face => e.1.1) (fun e => e.1.2) (fun _ _ => 1)
          (fun _ => 1) (fun e => B e * rot (X e) (a e * τ)))) 0
      ≤ (J - J / (12 + 9 * J)) * ∑ e, a e ^ 2 := by
  have h := block_stiff (ι := Ray) (ε := Face) (κ := Empty) hf hJ hs
    (s := fun e : Face => e.1.1) (t := fun e => e.1.2)
    (fun e he => (ne_of_lt e.2) (congrArg Prod.fst he))
    (k := 6) (by decide)
    (W := fun _ _ => 1) (fun _ => continuous_const)
    (g := fun _ => 1) continuous_const (fun _ => one_pos) B hB X hX a
  have e : (12 : ℝ) + (3 / 2) * ((6 : ℕ) : ℝ) * J = 12 + 9 * J := by push_cast; ring
  rwa [e] at h

#print axioms face_Ft_lower
#print axioms block_stiff
#print axioms block24_stiff
end YM.MK
