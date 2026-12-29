import YM.Copies.Integrales
import YM.Vac.Shelter
import YM.SectorNext.VACUUM_NORMALIZATION.Covered

/-!
# NEW FILE. The densities at level 0 satisfy the contract

`contrat` : for every density of the class `LevelZero`, at a large coupling `x` and on a torus of side `b` at most a power of
`log x`, the masses of the three sectors are given by the integrals of `Contrat.lean`, up to factors close to one and to a
term `exp (V - c mon² / 2)` for the fields with a large plaquette.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology

/-! ### Growth -/

lemma mon_ge (x : ℝ) : 1 ≤ mon x := Real.one_le_exp (sq_nonneg _)

lemma croissance (A : ℕ) : ∀ᶠ x : ℝ in atTop,
    (Real.log x)^(4*A) * mon x^4 * (Real.sqrt x)⁻¹ ≤ Real.exp (-(Real.log x)/4) := by
  have h1 : (fun u : ℝ => (4*A:ℝ)*u + 4*u^2) =o[atTop] Real.exp := by
    have a1 := (Real.isLittleO_pow_exp_atTop (n := 1)).const_mul_left (4*A:ℝ)
    have a2 := (Real.isLittleO_pow_exp_atTop (n := 2)).const_mul_left (4:ℝ)
    simpa using a1.add a2
  have h2 := h1.bound (c := 1/4) (by norm_num)
  have h3 := (Real.tendsto_log_atTop.comp Real.tendsto_log_atTop).eventually h2
  filter_upwards [h3, eventually_gt_atTop 0, Real.tendsto_log_atTop.eventually_ge_atTop 1] with x h hx hL
  have hL0 : 0 < Real.log x := by linarith
  have e1 : (Real.log x)^(4*A) = Real.exp ((4*A:ℝ) * Real.log (Real.log x)) := by
    have := Real.exp_nat_mul (Real.log (Real.log x)) (4*A)
    rw [Real.exp_log hL0] at this
    rw [← this]; push_cast; rfl
  have e2 : mon x^4 = Real.exp (4*(Real.log (Real.log x))^2) := by
    unfold mon; rw [← Real.exp_nat_mul]; norm_num
  have e3 : (Real.sqrt x)⁻¹ = Real.exp (-(Real.log x/2)) := by
    rw [Real.exp_neg, Real.exp_half, Real.exp_log hx]
  rw [e1, e2, e3, ← Real.exp_add, ← Real.exp_add]
  apply Real.exp_le_exp.mpr
  simp only [comp_apply, Real.norm_eq_abs, Real.exp_log hL0, abs_of_pos hL0] at h
  have := le_abs_self ((4*A:ℝ)*Real.log (Real.log x) + 4*(Real.log (Real.log x))^2)
  linarith

section densite
variable {n : Side} {R : Rep (groupe Om) n} {σ C Λ δ w : ℝ}

lemma card_signed : (Fintype.card Signed : ℝ) = 384 := by
  let e : Signed ≃ Equiv.Perm Axis × (Axis → Bool) :=
    { toFun b := (b.perm,b.flip), invFun a := ⟨a.1,a.2⟩, left_inv _ := rfl, right_inv _ := rfl }
  have : Fintype.card Signed = 384 := by
    rw [Fintype.card_congr e, Fintype.card_prod, Fintype.card_perm, Fintype.card_fun, Fintype.card_fin, Fintype.card_bool]; rfl
  rw [this]; norm_num

lemma chord_pull (U : Config (groupe Om) n) (s : Signed) (f : Face (Per n)) :
    (groupe Om).chord (faceValue (pull s 0 U) f) = (groupe Om).chord (faceValue U (Face.send s 0 f)) :=
  Face.send_price U f s 0 (groupe Om).chord (groupe Om).chord_inv fun k g => (groupe Om).chord_conj g k

lemma calme_pull {ρ : ℝ} {U : Config (groupe Om) n} (h : U ∈ Calme n ρ) (s : Signed) : pull s 0 U ∈ Calme n ρ := by
  intro f; rw [chord_pull]; exact h _

