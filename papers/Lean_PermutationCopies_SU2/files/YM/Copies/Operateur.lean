import YM.Copies.Familles
import Grand.PortNorm

/-!
# NEW FILE. The gap of the twisted section as a statement on the transfer operator

`GapAt` (in `Familles.lean`) speaks of the traces of the powers of the transfer operator. `GapOp` speaks of the operator
itself: a continuous, strictly positive eigenfunction with the eigenvalue `lam`, and, on the square integrable functions
which are orthogonal to it and have no electric flux along the long side `M`, a norm at most `lam * exp (-g)`.
`gapOp_of_gapAt` : `GapAt` implies `GapOp`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open MeasureTheory PlanLean2 Filter
open scoped BigOperators Topology Matrix.Norms.Frobenius

/-! ### The objects of the statement -/

/-- The sides of the section: `M` (long), `N` and `N` (short). -/
abbrev cotes (N M : ℕ) : Fin 3 → ℕ := ![M, N, N]

/-- A field of the section: an element of SU(2) on each link. -/
abbrev Coupe (N M : ℕ) := Lien (cotes N M) → S.El

/-- The product of the Haar probability measures. -/
def haarC (N M : ℕ) [∀ i, NeZero (cotes N M i)] : Measure (Coupe N M) := Measure.pi fun _ => S.probHaar

section objets
variable {N M : ℕ} [∀ i, NeZero (cotes N M i)]

/-- The Wilson action of a slice: `1 - Re tr U / 2` for each plaquette `U`. The plaquette at the corner of each short plane
`N × N` has the sign `-1` : one unit of 't Hooft flux. -/
def actionS (X : Coupe N M) : ℝ := ∑ y : Site (cotes N M), ∑ i : Fin 3, ∑ j : Fin 3,
  if i < j then S.price ((if (i = 1 ∧ j = 2) ∧ y 1 = 0 ∧ y 2 = 0 then negOne else 1) * plaq X y i j) else 0

/-- The action of the plaquettes between two consecutive slices `X` and `Y`, with the vertical links `H`. -/
def actionT (X : Coupe N M) (H : Site (cotes N M) → S.El) (Y : Coupe N M) : ℝ :=
  ∑ y : Site (cotes N M), ∑ i : Fin 3, S.price (H y * Y (y,i) * (H (y + Pi.single i 1))⁻¹ * (X (y,i))⁻¹)

/-- **The transfer kernel** of the Wilson theory at the coupling `β`, one time step. -/
def transfert (β : ℝ) (X Y : Coupe N M) : ℝ :=
  ∫ H : Site (cotes N M) → S.El, Real.exp (-β * (actionS X / 2 + actionS Y / 2 + actionT X H Y)) ∂(Measure.pi fun _ => S.probHaar)

/-- The centre transformation along `M` : `-1` on the links of the direction `M` which start in the slice zero. The functions
which it leaves unchanged are the states without electric flux along `M`. -/
def centre (X : Coupe N M) : Coupe N M := fun l => if l.2 = 0 ∧ l.1 0 = 0 then negOne * X l else X l
end objets

/-- **The gap of the transfer operator of the section `N × N × M`, on the states without electric flux along `M`.** -/
def GapOp (β : ℝ) (N M : ℕ) [∀ i, NeZero (cotes N M i)] (g : ℝ) : Prop :=
  ∃ (ψ : Coupe N M → ℝ) (lam : ℝ), 0 < lam ∧ Continuous ψ ∧ (∀ X, 0 < ψ X) ∧ (∀ X, ψ (centre X) = ψ X) ∧
    (∀ X, ∫ Y, transfert β X Y * ψ Y ∂haarC N M = lam * ψ X) ∧
    ∀ f : Coupe N M → ℝ, MemLp f 2 (haarC N M) → (∀ᵐ X ∂haarC N M, f (centre X) = f X) → ∫ X, f X * ψ X ∂haarC N M = 0 →
      ∫ X, (∫ Y, transfert β X Y * f Y ∂haarC N M) ^ 2 ∂haarC N M ≤ (lam * Real.exp (-g)) ^ 2 * ∫ X, f X ^ 2 ∂haarC N M

