import YM.Cells.Embedded
import YM.Vac.Shelter
import YM.Work.E01
import YM.Work.H03
import YM.Copies.Detecte

/-!
# NEW FILE. No defect in the Wilson measure (statement L2)

`bad` is a set of group elements, stable by conjugation and inversion, on which the price is at least one.
Under the Wilson measure at coupling `β ≥ 1`, on a torus whose side is divisible by four, a given plaquette
is bad with probability at most a power of `β` times `exp (-β)`. The proof is the chessboard estimate of the
public files (`Cells.laws`) with cells of side two, together with their lower bound of small balls.
For the copies group, `bad` is the complement of the identity component.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open Function Filter Set MeasureTheory Lattice Wilson RG Cells
open scoped Topology BigOperators Classical Matrix.Norms.Frobenius

variable {G : Gauge} {n : Side}

structure Bad (bad : Set G.El) : Prop where
  meas : MeasurableSet bad
  conj : ∀ u v, u*v*u⁻¹ ∈ bad ↔ v ∈ bad
  inv : ∀ u, u⁻¹ ∈ bad ↔ u ∈ bad
  price : ∀ u ∈ bad, 1 ≤ G.price u

def mark (bad : Set G.El) (u : G.El) : ℂ := if u ∈ bad then 1 else 0
def test (bad : Set G.El) (p : Face (Per n)) : Config G n → ℂ := fun U => mark bad (faceValue U p)

lemma mark_star (bad : Set G.El) (u : G.El) : star (mark bad u) = mark bad u := by
  unfold mark; split <;> simp
lemma mark_le (bad : Set G.El) (u : G.El) : ‖mark bad u‖ ≤ 1 := by unfold mark; split <;> simp

variable {bad : Set G.El} (h : Bad bad)
include h

lemma test_copy (T : Tiling n) (p : Face (Per n)) (i : T.Cell) :
    T.copy i (test bad p) = test bad (Face.send (T.omega i) (T.translateBy i) p) := by
  funext U
  have he : test bad p (pull (T.omega i) (T.translateBy i) U) =
      test bad (Face.send (T.omega i) (T.translateBy i) p) U :=
    Face.send_price U p (T.omega i) (T.translateBy i) (mark bad)
      (fun k => by unfold mark; simp only [h.inv]) (fun k g => by unfold mark; simp only [h.conj])
  unfold Tiling.copy
  split_ifs
  · rw [he]; exact mark_star bad _
  · exact he

omit h in
lemma face_cont (p : Face (Per n)) : Continuous (fun U : Config G n => faceValue U p) := by
  unfold faceValue; fun_prop

lemma bad_meas (p : Face (Per n)) : MeasurableSet {U : Config G n | faceValue U p ∈ bad} :=
  (face_cont p).measurable h.meas

omit h in
lemma test_eq (p : Face (Per n)) :
    test bad p = {U : Config G n | faceValue U p ∈ bad}.indicator (1 : Config G n → ℂ) := by
  funext U; unfold test mark Set.indicator; simp

lemma test_interior (K : Set (Site n)) (p : Face (Per n)) (hp : (touched p : Set (Site n)) ⊆ K) :
    Interior (G := G) K (test bad p) := by
  refine ⟨fun k U => ?_, ?_, fun U V hUV => ?_, 1, fun U => mark_le bad _⟩
  · unfold test mark; rw [face_gauge]; simp only [h.conj]
  · rw [test_eq]; exact measurable_const.indicator (bad_meas h p)
  · have ht : faceValue U p = faceValue V p := by
      apply travel_local
      apply agrees_mono hUV
      exact fun x he => hp (Finset.mem_coe.mpr (List.mem_toFinset.mpr he))
    unfold test; rw [ht]

lemma test_mass (β : ℝ) (p : Face (Per n)) :
    ‖moment β (test bad p)‖ = (law G n β).real {U | faceValue U p ∈ bad} := by
  unfold moment
  rw [test_eq, integral_indicator (bad_meas h p)]
  change ‖∫ (_ : Config G n) in _, (1:ℂ) ∂ law G n β‖ = _
  rw [setIntegral_const, norm_smul]; simp [Real.norm_of_nonneg measureReal_nonneg]
omit h

/-- Cells of side two. -/
def carreaux (h4 : 4 ∣ n.val) (o : Site n) : Tiling n where
  period := ⟨n.val/2, Nat.div_pos ((by norm_num : 2 ≤ 4).trans (Nat.le_of_dvd n.property h4)) (by norm_num)⟩
  units := ⟨⟨2, by norm_num⟩, by change n.val = n.val/2*2; omega⟩
  widthHalf := ⟨n.val/4, Nat.div_pos (Nat.le_of_dvd n.property h4) (by norm_num)⟩
  even := by change n.val/2 = 2*(n.val/4); omega
  kind := .link
  base := o

