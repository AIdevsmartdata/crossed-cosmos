import YM.Copies.Plaquette

/-!
# NEW FILE. All the flat finite parts with the same holonomies have the same weight

`sector_mass` : the integral of a gauge invariant function over the sector with holonomies `h` is a number `orbits Ω n`,
which does not depend on `h`, times the integral over the fields whose finite part is the seam field `seam h`:
`h μ` on the links of axis `μ` which start at the last site, zero elsewhere.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology Classical

/-! ### Functions on `ℤ⁴` which do not change along the steps -/

lemma const_of_steps {X : Type*} (f : Cover → X) (h : ∀ y j, f (y + step j) = f y) (y : Cover) : f y = f 0 := by
  have h1 (j : Axis) (m : ℤ) : ∀ y : Cover, f (y + m • step j) = f y := by
    induction m using Int.induction_on with
    | zero => intro y; simp
    | succ m ih => intro y; rw [add_smul, one_smul, ← add_assoc, h, ih]
    | pred m ih =>
      intro y
      have h2 := h (y + (-(m:ℤ) - 1) • step j) j
      rw [← h2, add_assoc, ← add_one_zsmul, sub_add_cancel, ih]
  have e : y = 0 + y 0 • step 0 + y 1 • step 1 + y 2 • step 2 + y 3 • step 3 := by
    funext i; fin_cases i <;> simp [step_apply]
  rw [e, h1, h1, h1, h1]

section flatQ
variable {Q : Type*} [CommGroup Q] {n : Side}

lemma travel_mul {R : Type*} [AddCommGroup R] [One R] (σ τ : Links R Q) (x : Four R) (w : Walk) :
    travel (fun e => σ e * τ e) x w = travel σ x w * travel τ x w := by
  induction w generalizing x with
  | nil => simp [travel]
  | cons d w ih =>
    rw [travel, travel, travel, ih]
    have : d.read (fun e => σ e * τ e) x = d.read σ x * d.read τ x := by
      rcases d with ⟨i,b|b⟩
      · rfl
      · change (σ _ * τ _)⁻¹ = (σ _)⁻¹ * (τ _)⁻¹; exact mul_inv _ _
    rw [this]; exact mul_mul_mul_comm _ _ _ _

lemma travel_inv {R : Type*} [AddCommGroup R] [One R] (σ : Links R Q) (x : Four R) (w : Walk) :
    travel (fun e => (σ e)⁻¹) x w = (travel σ x w)⁻¹ := by
  induction w generalizing x with
  | nil => simp [travel]
  | cons d w ih =>
    rw [travel, travel, ih, mul_inv]; congr 1
    rcases d with ⟨i,b|b⟩ <;> rfl

lemma gauge_solve (r s s' u : Q) : r * u * (r * (s * s'⁻¹))⁻¹ = s' ↔ u = s := by
  rw [mul_inv, mul_inv, inv_inv, mul_comm r u, mul_assoc, mul_inv_cancel_left, ← mul_assoc]
  constructor
  · intro h; exact mul_inv_eq_one.mp (mul_eq_right.mp h)
  · rintro rfl; rw [mul_inv_cancel, one_mul]