/-! ### From the power sums to one largest term -/

/-- Two families with the same even power sums: if the first is `lam` and numbers at most `lam q`, then the second has one term
of absolute value `lam`, and the others are at most `lam q`. -/
lemma sommet {I J : Type} {x : I → ℝ} {l : J → ℝ} {Y : ℕ → ℝ} {lam q : ℝ} (hlam : 0 < lam) (hq0 : 0 < q) (hq1 : q < 1)
    (hx : ∀ i, 0 ≤ x i ∧ x i ≤ q) (h : ∀ t : ℕ, Even t → 0 < t → HasSum (fun i => x i ^ t) (Y t / lam ^ t - 1))
    (h' : ∀ t : ℕ, Even t → 0 < t → HasSum (fun j => l j ^ t) (Y t)) :
    ∃ i, l i ≠ 0 ∧ ∀ j, j ≠ i → |l j| ≤ |l i| * q := by
  classical
  let a : J → ℝ := fun j => (l j / lam) ^ 2
  let r : ℕ → ℝ := fun k => Y (2*k) / lam ^ (2*k) - 1
  have ha0 (j : J) : 0 ≤ a j := sq_nonneg _
  have hs (k : ℕ) (hk : 1 ≤ k) : HasSum (fun j => a j ^ k) (1 + r k) := by
    have h1 := (h' (2*k) (even_two_mul k) (by omega)).div_const (lam ^ (2*k))
    have e : Y (2*k) / lam ^ (2*k) = 1 + r k := by simp only [r]; ring
    rw [e] at h1
    refine h1.congr_fun fun j => ?_
    simp only [a]; rw [← pow_mul, div_pow]
  have hr (k : ℕ) (hk : 1 ≤ k) : r k ≤ q ^ (2*(k-1)) * r 1 := by
    have h1 := h (2*k) (even_two_mul k) (by omega)
    have h2 := (h (2*1) (even_two_mul 1) (by omega)).mul_left (q ^ (2*(k-1)))
    refine hasSum_le (fun i => ?_) h1 h2
    rw [show 2*k = 2*(k-1) + 2*1 by omega, pow_add]
    exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (hx i).1 (hx i).2 _) (pow_nonneg (hx i).1 _)
  have hr0 (k : ℕ) (hk : 1 ≤ k) : 0 ≤ r k :=
    (h (2*k) (even_two_mul k) (by omega)).nonneg fun i => pow_nonneg (hx i).1 _
  have hr1 (k : ℕ) (hk : 1 ≤ k) : r k ≤ r 1 :=
    (hr k hk).trans (mul_le_of_le_one_left (hr0 1 le_rfl) (pow_le_one₀ hq0.le hq1.le))
  -- all the terms are at most one
  have h1 (j : J) : a j ≤ 1 := by
    by_contra hn
    push Not at hn
    obtain ⟨k,hk⟩ := pow_unbounded_of_one_lt (1 + r 1) hn
    have hk1 : 1 ≤ k := by
      by_contra h0
      have : k = 0 := by omega
      rw [this, pow_zero] at hk
      linarith [hr0 1 le_rfl]
    have h2 := le_hasSum (hs k hk1) j fun m _ => pow_nonneg (ha0 m) k
    linarith [hr1 k hk1]
  -- one term is equal to one
  have h2 : ∃ i, a i = 1 := by
    by_contra hn
    push Not at hn
    have hlt (j : J) : a j < 1 := lt_of_le_of_ne (h1 j) (hn j)
    have hs1 := hs 1 le_rfl
    simp only [pow_one] at hs1
    have hp : 0 < 1 + r 1 := by linarith [hr0 1 le_rfl]
    obtain ⟨i₀,hi,hmax⟩ := exists_top ha0 hs1 hp
    obtain ⟨k,hk⟩ := exists_pow_lt_of_lt_one (show 0 < 1/(1 + r 1) by positivity) (hlt i₀)
    have h3 : 1 + r (k+1) ≤ a i₀ ^ k * (1 + r 1) := by
      refine hasSum_le (fun j => ?_) (hs (k+1) (by omega)) (hs1.mul_left (a i₀ ^ k))
      rw [pow_succ]
      exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (ha0 j) (hmax j) k) (ha0 j)
    have h4 : a i₀ ^ k * (1 + r 1) < 1 := by
      calc a i₀ ^ k * (1 + r 1) < 1/(1 + r 1) * (1 + r 1) := mul_lt_mul_of_pos_right hk hp
        _ = 1 := by field_simp
    linarith [hr0 (k+1) (by omega)]
  obtain ⟨i,hi⟩ := h2
  have hli : |l i| = lam := by
    have : |l i / lam| = 1 := by
      have h3 : |l i / lam| ^ 2 = 1 := by rw [sq_abs]; exact hi
      exact (pow_eq_one_iff_of_nonneg (abs_nonneg _) (by norm_num)).mp h3
    rwa [abs_div, abs_of_pos hlam, div_eq_one_iff_eq hlam.ne'] at this
  refine ⟨i, fun h0 => by rw [h0, abs_zero] at hli; exact hlam.ne hli, fun j hj => ?_⟩
  -- the others
  have h3 (k : ℕ) (hk : 1 ≤ k) : a j ^ k ≤ r k := by
    have h4 := sum_le_hasSum {i,j} (fun m _ => pow_nonneg (ha0 m) k) (hs k hk)
    rw [Finset.sum_pair hj.symm, hi, one_pow] at h4
    linarith
  have h5 : a j ≤ q^2 := by
    by_contra hn
    push Not at hn
    have hq2 : 0 < q^2 := by positivity
    have h6 : 1 < a j / q^2 := (one_lt_div hq2).mpr hn
    obtain ⟨k,hk⟩ := pow_unbounded_of_one_lt (r 1 / q^2) h6
    have h7 : a j ^ (k+1) ≤ q^(2*k) * r 1 := (h3 (k+1) (by omega)).trans (hr (k+1) (by omega))
    have h8 : (a j / q^2) ^ (k+1) ≤ r 1 / q^2 := by
      rw [div_pow, div_le_div_iff₀ (by positivity) hq2]
      calc a j ^ (k+1) * q^2 ≤ (q^(2*k) * r 1) * q^2 := mul_le_mul_of_nonneg_right h7 hq2.le
        _ = r 1 * (q^2)^(k+1) := by ring
    have h9 : (a j / q^2) ^ k ≤ (a j / q^2) ^ (k+1) := pow_le_pow_right₀ h6.le (by omega)
    linarith
  have h6 : |l j / lam| ≤ q := by
    refine (pow_le_pow_iff_left₀ (abs_nonneg _) hq0.le (by norm_num : (2:ℕ) ≠ 0)).mp ?_
    rw [sq_abs]; exact h5
  rw [abs_div, abs_of_pos hlam, div_le_iff₀ hlam] at h6
  rw [hli]; linarith

/-! ### An abstract kernel with an involution -/

section abstrait
variable {X : Type} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X] [MeasurableSpace X] [BorelSpace X]
  (μ : Measure X) [IsProbabilityMeasure μ] {K : X → X → ℝ}