lemma cells_card (h4 : 4 ∣ n.val) (o : Site n) : 16 * Fintype.card (carreaux h4 o).Cell = Fintype.card (Site n) := by
  rw [site_card, site_card]
  change 16*(n.val/2)^4 = n.val^4
  obtain ⟨k,hk⟩ := h4
  rw [hk, show 4*k/2 = 2*k by omega]; ring

lemma touched_cell (h4 : 4 ∣ n.val) (p : Face (Per n)) :
    (touched p : Set (Site n)) ⊆ (carreaux h4 p.1).chamber 0 := by
  have hn : 4 ≤ n.val := Nat.le_of_dvd n.property h4
  have h1 : (1 : Per n).val = 1 := ZMod.val_one'' (by omega)
  have h0 : (0 : Per n).val = 0 := ZMod.val_zero
  have hab : p.2.val.1 ≠ p.2.val.2 := p.2.property.ne
  intro x hx i
  rw [Tiling.starts_zero]
  change (x i - p.1 i).val < 2
  have hx' : x ∈ visits p.1 (square p.2.val.1 p.2.val.2) := by simpa [touched] using hx
  simp only [square, visits, List.mem_cons, List.not_mem_nil, or_false, Step.vec_pos, Step.vec_neg] at hx'
  have key (e : Per n) (he : e = 0 ∨ e = 1) : e.val < 2 := by
    rcases he with rfl | rfl
    · rw [h0]; norm_num
    · rw [h1]; norm_num
  apply key
  rcases hx' with rfl | rfl | rfl | rfl | rfl
  · left; simp
  · simp only [Pi.add_apply, step_apply, add_sub_cancel_left]; split <;> simp
  · simp only [Pi.add_apply, step_apply]
    by_cases ha : i = p.2.val.1
    · have hb : i ≠ p.2.val.2 := fun hb => hab (ha.symm.trans hb)
      right; simp [ha, hab]
    · by_cases hb : i = p.2.val.2
      · right; simp [hb, Ne.symm hab]
      · left; simp [ha, hb]
  · simp only [Pi.add_apply, Pi.neg_apply, step_apply]
    by_cases hb : i = p.2.val.2
    · right; rw [if_pos hb]; ring
    · left; rw [if_neg hb]; ring
  · left; simp only [Pi.add_apply, Pi.neg_apply, step_apply]; ring

lemma send_injective (T : Tiling n) (p : Face (Per n)) (hp : (touched p : Set (Site n)) ⊆ T.chamber 0) :
    Injective (fun i => Face.send (T.omega i) (T.translateBy i) p) := by
  -- the argument of `Therm.trigger_injective` in the public files
  have ht (i : T.Cell) : T.which (Face.send (T.omega i) (T.translateBy i) p).1 = i := by
    refine T.which_chamber ?_
    have ht := Work.E01.base_touched (Face.send (T.omega i) (T.translateBy i) p)
    rw [Work.H03.touched_send] at ht
    obtain ⟨y,hy,hY⟩ := Finset.mem_image.mp ht
    rw [← hY]; exact T.enumerate i (hp hy)
  exact fun i j hij => Eq.trans (ht i).symm ((congr_arg (fun z : Face (Per n) => T.which z.1) hij).trans (ht j))