/-- The base terms on a healthy field. -/
lemma base_calme {U : Config (groupe Om) n} (h : U ∈ Calme n R.p.threshold) :
    ∑ f, R.path.baseTerm R.clip R.p U f = R.clip.direct * energy U + (1/2) * ∑ f, ‖R.path.ell U f‖^2 := by
  unfold energy
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun f _ => ?_
  have hk : PathData.kept R.clip R.p.threshold f.1 U := by
    intro p
    refine (h p).trans (le_mul_of_one_le_right R.p.threshold_pos.le (Real.one_le_exp ?_))
    exact div_nonneg (Nat.cast_nonneg _) R.clip.radius_pos.le
  unfold PathData.baseTerm PathData.clipped
  rw [if_pos (h f), if_pos hk, Gauge.chord_price]; ring

/-- The exponent on a healthy field. -/
lemma exposant_calme (h : R.Lawful σ C Λ δ w) (hb : 0 ≤ R.beta) {U : Config (groupe Om) n} (hU : U ∈ Calme n R.p.threshold) :
    |R.exponent U - (R.v * Fintype.card (Site n) - R.beta * quad R.clip.direct R.path U)| ≤
      Fintype.card (Site n) * R.exCost C Λ δ := by
  let P : Signed → ℝ := fun s => R.path.principal R.clip R.p R.beta (pull s 0 U)
  let B : Signed → ℝ := fun s => R.beta * ∑ f, R.path.baseTerm R.clip R.p (pull s 0 U) f
  have h1 (s : Signed) : |P s - B s| ≤ Fintype.card (Site n) * PathData.loopsPrice R.p R.beta C Λ :=
    R.path.volume_price R.clip R.p R.beta hb (pull s 0 U) h.paths
  have h2 : (384:ℝ)⁻¹ * ∑ s, B s = R.beta * quad R.clip.direct R.path U := by
    unfold B quad
    simp only [base_calme (calme_pull hU _), energy_pull]
    rw [← Finset.mul_sum, Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, card_signed, ← Finset.mul_sum]
    ring
  have h3 : R.path.inChannels R.clip R.p R.beta U = (384:ℝ)⁻¹ * ∑ s, P s := by
    unfold PathData.inChannels; rw [card_signed]
  have h4 : |(384:ℝ)⁻¹ * ∑ s, P s - (384:ℝ)⁻¹ * ∑ s, B s| ≤ Fintype.card (Site n) * PathData.loopsPrice R.p R.beta C Λ := by
    rw [← mul_sub, ← Finset.sum_sub_distrib, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 384⁻¹)]
    have h5 : |∑ s, (P s - B s)| ≤ 384 * (Fintype.card (Site n) * PathData.loopsPrice R.p R.beta C Λ) := by
      refine (Finset.abs_sum_le_sum_abs _ _).trans ((Finset.sum_le_sum fun s _ => h1 s).trans_eq ?_)
      rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, card_signed]
    calc _ ≤ (384:ℝ)⁻¹ * (384 * (Fintype.card (Site n) * PathData.loopsPrice R.p R.beta C Λ)) :=
          mul_le_mul_of_nonneg_left h5 (by norm_num)
      _ = _ := by ring
  have h6 := volumeE R.activities h.labels U
  rw [h2] at h4
  unfold Rep.exponent Rep.exCost
  rw [h3]
  have h7 := abs_le.mp h4
  have h8 := abs_le.mp h6
  rw [abs_le]; constructor <;> linarith [h7.1, h7.2, h8.1, h8.2]

