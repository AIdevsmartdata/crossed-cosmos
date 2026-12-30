import YM.Copies.Plat
import YM.Vac.Shelter
import YM.RG.Push

/-!
# NEW FILE. How much mass leaves a sector in one blocking step

`leak` is the probability that the noise of one link leaves the kernel of `π`. One step of the
renormalization takes at most `(number of coarse links) * leak` of the total mass out of a sector.
If the price is at least one outside the kernel, `leak` is at most a power of the coupling times `exp (-β)`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology Classical

variable {G : Gauge} {Q : Type*} [Group Q] {π : G.El →* Q} {c f : Side} (S : StepData c f)

/-- The probability that the noise of one link is outside the kernel. -/
def leak (β : ℝ) (π : G.El →* Q) : ℝ :=
  ∫ u : G.El, (if π u = 1 then 0 else 1) * ((S.penaltyZ β G)⁻¹ * S.penaltyWeight β u) ∂G.probHaar

lemma one_link (β : ℝ) (v : G.El) :
    ∫ u : G.El, (S.penaltyZ β G)⁻¹ * S.penaltyWeight β (u * v⁻¹) ∂G.probHaar = 1 := by
  have h := (measurePreserving_mul_right G.probHaar v⁻¹).integral_comp
    ((Homeomorph.mulRight v⁻¹).measurableEmbedding) (S.penaltyWeight β)
  rw [integral_const_mul, h, ← StepData.penaltyZ, inv_mul_cancel₀ (S.penaltyZ_pos β).ne']

lemma one_link_out (β : ℝ) (v : G.El) :
    ∫ u : G.El, (if π (u * v⁻¹) = 1 then 0 else 1) * ((S.penaltyZ β G)⁻¹ * S.penaltyWeight β (u * v⁻¹)) ∂G.probHaar =
      leak S β π := by
  have h := (measurePreserving_mul_right G.probHaar v⁻¹).integral_comp
    ((Homeomorph.mulRight v⁻¹).measurableEmbedding)
    (fun u => (if π u = 1 then (0:ℝ) else 1) * ((S.penaltyZ β G)⁻¹ * S.penaltyWeight β u))
  exact h

lemma leak_nonneg (β : ℝ) : 0 ≤ leak S β π := by
  apply integral_nonneg; intro u
  have := S.penaltyZ_pos (G := G) β
  have hw : 0 < S.penaltyWeight β u := Real.exp_pos _
  change 0 ≤ (if π u = 1 then (0:ℝ) else 1) * ((S.penaltyZ β G)⁻¹ * S.penaltyWeight β u)
  split <;> positivity

lemma noise_nonneg (β : ℝ) (Y V : Config G c) : 0 ≤ S.noise β Y V :=
  Finset.prod_nonneg fun _ _ => mul_nonneg (inv_pos.2 (S.penaltyZ_pos _)).le (Real.exp_pos _).le

/-- `A` contains every field whose image agrees with the image of `Y`. -/
lemma noise_out (β : ℝ) (Y : Config G c) {A : Set (Config G c)} (hA : MeasurableSet A)
    (hπ : MeasurableSet {u : G.El | π u = 1})
    (h : ∀ V : Config G c, (∀ e, π (V e) = π (Y e)) → V ∈ A) :
    ∫ V in Aᶜ, S.noise β Y V ∂prior G c ≤ Fintype.card (Edge (Site c)) * leak S β π := by
  let g (e b : Edge (Site c)) (u : G.El) : ℝ :=
    (if b = e then (if π (u * (Y b)⁻¹) = 1 then 0 else 1) else 1) * ((S.penaltyZ β G)⁻¹ * S.penaltyWeight β (u * (Y b)⁻¹))
  have hZ : 0 < (S.penaltyZ β G)⁻¹ := inv_pos.2 (S.penaltyZ_pos _)
  have hg0 (e b u) : 0 ≤ g e b u := by
    have hw : 0 < S.penaltyWeight β (u * (Y b)⁻¹) := Real.exp_pos _
    simp only [g]; split
    · split <;> positivity
    · positivity
  have hprod (e : Edge (Site c)) (V : Config G c) : ∏ b, g e b (V b) =
      (if π (V e * (Y e)⁻¹) = 1 then 0 else 1) * S.noise β Y V := by
    simp only [g, Finset.prod_mul_distrib, StepData.noise]
    rw [Finset.prod_ite_eq' Finset.univ e (fun b => if π (V b * (Y b)⁻¹) = 1 then (0:ℝ) else 1)]
    simp
  have hint (e : Edge (Site c)) : ∫ V, ∏ b, g e b (V b) ∂prior G c = leak S β π := by
    unfold prior
    rw [integral_fintype_prod_eq_prod (fun b u => g e b u)]
    rw [Finset.prod_eq_single e]
    · simp only [g, if_true]; exact one_link_out S β (Y e)
    · intro b _ hb
      simp only [g, if_neg hb, one_mul]; exact one_link S β (Y b)
    · intro h; exact absurd (Finset.mem_univ e) h
  have hmeas (e : Edge (Site c)) : MeasurableSet {V : Config G c | π (V e * (Y e)⁻¹) = 1} := by
    have hm : Measurable fun V : Config G c => V e * (Y e)⁻¹ := (measurable_pi_apply e).mul_const _
    exact hm hπ
  have hI (e : Edge (Site c)) : Integrable (fun V : Config G c => ∏ b, g e b (V b)) (prior G c) := by
    simp_rw [hprod e]
    have : (fun V : Config G c => (if π (V e * (Y e)⁻¹) = 1 then (0:ℝ) else 1) * S.noise β Y V) =
        ({V : Config G c | π (V e * (Y e)⁻¹) = 1}ᶜ).indicator (S.noise β Y) := by
      funext V
      by_cases hv : π (V e * (Y e)⁻¹) = 1
      · rw [if_pos hv, zero_mul, indicator_of_notMem]; simpa using hv
      · rw [if_neg hv, one_mul, indicator_of_mem]; simpa using hv
    rw [this]; exact (S.noise_integrable β Y).indicator (hmeas e).compl
  rw [← integral_indicator hA.compl]
  calc
    _ ≤ ∫ V, ∑ e, ∏ b, g e b (V b) ∂prior G c := by
      refine integral_mono ((S.noise_integrable β Y).indicator hA.compl) (integrable_finsetSum _ fun e _ => hI e) fun V => ?_
      have hs : ∀ e ∈ Finset.univ, 0 ≤ ∏ b, g e b (V b) := fun e _ => Finset.prod_nonneg fun b _ => hg0 e b _
      by_cases hV : V ∈ A
      · rw [indicator_of_notMem (by simpa using hV)]; exact Finset.sum_nonneg hs
      · rw [indicator_of_mem (by simpa using hV)]
        have : ∃ e, π (V e) ≠ π (Y e) := by
          by_contra hn; push Not at hn; exact hV (h V hn)
        obtain ⟨e,he⟩ := this
        have h1 : ¬ π (V e * (Y e)⁻¹) = 1 := by rw [map_mul, map_inv, mul_inv_eq_one]; exact he
        calc
          S.noise β Y V = ∏ b, g e b (V b) := by rw [hprod, if_neg h1, one_mul]
          _ ≤ _ := Finset.single_le_sum hs (Finset.mem_univ e)
    _ = ∑ e : Edge (Site c), leak S β π := by
      rw [integral_finsetSum _ fun e _ => hI e]; exact Finset.sum_congr rfl fun e _ => hint e
    _ = _ := by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]

variable {F : Set G.El}

lemma density_out (hF : Detects π F) (hb : S.patch.Branches S.kernel G) (β : ℝ)
    (hπ : MeasurableSet {u : G.El | π u = 1}) {T : Set (Axis → Q)} (hT : MeasurableSet (Sec π c T))
    {U : Config G f} (hU : U ∈ Sec π f T) :
    ∫ V in (Sec π c T)ᶜ, S.density β U V ∂prior G c ≤ Fintype.card (Edge (Site c)) * leak S β π := by
  unfold StepData.density
  rw [integral_finsetSum _ fun t _ => ((S.noise_integrable β _).const_mul _).integrableOn]
  simp_rw [integral_const_mul]
  calc
    _ ≤ ∑ t, S.likelihood U t * (Fintype.card (Edge (Site c)) * leak S β π) :=
      Finset.sum_le_sum fun t _ => mul_le_mul_of_nonneg_left
        (noise_out S β _ hT hπ fun V hV => kept S hF hb hU t hV) (S.likelihood_pos U t)
    _ = _ := by rw [← Finset.sum_mul, S.chosen hb, one_mul]

/-- **One step.** The mass of a sector decreases by at most `links * leak * total mass`. -/
theorem one_step (hF : Detects π F) (hb : S.patch.Branches S.kernel G) (β : ℝ)
    (hπ : MeasurableSet {u : G.El | π u = 1}) {T : Set (Axis → Q)} (hT : MeasurableSet (Sec π c T))
    (hT' : MeasurableSet (Sec π f T)) {φ : Config G f → ℝ} (h0 : ∀ U, 0 ≤ φ U) (hφ : Integrable φ (prior G f)) :
    ∫ U in Sec π f T, φ U ∂prior G f ≤ (∫ V in Sec π c T, S.push β φ V ∂prior G c) +
      Fintype.card (Edge (Site c)) * leak S β π * ∫ U, φ U ∂prior G f := by
  have hk := S.isKernel hb β
  let A := Sec π c T
  let a (U : Config G f) : ℝ := ∫ V in A, S.density β U V ∂prior G c
  have hsplit (U : Config G f) : a U + ∫ V in Aᶜ, S.density β U V ∂prior G c = 1 := by
    rw [integral_add_compl hT (S.density_integrable β U)]; exact S.density_total hb β U
  have ha0 (U : Config G f) : 0 ≤ a U := setIntegral_nonneg hT fun V _ => S.density_positive β U V
  have ha1 (U : Config G f) (hU : U ∈ Sec π f T) : 1 ≤ a U + Fintype.card (Edge (Site c)) * leak S β π := by
    have := density_out S hF hb β hπ hT hU
    linarith [hsplit U]
  have hprod : Integrable (fun p : Config G f × Config G c => S.density β p.1 p.2 • φ p.1)
      ((prior G f).prod ((prior G c).restrict A)) := by
    refine (StepData.push_integrand hk φ hφ).mono_measure ?_
    exact Measure.prod_mono le_rfl Measure.restrict_le_self
  have hswap : ∫ V in A, S.push β φ V ∂prior G c = ∫ U, a U * φ U ∂prior G f := by
    unfold StepData.push
    rw [← integral_integral_swap (μ := prior G f) (ν := (prior G c).restrict A)
      (f := fun x V => S.density β x V • φ x) hprod]
    refine integral_congr_ae (Eventually.of_forall fun U => ?_)
    change ∫ V in A, S.density β U V • φ U ∂prior G c = _
    rw [integral_smul_const]; rfl
  have hint : Integrable (fun U => a U * φ U) (prior G f) := by
    have := hprod.integral_prod_left
    refine this.congr (Eventually.of_forall fun U => ?_)
    change ∫ V in A, S.density β U V • φ U ∂prior G c = _
    rw [integral_smul_const]; rfl
  let δ := Fintype.card (Edge (Site c)) * leak S β π
  have hδ : 0 ≤ δ := mul_nonneg (Nat.cast_nonneg _) (leak_nonneg S β)
  rw [hswap, ← integral_const_mul, ← integral_add hint (hφ.const_mul _), ← integral_indicator hT']
  refine integral_mono (hφ.indicator hT') (hint.add (hφ.const_mul _)) fun U => ?_
  change (Sec π f T).indicator φ U ≤ a U * φ U + δ * φ U
  by_cases hU : U ∈ Sec π f T
  · rw [indicator_of_mem hU, ← add_mul]
    exact le_mul_of_one_le_left (h0 U) (ha1 U hU)
  · rw [indicator_of_notMem hU]
    exact add_nonneg (mul_nonneg (ha0 U) (h0 U)) (mul_nonneg hδ (h0 U))

/-- Size of the leak. -/
theorem leak_le (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u) (hπ : MeasurableSet {u : G.El | π u = 1})
    (hpen : S.kernel.penalty = 1) {β : ℝ} (hβ : 1 ≤ β) :
    leak S β π ≤ ((((Real.sqrt β)⁻¹/4)^(Module.finrank ℝ G.Mat)) * Real.exp (-1))⁻¹ * Real.exp (-β) := by
  let r := (Real.sqrt β)⁻¹
  have hβ0 : 0 < β := by linarith
  have hr : 0 < r := inv_pos.mpr (Real.sqrt_pos.mpr hβ0)
  have hr1 : r ≤ 1 := inv_le_one_of_one_le₀ (Real.one_le_sqrt.mpr hβ)
  have hr2 : β * r^2 = 1 := by
    change β * ((Real.sqrt β)⁻¹)^2 = 1
    rw [inv_pow, Real.sq_sqrt hβ0.le]; exact mul_inv_cancel₀ hβ0.ne'
  have hw (u : G.El) : S.penaltyWeight β u = Real.exp (-β * G.price u) := by
    unfold StepData.penaltyWeight; rw [hpen, mul_one]
  have hi : Integrable (S.penaltyWeight (G := G) β) G.probHaar :=
    (S.penaltyWeight_cont β).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hlow : ((r/4)^(Module.finrank ℝ G.Mat)) * Real.exp (-1) ≤ S.penaltyZ β G := by
    calc
      _ ≤ G.probHaar.real (G.shell r) * Real.exp (-1) := mul_le_mul_of_nonneg_right (G.shell_ge r hr hr1) (Real.exp_pos _).le
      _ = ∫ u in G.shell r, Real.exp (-1) ∂G.probHaar := by rw [setIntegral_const, smul_eq_mul]
      _ ≤ ∫ u in G.shell r, S.penaltyWeight β u ∂G.probHaar := by
        refine setIntegral_mono_on (integrable_const _).integrableOn hi.integrableOn (G.shell_meas r) fun u hu => ?_
        rw [hw]; apply Real.exp_le_exp.mpr
        have h1 := G.chord_price u
        have h2 : (G.chord u)^2 ≤ r^2 := pow_le_pow_left₀ (G.chord_nonneg _) hu 2
        nlinarith
      _ ≤ _ := setIntegral_le_integral hi (Eventually.of_forall fun u => (Real.exp_pos _).le)
  have hpos : 0 < ((r/4)^(Module.finrank ℝ G.Mat)) * Real.exp (-1) := by positivity
  have hZ := S.penaltyZ_pos (G := G) β
  have hbound (u : G.El) : (if π u = 1 then (0:ℝ) else 1) * ((S.penaltyZ β G)⁻¹ * S.penaltyWeight β u) ≤
      (S.penaltyZ β G)⁻¹ * Real.exp (-β) := by
    by_cases hu : π u = 1
    · rw [if_pos hu, zero_mul]; positivity
    · rw [if_neg hu, one_mul, hw]
      refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr ?_) (inv_pos.mpr hZ).le
      nlinarith [hp u hu]
  have hmeasI : Integrable (fun u : G.El => (if π u = 1 then (0:ℝ) else 1) * ((S.penaltyZ β G)⁻¹ * S.penaltyWeight β u)) G.probHaar := by
    have : (fun u : G.El => (if π u = 1 then (0:ℝ) else 1) * ((S.penaltyZ β G)⁻¹ * S.penaltyWeight β u)) =
        ({u : G.El | π u = 1}ᶜ).indicator (fun u => (S.penaltyZ β G)⁻¹ * S.penaltyWeight β u) := by
      funext u
      by_cases hv : π u = 1
      · rw [if_pos hv, zero_mul, indicator_of_notMem]; simpa using hv
      · rw [if_neg hv, one_mul, indicator_of_mem]; simpa using hv
    rw [this]; exact (hi.const_mul _).indicator hπ.compl
  calc
    leak S β π ≤ ∫ _u : G.El, (S.penaltyZ β G)⁻¹ * Real.exp (-β) ∂G.probHaar :=
      integral_mono hmeasI (integrable_const _) hbound
    _ = (S.penaltyZ β G)⁻¹ * Real.exp (-β) := by simp
    _ ≤ _ := mul_le_mul_of_nonneg_right (inv_anti₀ hpos hlow) (Real.exp_pos _).le
end YM.Copies