/-- Lower bound of the partition function: all links close to one. -/
lemma partition_low (β : ℝ) (hβ : 1 ≤ β) :
    (Real.exp (-3) * (((Real.sqrt β)⁻¹/16)^(Module.finrank ℝ G.Mat))^4)^(Fintype.card (Site n)) ≤ partition G n β := by
  let r := (Real.sqrt β)⁻¹
  have hβ0 : 0 < β := by linarith
  have hr : 0 < r := inv_pos.mpr (Real.sqrt_pos.mpr hβ0)
  have hr1 : r ≤ 1 := inv_le_one_of_one_le₀ (Real.one_le_sqrt.mpr hβ)
  have hr2 : β * r^2 = 1 := by
    change β * ((Real.sqrt β)⁻¹)^2 = 1
    rw [inv_pow, Real.sq_sqrt hβ0.le]; exact mul_inv_cancel₀ hβ0.ne'
  let N := Fintype.card (Site n)
  have hE : Fintype.card (Edge (Site n)) = 4*N := by
    rw [Fintype.card_prod, Fintype.card_fin]; ring
  have hF : Fintype.card (Face (Per n)) = 6*N := by
    have : Fintype.card PlaqAxes = 6 := by decide
    change Fintype.card (Site n × PlaqAxes) = _
    rw [Fintype.card_prod, this]; ring
  have hcalm : ∀ U ∈ calm G n r, Real.exp (-(3*N:ℝ)) ≤ bare β U := by
    intro U hU
    unfold bare
    apply Real.exp_le_exp.mpr
    have hen : energy U ≤ (6*N) * (r^2/2) := by
      unfold energy
      calc
        _ ≤ ∑ _p : Face (Per n), r^2/2 := Finset.sum_le_sum fun p _ => by
          have h1 := G.chord_price (faceValue U p)
          have h2 := faceBound hU p
          have h3 := pow_le_pow_left₀ (G.chord_nonneg _) h2 2
          linarith
        _ = _ := by rw [Finset.sum_const, Finset.card_univ, hF, nsmul_eq_mul]; push_cast; ring
    have : β * energy U ≤ 3*N := by
      calc
        _ ≤ β * ((6*N) * (r^2/2)) := mul_le_mul_of_nonneg_left hen hβ0.le
        _ = 3*N*(β*r^2) := by ring
        _ = _ := by rw [hr2, mul_one]
    linarith
  have hspace := space G n r hr hr1
  rw [hE] at hspace
  have hint : Real.exp (-(3*N:ℝ)) * (prior G n).real (calm G n r) ≤ partition G n β := by
    unfold partition
    calc
      _ = ∫ U in calm G n r, Real.exp (-(3*N:ℝ)) ∂(prior G n) := by
        rw [setIntegral_const, smul_eq_mul, mul_comm]
      _ ≤ ∫ U in calm G n r, bare β U ∂(prior G n) :=
        setIntegral_mono_on (integrable_const _).integrableOn (bare_integrable β).integrableOn (calm_meas r) hcalm
      _ ≤ _ := setIntegral_le_integral (bare_integrable β) (Eventually.of_forall fun U => (bare_pos β U).le)
  refine le_trans ?_ hint
  rw [mul_pow, ← Real.exp_nat_mul]
  refine mul_le_mul (le_of_eq (by congr 1; ring)) ?_ (by positivity) (Real.exp_pos _).le
  rw [← pow_mul]; exact hspace