/-- The exponent on a field with a large plaquette. -/
lemma exposant_hors (h : R.Lawful σ C Λ δ w) (hb : 0 ≤ R.beta) {U : Config (groupe Om) n} (hU : U ∉ Calme n R.p.threshold) :
    R.exponent U ≤ R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ -
      R.beta * (R.clip.linear * R.p.threshold^2) := by
  have ht := R.p.threshold_pos
  unfold Calme at hU
  simp only [mem_setOf_eq, not_forall, not_le] at hU
  obtain ⟨p,hp⟩ := hU
  have h1 (s : Signed) : R.beta * (R.clip.linear * R.p.threshold^2) - Fintype.card (Site n) * PathData.loopsPrice R.p R.beta C Λ ≤
      R.path.principal R.clip R.p R.beta (pull s 0 U) := by
    obtain ⟨f,hf⟩ := (Finite.injective_iff_surjective.mp (Face.injective_send s (0 : Site n))) p
    have hc : R.p.threshold < (groupe Om).chord (faceValue (pull s 0 U) f) := by rw [chord_pull, hf]; exact hp
    have h2 : R.clip.linear * R.p.threshold^2 ≤ R.path.baseTerm R.clip R.p (pull s 0 U) f := by
      have h3 : R.clip.linear * R.p.threshold^2 ≤ PathData.clipped R.clip R.p.threshold ((groupe Om).chord (faceValue (pull s 0 U) f)) := by
        unfold PathData.clipped
        rw [if_neg hc.not_ge]
        have := mul_le_mul_of_nonneg_left hc.le (mul_nonneg R.clip.tail_pos.le ht.le)
        nlinarith
      unfold PathData.baseTerm
      refine h3.trans (le_add_of_nonneg_right ?_)
      split
      · positivity
      · exact le_rfl
    have h4 := h2.trans (Finset.single_le_sum (fun g _ => R.path.base_nonneg R.clip R.p (pull s 0 U) g) (Finset.mem_univ f))
    have h5 := (abs_le.mp (R.path.volume_price R.clip R.p R.beta hb (pull s 0 U) h.paths)).1
    have h6 := mul_le_mul_of_nonneg_left h4 hb
    linarith
  have h7 : R.beta * (R.clip.linear * R.p.threshold^2) - Fintype.card (Site n) * PathData.loopsPrice R.p R.beta C Λ ≤
      R.path.inChannels R.clip R.p R.beta U := by
    unfold PathData.inChannels
    rw [card_signed]
    have h8 := Finset.sum_le_sum fun s (_ : s ∈ (Finset.univ : Finset Signed)) => h1 s
    rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, card_signed] at h8
    calc _ = (384:ℝ)⁻¹ * (384 * (R.beta * (R.clip.linear * R.p.threshold^2) - Fintype.card (Site n) * PathData.loopsPrice R.p R.beta C Λ)) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left h8 (by norm_num)
  have h9 := (abs_le.mp (volumeE R.activities h.labels U)).1
  unfold Rep.exponent Rep.exCost
  linarith

/-- The density below. -/
lemma dens_min (h : R.Lawful σ C Λ δ w) (hb : 0 ≤ R.beta) (hpos : ∀ U, 0 ≤ R.eval U) (U : Config (groupe Om) n) :
    Real.exp (R.v * Fintype.card (Site n) - Fintype.card (Site n) * R.exCost C Λ δ) *
      densQ R.beta R.clip.direct R.p.threshold R.path n U ≤ R.eval U := by
  unfold densQ
  by_cases hU : U ∈ Calme n R.p.threshold
  · rw [indicator_of_mem hU, ← Real.exp_add]
    have hf : flags R.p.threshold U = ∅ := by
      rw [Finset.eq_empty_iff_forall_notMem]; intro i hi
      obtain ⟨p,-,hp⟩ := (flags_spec ..).mp hi
      exact hp.not_ge (hU p)
    unfold Rep.eval
    rw [Activities.gas_one _ _ hf, mul_one]
    apply Real.exp_le_exp.mpr
    have := (abs_le.mp (exposant_calme h hb hU)).1
    linarith
  · rw [indicator_of_notMem hU, mul_zero]; exact hpos U

/-- The density above. -/
lemma dens_max (h : R.Lawful σ C Λ δ w) (hw : w ≤ 1) (hb : 0 ≤ R.beta) (U : Config (groupe Om) n) :
    R.eval U ≤ Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ) *
      densQ R.beta R.clip.direct R.p.threshold R.path n U +
      Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ - R.beta * (R.clip.linear * R.p.threshold^2)) := by
  have hg : R.eval U ≤ Real.exp (R.exponent U) := by
    have h1 := (abs_le.mp (YM.SectorNext.Vacuum.gas_le_one R.activities hw h.labels U)).2
    unfold Rep.eval
    exact mul_le_of_le_one_right (Real.exp_pos _).le h1
  refine hg.trans ?_
  unfold densQ
  by_cases hU : U ∈ Calme n R.p.threshold
  · rw [indicator_of_mem hU, ← Real.exp_add]
    refine le_add_of_le_of_nonneg (Real.exp_le_exp.mpr ?_) (Real.exp_pos _).le
    have := (abs_le.mp (exposant_calme h hb hU)).2
    linarith
  · rw [indicator_of_notMem hU, mul_zero, zero_add]
    exact Real.exp_le_exp.mpr (exposant_hors h hb hU)

