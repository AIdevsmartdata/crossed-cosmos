import YM.Copies.Defaut
import YM.Copies.Fuite
import YM.RG.History

/-!
# NEW FILE. The probability of a sector is the same at every level of a history

For a selected history, the Wilson probability of a sector on the finest torus and the normalized mass of the
same sector under the effective density of level `m` differ by at most `M * period^4 * exp (- bar / 2) / 3^m`,
**uniformly in the number of levels** `N ≥ m` and for every period index. `M` depends only on the group.
Hypotheses on the group: a homomorphism `π` to a finite group whose kernel is the centralizer of a set `F`,
price at least one outside the kernel, and a slope at least `10 + 1/16`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology Classical

variable {G : Gauge} {Q : Type*} [Group Q] {π : G.El →* Q} {F : Set G.El}

section sets
variable {n : Side}

def Plat (π : G.El →* Q) (n : Side) : Set (Config G n) := {U | ∀ p : Face (Per n), π (faceValue U p) = 1}

lemma plat_meas (h1 : MeasurableSet {u : G.El | π u = 1}) : MeasurableSet (Plat π n) := by
  have : Plat π n = ⋂ p : Face (Per n), {U : Config G n | π (faceValue U p) = 1} := by
    ext U; simp [Plat]
  rw [this]
  exact MeasurableSet.iInter fun p => (show Continuous fun U : Config G n => faceValue U p from by
    unfold faceValue; fun_prop).measurable h1

lemma sec_meas [Finite Q] (hπ : ∀ q, MeasurableSet {u : G.El | π u = q}) (T : Set (Axis → Q)) :
    MeasurableSet (Sec π n T) := by
  have : Sec π n T = Plat π n ∩ ⋃ h ∈ T, ⋂ i : Axis,
      {U : Config G n | π (travel U 0 (List.replicate n.val (posDir i))) = h i} := by
    ext U
    constructor
    · rintro ⟨h1,h2⟩
      refine ⟨h1, mem_iUnion₂.mpr ⟨_, h2, mem_iInter.mpr fun i => rfl⟩⟩
    · rintro ⟨h1,h2⟩
      obtain ⟨h,hT,hh⟩ := mem_iUnion₂.mp h2
      refine ⟨h1, ?_⟩
      have : hol π U = h := funext fun i => mem_iInter.mp hh i
      rw [this]; exact hT
  rw [this]
  refine (plat_meas (hπ 1)).inter (MeasurableSet.biUnion T.toFinite.countable fun h _ => MeasurableSet.iInter fun i => ?_)
  exact (continuous_travel (List.replicate n.val (posDir i)) (0 : Site n)).measurable (hπ (h i))

lemma sec_disjoint (T : Set (Axis → Q)) : Disjoint (Sec π n T) (Sec π n Tᶜ) :=
  disjoint_left.mpr fun _ h h' => h'.2 h.2
lemma sec_union (T : Set (Axis → Q)) : Sec π n T ∪ Sec π n Tᶜ = Plat π n := by
  ext U; constructor
  · rintro (h|h) <;> exact h.1
  · intro h
    by_cases hT : hol π U ∈ T
    · exact Or.inl ⟨h,hT⟩
    · exact Or.inr ⟨h,hT⟩

/-- Probabilities under the Wilson law as integrals of the weight. -/
lemma law_real (β : ℝ) {A : Set (Config G n)} (hA : MeasurableSet A) :
    (law G n β).real A = (∫ U in A, bare β U ∂prior G n) / partition G n β := by
  have hi : Integrable (fun U : Config G n => bare β U / partition G n β) ((prior G n).restrict A) :=
    ((bare_integrable β).div_const _).integrableOn
  rw [measureReal_def, law, withDensity_apply _ hA]
  unfold weight
  rw [← ofReal_integral_eq_lintegral_ofReal hi
    (Eventually.of_forall fun U => (div_pos (bare_pos β U) (partition_pos β)).le), integral_div]
  exact ENNReal.toReal_ofReal (div_nonneg (integral_nonneg fun U => (bare_pos β U).le) (partition_pos β).le)
end sets

section chain
variable (H : History G)