/-- For a continuous, symmetric, strictly positive kernel `K` which commutes with an involution `J`: if the half sums of the
traces with and without one insertion of `J` have the form of `GapAt`, then `K` has a positive invariant eigenfunction, and on
the invariant functions which are orthogonal to it its norm is smaller by the factor `q`. -/
theorem operateur (hc : Continuous (Function.uncurry K)) (hsym : ∀ x y, K x y = K y x) (hpos : ∀ x y, 0 < K x y)
    {J : X → X} (hJc : Continuous J) (hJ : MeasurePreserving J μ μ) (hJJ : ∀ x, J (J x) = x) (hKJ : ∀ x y, K (J x) (J y) = K x y)
    {I : Type} {x : I → ℝ} {Y : ℕ → ℝ} {lam q : ℝ} (hlam : 0 < lam) (hq0 : 0 < q) (hq1 : q < 1) (hx : ∀ i, 0 ≤ x i ∧ x i ≤ q)
    (h : ∀ t : ℕ, Even t → 0 < t → HasSum (fun i => x i ^ t) (Y t / lam ^ t - 1))
    (htr : ∀ a : ℕ, Even a → 0 < a → (traceTordue μ K id a + traceTordue μ K J a) / 2 = Y a) :
    ∃ (ψ : X → ℝ) (c : ℝ), 0 < c ∧ Continuous ψ ∧ (∀ x, 0 < ψ x) ∧ (∀ x, ψ (J x) = ψ x) ∧
      (∀ x, ∫ y, K x y * ψ y ∂μ = c * ψ x) ∧
      ∀ f : X → ℝ, MemLp f 2 μ → (∀ᵐ x ∂μ, f (J x) = f x) → ∫ x, f x * ψ x ∂μ = 0 →
        ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ ≤ (c * q) ^ 2 * ∫ x, f x ^ 2 ∂μ := by
  haveI : Nonempty X := nonempty_of_isProbabilityMeasure μ
  let R := Haar3.Aire.Flux.partie J K 1
  have hRd (x y : X) : R x y = (K x y + K (J x) y) / 2 := by
    change (K x y + 1 * K (J x) y) / 2 = _; rw [one_mul]
  have hR : Continuous (Function.uncurry R) := by
    have h1 : Continuous fun p : X × X => K (J p.1) p.2 := hc.comp ((hJc.comp continuous_fst).prodMk continuous_snd)
    exact (hc.add (continuous_const.mul h1)).div_const 2
  have hRs : ∀ x y, R x y = R y x := Haar3.Aire.Flux.partie_symm hJJ hsym hKJ 1
  have hRp (x y : X) : 0 < R x y := by rw [hRd]; linarith [hpos x y, hpos (J x) y]
  obtain ⟨D, -, hDb⟩ := OneBox.exists_bound hc
  have hK : ChaineHaar.Noyau.Borne K := ⟨hc.measurable, D, hDb⟩
  have hcyc (a : ℕ) (ha : Even a) (h0 : 0 < a) : D4.ChaineHaar.Noyau.cyc μ R a = Y a := by
    obtain ⟨m, rfl⟩ : ∃ m, a = m + 1 := ⟨a - 1, by omega⟩
    have h1 := Haar3.Aire.Flux.cyc_partie μ hK hJ hJJ hKJ (s := 1) (by norm_num) m
    have h3 : traceTordue μ K J (m+1) = ∫ x, ChaineHaar.Noyau.iter μ K m (J x) x ∂μ := Haar3.Aire.Flux.cyc_tordu μ hK hJ.measurable m
    have h4 : traceTordue μ K id (m+1) = ChaineHaar.Noyau.cyc μ K (m+1) := traceTordue_id μ K (m+1)
    rw [← htr (m+1) ha h0, h3, h4]; rw [one_mul] at h1; exact h1
  obtain ⟨C, hC0, hkb, φ, c, hφ, hcn, hc0, m, hm, hφm⟩ := D4.ChaineHaar.existe_estPropre_positive μ hR hRs hRp
  have hf := Grand.norm_orthogonal_le hR hRs hC0 hkb hφ hc0 hcn hq0.le hq1 fun {J'} {l} hl =>
    sommet hlam hq0 hq1 hx h fun t ht h0 => by
      have h2 : 2 ≤ t := by obtain ⟨u,hu⟩ := ht; omega
      have := hl t h2
      rw [hcyc t ht h0] at this; exact this
  obtain ⟨hφmeas, ⟨B, hB⟩, -, -, heig, -⟩ := hφ
  -- the two kernels agree on the invariant functions
  let e : X ≃ᵐ X := ⟨⟨J, J, hJJ, hJJ⟩, hJ.measurable, hJ.measurable⟩
  have hsub (g : X → ℝ) : ∫ y, g (J y) ∂μ = ∫ y, g y ∂μ := MeasurePreserving.integral_comp' (f := e) hJ g
  have hint (f : X → ℝ) (hfi : Integrable f μ) (x : X) : Integrable (fun y => K x y * f y) μ :=
    hfi.bdd_mul (c := D) (hc.comp (Continuous.prodMk_right x)).measurable.aestronglyMeasurable
      (Eventually.of_forall fun y => hDb x y)
  have hRK (f : X → ℝ) (hfi : Integrable f μ) (hfJ : ∀ᵐ x ∂μ, f (J x) = f x) (x : X) :
      ∫ y, R x y * f y ∂μ = ∫ y, K x y * f y ∂μ := by
    have h1 : ∫ y, K (J x) y * f y ∂μ = ∫ y, K x y * f y ∂μ := by
      rw [← hsub fun y => K (J x) y * f y]
      refine integral_congr_ae (hfJ.mono fun y hy => ?_)
      change K (J x) (J y) * f (J y) = K x y * f y
      rw [hKJ, hy]
    have h2 : (fun y => R x y * f y) = fun y => (1/2 : ℝ) * (K x y * f y) + (1/2 : ℝ) * (K (J x) y * f y) := by
      funext y; rw [hRd]; ring
    rw [h2, integral_add ((hint f hfi x).const_mul _) ((hint f hfi (J x)).const_mul _), integral_const_mul, integral_const_mul, h1]
    ring
  have hφi : Integrable φ μ := Integrable.of_bound hφmeas.aestronglyMeasurable B
    (Eventually.of_forall fun x => by rw [Real.norm_eq_abs]; exact hB x)
  have hφJ (x : X) : φ (J x) = φ x := by
    have h1 := heig (J x)
    have h2 : (fun y => R (J x) y * φ y) = fun y => R x y * φ y := by
      funext y; rw [hRd, hRd, hJJ, add_comm (K (J x) y)]
    rw [h2, heig x] at h1
    exact (mul_left_cancel₀ hc0.ne' h1).symm
  -- continuity of the eigenfunction
  have hB0 : 0 ≤ B := (abs_nonneg _).trans (hB (Classical.arbitrary X))
  have hφc : Continuous φ := by
    have hI : Continuous fun x => ∫ y, R x y * φ y ∂μ := by
      refine continuous_of_dominated (bound := fun _ => C * B) (fun x => ?_) (fun x => Eventually.of_forall fun y => ?_) (integrable_const _)
        (Eventually.of_forall fun y => ?_)
      · exact ((hR.comp (Continuous.prodMk_right x)).measurable.mul hφmeas).aestronglyMeasurable
      · rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
        exact mul_le_mul (hkb x y) (hB y) (abs_nonneg _) hC0
      · exact (hR.comp (Continuous.prodMk_left y)).mul continuous_const
    have e1 : φ = fun x => c⁻¹ * ∫ y, R x y * φ y ∂μ := by
      funext x; rw [heig x, inv_mul_cancel_left₀ hc0.ne']
    rw [e1]; exact continuous_const.mul hI
  refine ⟨φ, c, hc0, hφc, fun x => hm.trans_le (hφm x), hφJ, fun x => ?_, fun f hfL hfJ hfo => ?_⟩
  · rw [← hRK φ hφi (Eventually.of_forall hφJ) x]; exact heig x
  · have hfi : Integrable f μ := hfL.integrable (by norm_num)
    set F := hfL.toLp f with hF
    have hFf : (F : X → ℝ) =ᵐ[μ] f := hfL.coeFn_toLp
    have horth : ∫ y, φ y * (F : X → ℝ) y ∂μ = 0 := by
      rw [← hfo]
      exact integral_congr_ae (hFf.mono fun y hy => by simp only [hy]; ring)
    have hb := hf F horth
    have hsq (G : Lp ℝ 2 μ) : ‖G‖ ^ 2 = ∫ y, (G : X → ℝ) y ^ 2 ∂μ := by
      rw [← real_inner_self_eq_norm_sq, L2.inner_def]
      exact integral_congr_ae (Eventually.of_forall fun y => by simp [pow_two])
    have hKF : (D4.MassGap.SlabKernelOperator.kernelCLM R C (D4.MassGap.KernelEigen.kmeas hR) hC0 hkb μ μ F : X → ℝ) =ᵐ[μ]
        fun x => ∫ y, K x y * f y ∂μ := by
      have h1 := D4.MassGap.SlabKernelOperator.coeFn_kernelCLM R C (D4.MassGap.KernelEigen.kmeas hR) hC0 hkb μ μ F
      refine h1.trans (Eventually.of_forall fun x => ?_)
      unfold D4.MassGap.SlabKernelOperator.kernelFun
      change ∫ y, R x y * (F : X → ℝ) y ∂μ = ∫ y, K x y * f y ∂μ
      rw [← hRK f hfi hfJ x]
      exact integral_congr_ae (hFf.mono fun y hy => by simp only [hy])
    rw [hsq, hsq] at hb
    calc ∫ x, (∫ y, K x y * f y ∂μ) ^ 2 ∂μ =
          ∫ x, (D4.MassGap.SlabKernelOperator.kernelCLM R C (D4.MassGap.KernelEigen.kmeas hR) hC0 hkb μ μ F : X → ℝ) x ^ 2 ∂μ :=
          integral_congr_ae (hKF.mono fun x hx => by simp only [hx])
      _ ≤ (c * q) ^ 2 * ∫ y, (F : X → ℝ) y ^ 2 ∂μ := hb
      _ = _ := by congr 1; exact integral_congr_ae (hFf.mono fun y hy => by simp only [hy])
end abstrait

/-! ### The real kernel -/

section concret
variable {N M : ℕ} [∀ i, NeZero (cotes N M i)]

/-- The flux of the section in the notation of `Tore.lean`. -/
def fluxC : Fin 3 → Fin 3 → Bool := fun i j => flux false i.succ j.succ

lemma fluxC_iff : ∀ i j : Fin 3, i < j → (fluxC i j = true ↔ i = 1 ∧ j = 2) := by decide

lemma dens_action (β : ℝ) (X : Coupe N M) : dens (wt β) negOne fluxC X = Real.exp (-β * actionS X) := by
  unfold dens actionS
  rw [Finset.mul_sum, Real.exp_sum]
  refine Finset.prod_congr rfl fun y _ => ?_
  rw [Finset.mul_sum, Real.exp_sum]
  refine Finset.prod_congr rfl fun i _ => ?_
  rw [Finset.mul_sum, Real.exp_sum]
  refine Finset.prod_congr rfl fun j _ => ?_
  by_cases hij : i < j
  · rw [if_pos hij, if_pos hij]
    have e : (fluxC i j = true ∧ y i = 0 ∧ y j = 0) ↔ ((i = 1 ∧ j = 2) ∧ y 1 = 0 ∧ y 2 = 0) := by
      rw [fluxC_iff i j hij]
      constructor
      · rintro ⟨⟨rfl,rfl⟩,h1,h2⟩; exact ⟨⟨rfl,rfl⟩,h1,h2⟩
      · rintro ⟨⟨rfl,rfl⟩,h1,h2⟩; exact ⟨⟨rfl,rfl⟩,h1,h2⟩
    unfold wt
    by_cases h : (i = 1 ∧ j = 2) ∧ y 1 = 0 ∧ y 2 = 0
    · rw [if_pos h, if_pos (e.mpr h)]
    · rw [if_neg h, if_neg fun h' => h (e.mp h')]
  · rw [if_neg hij, if_neg hij, mul_zero, Real.exp_zero]

lemma entre_action (β : ℝ) (X : Coupe N M) (H : Site (cotes N M) → S.El) (Y : Coupe N M) :
    entre (wt β) X H Y = Real.exp (-β * actionT X H Y) := by
  unfold entre actionT
  rw [Finset.mul_sum, Real.exp_sum]
  refine Finset.prod_congr rfl fun y _ => ?_
  rw [Finset.mul_sum, Real.exp_sum]; rfl

/-- The kernel of the statement is the kernel of the proofs. -/
theorem transfert_eq (β : ℝ) (X Y : Coupe N M) : transfert β X Y = noyau (wt β) negOne fluxC X Y := by
  unfold transfert noyau
  rw [haar_same]
  refine integral_congr_ae (Eventually.of_forall fun H => ?_)
  change Real.exp _ = Real.sqrt (dens (wt β) negOne fluxC X) * Real.sqrt (dens (wt β) negOne fluxC Y) * entre (wt β) X H Y
  rw [dens_action, dens_action, entre_action, ← Real.exp_half, ← Real.exp_half, ← Real.exp_add, ← Real.exp_add]
  congr 1; ring

omit [∀ i, NeZero (cotes N M i)] in
lemma centre_eq (X : Coupe N M) : centre X = torsion negOne ![true, false, false] X := by
  funext ⟨y,i⟩
  unfold centre torsion
  by_cases hi : i = 0
  · subst hi
    by_cases h : y 0 = 0
    · rw [if_pos ⟨rfl,h⟩, if_pos ⟨rfl,h⟩]
    · rw [if_neg fun h' => h h'.2, if_neg fun h' => h h'.2, one_mul]
  · have hs : ¬ ((![true, false, false] : Fin 3 → Bool) i = true) := by revert hi; revert i; decide
    rw [if_neg fun h' => hi h'.1, if_neg fun h' => hs h'.1, one_mul]

omit [∀ i, NeZero (cotes N M i)] in
lemma mot_cont {G' T : Type} [Group G'] [TopologicalSpace G'] [IsTopologicalGroup G'] (u v : T) (a b : G') :
    Continuous fun H : T → G' => H u * a * (H v)⁻¹ * b :=
  (((continuous_apply u).mul continuous_const).mul (continuous_apply v).inv).mul continuous_const

lemma actionT_cont (X Y : Coupe N M) : Continuous fun H : Site (cotes N M) → S.El => actionT X H Y := by
  unfold actionT
  exact continuous_finsetSum _ fun y _ => continuous_finsetSum _ fun i _ =>
    S.continuous_price.comp (mot_cont y (y + Pi.single i 1) (Y (y,i)) (X (y,i))⁻¹)

lemma transfert_pos (β : ℝ) (X Y : Coupe N M) : 0 < transfert β X Y := by
  have h1 : Continuous fun H : Site (cotes N M) → S.El => Real.exp (-β * (actionS X / 2 + actionS Y / 2 + actionT X H Y)) :=
    Real.continuous_exp.comp (continuous_const.mul (continuous_const.add (actionT_cont X Y)))
  have h2 : Integrable (fun H : Site (cotes N M) → S.El => Real.exp (-β * (actionS X / 2 + actionS Y / 2 + actionT X H Y)))
      (Measure.pi fun _ => S.probHaar) := h1.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  exact integral_exp_pos h2

omit [∀ i, NeZero (cotes N M i)] in
lemma gapAt_pos {β g : ℝ} (h : GapAt β N M g) : 0 < N ∧ 0 < M := by
  by_contra hn
  obtain ⟨lam,I,x,hlam,hx,hs⟩ := h
  have h0 (s : Bool) : boxZ β N s M 2 = 0 := by
    unfold boxZ; rw [dif_neg fun h' => hn ⟨h'.1, h'.2.1⟩]
  have h1 := (hs 2 even_two (by norm_num)).nonneg fun i => pow_nonneg (hx i).1 2
  unfold Yf at h1
  rw [h0, h0] at h1; norm_num at h1

/-- **From the traces to the operator.** -/
theorem gapOp_of_gapAt (β : ℝ) {g : ℝ} (hg : 0 < g) (h : GapAt β N M g) : GapOp β N M g := by
  obtain ⟨hN,hM⟩ := gapAt_pos h
  obtain ⟨lam,I,x,hlam,hx,hs⟩ := h
  have hw := wt_poids β
  have hμ : haarC N M = Measure.pi fun _ : Lien (cotes N M) => haarP S.El := by unfold haarC; rw [haar_same]
  haveI : IsProbabilityMeasure (haarC N M) := by unfold haarC; infer_instance
  have hK : (transfert β : Coupe N M → Coupe N M → ℝ) = noyau (wt β) negOne fluxC := funext fun X => funext fun Y => transfert_eq β X Y
  have hJ : (centre : Coupe N M → Coupe N M) = torsion negOne ![true, false, false] := funext centre_eq
  have htr (a : ℕ) (ha : Even a) (h0 : 0 < a) :
      (traceTordue (haarC N M) (transfert β) id a + traceTordue (haarC N M) (transfert β) centre a) / 2 = Yf β N M a := by
    haveI : NeZero a := ⟨h0.ne'⟩
    haveI hs := sides_pos hN hM h0
    haveI hs' : ∀ i, NeZero ((Fin.cons a (cotes N M) : Fin 4 → ℕ) i) := hs
    have e0 : boxZ β N false M a = traceTordue (haarC N M) (transfert β) id a := by
      unfold boxZ; rw [dif_pos ⟨hN,hM,h0⟩, hK, hμ]
      have h1 := Zt_trace (L := cotes N M) hw negOne_comm negOne_sq (a := a) (κ := flux false) (s := fun _ => false) (m := fluxC)
        (by decide) (fun i j => rfl)
      have h2 : torsion (L := cotes N M) negOne (fun _ => false) = id := funext fun X => torsion_nulle negOne X
      rw [h2] at h1; exact h1
    have e1 : boxZ β N true M a = traceTordue (haarC N M) (transfert β) centre a := by
      unfold boxZ; rw [dif_pos ⟨hN,hM,h0⟩, hK, hμ, hJ]
      exact Zt_trace (L := cotes N M) hw negOne_comm negOne_sq (a := a) (κ := flux true) (s := ![true, false, false]) (m := fluxC)
        (by decide) (by decide)
    unfold Yf; rw [e0, e1]
  exact operateur (haarC N M) (K := transfert β) (J := centre)
    (by rw [hK]; exact noyau_continu hw.cont negOne fluxC)
    (by rw [hK]; exact noyau_sym hw negOne fluxC)
    (transfert_pos β)
    (by rw [hJ]; exact torsion_continue negOne _)
    (by rw [hJ, hμ]; exact torsion_mesure negOne _)
    (by rw [hJ]; exact torsion_involutive negOne_sq _)
    (by rw [hJ, hK]; exact noyau_torsion (wt β) negOne_comm _ fluxC)
    hlam (Real.exp_pos _) (Real.exp_lt_one_iff.mpr (neg_lt_zero.mpr hg)) hx hs htr
end concret
end YM.Copies

#print axioms YM.Copies.gapOp_of_gapAt