/-- A flat connection on the torus with trivial holonomies is a pure gauge. -/
theorem pure_gauge (τ : Links (Per n) Q) (hf : ∀ p : Face (Per n), faceValue τ p = 1)
    (hh : ∀ i, travel τ 0 (List.replicate n.val (posDir i)) = 1) :
    ∃ r : Site n → Q, ∀ x i, r x * τ (x,i) = r (x + step i) := by
  let W : Links ℤ Q := expandAt 0 τ
  have hW : ∀ p : Face ℤ, faceValue W p = 1 := fun p => by
    have : faceValue W p = faceValue τ (wrap n p.1 + 0, p.2) := travel_at _ _ _ _
    rw [this]; exact hf _
  let κ : Cover → Q := fun y => travel W 0 (route 0 y 1)
  have hκ (y : Cover) (i : Axis) : κ y * W (y,i) = κ (y + step i) := poincare hW y i
  have hκ0 : κ 0 = 1 := by
    have : route (0:Cover) 0 1 = [] := by unfold route axisRoute; simp [straight, allAxes]
    change travel W 0 (route 0 0 1) = 1; rw [this]; rfl
  have hper (y : Cover) (i : Axis) : W (y + n.val • step i, i) = W (y,i) := by
    change τ (wrap n (y + n.val • step i) + 0, i) = τ (wrap n y + 0, i)
    congr 2; rw [map_add, map_nsmul, wrap_step]
    have : n.val • (step i : Site n) = 0 := by funext j; simp [step_apply]
    rw [this, add_zero]
  have hperj (y : Cover) (i j : Axis) : W (y + n.val • step i, j) = W (y,j) := by
    change τ (wrap n (y + n.val • step i) + 0, j) = τ (wrap n y + 0, j)
    congr 2; rw [map_add, map_nsmul, wrap_step]
    have : n.val • (step i : Site n) = 0 := by funext j; simp [step_apply]
    rw [this, add_zero]
  -- the transport along the axis `i`
  have hline (i : Axis) (m : ℕ) : travel W 0 (List.replicate m (posDir i)) = κ (m • step i) := by
    induction m with
    | zero => simp [travel, hκ0]
    | succ m ih =>
      rw [List.replicate_succ', travel_append, stop_axis, zero_add, ih]
      change κ (m • step i) * (W (m • step i, i) * 1) = _
      rw [mul_one, hκ, succ_nsmul]
  have hn (i : Axis) : κ (n.val • step i) = 1 := by
    rw [← hline]
    have : travel W 0 (List.replicate n.val (posDir i)) = travel τ (wrap n 0 + 0) (List.replicate n.val (posDir i)) := travel_at _ _ _ _
    rw [this, map_zero, add_zero, hh]
  have hshift (i : Axis) (y : Cover) : κ (y + n.val • step i) = κ y := by
    have h1 := const_of_steps (fun y => κ (y + n.val • step i) * (κ y)⁻¹) (fun y j => by
      rw [show y + step j + n.val • step i = y + n.val • step i + step j by abel, ← hκ, ← hκ y j, hperj, mul_inv]
      rw [mul_mul_mul_comm, mul_inv_cancel, mul_one]) y
    rw [zero_add, hn, hκ0, inv_one, mul_one, mul_inv_eq_one] at h1
    exact h1
  have hwrap (y v : Cover) : κ (y + n.val • v) = κ y := by
    have h1 := const_of_steps (fun v => κ (y + n.val • v)) (fun v j => by
      rw [smul_add, ← add_assoc, hshift]) v
    rwa [smul_zero, add_zero] at h1
  refine ⟨fun x => κ (lift x), fun x i => ?_⟩
  have h1 := hκ (lift x) i
  have h2 : W (lift x, i) = τ (x,i) := by
    change τ (wrap n (lift x) + 0, i) = _; rw [wrap_lift, add_zero]
  rw [h2] at h1
  change κ (lift x) * τ (x,i) = κ (lift (x + step i))
  rw [h1]
  -- `lift x + step i` and `lift (x + step i)` differ by a period
  have h3 : wrap n (lift x + step i) = wrap n (lift (x + step i)) := by rw [map_add, wrap_lift, wrap_step, wrap_lift]
  have h4 (j : Axis) : (n.val : ℤ) ∣ (lift (x + step i)) j - (lift x + step i : Cover) j :=
    (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp (congr_fun h3 j)
  choose v hv using h4
  have h5 : lift (x + step i) = lift x + step i + n.val • v := by
    funext j; have := hv j
    change lift (x + step i) j = (lift x + step i : Cover) j + n.val • v j
    rw [nsmul_eq_mul]; linarith
  rw [h5, hwrap]
end flatQ

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

lemma cls_add (b b' : Fin3 Ω) : cls Ω (b + b') = cls Ω b * cls Ω b' := by
  obtain ⟨g,hg⟩ := T_mul Ω 1 1 b.1 b'.1 b.2.1 b'.2.1 b.2.2 b'.2.2
  have : elt 1 b * elt 1 b' = elt g (b + b') := mt_inj Ω (by rw [mt_mul, mt_elt, mt_elt, hg]; rfl)
  rw [← proj_elt Ω g, ← this, map_mul]; rfl

lemma cls_zero : cls Ω 0 = 1 := by
  have := cls_add Ω 0 0
  rw [add_zero] at this
  exact (mul_eq_left.mp this.symm)

lemma cls_surj (q : Part Ω) : ∃ b, cls Ω b = q := by
  obtain ⟨u,rfl⟩ := QuotientGroup.mk'_surjective (K Ω) q
  obtain ⟨g,a,α,γ,h⟩ := mt_form Ω u
  refine ⟨(a,α,γ), ?_⟩
  rw [← proj_elt Ω g]
  exact congr_arg (proj Ω) (mt_inj Ω h.symm)

instance partComm : CommGroup (Part Ω) :=
  { (inferInstance : Group (Part Ω)) with
    mul_comm := fun q q' => by
      obtain ⟨b,rfl⟩ := cls_surj Ω q
      obtain ⟨b',rfl⟩ := cls_surj Ω q'
      rw [← cls_add, ← cls_add, add_comm] }

variable {n : Side}

/-- Flat finite parts with holonomies `h`. -/
def Flats (n : Side) (h : Axis → Part Ω) : Set (Links (Per n) (Part Ω)) :=
  {σ | (∀ p : Face (Per n), faceValue σ p = 1) ∧ ∀ i, travel σ 0 (List.replicate n.val (posDir i)) = h i}

/-- The fields with finite part `σ`. -/
def Fib (σ : Links (Per n) (Part Ω)) : Set (Config (groupe Ω) n) := {U | ∀ e, proj Ω (U e) = σ e}

lemma fib_meas (σ : Links (Per n) (Part Ω)) : MeasurableSet (Fib Ω σ) := by
  have : Fib Ω σ = ⋂ e, {U : Config (groupe Ω) n | proj Ω (U e) = σ e} := by ext U; simp [Fib]
  rw [this]
  refine MeasurableSet.iInter fun e => ?_
  have hm : Measurable fun U : Config (groupe Ω) n => U e := measurable_pi_apply e
  exact hm (fibers Ω (σ e))

lemma sec_flats (h : Axis → Part Ω) : Sec (proj Ω) n {h} = ⋃ σ ∈ Flats Ω n h, Fib Ω σ := by
  ext U
  constructor
  · rintro ⟨h1,h2⟩
    refine mem_iUnion₂.mpr ⟨fun e => proj Ω (U e), ⟨fun p => ?_, fun i => ?_⟩, fun e => rfl⟩
    · unfold faceValue; rw [travel_map (proj Ω)]; exact h1 p
    · rw [travel_map (proj Ω)]; exact congr_fun h2 i
  · intro hU
    obtain ⟨σ,⟨h1,h2⟩,h3⟩ := mem_iUnion₂.mp hU
    have e : σ = fun e => proj Ω (U e) := funext fun e => (h3 e).symm
    subst e
    refine ⟨fun p => ?_, funext fun i => ?_⟩
    · have := h1 p; unfold faceValue at this; rw [travel_map (proj Ω)] at this; exact this
    · have := h2 i; rw [travel_map (proj Ω)] at this; exact this

/-- Gauge equivalence of the flat parts with the same holonomies. -/
lemma same_mass {h : Axis → Part Ω} {σ σ' : Links (Per n) (Part Ω)} (hσ : σ ∈ Flats Ω n h) (hσ' : σ' ∈ Flats Ω n h)
    {F : Config (groupe Ω) n → ℝ} (hF : ∀ t U, F (gauge t U) = F U) :
    ∫ U in Fib Ω σ, F U ∂prior (groupe Ω) n = ∫ U in Fib Ω σ', F U ∂prior (groupe Ω) n := by
  obtain ⟨r,hr⟩ := pure_gauge (fun e => σ e * (σ' e)⁻¹)
    (fun p => by unfold faceValue; rw [travel_mul, travel_inv]; have h1 := hσ.1 p; have h2 := hσ'.1 p; unfold faceValue at h1 h2; rw [h1, h2]; simp)
    (fun i => by rw [travel_mul, travel_inv, hσ.2 i, hσ'.2 i, mul_inv_cancel])
  choose t ht using fun x => QuotientGroup.mk'_surjective (K Ω) (r x)
  have hg : ∀ U : Config (groupe Ω) n, gauge t U ∈ Fib Ω σ' ↔ U ∈ Fib Ω σ := by
    intro U
    refine forall_congr' fun e => ?_
    obtain ⟨x,i⟩ := e
    have h1 : proj Ω (gauge t U (x,i)) = r x * proj Ω (U (x,i)) * (r (x + step i))⁻¹ := by
      change proj Ω (t x * U (x,i) * (t (x + step i))⁻¹) = _
      rw [map_mul, map_mul, map_inv]
      rw [show proj Ω (t x) = r x from ht x, show proj Ω (t (x + step i)) = r (x + step i) from ht _]
    rw [h1, ← hr x i]; exact gauge_solve _ _ _ _
  have hmp := prior_gauge (G := groupe Ω) t
  have hset : (gauge t) ⁻¹' (Fib Ω σ') = Fib Ω σ := by ext U; exact hg U
  rw [← integral_indicator (fib_meas Ω σ), ← integral_indicator (fib_meas Ω σ')]
  have hmeq := hmp.map_eq
  have hinvg : Function.LeftInverse (gauge (K := (groupe Ω).El) (R := Per n) t) (gauge fun x => (t x)⁻¹) := by
    intro U; funext e; simp [Lattice.gauge, mul_assoc]
  let E : Config (groupe Ω) n ≃ᵐ Config (groupe Ω) n :=
    { toFun := gauge t
      invFun := gauge fun x => (t x)⁻¹
      left_inv := by intro U; funext e; simp [Lattice.gauge, mul_assoc]
      right_inv := hinvg
      measurable_toFun := hmp.measurable
      measurable_invFun := (prior_gauge (G := groupe Ω) fun x => (t x)⁻¹).measurable }
  have hE : MeasurePreserving E (prior (groupe Ω) n) (prior (groupe Ω) n) := hmp
  rw [← hE.integral_comp' (Fib Ω σ' |>.indicator F)]
  refine integral_congr_ae (Eventually.of_forall fun U => ?_)
  change (Fib Ω σ).indicator F U = (Fib Ω σ').indicator F (gauge t U)
  by_cases hU : U ∈ Fib Ω σ
  · rw [indicator_of_mem hU, indicator_of_mem ((hg U).mpr hU), hF]
  · rw [indicator_of_notMem hU, indicator_of_notMem fun h => hU ((hg U).mp h)]

/-! ### The seam field -/

variable {Ω}
/-- `h μ` on the links of axis `μ` from the last site, zero elsewhere. -/
def seam (n : Side) (h : Axis → Fin3 Ω) : Edge (Site n) → Fin3 Ω := fun e => if e.1 e.2 = -1 then h e.2 else 0

omit [Fintype Ω] [DecidableEq Ω] in
lemma seam_flat (h : Axis → Fin3 Ω) : FlatPart (seam n h) := by
  rintro ⟨x,⟨⟨i,j⟩,hij⟩⟩
  have hne : i ≠ j := ne_of_lt hij
  simp only [seam, Pi.add_apply, step_apply, if_neg hne, if_neg hne.symm, add_zero]
  exact add_comm _ _

lemma seam_flats (h : Axis → Fin3 Ω) (hn : 2 ≤ n.val) : (fun e => cls Ω (seam n h e)) ∈ Flats Ω n fun i => cls Ω (h i) := by
  constructor
  · intro p
    unfold faceValue
    rw [face_eq]
    have h1 := seam_flat (n := n) h p
    have h2 := congr_arg (cls Ω) h1
    rw [cls_add, cls_add] at h2
    rw [h2, mul_inv_eq_one, mul_inv_eq_iff_eq_mul]
  · intro i
    have hstop (m : ℕ) : stop (0 : Site n) (List.replicate m (posDir i)) = m • step i := by
      induction m with
      | zero => simp [stop]
      | succ m ih => rw [List.replicate_succ', stop_append, ih, succ_nsmul]; rfl
    have hlt (m : ℕ) (hm : m < n.val) : travel (fun e => cls Ω (seam n h e)) 0 (List.replicate m (posDir i)) = 1 := by
      induction m with
      | zero => rfl
      | succ m ih =>
        rw [List.replicate_succ', travel_append, ih (by omega), one_mul, hstop]
        change cls Ω (seam n h (m • step i, i)) * 1 = 1
        rw [mul_one]
        have hz : ¬ ((m • step i : Site n) i = -1) := by
          intro e
          have e1 : ((m : ZMod n.val)) = -1 := by simpa [step_apply] using e
          have e2 : ((m + 1 : ℕ) : ZMod n.val) = 0 := by push_cast; rw [e1]; ring
          have := Nat.le_of_dvd (by omega) ((ZMod.natCast_eq_zero_iff _ _).mp e2)
          omega
        unfold seam; rw [if_neg hz, cls_zero]
    obtain ⟨m,hm⟩ : ∃ m, n.val = m + 1 := ⟨n.val - 1, by omega⟩
    have hrep : List.replicate n.val (posDir i) = List.replicate (m+1) (posDir i) := by rw [hm]
    rw [hrep, List.replicate_succ', travel_append, hlt m (by omega), one_mul, hstop]
    change cls Ω (seam n h (m • step i, i)) * 1 = _
    rw [mul_one]
    have hz : (m • step i : Site n) i = -1 := by
      have e2 : ((m + 1 : ℕ) : ZMod n.val) = 0 := by rw [← hm]; exact ZMod.natCast_self _
      push_cast at e2
      have : ((m : ZMod n.val)) = -1 := eq_neg_of_add_eq_zero_left e2
      simpa [step_apply] using this
    unfold seam; rw [if_pos hz]

variable (Ω) in
/-- The number of flat finite parts without holonomy. -/
def orbits (n : Side) : ℕ := (Set.toFinite (Flats Ω n 1)).toFinset.card

lemma flats_card (h : Axis → Fin3 Ω) (hn : 2 ≤ n.val) : (Set.toFinite (Flats Ω n fun i => cls Ω (h i))).toFinset.card = orbits Ω n := by
  let s : Links (Per n) (Part Ω) := fun e => cls Ω (seam n h e)
  have hs := seam_flats (n := n) h hn
  unfold orbits
  have hf (p : Face (Per n)) : travel s p.1 (square p.2.val.1 p.2.val.2) = 1 := hs.1 p
  refine Finset.card_bij' (fun σ _ => fun e => σ e * (s e)⁻¹) (fun σ _ => fun e => σ e * s e) ?_ ?_ ?_ ?_
  · intro σ hσ
    have hσ : σ ∈ Flats Ω n fun i => cls Ω (h i) := by simpa using hσ
    have hσ1 (p : Face (Per n)) : travel σ p.1 (square p.2.val.1 p.2.val.2) = 1 := hσ.1 p
    suffices (fun e => σ e * (s e)⁻¹) ∈ Flats Ω n 1 by simpa using this
    refine ⟨fun p => ?_, fun i => ?_⟩
    · unfold faceValue; rw [travel_mul σ (fun e => (s e)⁻¹), travel_inv, hσ1, hf, inv_one, mul_one]
    · rw [travel_mul σ (fun e => (s e)⁻¹), travel_inv, hσ.2 i, hs.2 i, mul_inv_cancel]; rfl
  · intro σ hσ
    have hσ : σ ∈ Flats Ω n 1 := by simpa using hσ
    have hσ1 (p : Face (Per n)) : travel σ p.1 (square p.2.val.1 p.2.val.2) = 1 := hσ.1 p
    suffices (fun e => σ e * s e) ∈ Flats Ω n fun i => cls Ω (h i) by simpa using this
    refine ⟨fun p => ?_, fun i => ?_⟩
    · unfold faceValue; rw [travel_mul σ s, hσ1, hf, mul_one]
    · rw [travel_mul σ s, hσ.2 i, hs.2 i]; exact one_mul _
  · intro σ _; funext e; exact inv_mul_cancel_right _ _
  · intro σ _; funext e; exact mul_inv_cancel_right _ _

/-- **The sector as one integral over the seam field.** -/
theorem sector_mass (h : Axis → Fin3 Ω) (hn : 2 ≤ n.val) {F : Config (groupe Ω) n → ℝ}
    (hF : ∀ t U, F (gauge t U) = F U) (hi : Integrable F (prior (groupe Ω) n)) :
    ∫ U in Sec (proj Ω) n {fun i => cls Ω (h i)}, F U ∂prior (groupe Ω) n =
      orbits Ω n * ∫ U in Over Ω (seam n h), F U ∂prior (groupe Ω) n := by
  have hfin : Sec (proj Ω) n {fun i => cls Ω (h i)} = ⋃ σ ∈ (Set.toFinite (Flats Ω n fun i => cls Ω (h i))).toFinset, Fib Ω σ := by
    rw [sec_flats]; simp
  rw [hfin, integral_biUnion_finset _ (fun σ _ => fib_meas Ω σ) (fun σ _ σ' _ hne => ?_) (fun σ _ => hi.integrableOn)]
  · have hs := seam_flats (n := n) h hn
    rw [Finset.sum_congr rfl fun σ hσ => same_mass Ω (by simpa using hσ) hs hF, Finset.sum_const, flats_card h hn, nsmul_eq_mul]
    rfl
  · refine disjoint_left.mpr fun U h1 h2 => hne (funext fun e => (h1 e).symm.trans (h2 e))
end YM.Copies