/-- Number of links times leak: the part of the mass that can leave a sector at step `j`. -/
def loss (N p j : ℕ) (π : G.El →* Q) : ℝ :=
  Fintype.card (Edge (Site (H.S.side j p))) * leak (H.levels.clock.op j p) (H.β N p (j+1)) π

lemma eval_nonneg (h : H.Selected) (N p m : ℕ) (hm : m ≤ N) : ∀ U, 0 ≤ (H.rep N p m).eval U := by
  induction hm using Nat.decreasingInduction with
  | self => intro U; rw [(h.starts N p).2]; exact (bare_pos _ U).le
  | of_succ k hk ih =>
    intro V
    rw [(h.steps N p k hk).1]
    exact integral_nonneg fun U => smul_nonneg ((H.levels.clock.op k p).density_positive _ U V) (ih U)

lemma eval_int (h : H.Selected) (N p m : ℕ) (hm : m ≤ N) :
    Integrable (H.rep N p m).eval (prior G (H.S.side m p)) :=
  ((H.rep N p m).envelope (h.represents N p m hm).good).integrable _

lemma chain [Finite Q] (h : H.Selected) (hF : Detects π F) (hπ : ∀ q, MeasurableSet {u : G.El | π u = q})
    (T : Set (Axis → Q)) (N p m : ℕ) (hm : m ≤ N) :
    ∫ U in Sec π _ T, (H.rep N p N).eval U ∂prior G (H.S.side N p) ≤
      (∫ U in Sec π _ T, (H.rep N p m).eval U ∂prior G (H.S.side m p)) +
        (∑ j ∈ Finset.Ico m N, loss H N p j π) * partition G (H.S.side N p) (H.β N p N) := by
  induction hm using Nat.decreasingInduction with
  | self => simp
  | of_succ k hk ih =>
    have h1 := one_step (H.levels.clock.op k p) hF (H.levels.blocks k p).branches (H.β N p (k+1)) (hπ 1)
      (sec_meas hπ T) (sec_meas hπ T) (eval_nonneg H h N p (k+1) hk) (eval_int H h N p (k+1) hk)
    rw [H.partition_eq h N p (k+1) hk, ← (h.steps N p k hk).1] at h1
    rw [Finset.sum_eq_sum_Ico_succ_bot (Nat.lt_of_succ_le hk), add_mul]
    refine ih.trans ?_
    have h2 : ∫ U in Sec π _ T, (H.rep N p (k+1)).eval U ∂prior G (H.S.side (k+1) p) ≤
      (∫ U in Sec π _ T, (H.rep N p k).eval U ∂prior G (H.S.side k p)) +
        loss H N p k π * partition G (H.S.side N p) (H.β N p N) := h1
    linarith

