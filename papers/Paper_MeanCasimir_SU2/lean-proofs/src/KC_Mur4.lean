import KC_Mur3

/-! # The limit `λ → ∞`: the attached spins freeze

One attachment per site (`t` injective) with positive strength. -/

open MeasureTheory Real Filter Topology Finset Set ProbabilityTheory

namespace YM.Mur

/-! ### Concentration of `e^{-λV}` on the zeros of `V` -/

lemma concentration {X : Type*} [TopologicalSpace X] [MeasurableSpace X] [OpensMeasurableSpace X]
    (m : Measure X) [IsFiniteMeasure m] {K : Set X} (hK : IsCompact K) (ae : ∀ᵐ x ∂m, x ∈ K)
    {V D w : X → ℝ} (cV : Continuous V) (cD : Continuous D) (cw : Continuous w)
    (w0 : ∀ x ∈ K, 0 ≤ w x) (V0 : ∀ x ∈ K, 0 ≤ V x) (D0 : ∀ x ∈ K, V x = 0 → D x = 0)
    (mass : ∀ η > 0, 0 < ∫ x, {x | V x < η}.indicator w x ∂m)
    (integ : ∀ h : X → ℝ, Continuous h → Integrable h m) :
    Tendsto (fun lam : ℝ => (∫ x, D x * (w x * Real.exp (-lam * V x)) ∂m)
      / ∫ x, w x * Real.exp (-lam * V x) ∂m) atTop (𝓝 0) := by
  refine Metric.tendsto_atTop.2 fun ε hε => ?_
  -- `D` is small where `V` is small
  obtain ⟨η, hη, small⟩ : ∃ η > 0, ∀ x ∈ K, V x < η → |D x| < ε / 2 := by
    set S := K ∩ {x | ε / 2 ≤ |D x|} with hS
    have cS : IsCompact S := hK.inter_right (isClosed_le continuous_const cD.abs)
    rcases S.eq_empty_or_nonempty with h | h
    · refine ⟨1, one_pos, fun x hx _ => ?_⟩
      by_contra c
      have : x ∈ S := ⟨hx, not_lt.1 c⟩
      rw [h] at this; exact this
    obtain ⟨y, hy, mn⟩ := cS.exists_isMinOn h cV.continuousOn
    have pos : 0 < V y := by
      refine lt_of_le_of_ne (V0 y hy.1) fun e => ?_
      have := D0 y hy.1 e.symm
      have h2 : ε / 2 ≤ |D y| := hy.2
      rw [this, abs_zero] at h2
      linarith
    refine ⟨V y, pos, fun x hx lt => ?_⟩
    by_contra c
    exact absurd (mn ⟨hx, not_lt.1 c⟩) (not_le.2 lt)
  obtain ⟨C, hC⟩ := hK.exists_bound_of_continuousOn (cD.mul cw).continuousOn
  set C' := |C| * m.real Set.univ with hC'
  set c := ∫ x, {x | V x < η / 2}.indicator w x ∂m with hc
  have c0 : 0 < c := mass _ (half_pos hη)
  have lim : Tendsto (fun lam : ℝ => C' / c * Real.exp (-(η / 2) * lam)) atTop (𝓝 0) := by
    have h : Tendsto (fun lam : ℝ => Real.exp (-(η / 2) * lam)) atTop (𝓝 0) :=
      Real.tendsto_exp_atBot.comp
        (tendsto_id.const_mul_atTop_of_neg (by linarith : -(η / 2) < 0))
    simpa using h.const_mul (C' / c)
  obtain ⟨L, hL⟩ := eventually_atTop.1 (lim.eventually (gt_mem_nhds (half_pos hε)))
  refine ⟨max L 0, fun lam hl => ?_⟩
  have l0 : 0 ≤ lam := (le_max_right _ _).trans hl
  set W := fun x => w x * Real.exp (-lam * V x) with hW
  have cW : Continuous W := cw.mul (continuous_const.mul cV).rexp
  set Z := ∫ x, W x ∂m with hZ
  have msV : MeasurableSet {x | V x < η / 2} := (isOpen_lt cV continuous_const).measurableSet
  have low : c * Real.exp (-lam * (η / 2)) ≤ Z := by
    rw [hc, ← integral_mul_const]
    refine integral_mono_ae (((integ w cw).indicator msV).mul_const _) (integ W cW)
      (ae.mono fun x hx => ?_)
    show {x | V x < η / 2}.indicator w x * _ ≤ W x
    by_cases h : V x < η / 2
    · rw [Set.indicator_of_mem (show x ∈ {x | V x < η / 2} from h)]
      refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) (w0 x hx)
      have := mul_le_mul_of_nonneg_left h.le l0
      linarith
    · rw [Set.indicator_of_notMem (show x ∉ {x | V x < η / 2} from h), zero_mul]
      exact mul_nonneg (w0 x hx) (Real.exp_pos _).le
  have Zpos : 0 < Z := lt_of_lt_of_le (mul_pos c0 (Real.exp_pos _)) low
  have up : |∫ x, D x * W x ∂m| ≤ ε / 2 * Z + C' * Real.exp (-lam * η) := by
    have e : ε / 2 * Z + C' * Real.exp (-lam * η)
        = ∫ x, (ε / 2 * W x + |C| * Real.exp (-lam * η)) ∂m := by
      rw [integral_add ((integ W cW).const_mul _) (integrable_const _), integral_const_mul,
        integral_const, hC', smul_eq_mul]
      ring
    rw [e, ← Real.norm_eq_abs]
    refine norm_integral_le_of_norm_le (((integ W cW).const_mul _).add (integrable_const _))
      (ae.mono fun x hx => ?_)
    have Wx : 0 ≤ W x := mul_nonneg (w0 x hx) (Real.exp_pos _).le
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg Wx]
    by_cases h : V x < η
    · have := mul_le_mul_of_nonneg_right (small x hx h).le Wx
      have p := mul_nonneg (abs_nonneg C) (Real.exp_pos (-lam * η)).le
      linarith
    · have hb : |D x * w x| ≤ |C| := by
        rw [← Real.norm_eq_abs]; exact (hC x hx).trans (le_abs_self _)
      rw [abs_mul, abs_of_nonneg (w0 x hx)] at hb
      have ex : Real.exp (-lam * V x) ≤ Real.exp (-lam * η) := by
        refine Real.exp_le_exp.2 ?_
        have := mul_le_mul_of_nonneg_left (not_lt.1 h) l0
        linarith
      have a : |D x| * W x ≤ |C| * Real.exp (-lam * η) := by
        have := mul_le_mul hb ex (Real.exp_pos _).le (abs_nonneg _)
        simp only [hW]; rw [← mul_assoc]; exact this
      have p := mul_nonneg (by linarith : (0:ℝ) ≤ ε / 2) Wx
      linarith
  rw [Real.dist_eq, sub_zero, abs_div, abs_of_pos Zpos, div_lt_iff₀ Zpos]
  have key : C' * Real.exp (-lam * η) < ε / 2 * Z := by
    have h := hL lam ((le_max_left _ _).trans hl)
    have e : C' * Real.exp (-lam * η)
        = (C' / c * Real.exp (-(η / 2) * lam)) * (c * Real.exp (-lam * (η / 2))) := by
      have : Real.exp (-lam * η)
          = Real.exp (-(η / 2) * lam) * Real.exp (-lam * (η / 2)) := by
        rw [← Real.exp_add]; congr 1; ring
      rw [this]; field_simp
    rw [e]
    refine lt_of_lt_of_le (mul_lt_mul_of_pos_right h (mul_pos c0 (Real.exp_pos _))) ?_
    exact mul_le_mul_of_nonneg_left low (half_pos hε).le
  linarith

/-! ### Independence of disjoint coordinates -/

lemma integral_pi_mul {I Y : Type*} [Fintype I] [DecidableEq I] [MeasurableSpace Y] [Nonempty Y]
    (μ0 : Measure Y) [IsProbabilityMeasure μ0] (S : Finset I) {f g : (I → Y) → ℝ}
    (mf : Measurable f) (mg : Measurable g)
    (hf : ∀ y y', (∀ i ∈ S, y i = y' i) → f y = f y')
    (hg : ∀ y y', (∀ i ∉ S, y i = y' i) → g y = g y') :
    ∫ y, f y * g y ∂(Measure.pi fun _ : I => μ0)
      = (∫ y, f y ∂(Measure.pi fun _ => μ0)) * ∫ y, g y ∂(Measure.pi fun _ => μ0) := by
  classical
  obtain ⟨y0⟩ := ‹Nonempty Y›
  have h : iIndepFun (fun (i : I) (y : I → Y) => y i) (Measure.pi fun _ => μ0) :=
    iIndepFun_pi (μ := fun _ => μ0) (X := fun _ => id) (fun _ => aemeasurable_id)
  have h2 := h.indepFun_finset S Sᶜ disjoint_compl_right (fun i => measurable_pi_apply i)
  let eS : (S → Y) → (I → Y) := fun z i => if hi : i ∈ S then z ⟨i, hi⟩ else y0
  let eT : ((Sᶜ : Finset I) → Y) → (I → Y) := fun z i => if hi : i ∈ Sᶜ then z ⟨i, hi⟩ else y0
  have mS : Measurable eS := by
    refine measurable_pi_lambda _ fun i => ?_
    by_cases hi : i ∈ S
    · simp only [eS, dif_pos hi]; exact measurable_pi_apply _
    · simp only [eS, dif_neg hi]; exact measurable_const
  have mT : Measurable eT := by
    refine measurable_pi_lambda _ fun i => ?_
    by_cases hi : i ∈ Sᶜ
    · simp only [eT, dif_pos hi]; exact measurable_pi_apply _
    · simp only [eT, dif_neg hi]; exact measurable_const
  have h3 := h2.comp (mf.comp mS) (mg.comp mT)
  have ef : (f ∘ eS) ∘ (fun (y : I → Y) (i : S) => y i) = f := by
    funext y
    exact hf _ _ fun i hi => by simp [eS, hi]
  have eg : (g ∘ eT) ∘ (fun (y : I → Y) (i : (Sᶜ : Finset I)) => y i) = g := by
    funext y
    exact hg _ _ fun i hi => by simp [eT, hi]
  rw [ef, eg] at h3
  exact h3.integral_fun_mul_eq_mul_integral mf.aestronglyMeasurable mg.aestronglyMeasurable

/-! ### Freezing -/

variable {I E F P : Type*} [Fintype I] [DecidableEq I] [Fintype E] [Fintype F] [Fintype P]
  (d : Data I E F P)

/-- The attached sites. -/
def att : Finset I := univ.image d.t

/-- The angle imposed at each attached site. -/
noncomputable def sig (g : P → ℝ) (x : I) : T := ∑ p, if d.t p = x then (g p : T) else 0

/-- The partition function with the attached spins frozen at `(e^{i g}, 0)`. -/
noncomputable def Zfr (f : F → ℝ) (g : P → ℝ) : ℝ :=
  ∫ r, (∫ θ, ∫ φ, (∏ x ∈ (att d)ᶜ, r x) * Real.exp (expo d 0 f g
    (fun x => if x ∈ att d then 1 else r x) (fun x => if x ∈ att d then sig d g x else θ x) φ)
      ∂hm I ∂hm I) ∂cube I

/-- One-site measure of `(r, θ)`. -/
noncomputable abbrev mu0 : Measure (ℝ × T) :=
  (volume.restrict (Icc (0:ℝ) 1)).prod AddCircle.haarAddCircle

noncomputable abbrev my (I : Type*) [Fintype I] : Measure (I → ℝ × T) := Measure.pi fun _ => mu0

/-- Compact support of `my`. -/
def Ky (I : Type*) : Set (I → ℝ × T) := Set.pi Set.univ fun _ => Icc (0:ℝ) 1 ×ˢ Set.univ

lemma Ky_compact : IsCompact (Ky I) :=
  isCompact_univ_pi fun _ => isCompact_Icc.prod isCompact_univ

lemma ae_Ky : ∀ᵐ y ∂my I, y ∈ Ky I := by
  have h : ∀ᵐ z ∂mu0, z ∈ Icc (0:ℝ) 1 ×ˢ (Set.univ : Set T) :=
    (Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem measurableSet_Icc)).mono
      fun z hz => ⟨hz, Set.mem_univ _⟩
  have : ∀ x : I, ∀ᵐ y ∂my I, y x ∈ Icc (0:ℝ) 1 ×ˢ (Set.univ : Set T) := fun x =>
    (Measure.quasiMeasurePreserving_eval (μ := fun _ : I => mu0) x).ae h
  filter_upwards [ae_all_iff.2 this] with y hy
  exact fun x _ => hy x

lemma integ_y {h : (I → ℝ × T) → ℝ} (ch : Continuous h) : Integrable h (my I) := by
  obtain ⟨C, hC⟩ := (Ky_compact (I := I)).exists_bound_of_continuousOn ch.continuousOn
  exact Integrable.of_bound ch.aestronglyMeasurable C (ae_Ky.mono fun y hy => hC y hy)

/-- `∫ dr ∫ dθ = ∫ d(r,θ)`. -/
lemma integral_y {h : (I → ℝ × T) → ℝ} (ch : Continuous h) :
    ∫ y, h y ∂my I = ∫ r, ∫ θ, h (fun x => (r x, θ x)) ∂hm I ∂cube I := by
  have mp := measurePreserving_arrowProdEquivProdArrow ℝ T I
    (fun _ => volume.restrict (Icc (0:ℝ) 1)) (fun _ => AddCircle.haarAddCircle)
  have e := (mp.symm _).integral_comp' h
  rw [← e]
  have c : Continuous (fun z : (I → ℝ) × (I → T) => h (fun x => (z.1 x, z.2 x))) :=
    ch.comp (continuous_pi fun x => ((continuous_apply x).comp continuous_fst).prodMk
      ((continuous_apply x).comp continuous_snd))
  have i : Integrable (fun z : (I → ℝ) × (I → T) => h (fun x => (z.1 x, z.2 x)))
      ((cube I).prod (hm I)) := by
    obtain ⟨C, hC⟩ := ((cube_compact (I := I)).prod
      (isCompact_univ (X := I → T))).exists_bound_of_continuousOn c.continuousOn
    refine Integrable.of_bound c.aestronglyMeasurable C ?_
    exact (Measure.quasiMeasurePreserving_fst.ae ae_cube).mono
      fun z hz => hC z ⟨hz, Set.mem_univ _⟩
  exact integral_prod _ i

/-- The integrand after the shift of the phases, with `φ` integrated. -/
noncomputable def Gb (f : F → ℝ) (g : P → ℝ) (y : I → ℝ × T) : ℝ :=
  ∫ φ, (∏ x ∈ (att d)ᶜ, (y x).1) * Real.exp (expo d 0 f g (fun x => (y x).1)
    (fun x => (y x).2 + sig d g x) φ) ∂hm I

noncomputable def freeze (y : I → ℝ × T) : I → ℝ × T :=
  fun x => if x ∈ att d then (1, 0) else y x

noncomputable def Vy (y : I → ℝ × T) : ℝ := ∑ p, d.a p * (1 - (y (d.t p)).1 * cosT (y (d.t p)).2)

noncomputable def wy (y : I → ℝ × T) : ℝ := ∏ x ∈ att d, (y x).1

lemma cont_expo {α : Type*} [TopologicalSpace α] {r : α → I → ℝ} {θ φ : α → I → T}
    (cr : Continuous r) (cθ : Continuous θ) (cφ : Continuous φ) (lam : ℝ) (f : F → ℝ)
    (g : P → ℝ) : Continuous (fun a => expo d lam f g (r a) (θ a) (φ a)) := by
  have r' : ∀ x, Continuous (fun a => r a x) := fun x => (continuous_apply x).comp cr
  have t' : ∀ x, Continuous (fun a => θ a x) := fun x => (continuous_apply x).comp cθ
  have p' : ∀ x, Continuous (fun a => φ a x) := fun x => (continuous_apply x).comp cφ
  have rb' : ∀ x, Continuous (fun a => rb (r a) x) := fun x => (cont_rb x).comp cr
  unfold expo
  refine ((continuous_finset_sum _ fun e _ => continuous_const.mul
    ((((r' _).mul (r' _)).mul (cont_cosT.comp ((t' _).sub (t' _)))).add
      (((rb' _).mul (rb' _)).mul (cont_cosT.comp ((p' _).sub (p' _)))))).add
    (continuous_finset_sum _ fun j _ => (continuous_const.mul (r' _)).mul
      (cont_cosT.comp ((t' _).sub continuous_const)))).add
    (continuous_const.mul (continuous_finset_sum _ fun p _ => (continuous_const.mul (r' _)).mul
      (cont_cosT.comp ((t' _).sub continuous_const))))

lemma cont_Gb (f : F → ℝ) (g : P → ℝ) : Continuous (Gb d f g) := by
  have c : Continuous (Function.uncurry fun (y : I → ℝ × T) (φ : I → T) =>
      (∏ x ∈ (att d)ᶜ, (y x).1) * Real.exp (expo d 0 f g (fun x => (y x).1)
        (fun x => (y x).2 + sig d g x) φ)) := by
    have y1 : ∀ x, Continuous (fun p : (I → ℝ × T) × (I → T) => (p.1 x).1) :=
      fun x => continuous_fst.comp ((continuous_apply x).comp continuous_fst)
    refine (continuous_finset_prod _ fun x _ => y1 x).mul (Continuous.rexp ?_)
    exact cont_expo d (r := fun p : (I → ℝ × T) × (I → T) => fun x => (p.1 x).1)
      (θ := fun p => fun x => (p.1 x).2 + sig d g x) (φ := fun p => p.2) (continuous_pi y1)
      (continuous_pi fun x => (continuous_snd.comp ((continuous_apply x).comp
        continuous_fst)).add continuous_const) continuous_snd 0 f g
  have h := continuous_parametric_integral_of_continuous (μ := hm I) c isCompact_univ
  simp only [Measure.restrict_univ] at h
  exact h

lemma cont_freeze : Continuous (freeze d) := by
  refine continuous_pi fun x => ?_
  unfold freeze
  split_ifs
  exacts [continuous_const, continuous_apply x]

lemma cont_Vy : Continuous (Vy d) :=
  continuous_finset_sum _ fun p _ => continuous_const.mul (continuous_const.sub
    ((continuous_fst.comp (continuous_apply _)).mul
      (cont_cosT.comp (continuous_snd.comp (continuous_apply _)))))

lemma cont_wy : Continuous (wy d) :=
  continuous_finset_prod _ fun x _ => continuous_fst.comp (continuous_apply x)

variable (inj : Function.Injective d.t)

include inj in
lemma sig_att (g : P → ℝ) (p : P) : sig d g (d.t p) = (g p : T) := by
  unfold sig
  rw [sum_eq_single p]
  · rw [if_pos rfl]
  · intro q _ h; rw [if_neg (fun e => h (inj e))]
  · simp

lemma sig_off (g : P → ℝ) {x : I} (hx : x ∉ att d) : sig d g x = 0 := by
  refine sum_eq_zero fun p _ => if_neg fun h => hx ?_
  exact mem_image.2 ⟨p, mem_univ _, h⟩

include inj in
/-- The partition function after `θ → θ + σ_g`. -/
lemma Zs_shift (lam : ℝ) (f : F → ℝ) (g : P → ℝ) :
    Zs d lam f g = Real.exp (lam * ∑ p, d.a p)
      * ∫ y, Gb d f g y * (wy d y * Real.exp (-lam * Vy d y)) ∂my I := by
  have cg : Continuous (fun y => Gb d f g y * (wy d y * Real.exp (-lam * Vy d y))) :=
    (cont_Gb d f g).mul ((cont_wy d).mul (continuous_const.mul (cont_Vy d)).rexp)
  rw [integral_y cg, ← integral_const_mul]
  unfold Zs
  refine integral_congr_ae (Eventually.of_forall fun r => ?_)
  show _ * _ = _ * _
  have sh := integral_add_right_eq_self (μ := hm I)
    (fun θ => ∫ φ, Real.exp (expo d lam f g r θ φ) ∂hm I) (sig d g)
  rw [← sh, ← integral_const_mul, ← integral_const_mul]
  refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
  have ex : ∀ φ, Real.exp (expo d lam f g r (θ + sig d g) φ)
      = Real.exp (expo d 0 f g r (θ + sig d g) φ)
        * Real.exp (lam * ∑ p, d.a p * r (d.t p) * cosT (θ (d.t p))) := by
    intro φ
    rw [← Real.exp_add]
    congr 1
    unfold expo
    rw [zero_mul, add_zero]
    congr 2
    refine sum_congr rfl fun p _ => ?_
    rw [Pi.add_apply, sig_att d inj, add_sub_cancel_right]
  have en : Real.exp (lam * ∑ p, d.a p) * Real.exp (-lam * Vy d (fun x => (r x, θ x)))
      = Real.exp (lam * ∑ p, d.a p * r (d.t p) * cosT (θ (d.t p))) := by
    rw [← Real.exp_add]
    congr 1
    have : Vy d (fun x => (r x, θ x))
        = (∑ p, d.a p) - ∑ p, d.a p * r (d.t p) * cosT (θ (d.t p)) := by
      unfold Vy
      rw [← sum_sub_distrib]
      exact sum_congr rfl fun p _ => by ring
    rw [this]; ring
  have prods : (∏ x, r x) = (∏ x ∈ (att d)ᶜ, r x) * wy d (fun x => (r x, θ x)) := by
    unfold wy
    rw [mul_comm, prod_mul_prod_compl]
  show (∏ x, r x) * ∫ φ, Real.exp (expo d lam f g r (θ + sig d g) φ) ∂hm I
    = Real.exp (lam * ∑ p, d.a p) * (Gb d f g (fun x => (r x, θ x))
      * (wy d (fun x => (r x, θ x)) * Real.exp (-lam * Vy d (fun x => (r x, θ x)))))
  simp only [ex, integral_mul_const]
  have G : Gb d f g (fun x => (r x, θ x))
      = (∏ x ∈ (att d)ᶜ, r x) * ∫ φ, Real.exp (expo d 0 f g r (θ + sig d g) φ) ∂hm I := by
    unfold Gb
    rw [integral_const_mul]
    rfl
  rw [G, prods, ← en]
  ring

include inj in
lemma Zfr_eq (f : F → ℝ) (g : P → ℝ) : Zfr d f g = ∫ y, Gb d f g (freeze d y) ∂my I := by
  have cg : Continuous (fun y => Gb d f g (freeze d y)) := (cont_Gb d f g).comp (cont_freeze d)
  rw [integral_y cg]
  unfold Zfr
  refine integral_congr_ae (Eventually.of_forall fun r => ?_)
  refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
  show (∫ φ, _ ∂hm I) = Gb d f g (freeze d fun x => (r x, θ x))
  unfold Gb
  refine integral_congr_ae (Eventually.of_forall fun φ => ?_)
  have e1 : (fun x => (freeze d (fun x => (r x, θ x)) x).1)
      = fun x => if x ∈ att d then 1 else r x := by
    funext x; unfold freeze; split_ifs <;> rfl
  have e2 : (fun x => (freeze d (fun x => (r x, θ x)) x).2 + sig d g x)
      = fun x => if x ∈ att d then sig d g x else θ x := by
    funext x
    unfold freeze
    split_ifs with h
    · exact zero_add _
    · rw [sig_off d g h]; exact add_zero _
  show _ = _ * Real.exp _
  have e3 : ∏ x ∈ (att d)ᶜ, (if x ∈ att d then (1:ℝ) else r x) = ∏ x ∈ (att d)ᶜ, r x := by
    refine Finset.prod_congr rfl (fun (x : I) (hx : x ∈ (att d)ᶜ) => ?_)
    have hn : x ∉ att d := Finset.mem_compl.mp hx
    simp [hn]
  rw [e1, e2, e3]

/-- A set of positive measure near `r = 1`, `θ = 0` on which continuous positive functions have
positive integral. -/
lemma mass_near {h V : (I → ℝ × T) → ℝ} (ch : Continuous h) (cV : Continuous V)
    (h0 : ∀ y ∈ Ky I, 0 ≤ h y) (hp : ∀ y, (∀ x, 0 < (y x).1) → 0 < h y)
    (V1 : V (fun _ => (1, 0)) = 0) {η : ℝ} (hη : 0 < η) :
    0 < ∫ y, {y | V y < η}.indicator h y ∂my I := by
  have ms : MeasurableSet {y | V y < η} := (isOpen_lt cV continuous_const).measurableSet
  obtain ⟨δ, hδ, near⟩ := Metric.continuousAt_iff.1 (cV.continuousAt (x := fun _ => (1, 0))) η hη
  set δ' := min δ 1 with hδ'
  have d0 : 0 < δ' := lt_min hδ one_pos
  set U : Set (I → ℝ × T) := Set.pi Set.univ
    fun _ => Ioo (1 - δ') 1 ×ˢ Metric.ball (0 : T) δ' with hU
  have sub : U ⊆ Function.support ({y | V y < η}.indicator h) ∩ Ky I := by
    intro y hy
    have y1 : ∀ x, (y x).1 ∈ Ioo (1 - δ') 1 := fun x => (hy x (Set.mem_univ _)).1
    have pos : ∀ x, 0 < (y x).1 := fun x => by
      have := (y1 x).1
      have : δ' ≤ 1 := min_le_right _ _
      linarith
    have dy : dist y (fun _ => ((1:ℝ), (0:T))) < δ := by
      refine (dist_pi_lt_iff hδ).2 fun x => ?_
      rw [Prod.dist_eq, max_lt_iff]
      have a : δ' ≤ δ := min_le_left _ _
      refine ⟨?_, lt_of_lt_of_le (Metric.mem_ball.1 (hy x (Set.mem_univ _)).2) a⟩
      rw [Real.dist_eq, abs_lt]
      obtain ⟨u, v⟩ := y1 x
      exact ⟨by linarith, by linarith⟩
    have Vy : V y < η := by
      have := near dy
      rw [V1, Real.dist_eq, sub_zero] at this
      exact (le_abs_self _).trans_lt this
    refine ⟨?_, fun x _ => ⟨⟨(pos x).le, (y1 x).2.le⟩, Set.mem_univ _⟩⟩
    rw [Function.mem_support, Set.indicator_of_mem (show y ∈ {y | V y < η} from Vy)]
    exact (hp y pos).ne'
  have mU : 0 < my I U := by
    rw [hU, Measure.pi_pi]
    refine CanonicallyOrderedAdd.prod_pos.2 fun x _ => ?_
    rw [Measure.prod_prod]
    refine ENNReal.mul_pos ?_ (Metric.measure_ball_pos _ _ d0).ne'
    have e : (volume.restrict (Icc (0:ℝ) 1)) (Ioo (1 - δ') 1) = ENNReal.ofReal δ' := by
      have : δ' ≤ 1 := min_le_right _ _
      have incl : Set.Ioo (1 - δ') 1 ⊆ Set.Icc (0:ℝ) 1 :=
        fun z hz => ⟨by linarith [hz.1], hz.2.le⟩
      rw [Measure.restrict_apply measurableSet_Ioo, Set.inter_eq_left.2 incl, Real.volume_Ioo]
      congr 1; ring
    rw [e]
    exact (ENNReal.ofReal_pos.2 d0).ne'
  refine (integral_pos_iff_support_of_nonneg_ae (ae_Ky.mono fun y hy => ?_)
    ((integ_y ch).indicator ms)).2 ?_
  · exact Set.indicator_apply_nonneg fun _ => h0 y hy
  · exact lt_of_lt_of_le mU (measure_mono fun y hy => (sub hy).1)

variable (ha : ∀ p, 0 < d.a p)

include inj ha in
/-- `Z_λ / (e^{λ Σa} ∫ W_λ) → Z_frozen`. -/
lemma tendsto_normalized (f : F → ℝ) (g : P → ℝ) :
    Tendsto (fun lam => (∫ y, Gb d f g y * (wy d y * Real.exp (-lam * Vy d y)) ∂my I)
      / ∫ y, wy d y * Real.exp (-lam * Vy d y) ∂my I) atTop (𝓝 (Zfr d f g)) := by
  have w0 : ∀ y ∈ Ky I, 0 ≤ wy d y := fun y hy =>
    prod_nonneg fun x _ => (hy x (Set.mem_univ _)).1.1
  have V0 : ∀ y ∈ Ky I, 0 ≤ Vy d y := by
    intro y hy
    refine sum_nonneg fun p _ => mul_nonneg (ha p).le (sub_nonneg.2 ?_)
    obtain ⟨⟨r0, r1⟩, -⟩ := hy (d.t p) (Set.mem_univ _)
    have c := (abs_le.1 (abs_cosT (y (d.t p)).2)).2
    exact (mul_le_mul_of_nonneg_left c r0).trans (by simpa using r1)
  have V1 : Vy d (fun _ => (1, 0)) = 0 := by
    refine sum_eq_zero fun p _ => ?_
    have : cosT (0 : T) = 1 := by
      rw [← AddCircle.coe_zero, cosT_coe, Real.cos_zero]
    simp [this]
  set D := fun y => Gb d f g y - Gb d f g (freeze d y) with hD
  have D0 : ∀ y ∈ Ky I, Vy d y = 0 → D y = 0 := by
    intro y hy hv
    have each : ∀ p, (y (d.t p)).1 = 1 ∧ (y (d.t p)).2 = 0 := by
      intro p
      have nonneg : ∀ q ∈ (Finset.univ : Finset P), 0 ≤ d.a q * (1 - (y (d.t q)).1 * cosT (y (d.t q)).2) := by
        intro q _
        refine mul_nonneg (ha q).le (sub_nonneg.2 ?_)
        obtain ⟨⟨r0, r1⟩, -⟩ := hy (d.t q) (Set.mem_univ _)
        have c := (abs_le.1 (abs_cosT (y (d.t q)).2)).2
        exact (mul_le_mul_of_nonneg_left c r0).trans (by simpa using r1)
      have z := (sum_eq_zero_iff_of_nonneg nonneg).1 hv p (mem_univ _)
      have prod1 : (y (d.t p)).1 * cosT (y (d.t p)).2 = 1 := by
        rcases mul_eq_zero.1 z with h | h
        · exact absurd h (ha p).ne'
        · linarith
      obtain ⟨⟨r0, r1⟩, -⟩ := hy (d.t p) (Set.mem_univ _)
      have c := (abs_le.1 (abs_cosT (y (d.t p)).2)).2
      have re : (y (d.t p)).1 = 1 := by
        have := mul_le_mul_of_nonneg_left c r0
        linarith
      refine ⟨re, ?_⟩
      rw [re, one_mul] at prod1
      obtain ⟨u, hu⟩ := QuotientAddGroup.mk_surjective (y (d.t p)).2
      rw [← hu] at prod1 ⊢
      obtain ⟨k, hk⟩ := (Real.cos_eq_one_iff u).1 prod1
      exact (AddCircle.coe_eq_zero_iff (2 * π)).2 ⟨k, by simpa [zsmul_eq_mul] using hk⟩
    have : freeze d y = y := by
      funext x
      unfold freeze
      split_ifs with h
      · obtain ⟨p, -, rfl⟩ := mem_image.1 h
        exact (Prod.ext (each p).1 (each p).2).symm
      · rfl
    simp only [hD, this, sub_self]
  have cD : Continuous D := (cont_Gb d f g).sub ((cont_Gb d f g).comp (cont_freeze d))
  have wpos : ∀ y : I → ℝ × T, (∀ x, 0 < (y x).1) → 0 < wy d y := fun y h =>
    prod_pos fun x _ => h x
  have con := concentration (my I) Ky_compact ae_Ky (cont_Vy d) cD (cont_wy d) w0 V0 D0
    (fun η hη => mass_near (cont_wy d) (cont_Vy d) w0 wpos V1 hη) (fun h ch => integ_y ch)
  have main := con.add_const (Zfr d f g)
  rw [zero_add] at main
  refine main.congr fun lam => ?_
  set W := fun y => wy d y * Real.exp (-lam * Vy d y) with hW
  have cW : Continuous W := (cont_wy d).mul (continuous_const.mul (cont_Vy d)).rexp
  have Wpos : 0 < ∫ y, W y ∂my I := by
    have p := mass_near (I := I) (h := W) (V := fun _ => 0) cW continuous_const
      (fun y hy => mul_nonneg (w0 y hy) (Real.exp_pos _).le)
      (fun y h => mul_pos (wpos y h) (Real.exp_pos _)) rfl one_pos
    have e : {y : I → ℝ × T | (0:ℝ) < 1} = Set.univ :=
      by ext; simp
    rwa [e, Set.indicator_univ] at p
  -- the frozen part is independent of the weight
  have indep : ∫ y, W y * Gb d f g (freeze d y) ∂my I = (∫ y, W y ∂my I) * Zfr d f g := by
    rw [Zfr_eq d inj]
    refine integral_pi_mul mu0 (att d) cW.measurable
      ((cont_Gb d f g).comp (cont_freeze d)).measurable (fun y y' h => ?_) (fun y y' h => ?_)
    · have a : wy d y = wy d y' := prod_congr rfl fun x hx => by rw [h x hx]
      have c : Vy d y = Vy d y' := sum_congr rfl fun p _ => by
        rw [h (d.t p) (mem_image_of_mem _ (mem_univ _))]
      simp only [hW, a, c]
    · have : freeze d y = freeze d y' := by
        funext x
        unfold freeze
        split_ifs with hx
        · rfl
        · exact h x hx
      rw [this]
  have i1 : Integrable (fun y => D y * W y) (my I) := integ_y (cD.mul cW)
  have i2 : Integrable (fun y => W y * Gb d f g (freeze d y)) (my I) :=
    integ_y (cW.mul ((cont_Gb d f g).comp (cont_freeze d)))
  have split : ∫ y, Gb d f g y * W y ∂my I
      = (∫ y, D y * W y ∂my I) + (∫ y, W y ∂my I) * Zfr d f g := by
    rw [← indep, ← integral_add i1 i2]
    exact integral_congr_ae (Eventually.of_forall fun y => by simp only [hD]; ring)
  rw [split, add_div, mul_div_cancel_left₀ _ Wpos.ne']

include inj in
lemma Zfr_pos (f : F → ℝ) (g : P → ℝ) : 0 < Zfr d f g := by
  rw [Zfr_eq d inj]
  have c : Continuous (fun y => Gb d f g (freeze d y)) := (cont_Gb d f g).comp (cont_freeze d)
  have Gpos : ∀ y : I → ℝ × T, (∀ x ∈ (att d)ᶜ, 0 < (y x).1) → 0 < Gb d f g y := by
    intro y hy
    unfold Gb
    rw [integral_const_mul]
    refine mul_pos (prod_pos hy) ?_
    have ce : Continuous (fun φ : I → T => Real.exp (expo d 0 f g (fun x => (y x).1)
        (fun x => (y x).2 + sig d g x) φ)) :=
      (cont_expo d (r := fun _ : I → T => fun x => (y x).1)
        (θ := fun _ => fun x => (y x).2 + sig d g x) (φ := fun φ => φ) continuous_const
        continuous_const continuous_id 0 f g).rexp
    apply (integral_pos_iff_support_of_nonneg (fun _ => (Real.exp_pos _).le)
      (integrable_cont (hm I) ce)).2
    rw [show Function.support (fun φ : I → T => Real.exp (expo d 0 f g (fun x => (y x).1)
        (fun x => (y x).2 + sig d g x) φ)) = Set.univ from
      Set.eq_univ_of_forall (fun _ => (Real.exp_pos _).ne'), measure_univ]
    exact zero_lt_one
  have fz : ∀ (y : I → ℝ × T), (∀ x ∈ (att d)ᶜ, 0 ≤ (y x).1) → 0 ≤ Gb d f g y := by
    intro y hy
    unfold Gb
    exact integral_nonneg fun φ => mul_nonneg (prod_nonneg hy) (Real.exp_pos _).le
  have e1 : ∀ (y : I → ℝ × T) x, x ∈ (att d)ᶜ → (freeze d y x).1 = (y x).1 := by
    intro y x hx; unfold freeze; rw [if_neg (Finset.mem_compl.1 hx)]
  have p := mass_near (I := I) (h := fun y => Gb d f g (freeze d y)) (V := fun _ => 0) c
    continuous_const
    (fun y hy => fz _ fun x hx => by rw [e1 y x hx]; exact (hy x (Set.mem_univ _)).1.1)
    (fun y h => Gpos _ fun x hx => by rw [e1 y x hx]; exact h x) rfl one_pos
  have e : {y : I → ℝ × T | (0:ℝ) < 1} = Set.univ := by ext; simp
  rwa [e, Set.indicator_univ] at p

include inj ha in
/-- **Freezing**: `R(λ) → R_frozen` as `λ → ∞`. -/
theorem R_tendsto_frozen (f : F → ℝ) (g : P → ℝ) :
    Tendsto (fun lam => Zs d lam f g / Zs d lam 0 0) atTop (𝓝 (Zfr d f g / Zfr d 0 0)) := by
  have h := (tendsto_normalized d inj ha f g).div (tendsto_normalized d inj ha 0 0)
    (Zfr_pos d inj 0 0).ne'
  refine h.congr fun lam => ?_
  have cW : Continuous (fun y => wy d y * Real.exp (-lam * Vy d y)) :=
    (cont_wy d).mul (continuous_const.mul (cont_Vy d)).rexp
  have Wpos : 0 < ∫ y, wy d y * Real.exp (-lam * Vy d y) ∂my I := by
    have p := mass_near (I := I) (h := fun y => wy d y * Real.exp (-lam * Vy d y))
      (V := fun _ => 0) cW continuous_const
      (fun y hy => mul_nonneg (prod_nonneg fun x _ => (hy x (Set.mem_univ _)).1.1)
        (Real.exp_pos _).le)
      (fun y h => mul_pos (prod_pos fun x _ => h x) (Real.exp_pos _)) rfl one_pos
    have e : {y : I → ℝ × T | (0:ℝ) < 1} = Set.univ :=
      by ext; simp
    rwa [e, Set.indicator_univ] at p
  simp only [Pi.div_apply]
  rw [Zs_shift d inj, Zs_shift d inj, mul_div_mul_left _ _ (Real.exp_pos _).ne',
    div_div_div_cancel_right₀ Wpos.ne']

include inj ha in
/-- **Corollary**: freezing the attached spins at the twisted values never lowers the cost. -/
theorem frozen_le_free (f : F → ℝ) (g : P → ℝ) :
    Zfr d f g / Zfr d 0 0 ≤ Zs d 0 f g / Zs d 0 0 0 := by
  refine le_of_tendsto (R_tendsto_frozen d inj ha f g) ?_
  filter_upwards [eventually_ge_atTop (0:ℝ)] with lam hl
  exact R_le_R_zero d f g hl

#print axioms R_tendsto_frozen
#print axioms frozen_le_free

end YM.Mur
