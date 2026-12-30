import GasSector

/-!
# Positive mass on a marked good sector, including the initial level

The scheduled budget in Lives identifies the flags of every representation.
With no flags the gas is exactly one, also at the top where no PostEdge is
available. A flat lift gives a product of translated Haar balls inside the
marked set. The packing estimate from YM.Gauge.Size uses the ambient real
matrix dimension in the volume exponent.
-/

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical

variable {G : Gauge} {X : Metals G} {D : Rolls X.p} {A : Alloy X D}
variable {N n i h : ℕ} {r : ℕ → ℝ} {s : Side}

theorem SafePost.eval_eq_good {Q : PostRep A n i} (safe : SafePost A N n r i Q)
    {U : Config G (A.B.a.S.side i n)} (hu : U ∈ goodSites A n i) :
    Q.eval U = Real.exp (Q.exponent U) := by
  have hf : flags Q.p.threshold U = ∅ := by rw [safe.1.point]; exact hu
  rw [Rep.eval, Q.activities.gas_one Q.p hf, mul_one]

theorem SafePost.eval_pos_good {Q : PostRep A n i} (safe : SafePost A N n r i Q)
    {U : Config G (A.B.a.S.side i n)} (hu : U ∈ goodSites A n i) :
    0 < Q.eval U := by
  rw [safe.eval_eq_good hu]
  exact Real.exp_pos _