/-- **The sector probabilities at the top and at level `m` of a history.** -/
theorem two_ends [Finite Q] (h : H.Selected) (hF : Detects π F) (hπ : ∀ q, MeasurableSet {u : G.El | π u = q})
    (T : Set (Axis → Q)) (N p m : ℕ) (hm : m ≤ N) :
    |(law G (H.S.side N p) (H.β N p N)).real (Sec π _ T) -
      (∫ U in Sec π _ T, (H.rep N p m).eval U ∂prior G (H.S.side m p)) / partition G (H.S.side N p) (H.β N p N)| ≤
    (law G (H.S.side N p) (H.β N p N)).real (Plat π _)ᶜ + ∑ j ∈ Finset.Ico m N, loss H N p j π := by
  let Z := partition G (H.S.side N p) (H.β N p N)
  have hZ : 0 < Z := partition_pos _
  let a (T : Set (Axis → Q)) := ∫ U in Sec π _ T, (H.rep N p N).eval U ∂prior G (H.S.side N p)
  let b (T : Set (Axis → Q)) := ∫ U in Sec π _ T, (H.rep N p m).eval U ∂prior G (H.S.side m p)
  let s := ∑ j ∈ Finset.Ico m N, loss H N p j π
  have hc (T : Set (Axis → Q)) : a T ≤ b T + s * Z := chain H h hF hπ T N p m hm
  have hlaw (A : Set (Config G (H.S.side N p))) (hA : MeasurableSet A) :
      (law G (H.S.side N p) (H.β N p N)).real A = (∫ U in A, (H.rep N p N).eval U ∂prior G _) / Z := by
    rw [law_real _ hA, (h.starts N p).2]
  have hsum : a T + a Tᶜ + ∫ U in (Plat π _)ᶜ, (H.rep N p N).eval U ∂prior G (H.S.side N p) = Z := by
    have h1 := eval_int H h N p N le_rfl
    simp only [a]
    rw [← setIntegral_union (sec_disjoint T) (sec_meas hπ _) h1.integrableOn h1.integrableOn, sec_union,
      integral_add_compl (plat_meas (hπ 1)) h1, H.partition_eq h N p N le_rfl]
  have hsum0 : b T + b Tᶜ ≤ Z := by
    have h1 := eval_int H h N p m hm
    have hz : Z = ∫ U, (H.rep N p m).eval U ∂prior G (H.S.side m p) := (H.partition_eq h N p m hm).symm
    simp only [b]
    rw [← setIntegral_union (sec_disjoint T) (sec_meas hπ _) h1.integrableOn h1.integrableOn, hz]
    exact setIntegral_le_integral h1 (Eventually.of_forall (eval_nonneg H h N p m hm))
  rw [hlaw _ (sec_meas hπ T), hlaw _ (plat_meas (hπ 1)).compl, ← sub_div, abs_div, abs_of_pos hZ, div_le_iff₀ hZ, add_mul,
    div_mul_cancel₀ _ hZ.ne']
  change |a T - b T| ≤ _ + s * Z
  have hd : 0 ≤ ∫ U in (Plat π _)ᶜ, (H.rep N p N).eval U ∂prior G (H.S.side N p) :=
    integral_nonneg fun U => eval_nonneg H h N p N le_rfl U
  rw [abs_le]
  constructor
  · linarith [hc T, hc Tᶜ]
  · linarith [hc T]
end chain

section numbers

lemma poly_exp (a : ℝ) (ha : 0 ≤ a) (n : ℕ) : ∃ M : ℝ, 0 < M ∧ ∀ β : ℝ, 1 ≤ β →
    (a * Real.sqrt β)^n * Real.exp (-β) ≤ M * Real.exp (-β/2) := by
  refine ⟨a^n * 2^n * (n.factorial : ℝ) + 1, by positivity, fun β hβ => ?_⟩
  have hβ0 : 0 ≤ β := by linarith
  have h1 : Real.sqrt β ≤ β := Real.sqrt_le_iff.mpr ⟨hβ0, by nlinarith⟩
  have h2 : (a * Real.sqrt β)^n ≤ (a*β)^n := pow_le_pow_left₀ (by positivity) (mul_le_mul_of_nonneg_left h1 ha) n
  have h3 := Real.pow_div_factorial_le_exp (β/2) (by positivity) n
  have hf : (0:ℝ) < n.factorial := by exact_mod_cast n.factorial_pos
  have h4 : β^n ≤ 2^n * n.factorial * Real.exp (β/2) := by
    rw [div_le_iff₀ hf, div_pow, div_le_iff₀ (by positivity)] at h3
    linarith
  have h5 : (a*β)^n ≤ (a^n * 2^n * (n.factorial : ℝ) + 1) * Real.exp (β/2) := by
    rw [mul_pow]
    calc
      _ ≤ a^n * (2^n * n.factorial * Real.exp (β/2)) := mul_le_mul_of_nonneg_left h4 (by positivity)
      _ ≤ _ := by nlinarith [Real.exp_pos (β/2)]
  calc
    _ ≤ ((a^n * 2^n * (n.factorial : ℝ) + 1) * Real.exp (β/2)) * Real.exp (-β) :=
      mul_le_mul_of_nonneg_right (h2.trans h5) (Real.exp_pos _).le
    _ = _ := by rw [mul_assoc, ← Real.exp_add]; congr 2; ring

variable (G) in
/-- One constant for the defects of the Wilson law and for the noise. -/
lemma constants : ∃ M : ℝ, 0 < M ∧ ∀ β : ℝ, 1 ≤ β →
    ((((Real.sqrt β)⁻¹/4)^(Module.finrank ℝ G.Mat)) * Real.exp (-1))⁻¹ * Real.exp (-β) ≤ M * Real.exp (-β/2) ∧
    ((Real.exp (-3) * (((Real.sqrt β)⁻¹/16)^(Module.finrank ℝ G.Mat))^4)^16)⁻¹ * Real.exp (-β) ≤ M * Real.exp (-β/2) := by
  let d := Module.finrank ℝ G.Mat
  obtain ⟨M₁,h1,H1⟩ := poly_exp 4 (by norm_num) d
  obtain ⟨M₂,h2,H2⟩ := poly_exp 16 (by norm_num) (d*4*16)
  refine ⟨Real.exp 1 * M₁ + (Real.exp 3)^16 * M₂, by positivity, fun β hβ => ?_⟩
  have hs : 0 < Real.sqrt β := Real.sqrt_pos.mpr (by linarith)
  have e1 : (((Real.sqrt β)⁻¹/4)^d * Real.exp (-1))⁻¹ = Real.exp 1 * (4 * Real.sqrt β)^d := by
    rw [mul_inv, ← inv_pow, inv_div, div_inv_eq_mul, Real.exp_neg, inv_inv, mul_comm]
  have e2 : ((Real.exp (-3) * (((Real.sqrt β)⁻¹/16)^d)^4)^16)⁻¹ = (Real.exp 3)^16 * (16 * Real.sqrt β)^(d*4*16) := by
    rw [← inv_pow, mul_inv, ← inv_pow, ← inv_pow, inv_div, div_inv_eq_mul, Real.exp_neg, inv_inv, mul_pow, ← pow_mul, ← pow_mul, mul_assoc d]
  have hE : 0 < Real.exp (-β/2) := Real.exp_pos _
  constructor
  · rw [e1, mul_assoc]
    calc
      _ ≤ Real.exp 1 * (M₁ * Real.exp (-β/2)) := mul_le_mul_of_nonneg_left (H1 β hβ) (Real.exp_pos _).le
      _ ≤ _ := by rw [add_mul, ← mul_assoc]; exact le_add_of_nonneg_right (by positivity)
  · rw [e2, mul_assoc]
    calc
      _ ≤ (Real.exp 3)^16 * (M₂ * Real.exp (-β/2)) := mul_le_mul_of_nonneg_left (H2 β hβ) (by positivity)
      _ ≤ _ := by rw [add_mul, ← mul_assoc]; exact le_add_of_nonneg_left (by positivity)

variable (H : History G)

/-- The coupling grows at least like `(slope - 1/16) * log (number of fine cells)`. -/
lemma grows (h : H.Selected) (N p m : ℕ) (hm : m ≤ N) :
    H.levels.clock.bar + (G.slopeConstant - 1/16) * H.S.scale m ≤ H.β N p m := by
  induction m with
  | zero => rw [h.reaches N p]; simp
  | succ m ih =>
    have h1 := ih (Nat.le_of_succ_le hm)
    have h2 := (h.steps N p m hm).2
    have h3 := H.levels.fits.driftSmall m
    have hL : 0 < Real.log (H.S.block m).val := Real.log_pos (by
      have := H.S.block_large m
      exact_mod_cast (by omega : 1 < (H.S.block m).val))
    have h4 : (((H.levels.clock.J (m+1) : ℝ))^2)⁻¹ ≤ 1/16 := by
      have hJ : (4:ℝ) ≤ H.levels.clock.J (m+1) := by exact_mod_cast H.levels.clock.adm (m+1)
      rw [one_div]; exact inv_anti₀ (by norm_num) (by nlinarith)
    have h5 : (H.levels.clock.params (m+1)).drift ≤ 1/16 * Real.log (H.S.block m).val :=
      (div_le_iff₀ hL).mp (h3.trans h4)
    rw [H.S.scale_succ]
    have h6 := (abs_le.mp h2).1
    change -(H.levels.clock.params (m+1)).drift ≤ H.β N p (m+1) - H.β N p m - G.slopeConstant * Real.log (H.S.block m).val at h6
    nlinarith

lemma scale_large (m : ℕ) : (m:ℝ) * Real.log 3 ≤ H.S.scale m := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [H.S.scale_succ]
    have : Real.log 3 ≤ Real.log (H.S.block m).val := Real.log_le_log (by norm_num) (by exact_mod_cast H.S.block_large m)
    push_cast; linarith

lemma side_eq (m p : ℕ) : ((H.S.side m p).val : ℝ) = (H.S.period p).val * Real.exp (H.S.scale m) := by
  have : (0:ℝ) < (H.S.denominator m).val := by exact_mod_cast (H.S.denominator m).property
  unfold Schedule.scale Schedule.a
  rw [inv_inv, Real.exp_log this]; simp [Schedule.side]

/-- `side^4 * exp (-β/2)` is summable along the levels, uniformly. -/
lemma volume_term (hs : 10 + 1/16 ≤ G.slopeConstant) (m p : ℕ) {β : ℝ}
    (hβ : H.levels.clock.bar + (G.slopeConstant - 1/16) * H.S.scale m ≤ β) :
    ((H.S.side m p).val : ℝ)^4 * Real.exp (-β/2) ≤
      ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2) * (1/3)^m := by
  have h0 : 0 ≤ H.S.scale m := (mul_nonneg (Nat.cast_nonneg m) (Real.log_nonneg (by norm_num))).trans (scale_large H m)
  have h1 : (1/3:ℝ)^m = Real.exp (-((m:ℝ) * Real.log 3)) := by
    rw [one_div, inv_pow, Real.exp_neg, mul_comm, Real.exp_mul, Real.exp_log (by norm_num), Real.rpow_natCast]
  rw [side_eq, mul_pow, ← Real.exp_nat_mul, mul_assoc, ← Real.exp_add, h1, mul_assoc, ← Real.exp_add]
  refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr ?_) (by positivity)
  have h2 := scale_large H m
  push_cast
  nlinarith