lemma dens_integrable (h : R.Lawful σ C Λ δ w) : Integrable R.eval (prior (groupe Om) n) := (R.envelope h).integrable _

lemma total_max (h : R.Lawful σ C Λ δ w) (hw : w ≤ 1) (hb : 0 ≤ R.beta) :
    ∫ U, R.eval U ∂prior (groupe Om) n ≤ Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ) := by
  have h1 (U : Config (groupe Om) n) : R.eval U ≤ Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ) := by
    have h2 := (abs_le.mp (YM.SectorNext.Vacuum.gas_le_one R.activities hw h.labels U)).2
    have h3 : R.exponent U ≤ R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ := R.exponent_hi h hb U
    unfold Rep.eval
    exact (mul_le_of_le_one_right (Real.exp_pos _).le h2).trans (Real.exp_le_exp.mpr h3)
  have h4 := integral_mono (dens_integrable h) (integrable_const _) h1
  simpa using h4

variable {r : ℕ} [NeZero r] {K : Type} [Fintype K] {t : ZMod 9} (Fe : Feuilles r K t)

lemma sector_meas (s : Bool) (t : ZMod 9) : MeasurableSet (Sector n (holo s t)) := sec_meas (fibers Om) _

include Fe in
/-- The mass of a sector below. -/
theorem masse_min (h : R.Lawful σ C Λ δ w) (hb : 0 ≤ R.beta) (hpos : ∀ U, 0 ≤ R.eval U) (hn : 2 ≤ n.val) (s : Bool) :
    Real.exp (R.v * Fintype.card (Site n) - Fintype.card (Site n) * R.exCost C Λ δ) *
      (facteur n * integrale (R.beta/81) R.clip.direct R.path.row s (big n.val r) R.p.threshold ^ Fintype.card K) ≤ massOf R (holo s t) := by
  have hr := Sommable.of_bounds h.paths
  have hc := R.clip.quadratic_pos.le
  have h1 := secteur_min (R := R.path) Fe hr hn s hb hc R.p.threshold_pos.le
  have h2 := densQ_int (n := n) (R := R.path) hr hb hc R.p.threshold
  refine (mul_le_mul_of_nonneg_left h1 (Real.exp_pos _).le).trans ?_
  unfold massOf
  rw [← integral_const_mul]
  exact setIntegral_mono (h2.const_mul _).integrableOn (dens_integrable h).integrableOn fun U => dens_min h hb hpos U

include Fe in
/-- The mass of a sector above. -/
theorem masse_max (h : R.Lawful σ C Λ δ w) (hw : w ≤ 1) (hb : 0 ≤ R.beta) (hn : 2 ≤ n.val) (s : Bool) :
    massOf R (holo s t) ≤ Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ) *
      (facteur n * integrale (R.beta/81) R.clip.direct R.path.row s (big n.val r) (9*R.p.threshold) ^ Fintype.card K) +
      Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ - R.beta * (R.clip.linear * R.p.threshold^2)) := by
  have hr := Sommable.of_bounds h.paths
  have hc := R.clip.quadratic_pos.le
  have h1 := secteur_max (R := R.path) Fe hr hn s hb hc R.p.threshold_pos.le
  have h2 := densQ_int (n := n) (R := R.path) hr hb hc R.p.threshold
  let E := Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ - R.beta * (R.clip.linear * R.p.threshold^2))
  have hE : 0 ≤ E := (Real.exp_pos _).le
  have h3 : ∫ U in Sector n (holo s t), E ∂prior (groupe Om) n ≤ E := by
    rw [setIntegral_const, smul_eq_mul]
    exact mul_le_of_le_one_left hE measureReal_le_one
  unfold massOf
  let D := Real.exp (R.v * Fintype.card (Site n) + Fintype.card (Site n) * R.exCost C Λ δ)
  have i1 : Integrable (fun U => D * densQ R.beta R.clip.direct R.p.threshold R.path n U) ((prior (groupe Om) n).restrict (Sector n (holo s t))) :=
    (h2.const_mul D).integrableOn
  have i2 : Integrable (fun _ : Config (groupe Om) n => E) ((prior (groupe Om) n).restrict (Sector n (holo s t))) := integrable_const _
  have h4 : ∫ U in Sector n (holo s t), R.eval U ∂prior (groupe Om) n ≤
      ∫ U in Sector n (holo s t), (D * densQ R.beta R.clip.direct R.p.threshold R.path n U + E) ∂prior (groupe Om) n :=
    integral_mono (dens_integrable h).integrableOn (i1.add i2) fun U => dens_max h hw hb U
  rw [integral_add i1 i2, integral_const_mul] at h4
  exact h4.trans (add_le_add (mul_le_mul_of_nonneg_left h1 (Real.exp_pos _).le) h3)