theorem marked_pos_of_measure (T : gasSets A n) (Q : ∀ j, j ≤ h → PostRep A n j)
    (hi : i ≤ h) (safe : SafePost A N n r i (Q i hi))
    (hm : 0 < prior G (A.B.a.S.side i n) (marked T i)) :
    0 < bucket (marked T) Q i := by
  rw [bucket, dif_pos hi]
  apply (setIntegral_pos_iff_support_of_nonneg_ae
    (Filter.Eventually.of_forall safe.2.2.2) safe.integrable.integrableOn).mpr
  exact hm.trans_le (measure_mono fun U hu => ⟨(safe.eval_pos_good hu.1).ne', hu⟩)

section Geometry
variable {L : Type*} [Group L] {π : G.El →* L} {T : Set (Axis → L)}

/-- Flatness here is in G itself, before taking the quotient. -/
def GasFlatLift (π : G.El →* L) (T : Set (Axis → L)) (s : Side) : Prop :=
  ∃ U : Config G s, (∀ p, faceValue U p = 1) ∧ hol π U ∈ T

/-- A radius t/4 on each link leaves a face budget t. -/
def gasTube (U : Config G s) (t : ℝ) : Set (Config G s) :=
  Set.pi (Set.univ : Set (Edge (Site s))) fun e =>
    (fun x : G.El => x * (U e)⁻¹) ⁻¹' G.shell (t/4)

lemma gasTube_measurable (U : Config G s) (t : ℝ) : MeasurableSet (gasTube U t) :=
  MeasurableSet.univ_pi fun e => (measurable_mul_const (U e)⁻¹) (G.shell_meas _)

lemma gasTube_volume (U : Config G s) {t : ℝ} (ht : 0 < t) (ht' : t ≤ 1) :
    ((t/16)^Module.finrank ℝ G.Mat)^Fintype.card (Edge (Site s)) ≤
      (prior G s).real (gasTube U t) := by
  have he (e : Edge (Site s)) :
      G.probHaar ((fun x : G.El => x * (U e)⁻¹) ⁻¹' G.shell (t/4)) =
        G.probHaar (G.shell (t/4)) :=
    (measurePreserving_mul_right G.probHaar (U e)⁻¹).measure_preimage
      (G.shell_meas _).nullMeasurableSet
  have hb : (t/16)^Module.finrank ℝ G.Mat ≤ G.probHaar.real (G.shell (t/4)) := by
    rw [show t/16 = (t/4)/4 by ring]
    exact G.shell_ge _ (by positivity) (by linarith only [ht'])
  unfold prior gasTube
  rw [measureReal_def, Measure.pi_pi]
  simp_rw [he]
  rw [Finset.prod_const, Finset.card_univ, ENNReal.toReal_pow]
  exact pow_le_pow_left₀ (by positivity) hb _

lemma gasTube_faces {U V : Config G s} {t : ℝ}
    (flat : ∀ p, faceValue U p = 1) (hv : V ∈ gasTube U t) (p : Face (Per s)) :
    G.chord (faceValue V p) ≤ t := by
  have hd := YM.SectorNext.Remainder.Affine.travel_bound (G := G) (n := s) (t/4)
    (square p.2.val.1 p.2.val.2) p.1 V U (fun e _ => hv e (Set.mem_univ _))
  change G.chord (faceValue V p * (faceValue U p)⁻¹) ≤ _ at hd
  rw [flat p, inv_one, mul_one] at hd
  exact hd.trans_eq (by simp [square]; ring)

lemma gas_same_link (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    {u v : G.El} (h : G.chord (v * u⁻¹) ≤ 1) : π v = π u := by
  have hs := pow_le_pow_left₀ (G.chord_nonneg _) h 2
  rw [G.chord_price, one_pow] at hs
  have he : π (v * u⁻¹) = 1 := by
    by_contra hn
    linarith only [hs,hp _ hn]
  rw [map_mul,map_inv] at he
  exact mul_inv_eq_one.mp he

lemma gas_fiber_open (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u) (q : L) :
    IsOpen {u : G.El | π u = q} := by
  rw [isOpen_iff_mem_nhds]
  intro u hu
  have ho : IsOpen {v : G.El | G.chord (v * u⁻¹) < 1} :=
    isOpen_lt (by fun_prop) continuous_const
  have hu' : G.chord (u * u⁻¹) < 1 := by simp
  refine Filter.mem_of_superset (ho.mem_nhds hu') ?_
  intro v hv
  change G.chord (v * u⁻¹) < 1 at hv
  exact (gas_same_link hp hv.le).trans hu

variable [Finite L]

lemma gasTube_marked (A : Alloy X D) (n i : ℕ)
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    {U : Config G (A.B.a.S.side i n)} (flat : ∀ p, faceValue U p = 1) (hh : hol π U ∈ T)
    {t : ℝ} (ht : t ≤ (A.B.a.budget i).threshold) :
    gasTube U t ⊆ marked (sectorsOf A n π T) i := by
  intro V hv
  have hg : V ∈ goodSites A n i := by
    change flags (A.B.a.budget i).threshold V = ∅
    rw [Finset.eq_empty_iff_forall_notMem]
    intro x hx
    obtain ⟨p,_,hbad⟩ := (flags_spec ..).mp hx
    exact hbad.not_ge ((gasTube_faces flat hv p).trans ht)
  have he : (fun e => π (V e)) = (fun e => π (U e)) := by
    funext e
    have hc : G.chord (V e * (U e)⁻¹) ≤ t/4 := hv e (Set.mem_univ _)
    exact gas_same_link hp (hc.trans (by linarith only [ht,(A.B.a.budget i).threshold_le]))
  have hhol : hol π V = hol π U := by
    funext j
    unfold hol
    rw [← YM.Copies.travel_map π V, ← YM.Copies.travel_map π U, he]
  refine ⟨hg,goodSites_flat A n i hp hg,?_⟩
  rw [hhol]
  exact hh

theorem marked_measure_pos (A : Alloy X D) (n i : ℕ)
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (lift : GasFlatLift π T (A.B.a.S.side i n)) :
    0 < prior G (A.B.a.S.side i n) (marked (sectorsOf A n π T) i) := by
  obtain ⟨U,flat,hh⟩ := lift
  have ht := (A.B.a.budget i).threshold_pos
  have hv := gasTube_volume U ht (A.B.a.budget i).threshold_le
  have hv' : 0 < (prior G (A.B.a.S.side i n)).real
      (gasTube U (A.B.a.budget i).threshold) := lt_of_lt_of_le (by positivity) hv
  refine lt_of_lt_of_le ?_ (measure_mono (gasTube_marked A n i hp flat hh le_rfl))
  apply pos_iff_ne_zero.mpr
  intro hz
  rw [measureReal_def,hz,ENNReal.toReal_zero] at hv'
  exact (lt_irrefl _) hv'

theorem marked_pos_of_flat (Q : ∀ i, i ≤ h → PostRep A n i)
    (safe : ∀ i (hi : i ≤ h), SafePost A N n r i (Q i hi))
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (lift : ∀ i ≤ h, GasFlatLift π T (A.B.a.S.side i n)) :
    ∀ i ≤ h, 0 < bucket (marked (sectorsOf A n π T)) Q i :=
  fun i hi => marked_pos_of_measure _ Q hi (safe i hi)
    (marked_measure_pos A n i hp (lift i hi))

set_option maxHeartbeats 1600000 in
/-- Quantitative version for use with a separate lower bound on the exponent.
The radius t can be chosen smaller than the scheduled threshold. -/
theorem marked_lower_of_exponent (Q : ∀ j, j ≤ h → PostRep A n j)
    (hi : i ≤ h) (safe : SafePost A N n r i (Q i hi))
    (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    {U : Config G (A.B.a.S.side i n)} (flat : ∀ p, faceValue U p = 1) (hh : hol π U ∈ T)
    {t b : ℝ} (ht : 0 < t) (ht' : t ≤ (A.B.a.budget i).threshold)
    (hb : ∀ V ∈ gasTube U t, b ≤ (Q i hi).exponent V) :
    ((t/16)^Module.finrank ℝ G.Mat)^Fintype.card (Edge (Site (A.B.a.S.side i n))) *
      Real.exp b ≤ bucket (marked (sectorsOf A n π T)) Q i := by
  have hsub := gasTube_marked A n i hp flat hh ht'
  have hvol := gasTube_volume U ht (ht'.trans (A.B.a.budget i).threshold_le)
  rw [bucket,dif_pos hi]
  refine le_trans (mul_le_mul_of_nonneg_right hvol (Real.exp_pos b).le) ?_
  calc
    _ = ∫ _V in gasTube U t, Real.exp b ∂prior G (A.B.a.S.side i n) := by
      rw [setIntegral_const,smul_eq_mul]
    _ ≤ ∫ V in gasTube U t, (Q i hi).eval V ∂prior G (A.B.a.S.side i n) := by
      refine setIntegral_mono_on (integrable_const _).integrableOn safe.integrable.integrableOn
        (gasTube_measurable U t) fun V hv => ?_
      rw [safe.eval_eq_good (hsub hv).1]
      exact Real.exp_monotone (hb V hv)
    _ ≤ _ := setIntegral_mono_set safe.integrable.integrableOn
      (Filter.Eventually.of_forall safe.2.2.2) (Filter.Eventually.of_forall fun _ hv => hsub hv)

end Geometry

section Seam
variable {L : Type*} [Group L] {π : G.El →* L} {T : Set (Axis → L)}

/-- Put each commuting lift on its own seam. The axial computation adapts
YM.Copies.seam_flats to G-valued links and includes a side of length one. -/
def gasSeam (s : Side) (a : Axis → G.El) : Config G s :=
  fun e => if e.1 e.2 = -1 then a e.2 else 1

lemma gasSeam_travel (s : Side) (a : Axis → G.El) (j : Axis) :
    travel (gasSeam s a) 0 (List.replicate s.val (posDir j)) = a j := by
  have hstop (m : ℕ) : stop (0 : Site s) (List.replicate m (posDir j)) = m • step j := by
    induction m with
    | zero => simp [stop]
    | succ m ih => rw [List.replicate_succ',stop_append,ih,succ_nsmul]; rfl
  have hlt (m : ℕ) (hm : m < s.val) :
      travel (gasSeam s a) 0 (List.replicate m (posDir j)) = 1 := by
    induction m with
    | zero => rfl
    | succ m ih =>
      rw [List.replicate_succ',travel_append,ih (by omega),one_mul,hstop]
      change gasSeam s a (m • step j,j) * 1 = 1
      have hz : ¬ ((m • step j : Site s) j = -1) := by
        intro e
        have e1 : (m : ZMod s.val) = -1 := by simpa [step_apply] using e
        have e2 : ((m + 1 : ℕ) : ZMod s.val) = 0 := by push_cast; rw [e1]; ring
        have := Nat.le_of_dvd (by omega) ((ZMod.natCast_eq_zero_iff _ _).mp e2)
        omega
      rw [mul_one,gasSeam,if_neg hz]
  have hs : 0 < s.val := s.property
  obtain ⟨m,hm⟩ : ∃ m, s.val = m + 1 := ⟨s.val - 1, by omega⟩
  have hrep : List.replicate s.val (posDir j) = List.replicate (m+1) (posDir j) := by rw [hm]
  rw [hrep,List.replicate_succ',travel_append,hlt m (by omega),one_mul,hstop]
  change gasSeam s a (m • step j,j) * 1 = _
  have hz : (m • step j : Site s) j = -1 := by
    have e2 : ((m + 1 : ℕ) : ZMod s.val) = 0 := by rw [← hm]; exact ZMod.natCast_self _
    push_cast at e2
    have : (m : ZMod s.val) = -1 := eq_neg_of_add_eq_zero_left e2
    simpa [step_apply] using this
  rw [mul_one,gasSeam,if_pos hz]

lemma gasFlatLift_of_commuting (a : Axis → G.El)
    (comm : ∀ i j : Axis, i < j → a i * a j = a j * a i)
    (ha : (fun i => π (a i)) ∈ T) (s : Side) : GasFlatLift π T s := by
  refine ⟨gasSeam s a,?_,?_⟩
  · rintro ⟨x,⟨⟨i,j⟩,hij⟩⟩
    have hne : i ≠ j := ne_of_lt hij
    unfold faceValue
    rw [YM.Copies.face_eq,mul_inv_eq_one,mul_inv_eq_iff_eq_mul]
    simp only [gasSeam,Pi.add_apply,step_apply,if_neg hne,if_neg hne.symm,add_zero]
    by_cases hx : x i = -1 <;> by_cases hy : x j = -1 <;> simp [hx,hy,comm i j hij]
  · have hh : hol π (gasSeam s a) = fun j => π (a j) := by
      funext j
      rw [hol,gasSeam_travel]
    rw [hh]
    exact ha

end Seam

variable {L : Type*} [Group L] [Finite L] {π : G.El →* L} {F : Set G.El}

set_option maxHeartbeats 3200000 in
/-- The same sequence works for every sector admitting flat lifts. Both the
fiber measurability and the strict marked mass hypotheses are discharged. -/
theorem postingGasPositive (g : G.Simple) (R : Factor A)
    (N n h : ℕ) (cut : h ≤ N)
    (history : History G) (selected : history.Selected)
    (shares : history.levels = A.B.a)
    (size : A.B.a.S.scale h ≤ 4*A.B.a.clock.bar) (slope : 0 ≤ G.slopeConstant)
    (W : PostRep A n h)
    (live : Lives (Roof.spatial A).bake N h n W)
    (beta : W.beta = history.β N n h) (pos : ∀ U, 0 ≤ W.eval U)
    (hbar : 1 ≤ A.B.a.clock.bar) (hpen : A.B.a.clock.kernel.penalty = 401)
    (hF : Detects π F) (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    (small : ∀ i < h, priceNoise A n (noiseConstant G) i ≤ 1 / 2) :
    ∃ Q : ∀ i, i ≤ h → PostRep A n i, Q h le_rfl = W ∧
      (∀ i (hi : i ≤ h), SafePost A N n (ladderRadius A.B.a h) i (Q i hi)) ∧
      (∀ i (hi : i < h), PostEdge A n i (Q (i+1) hi) (Q i hi.le)) ∧
      ∀ T : Set (Axis → L), (∀ i ≤ h, GasFlatLift π T (A.B.a.S.side i n)) →
        (∀ i ≤ h, 0 < bucket (marked (sectorsOf A n π T)) Q i) ∧
        GasConclusion (sectorsOf A n π T) Q (priceNoise A n (noiseConstant G)) := by
  obtain ⟨Q,hq,safe,edge,budget⟩ :=
    postingGasSector g R N n h cut history selected shares size slope W live beta pos
      hbar hpen hF hp (fun q => (gas_fiber_open hp q).measurableSet) small
  refine ⟨Q,hq,safe,edge,?_⟩
  intro T lift
  have hg := marked_pos_of_flat Q safe hp lift
  exact ⟨hg,budget T hg⟩

#check postingGasPositive
#print axioms postingGasPositive
#print axioms gasFlatLift_of_commuting
end YM.PhysicalNext.Repeat.ClearanceR