include h
/-- **A bad plaquette has a probability at most `(power of β) * exp (-β)`.** -/
theorem defect (h4 : 4 ∣ n.val) (β : ℝ) (hβ : 1 ≤ β) (p : Face (Per n)) :
    (law G n β).real {U | faceValue U p ∈ bad} ≤
      ((Real.exp (-3) * (((Real.sqrt β)⁻¹/16)^(Module.finrank ℝ G.Mat))^4)^16)⁻¹ * Real.exp (-β) := by
  have hβ0 : 0 < β := by linarith
  let T := carreaux h4 p.1
  have hp : (touched p : Set (Site n)) ⊆ T.chamber 0 := touched_cell h4 p
  let C := Fintype.card T.Cell
  have hC : 0 < C := T.cells_positive
  let A := Real.exp (-3) * (((Real.sqrt β)⁻¹/16)^(Module.finrank ℝ G.Mat))^4
  have hA : 0 < A := by
    have : 0 < (Real.sqrt β)⁻¹ := inv_pos.mpr (Real.sqrt_pos.mpr hβ0)
    positivity
  have hZ : (A^16)^C ≤ partition G n β := by
    rw [← pow_mul, cells_card h4 p.1]; exact partition_low β hβ
  -- chessboard
  have h1 : ‖moment β (test bad p)‖ ≤ T.rootTest β (test bad p) := by
    have := T.planted (laws G n β hβ0.le) (fun _ : Unit => (0 : T.Cell)) (fun _ _ _ => rfl)
      (fun _ => test bad p) (fun _ => test_interior h _ p hp)
    simpa using this
  -- the fully reflected product
  let Φ : Config G n → ℂ := fun U => ∏ i : T.Cell, T.copy i (test bad p) U
  have hΦ (U : Config G n) : ‖(bare β U : ℂ) * Φ U‖ ≤ Real.exp (-β * C) := by
    have hc (i : T.Cell) : T.copy i (test bad p) U = mark bad (faceValue U (Face.send (T.omega i) (T.translateBy i) p)) :=
      congr_fun (test_copy h T p i) U
    by_cases hall : ∀ i : T.Cell, faceValue U (Face.send (T.omega i) (T.translateBy i) p) ∈ bad
    · have hen : (C:ℝ) ≤ energy U := by
        have hinj := send_injective T p hp
        calc
          (C:ℝ) = ∑ _i : T.Cell, (1:ℝ) := by simp [C]
          _ ≤ ∑ i : T.Cell, G.price (faceValue U (Face.send (T.omega i) (T.translateBy i) p)) :=
            Finset.sum_le_sum fun i _ => h.price _ (hall i)
          _ = ∑ q ∈ Finset.univ.image (fun i => Face.send (T.omega i) (T.translateBy i) p), G.price (faceValue U q) :=
            by rw [Finset.sum_image (f := fun q => G.price (faceValue U q)) hinj.injOn]
          _ ≤ energy U := Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
            fun q _ _ => (G.price_range _).1
      have hn : ‖Φ U‖ ≤ 1 := by
        change ‖∏ i : T.Cell, T.copy i (test bad p) U‖ ≤ 1
        rw [norm_prod]
        exact Finset.prod_le_one (fun _ _ => norm_nonneg _) fun i _ => by rw [hc i]; exact mark_le bad _
      rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (bare_pos β U).le]
      calc
        _ ≤ bare β U * 1 := mul_le_mul_of_nonneg_left hn (bare_pos β U).le
        _ = Real.exp (-β * energy U) := mul_one _
        _ ≤ _ := Real.exp_le_exp.mpr (by nlinarith)
    · push Not at hall
      obtain ⟨i,hi⟩ := hall
      have : Φ U = 0 := Finset.prod_eq_zero (Finset.mem_univ i) (by rw [hc i]; unfold mark; rw [if_neg hi])
      rw [this, mul_zero, norm_zero]; exact (Real.exp_pos _).le
  have hint : Integrable Φ (law G n β) :=
    T.manyIntegral β (fun _ => test bad p) (fun _ => test_interior h _ p hp)
  have h2 : ‖moment β Φ‖ ≤ (partition G n β)⁻¹ * Real.exp (-β * C) := by
    rw [moment_formula β Φ hint, norm_mul, norm_inv, Complex.norm_real, Real.norm_of_nonneg (partition_pos β).le]
    refine mul_le_mul_of_nonneg_left ?_ (inv_nonneg.mpr (partition_pos β).le)
    simpa using norm_integral_le_of_norm_le_const (μ := prior G n) (Eventually.of_forall hΦ)
  have h3 : ‖moment β Φ‖ ≤ ((A^16)⁻¹ * Real.exp (-β))^C := by
    refine h2.trans ?_
    rw [mul_pow, inv_pow, ← Real.exp_nat_mul]
    refine mul_le_mul (inv_anti₀ (by positivity) hZ) (le_of_eq (by congr 1; ring)) (Real.exp_pos _).le (by positivity)
  have h4' : T.rootTest β (test bad p) ≤ (A^16)⁻¹ * Real.exp (-β) := by
    change ‖moment β Φ‖ ^ ((C:ℝ)⁻¹) ≤ _
    calc
      _ ≤ (((A^16)⁻¹ * Real.exp (-β))^C)^((C:ℝ)⁻¹) :=
        Real.rpow_le_rpow (norm_nonneg _) h3 (by positivity)
      _ = _ := Real.pow_rpow_inv_natCast (by positivity) hC.ne'
  rw [← test_mass h]
  exact h1.trans h4'
omit h

/-- The complement of the identity component of the copies group is a set of bad elements. -/
lemma bad_groupe (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω] :
    Bad (G := groupe Ω) {u | u ∉ K Ω} := by
  have hcl : IsClosed ((K Ω : Subgroup (groupe Ω).El) : Set (groupe Ω).El) := by
    have hc : IsClosed (range fun g : Ω → S.El => T Ω g 0 0 0) := (isCompact_range (T_cont Ω 0 0 0)).isClosed
    have hm : Continuous (mt Ω) := (groupe Ω).continuous_mat
    convert hc.preimage hm using 1
    ext u
    constructor
    · rintro ⟨g,hg⟩; exact ⟨g,hg.symm⟩
    · rintro ⟨g,hg⟩; exact ⟨g,hg.symm⟩
  refine ⟨hcl.measurableSet.compl, fun u v => ?_, fun u => ?_, fun u hu => (price_one Ω u hu).ge⟩
  · change u*v*u⁻¹ ∉ K Ω ↔ v ∉ K Ω
    rw [not_iff_not]
    constructor
    · intro h
      have := (K_normal Ω).conj_mem _ h u⁻¹
      simpa [mul_assoc] using this
    · exact fun h => (K_normal Ω).conj_mem _ h u
  · change u⁻¹ ∉ K Ω ↔ u ∉ K Ω
    rw [inv_mem_iff]
end YM.Copies