end densite

/-! ### The error of the exponent is small -/

lemma petit {st : Stage} {θ x C : ℝ} {A : ℕ} {b : Side} {R : Rep (groupe Om) b} (hR : LevelZero st θ x R) (hθ' : θ ≤ 1/4)
    (hx : 1 ≤ x) (hC : (b.val : ℝ) ≤ C * (Real.log x)^A) (hA : (Real.log x)^(4*A) * mon x^4 * (Real.sqrt x)⁻¹ ≤ Real.exp (-(Real.log x)/4)) :
    (Fintype.card (Site b) : ℝ) * R.exCost st.paths (2 * mon x ^ θ) ((Real.sqrt x)⁻¹ ^ ((11:ℝ)/5)) ≤
      C^4 * (3 + 2*st.paths) * Real.exp (-(Real.log x)/4) := by
  have hP := st.paths_pos
  have hm := mon_ge x
  have hx0 : 0 < x := by linarith
  set s := (Real.sqrt x)⁻¹ with hs
  have hsq : 1 ≤ Real.sqrt x := Real.one_le_sqrt.mpr hx
  have hs0 : 0 < s := inv_pos.mpr (by linarith)
  have hs1 : s ≤ 1 := inv_le_one_of_one_le₀ hsq
  have hxs : x * s^2 = 1 := by
    rw [hs, inv_pow, Real.sq_sqrt hx0.le]; exact mul_inv_cancel₀ hx0.ne'
  have hδ : s ^ ((11:ℝ)/5) ≤ s := by
    calc s ^ ((11:ℝ)/5) ≤ s ^ (1:ℝ) := Real.rpow_le_rpow_of_exponent_ge hs0 hs1 (by norm_num)
      _ = s := Real.rpow_one s
  have hθ : mon x ^ θ ≤ mon x := by
    calc mon x ^ θ ≤ mon x ^ (1:ℝ) := Real.rpow_le_rpow_of_exponent_le hm (by linarith)
      _ = mon x := Real.rpow_one _
  have hθ0 : 0 ≤ mon x ^ θ := Real.rpow_nonneg (by linarith) _
  have hb4 : (Fintype.card (Site b) : ℝ) = (b.val:ℝ)^4 := by rw [site_card]; push_cast; rfl
  have hex : R.exCost st.paths (2 * mon x ^ θ) (s ^ ((11:ℝ)/5)) ≤ (3 + 2*st.paths) * (mon x^4 * s) := by
    unfold Rep.exCost PathData.loopsPrice
    rw [hR.threshold, hR.beta]
    change s ^ ((11:ℝ)/5) + (x * (st.paths * (s * mon x)^3 + st.paths * (s * mon x)^4) + 2 * mon x ^ θ * (s * mon x)^2) ≤ _
    have e1 : x * (st.paths * (s * mon x)^3 + st.paths * (s * mon x)^4) = st.paths * (x*s^2) * (s * mon x^3 + s^2 * mon x^4) := by ring
    rw [e1, hxs, mul_one]
    have m1 : (1:ℝ) ≤ mon x^4 := one_le_pow₀ hm
    have m3 : mon x^3 ≤ mon x^4 := pow_le_pow_right₀ hm (by norm_num)
    have a1 : s ≤ mon x^4 * s := le_mul_of_one_le_left hs0.le m1
    have a2 : s * mon x^3 ≤ mon x^4 * s := by rw [mul_comm]; exact mul_le_mul_of_nonneg_right m3 hs0.le
    have a3 : s^2 * mon x^4 ≤ mon x^4 * s := by
      have : s^2 ≤ s := by nlinarith
      calc s^2 * mon x^4 ≤ s * mon x^4 := mul_le_mul_of_nonneg_right this (by positivity)
        _ = _ := mul_comm _ _
    have a4 : 2 * mon x ^ θ * (s * mon x)^2 ≤ 2 * (mon x^4 * s) := by
      have h1 : mon x ^ θ * (s * mon x)^2 ≤ mon x * (s * mon x)^2 := mul_le_mul_of_nonneg_right hθ (by positivity)
      have h2 : mon x * (s * mon x)^2 = s^2 * mon x^3 := by ring
      have h3 : s^2 * mon x^3 ≤ s^2 * mon x^4 := mul_le_mul_of_nonneg_left m3 (by positivity)
      linarith
    have a5 := mul_le_mul_of_nonneg_left (add_le_add a2 a3) hP.le
    linarith [hδ, a1, a4, a5]
  have hb0 : (0:ℝ) ≤ b.val := Nat.cast_nonneg _
  have hb5 : (b.val:ℝ)^4 ≤ C^4 * (Real.log x)^(4*A) := by
    calc (b.val:ℝ)^4 ≤ (C * (Real.log x)^A)^4 := pow_le_pow_left₀ hb0 hC 4
      _ = _ := by rw [mul_pow, ← pow_mul, mul_comm A 4]
  rw [hb4]
  have hpos : 0 ≤ (3 + 2*st.paths) * (mon x^4 * s) := by positivity
  calc (b.val:ℝ)^4 * R.exCost st.paths (2 * mon x ^ θ) (s ^ ((11:ℝ)/5)) ≤ (b.val:ℝ)^4 * ((3 + 2*st.paths) * (mon x^4 * s)) :=
        mul_le_mul_of_nonneg_left hex (by positivity)
    _ ≤ (C^4 * (Real.log x)^(4*A)) * ((3 + 2*st.paths) * (mon x^4 * s)) := mul_le_mul_of_nonneg_right hb5 hpos
    _ = C^4 * (3 + 2*st.paths) * ((Real.log x)^(4*A) * mon x^4 * s) := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left hA (by positivity)

/-- **The densities at level 0 satisfy the contract.** -/
theorem contrat : Contrat := by
  intro st θ C A hθ hθ' ε hε
  have hl := st.clip.tail_pos
  let e₀ := min (min (Real.log (1+ε)) ε) (min (st.clip.linear/2) (Real.log 2))
  have he₀ : 0 < e₀ := lt_min (lt_min (Real.log_pos (by linarith)) hε) (lt_min (by positivity) (Real.log_pos (by norm_num)))
  have lim : Tendsto (fun x : ℝ => C^4 * (3 + 2*st.paths) * Real.exp (-(Real.log x)/4)) atTop (𝓝 0) := by
    have h1 : Tendsto (fun x : ℝ => -(Real.log x)/4) atTop atBot :=
      (tendsto_neg_atTop_atBot.comp Real.tendsto_log_atTop).atBot_div_const (by norm_num)
    simpa using (Real.tendsto_exp_atBot.comp h1).const_mul (C^4 * (3 + 2*st.paths))
  have ev := (lim.eventually (gt_mem_nhds he₀)).and ((croissance A).and (eventually_ge_atTop 1))
  obtain ⟨x₂,hx₂⟩ := eventually_atTop.mp ev
  refine ⟨x₂, fun x hx b h4 _ hb R hR => ?_⟩
  obtain ⟨hlim,hcr,hx1⟩ := hx₂ x hx
  have hx0 : 0 < x := by linarith
  have hη := (petit hR hθ' hx1 hb hcr).trans hlim.le
  set η := (Fintype.card (Site b) : ℝ) * R.exCost st.paths (2 * mon x ^ θ) ((Real.sqrt x)⁻¹ ^ ((11:ℝ)/5)) with hηd
  have η1 : η ≤ Real.log (1+ε) := hη.trans ((min_le_left _ _).trans (min_le_left _ _))
  have η2 : η ≤ ε := hη.trans ((min_le_left _ _).trans (min_le_right _ _))
  have η3 : η ≤ st.clip.linear/2 := hη.trans ((min_le_right _ _).trans (min_le_left _ _))
  have η4 : η ≤ Real.log 2 := hη.trans ((min_le_right _ _).trans (min_le_right _ _))
  have hb0 : 0 ≤ R.beta := by rw [hR.beta]; exact hx0.le
  have hw : Real.exp (-(mon x ^ ((1:ℝ)/5))) ≤ 1 := Real.exp_le_one_iff.mpr (neg_nonpos.mpr (Real.rpow_nonneg (by linarith [mon_ge x]) _))
  have hn : 2 ≤ b.val := le_trans (by norm_num) (Nat.le_of_dvd b.property h4)
  have hgood := hR.good
  have hbt : R.beta * (R.clip.linear * R.p.threshold^2) = st.clip.linear * mon x^2 := by
    rw [hR.beta, hR.clip, hR.threshold, mul_pow, inv_pow, Real.sq_sqrt hx0.le]
    field_simp
  let V := R.v * Fintype.card (Site b)
  have hE : Real.exp (V + η - R.beta * (R.clip.linear * R.p.threshold^2)) ≤ Real.exp (V - st.clip.linear * mon x ^ 2 / 2) := by
    rw [hbt]
    apply Real.exp_le_exp.mpr
    have : (1:ℝ) ≤ mon x^2 := one_le_pow₀ (mon_ge x)
    nlinarith
  have hup : Real.exp (V + η) ≤ (1+ε) * Real.exp V := by
    rw [Real.exp_add, mul_comm]
    refine mul_le_mul_of_nonneg_right ?_ (Real.exp_pos _).le
    calc Real.exp η ≤ Real.exp (Real.log (1+ε)) := Real.exp_le_exp.mpr η1
      _ = 1 + ε := Real.exp_log (by linarith)
  have hlo : (1-ε) * Real.exp V ≤ Real.exp (V - η) := by
    rw [sub_eq_add_neg V η, Real.exp_add, mul_comm (Real.exp V)]
    refine mul_le_mul_of_nonneg_right ?_ (Real.exp_pos _).le
    have := Real.add_one_le_exp (-η)
    linarith
  have hI (β c ρ : ℝ) (s : Bool) (k : ℕ) [NeZero k] : 0 ≤ integrale β c R.path.row s (big b.val k) ρ := by
    unfold integrale; exact integral_nonneg fun U => (Real.exp_pos _).le
  have hf := facteur_nonneg (n := b)
  have hs : R.p.threshold = seuil x := hR.threshold
  refine ⟨?_, ?_, ?_, ?_⟩
  · refine (total_max hgood hw hb0).trans ?_
    change Real.exp (V + η) ≤ 2 * Real.exp V
    rw [Real.exp_add, mul_comm]
    refine mul_le_mul_of_nonneg_right ?_ (Real.exp_pos _).le
    calc Real.exp η ≤ Real.exp (Real.log 2) := Real.exp_le_exp.mpr η4
      _ = 2 := Real.exp_log (by norm_num)
  · have h1 := masse_min feuille9 hgood hb0 hR.nonneg hn false
    rw [hR.beta, hR.clip, hs, Fintype.card_unit, pow_one, ← holo_one] at h1
    refine le_trans ?_ h1
    change (1-ε) * (facteur b * Real.exp V * _) ≤ Real.exp (V - η) * _
    have h2 := mul_le_mul_of_nonneg_right hlo (mul_nonneg hf (hI (x/81) st.clip.direct (seuil x) false 9))
    calc _ = (1-ε) * Real.exp V * (facteur b * integrale (x/81) st.clip.direct R.path.row false (big b.val 9) (seuil x)) := by ring
      _ ≤ _ := h2
  · have h1 := masse_max feuille3 hgood hw hb0 hn false
    rw [← holo_two, Fintype.card_fin] at h1
    refine h1.trans (add_le_add ?_ hE)
    rw [hR.beta, hR.clip, hs]
    change Real.exp (V + η) * _ ≤ (1+ε) * (facteur b * Real.exp V * _)
    have h2 := mul_le_mul_of_nonneg_right hup (mul_nonneg hf (pow_nonneg (hI (x/81) st.clip.direct (9*seuil x) false 3) 3))
    calc _ ≤ _ := h2
      _ = _ := by ring
  · have h1 := masse_max feuille3 hgood hw hb0 hn true
    rw [← holo_three, Fintype.card_fin] at h1
    refine h1.trans (add_le_add ?_ hE)
    rw [hR.beta, hR.clip, hs]
    change Real.exp (V + η) * _ ≤ (1+ε) * (facteur b * Real.exp V * _)
    have h2 := mul_le_mul_of_nonneg_right hup (mul_nonneg hf (pow_nonneg (hI (x/81) st.clip.direct (9*seuil x) true 3) 3))
    calc _ ≤ _ := h2
      _ = _ := by ring
end YM.Copies

#print axioms YM.Copies.contrat