end numbers

/-- The Wilson law on the finest torus has a defect with a small probability. -/
lemma defects_le (hπ : ∀ q, MeasurableSet {u : G.El | π u = q})
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u) (hs : 10 + 1/16 ≤ G.slopeConstant) {M : ℝ} (hM : 0 < M)
    (hC : ∀ β : ℝ, 1 ≤ β →
      ((Real.exp (-3) * (((Real.sqrt β)⁻¹/16)^(Module.finrank ℝ G.Mat))^4)^16)⁻¹ * Real.exp (-β) ≤ M * Real.exp (-β/2))
    (H : History G) (h : H.Selected) (hbar : 1 ≤ H.levels.clock.bar) (N p : ℕ) :
    (law G (H.S.side N p) (H.β N p N)).real (Plat π _)ᶜ ≤
      6 * M * (((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2)) * (1/3)^N := by
  let P : ℝ := ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2)
  have hP : 0 ≤ P := by positivity
  have hβN : 1 ≤ H.β N p N := by
    have h1 := grows H h N p N le_rfl
    have h2 : 0 ≤ (G.slopeConstant - 1/16) * H.S.scale N :=
      mul_nonneg (by linarith) ((mul_nonneg (Nat.cast_nonneg N) (Real.log_nonneg (by norm_num))).trans (scale_large H N))
    linarith
  have hbad : Bad (G := G) {u | π u ≠ 1} := by
    refine ⟨(hπ 1).compl, fun u v => ?_, fun u => ?_, hp⟩
    · change π (u*v*u⁻¹) ≠ 1 ↔ π v ≠ 1
      rw [not_iff_not, map_mul, map_mul, map_inv, mul_inv_eq_one]
      exact mul_eq_left
    · change π u⁻¹ ≠ 1 ↔ π u ≠ 1
      rw [not_iff_not, map_inv, inv_eq_one]
  have hsub : (Plat π (H.S.side N p) : Set (Config G _))ᶜ ⊆
      ⋃ q ∈ (Finset.univ : Finset (Face (Per (H.S.side N p)))), {U : Config G _ | faceValue U q ∈ {u | π u ≠ 1}} := by
    intro U hU
    have : ∃ q : Face (Per (H.S.side N p)), π (faceValue U q) ≠ 1 := by
      by_contra hn; push Not at hn; exact hU hn
    obtain ⟨q,hq⟩ := this
    exact mem_iUnion₂.mpr ⟨q, Finset.mem_univ q, hq⟩
  have hcard : (Fintype.card (Face (Per (H.S.side N p))) : ℝ) = 6 * ((H.S.side N p).val : ℝ)^4 := by
    have h6 : Fintype.card PlaqAxes = 6 := by decide
    have : Fintype.card (Face (Per (H.S.side N p))) = (H.S.side N p).val^4 * 6 := by
      change Fintype.card (Site _ × PlaqAxes) = _
      rw [Fintype.card_prod, h6, site_card]
    rw [this]; push_cast; ring
  calc
    _ ≤ (law G (H.S.side N p) (H.β N p N)).real (⋃ q ∈ (Finset.univ : Finset (Face (Per (H.S.side N p)))),
          {U : Config G _ | faceValue U q ∈ {u | π u ≠ 1}}) := measureReal_mono hsub (measure_ne_top _ _)
    _ ≤ ∑ q : Face (Per (H.S.side N p)), (law G (H.S.side N p) (H.β N p N)).real
          {U : Config G _ | faceValue U q ∈ {u | π u ≠ 1}} := measureReal_biUnion_finset_le _ _
    _ ≤ ∑ _q : Face (Per (H.S.side N p)), M * Real.exp (-(H.β N p N)/2) :=
      Finset.sum_le_sum fun q _ => (defect hbad (H.S.side_four N p) _ hβN q).trans (hC _ hβN)
    _ = 6 * M * (((H.S.side N p).val : ℝ)^4 * Real.exp (-(H.β N p N)/2)) := by
      rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, hcard]; ring
    _ ≤ 6 * M * (P * (1/3)^N) :=
      mul_le_mul_of_nonneg_left (volume_term H hs N p (grows H h N p N le_rfl)) (by positivity)
    _ = _ := by simp only [P]; ring

/-- **Uniform in the cutoff.** The Wilson probability of a set of sectors on the finest torus is the
normalized mass of the same set of sectors at level `m`, up to `M * period^4 * exp (- bar / 2) / 3^m`. -/
theorem sectors_uniform [Finite Q] (hF : Detects π F) (hπ : ∀ q, MeasurableSet {u : G.El | π u = q})
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u) (hs : 10 + 1/16 ≤ G.slopeConstant) :
    ∃ M : ℝ, 0 < M ∧ ∀ H : History G, H.Selected → 1 ≤ H.levels.clock.bar → H.levels.clock.kernel.penalty = 1 →
      ∀ (N p m : ℕ), m ≤ N → ∀ (T : Set (Axis → Q)),
        |(law G (H.S.side N p) (H.β N p N)).real (Sec π _ T) -
          (∫ U in Sec π _ T, (H.rep N p m).eval U ∂prior G (H.S.side m p)) / partition G (H.S.side N p) (H.β N p N)| ≤
        M * ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2) * (1/3)^m := by
  obtain ⟨M,hM,hC⟩ := constants G
  refine ⟨14*M, by positivity, fun H h hbar hpen N p m hm T => (two_ends H h hF hπ T N p m hm).trans ?_⟩
  let P : ℝ := ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2)
  have hP : 0 ≤ P := by positivity
  have hscale (m : ℕ) : 0 ≤ (G.slopeConstant - 1/16) * H.S.scale m :=
    mul_nonneg (by linarith) ((mul_nonneg (Nat.cast_nonneg m) (Real.log_nonneg (by norm_num))).trans (scale_large H m))
  have hβ1 (m : ℕ) (hm : m ≤ N) : 1 ≤ H.β N p m := by linarith [grows H h N p m hm, hscale m]
  -- the defects
  have h1 : (law G (H.S.side N p) (H.β N p N)).real (Plat π _)ᶜ ≤ 6 * M * P * (1/3)^m := by
    refine (defects_le hπ hp hs hM (fun β hβ => (hC β hβ).2) H h hbar N p).trans ?_
    refine mul_le_mul_of_nonneg_left ?_ (by positivity)
    exact pow_le_pow_of_le_one (by norm_num) (by norm_num) hm
  -- the noise
  have h2 : ∑ j ∈ Finset.Ico m N, loss H N p j π ≤ 8 * M * P * (1/3)^m := by
    have hj (j : ℕ) (hj : j < N) : loss H N p j π ≤ 4 * M * P * (1/3)^j := by
      have hl := leak_le (H.levels.clock.op j p) hp (hπ 1) hpen (hβ1 (j+1) hj)
      have hl2 := hl.trans (hC _ (hβ1 (j+1) hj)).1
      have hcard : (Fintype.card (Edge (Site (H.S.side j p))) : ℝ) = 4 * ((H.S.side j p).val : ℝ)^4 := by
        have : Fintype.card (Edge (Site (H.S.side j p))) = (H.S.side j p).val^4 * 4 := by
          rw [Fintype.card_prod, site_card, Fintype.card_fin]
        rw [this]; push_cast; ring
      have hg : H.levels.clock.bar + (G.slopeConstant - 1/16) * H.S.scale j ≤ H.β N p (j+1) := by
        refine le_trans ?_ (grows H h N p (j+1) hj)
        rw [H.S.scale_succ]
        have hL : 0 ≤ Real.log (H.S.block j).val := Real.log_nonneg (by exact_mod_cast (H.S.block j).property)
        nlinarith
      unfold loss; rw [hcard]
      calc
        _ ≤ 4 * ((H.S.side j p).val : ℝ)^4 * (M * Real.exp (-(H.β N p (j+1))/2)) :=
          mul_le_mul_of_nonneg_left hl2 (by positivity)
        _ = 4 * M * (((H.S.side j p).val : ℝ)^4 * Real.exp (-(H.β N p (j+1))/2)) := by ring
        _ ≤ 4 * M * (P * (1/3)^j) := mul_le_mul_of_nonneg_left (volume_term H hs j p hg) (by positivity)
        _ = _ := by ring
    calc
      _ ≤ ∑ j ∈ Finset.Ico m N, 4 * M * P * (1/3)^j := Finset.sum_le_sum fun j hj' => hj j (Finset.mem_Ico.mp hj').2
      _ = 4 * M * P * ((1/3)^m * ∑ j ∈ Finset.range (N-m), (1/3:ℝ)^j) := by
        rw [Finset.sum_Ico_eq_sum_range, Finset.mul_sum, Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ => by rw [pow_add]
      _ ≤ 4 * M * P * ((1/3)^m * 2) := by
        refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left ?_ (by positivity)) (by positivity)
        rw [geom_sum_eq (by norm_num)]
        have : (0:ℝ) ≤ (1/3)^(N-m) := by positivity
        rw [div_le_iff_of_neg (by norm_num)]; linarith
      _ = _ := by ring
  calc
    _ ≤ 6 * M * P * (1/3)^m + 8 * M * P * (1/3)^m := add_le_add h1 h2
    _ = _ := by simp only [P]; ring

/-- **The defects disappear.** The Wilson probability of a defect on the finest torus tends to zero at a geometric
rate in the number of levels, at every fixed period. -/
theorem defects_uniform (hπ : ∀ q, MeasurableSet {u : G.El | π u = q})
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u) (hs : 10 + 1/16 ≤ G.slopeConstant) :
    ∃ M : ℝ, 0 < M ∧ ∀ H : History G, H.Selected → 1 ≤ H.levels.clock.bar → ∀ N p : ℕ,
      (law G (H.S.side N p) (H.β N p N)).real (Plat π _)ᶜ ≤
        M * ((H.S.period p).val : ℝ)^4 * Real.exp (-H.levels.clock.bar/2) * (1/3)^N := by
  obtain ⟨M,hM,hC⟩ := constants G
  refine ⟨6*M, by positivity, fun H h hbar N p => ?_⟩
  refine (defects_le hπ hp hs hM (fun β hβ => (hC β hβ).2) H h hbar N p).trans (le_of_eq ?_)
  ring
end YM.Copies
