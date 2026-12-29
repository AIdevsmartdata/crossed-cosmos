import YM.Copies.L7.Vide.Euler

/-!
# Every field of small action has a small representative in the Landau gauge

`Good B U` means that some gauge transform of `U` is a small field in the Landau gauge of the flat
background `B`. Among the fields of action at most `10⁻⁵`:

* the good fields are a closed set (`isClosed_good`), by the a priori estimate;
* the fields which are not good are a closed set (`isClosed_bad`), because the gauge functional of a good field
  has only one minimum.

So the action has a minimum on the set of the fields that are not good. This minimum is a critical point of the
action, hence flat, hence good. This is a contradiction (`landau_exists`).
-/

open Quaternion Finset

noncomputable section
namespace Vide.Data

variable {G : Type*} [AddCommGroup G] [Fintype G]

/-- `U` has a small representative in the Landau gauge of the background `B`. -/
def Good (B : Data G) (U : G → Fin 4 → ℍ[ℝ]) : Prop :=
  ∃ g : G → ℍ[ℝ], (∀ x, ‖g x‖ = 1) ∧ (∀ i x, 0 ≤ (B.rel g U i x).re) ∧
    ∑ i, qua (fun x => (B.rel g U i x).im) < 1 / 10 ^ 8 ∧
    B.dv (fun i x => (B.rel g U i x).im) = 0

/-- The fields of unit quaternions with an action at most `10⁻⁵`. -/
def Adm (e : Fin 4 → G) (ζ : Fin 4 → Fin 4 → G → ℝ) : Set (G → Fin 4 → ℍ[ℝ]) :=
  {U | (∀ x i, ‖U x i‖ = 1) ∧ act e ζ U ≤ 1 / 10 ^ 5}

lemma isCompact_adm (e : Fin 4 → G) (ζ : Fin 4 → Fin 4 → G → ℝ) : IsCompact (Adm e ζ) := by
  have h1 : IsCompact {U : G → Fin 4 → ℍ[ℝ] | ∀ x i, ‖U x i‖ = 1} := by
    have : {U : G → Fin 4 → ℍ[ℝ] | ∀ x i, ‖U x i‖ = 1} = Set.pi Set.univ fun _ =>
        Set.pi Set.univ fun _ => Metric.sphere (0 : ℍ[ℝ]) 1 := by
      ext g; simp [Set.mem_pi]
    rw [this]
    exact isCompact_univ_pi fun _ => isCompact_univ_pi fun _ => isCompact_sphere _ _
  exact h1.inter_right (isClosed_le (continuous_act e ζ) continuous_const)

variable {B : Data G}

lemma dsq_nonneg (a : Fin 4 → G → ℍ[ℝ]) : 0 ≤ B.dsq a := by
  unfold dsq
  have := fun f : G → ℍ[ℝ] => nsq_nonneg f
  have h1 := this (B.D₁ 0 (a 1) - B.D₁ 1 (a 0))
  have h2 := this (B.D₁ 0 (a 2) - B.D₁ 2 (a 0))
  have h3 := this (B.D₁ 0 (a 3) - B.D₁ 3 (a 0))
  have h4 := this (B.D₁ 1 (a 2) - B.D₁ 2 (a 1))
  have h5 := this (B.D₁ 1 (a 3) - B.D₁ 3 (a 1))
  have h6 := this (B.D₁ 2 (a 3) - B.D₁ 3 (a 2))
  linarith

/-- The a priori estimate for the relative field. -/
lemma a_priori_rel (hB : B.Flat) {N m n : ℕ} (hC : B.Closed N m n) {g : G → ℍ[ℝ]}
    (hg : ∀ x, ‖g x‖ = 1) {U : G → Fin 4 → ℍ[ℝ]} (hU : ∀ x i, ‖U x i‖ = 1)
    (hr : ∀ i x, 0 ≤ (B.rel g U i x).re) (hd : B.dv (fun i x => (B.rel g U i x).im) = 0)
    (hs : ∑ i, qua (fun x => (B.rel g U i x).im) ≤ 1 / 10 ^ 8) :
    0 ≤ act B.e B.ζ U ∧
    B.dsq (fun i x => (B.rel g U i x).im) ≤ 4 * act B.e B.ζ U ∧
    ∑ i, nsq (fun x => (B.rel g U i x).im) ≤ (N : ℝ) ^ 2 * act B.e B.ζ U ∧
    ∑ i, qua (fun x => (B.rel g U i x).im) ≤ 43 * act B.e B.ζ U ^ 2 := by
  have h := a_priori hB hC (fun i x => norm_rel hg hU i x) hr hd hs
  rw [rel_mul, act_gauge B.e B.ζ hg U] at h
  refine ⟨?_, h⟩
  have := dsq_nonneg (B := B) (fun i x => (B.rel g U i x).im)
  linarith [h.1]

omit [Fintype G] in
lemma continuous_dv (B : Data G) {X : Type*} [TopologicalSpace X] {a : X → Fin 4 → G → ℍ[ℝ]}
    (ha : Continuous a) : Continuous fun t => B.dv (a t) := by
  unfold dv D₂ nabInv tauInv
  fun_prop

omit [Fintype G] in
lemma continuous_im_rel (B : Data G) (i : Fin 4) (x : G) :
    Continuous fun p : (G → ℍ[ℝ]) × (G → Fin 4 → ℍ[ℝ]) => (B.rel p.1 p.2 i x).im :=
  Quaternion.continuous_im.comp (B.continuous_rel continuous_fst continuous_snd i x)

lemma continuous_quartic (B : Data G) : Continuous fun p : (G → ℍ[ℝ]) × (G → Fin 4 → ℍ[ℝ]) =>
    ∑ i, qua (fun x => (B.rel p.1 p.2 i x).im) := by
  unfold qua
  refine continuous_finsetSum univ fun i _ => continuous_finsetSum univ fun x _ => ?_
  have := B.continuous_im_rel i x
  fun_prop

/-- The good fields of small action are a closed set. -/
lemma isClosed_good (hB : B.Flat) {N m n : ℕ} (hC : B.Closed N m n) :
    IsClosed {U | U ∈ Adm B.e B.ζ ∧ B.Good U} := by
  obtain ⟨S, hS⟩ : ∃ S : Set ((G → ℍ[ℝ]) × (G → Fin 4 → ℍ[ℝ])), S =
      ({g : G → ℍ[ℝ] | ∀ x, ‖g x‖ = 1} ×ˢ Adm B.e B.ζ) ∩
      ({p | ∀ i x, 0 ≤ (B.rel p.1 p.2 i x).re} ∩
        ({p | ∑ i, qua (fun x => (B.rel p.1 p.2 i x).im) ≤ 1 / 10 ^ 8} ∩
          {p | B.dv (fun i x => (B.rel p.1 p.2 i x).im) = 0})) := ⟨_, rfl⟩
  have hc : IsCompact S := by
    rw [hS]
    refine (isCompact_unit.prod (isCompact_adm B.e B.ζ)).inter_right ?_
    refine IsClosed.inter ?_ (IsClosed.inter ?_ ?_)
    · simp only [Set.setOf_forall]
      refine isClosed_iInter fun i => isClosed_iInter fun x => ?_
      exact isClosed_le continuous_const
        (Quaternion.continuous_re.comp (B.continuous_rel continuous_fst continuous_snd i x))
    · exact isClosed_le B.continuous_quartic continuous_const
    · refine isClosed_eq (B.continuous_dv ?_) continuous_const
      exact continuous_pi fun i => continuous_pi fun x => B.continuous_im_rel i x
  have e : {U | U ∈ Adm B.e B.ζ ∧ B.Good U} = Prod.snd '' S := by
    ext U
    constructor
    · rintro ⟨hU, g, hg, hr, hs, hd⟩
      exact ⟨(g, U), by rw [hS]; exact ⟨⟨hg, hU⟩, hr, hs.le, hd⟩, rfl⟩
    · rintro ⟨⟨g, V⟩, hp, rfl⟩
      rw [hS] at hp
      obtain ⟨⟨hg, hU⟩, hr, hs, hd⟩ := hp
      refine ⟨hU, g, hg, hr, ?_, hd⟩
      have h := a_priori_rel hB hC hg hU.1 hr hd hs
      have h1 : act B.e B.ζ V ^ 2 ≤ (1 / 10 ^ 5) ^ 2 := pow_le_pow_left₀ h.1 hU.2 2
      calc _ ≤ _ := h.2.2.2
        _ ≤ 43 * (1 / 10 ^ 5) ^ 2 := by linarith
        _ < _ := by norm_num
  rw [e]
  exact (hc.image continuous_snd).isClosed

omit [Fintype G] in
/-- The relative field for a second gauge transformation and a background with other signs. -/
lemma rel_transition {B' : Data G} (he : B'.e = B.e) {σ : Fin 4 → G → ℝ}
    (hσ : ∀ i x, B'.U x i = σ i x • B.U x i) {g g₀ : G → ℍ[ℝ]} (hg₀ : ∀ x, ‖g₀ x‖ = 1)
    (U : G → Fin 4 → ℍ[ℝ]) (i : Fin 4) (x : G) :
    g x * star (g₀ x) * B.rel g₀ U i x * star (B.sh σ (fun x => g x * star (g₀ x)) i x) =
      B'.rel g U i x := by
  simp only [rel, sh, he, hσ, Quaternion.star_smul, star_mul, star_star, mul_smul_comm, mul_assoc,
    star_mul_cancel_left (hg₀ _), star_mul_cancel_left (B.unit x i)]

/-- A minimum of the gauge functional of a good field is a constant transform of the good one. -/
lemma good_of_min (hB : B.Flat) {N m n : ℕ} (hC : B.Closed N m n) {U : G → Fin 4 → ℍ[ℝ]}
    (hU : ∀ x i, ‖U x i‖ = 1) (hG : B.Good U) {g : G → ℍ[ℝ]} (hg : ∀ x, ‖g x‖ = 1)
    (hmin : ∀ g' : G → ℍ[ℝ], (∀ x, ‖g' x‖ = 1) → B.phi g U ≤ B.phi g' U) :
    (∀ i x, 0 < (B.rel g U i x).re) ∧ ∑ i, qua (fun x => (B.rel g U i x).im) < 1 / 10 ^ 8 := by
  obtain ⟨g₀, hg₀, hr, hs, hd⟩ := hG
  have q0 : ∀ i, 0 ≤ qua (fun x => (B.rel g₀ U i x).im) := fun i =>
    sum_nonneg fun x _ => by positivity
  have hs' : ∀ i, qua (fun x => (B.rel g₀ U i x).im) ≤ 1 / 10 ^ 8 := fun i =>
    (single_le_sum (fun i _ => q0 i) (mem_univ i)).trans hs.le
  have nw := fun i x => norm_rel (B := B) hg₀ hU i x
  obtain ⟨h, hh⟩ : ∃ h : G → ℍ[ℝ], h = fun x => g x * star (g₀ x) := ⟨_, rfl⟩
  have nh : ∀ x, ‖h x‖ = 1 := fun x => by
    rw [hh]; simp only; rw [norm_mul, Quaternion.norm_star, hg, hg₀, one_mul]
  have key := no_copies hB hC nw hr hd hs' (σ := fun _ _ => 1) (fun _ _ => one_mul 1)
    (fun _ => rfl) (fun _ => rfl) nh
  have tr : ∀ i x, h x * B.rel g₀ U i x * star (B.sh (fun _ _ => 1) h i x) = B.rel g U i x := by
    intro i x
    rw [hh]
    exact rel_transition (B' := B) rfl (fun i x => (one_smul ℝ _).symm) hg₀ U i x
  have hle : ∑ i, ∑ x, (‖h x * B.rel g₀ U i x * star (B.sh (fun _ _ => 1) h i x) - 1‖ ^ 2 -
      ‖B.rel g₀ U i x - 1‖ ^ 2) ≤ 0 := by
    simp only [tr, sum_sub_distrib]
    have := hmin g₀ hg₀
    unfold phi at this
    linarith
  have zero : ∑ i, ∑ x, ‖B.sh (fun _ _ => 1) h i x - h x‖ ^ 2 = 0 :=
    le_antisymm (by linarith)
      (sum_nonneg fun i _ => sum_nonneg fun x _ => sq_nonneg _)
  have eq : ∀ i x, B.sh (fun _ _ => 1) h i x = h x := by
    intro i x
    have h1 := (sum_eq_zero_iff_of_nonneg (fun i _ => sum_nonneg fun x _ => sq_nonneg _)).1 zero i
      (mem_univ i)
    have h2 := (sum_eq_zero_iff_of_nonneg (fun x _ => sq_nonneg _)).1 h1 x (mem_univ x)
    exact sub_eq_zero.1 (norm_eq_zero.1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 h2))
  have rel_eq : ∀ i x, B.rel g U i x = h x * B.rel g₀ U i x * star (h x) := by
    intro i x; rw [← tr, eq]
  constructor
  · intro i x
    rw [rel_eq, re_conj (nh x)]
    linarith [re_large (nw i) (hr i) (hs' i) x]
  · refine lt_of_eq_of_lt ?_ hs
    refine sum_congr rfl fun i _ => sum_congr rfl fun x _ => ?_
    simp only
    rw [rel_eq, im_conj (nh x), norm_conj (nh x)]

/-- The fields of small action which are not good are a closed set. -/
lemma isClosed_bad (hB : B.Flat) {N m n : ℕ} (hC : B.Closed N m n) :
    IsClosed {U | U ∈ Adm B.e B.ζ ∧ ¬ B.Good U} := by
  obtain ⟨S, hS⟩ : ∃ S : Set ((G → ℍ[ℝ]) × (G → Fin 4 → ℍ[ℝ])), S =
      ({g : G → ℍ[ℝ] | ∀ x, ‖g x‖ = 1} ×ˢ Adm B.e B.ζ) ∩
      ({p | ∀ g' : G → ℍ[ℝ], (∀ x, ‖g' x‖ = 1) → B.phi p.1 p.2 ≤ B.phi g' p.2} ∩
        ({p | ∃ i x, (B.rel p.1 p.2 i x).re ≤ 0} ∪
          {p | 1 / 10 ^ 8 ≤ ∑ i, qua (fun x => (B.rel p.1 p.2 i x).im)})) := ⟨_, rfl⟩
  have hc : IsCompact S := by
    rw [hS]
    refine (isCompact_unit.prod (isCompact_adm B.e B.ζ)).inter_right ?_
    refine IsClosed.inter ?_ (IsClosed.union ?_ ?_)
    · simp only [Set.setOf_forall]
      refine isClosed_iInter fun g' => isClosed_iInter fun _ => ?_
      exact isClosed_le (B.continuous_phi continuous_fst continuous_snd)
        (B.continuous_phi continuous_const continuous_snd)
    · simp only [Set.setOf_exists]
      refine isClosed_iUnion_of_finite fun i => isClosed_iUnion_of_finite fun x => ?_
      exact isClosed_le
        (Quaternion.continuous_re.comp (B.continuous_rel continuous_fst continuous_snd i x))
        continuous_const
    · exact isClosed_le continuous_const B.continuous_quartic
  have e : {U | U ∈ Adm B.e B.ζ ∧ ¬ B.Good U} = Prod.snd '' S := by
    ext U
    constructor
    · rintro ⟨hU, hG⟩
      obtain ⟨g, hg, hmin⟩ := B.exists_min_gauge U
      refine ⟨(g, U), ?_, rfl⟩
      rw [hS]
      refine ⟨⟨hg, hU⟩, hmin, ?_⟩
      by_contra hcon
      rw [Set.mem_union, not_or] at hcon
      obtain ⟨h1, h2⟩ := hcon
      refine hG ⟨g, hg, fun i x => ?_, not_le.1 h2, landau_of_min hg hU.1 hmin⟩
      by_contra h3
      exact h1 ⟨i, x, (not_le.1 h3).le⟩
    · rintro ⟨⟨g, V⟩, hp, rfl⟩
      rw [hS] at hp
      obtain ⟨⟨hg, hU⟩, hmin, hor⟩ := hp
      refine ⟨hU, fun hG => ?_⟩
      have h := good_of_min hB hC hU.1 hG hg hmin
      rcases hor with ⟨i, x, h1⟩ | h1
      · exact absurd (h.1 i x) (not_lt.2 h1)
      · exact absurd h.2 (not_lt.2 h1)
  rw [e]
  exact (hc.image continuous_snd).isClosed

/-- **Small action implies a small Landau gauge.** `B z` is a finite family of flat backgrounds with the same steps
and signs. We assume that every critical point of small action is gauge equivalent to one of them. -/
theorem landau_exists {Z : Type*} [Finite Z] {B : Z → Data G} {e : Fin 4 → G}
    {ζ : Fin 4 → Fin 4 → G → ℝ} (hBe : ∀ z, (B z).e = e) (hBζ : ∀ z, (B z).ζ = ζ)
    (hB : ∀ z, (B z).Flat) {N m n : ℕ} (hC : ∀ z, (B z).Closed N m n)
    (hvac : ∀ U : G → Fin 4 → ℍ[ℝ], (∀ x i, ‖U x i‖ = 1) → act e ζ U ≤ 1 / 10 ^ 5 →
      (∀ ξ : G → Fin 4 → ℍ[ℝ], (∀ x i, (ξ x i).re = 0) →
        deriv (fun t : ℝ => act e ζ (fun x i => NormedSpace.exp (t • ξ x i) * U x i)) 0 = 0) →
      ∃ z g, (∀ x, ‖g x‖ = 1) ∧ ∀ i x, (B z).rel g U i x = 1)
    {U : G → Fin 4 → ℍ[ℝ]} (hU : ∀ x i, ‖U x i‖ = 1) (hS : act e ζ U ≤ 1 / 10 ^ 5) :
    ∃ z, (B z).Good U := by
  by_contra hbad
  have hbad' : ∀ z, ¬ (B z).Good U := not_exists.1 hbad
  have cg : IsClosed (⋃ z, {U | U ∈ Adm e ζ ∧ (B z).Good U}) := by
    refine isClosed_iUnion_of_finite fun z => ?_
    have := isClosed_good (hB z) (hC z)
    rwa [hBe z, hBζ z] at this
  have cb : IsCompact (Adm e ζ ∩ ⋂ z, {U | U ∈ Adm e ζ ∧ ¬ (B z).Good U}) := by
    refine (isCompact_adm e ζ).inter_right (isClosed_iInter fun z => ?_)
    have := isClosed_bad (hB z) (hC z)
    rwa [hBe z, hBζ z] at this
  obtain ⟨V, hV, hmin⟩ := cb.exists_isMinOn
    ⟨U, ⟨hU, hS⟩, Set.mem_iInter.2 fun z => ⟨⟨hU, hS⟩, hbad' z⟩⟩ (continuous_act e ζ).continuousOn
  obtain ⟨⟨hV1, hV2⟩, hV3⟩ := hV
  have hV4 : ∀ z, ¬ (B z).Good V := fun z => (Set.mem_iInter.1 hV3 z).2
  -- the minimum is a critical point
  have hcrit : ∀ ξ : G → Fin 4 → ℍ[ℝ], (∀ x i, (ξ x i).re = 0) →
      deriv (fun t : ℝ => act e ζ (fun x i => NormedSpace.exp (t • ξ x i) * V x i)) 0 = 0 := by
    intro ξ hξ
    obtain ⟨c, hc⟩ : ∃ c : ℝ → G → Fin 4 → ℍ[ℝ],
        c = fun t x i => NormedSpace.exp (t • ξ x i) * V x i := ⟨_, rfl⟩
    have cc : Continuous c := by
      rw [hc]
      refine continuous_pi fun x => continuous_pi fun i => ?_
      have h1 : Continuous fun t : ℝ => NormedSpace.exp (t • ξ x i) :=
        continuous_iff_continuousAt.2 fun t =>
          (hasDerivAt_exp_smul_const (𝕂 := ℝ) (ξ x i) t).continuousAt
      exact h1.mul continuous_const
    have c0 : c 0 = V := by rw [hc]; funext x i; simp
    have hnot : c 0 ∈ (⋃ z, {U | U ∈ Adm e ζ ∧ (B z).Good U})ᶜ := by
      rw [c0]
      intro h
      obtain ⟨z, hz⟩ := Set.mem_iUnion.1 h
      exact hV4 z hz.2
    have ev := cc.continuousAt.eventually (cg.isOpen_compl.mem_nhds hnot)
    have hl : IsLocalMin (fun t : ℝ => act e ζ (c t)) 0 := by
      filter_upwards [ev] with t ht
      by_contra hlt
      have hlt' : act e ζ (c t) < act e ζ (c 0) := not_le.1 hlt
      rw [c0] at hlt'
      have hun : ∀ x i, ‖c t x i‖ = 1 := fun x i => by
        rw [hc]; simp only; rw [norm_mul, norm_exp_im (hξ x i), hV1, one_mul]
      have hadm : c t ∈ Adm e ζ := ⟨hun, hlt'.le.trans hV2⟩
      have hng : ∀ z, ¬ (B z).Good (c t) := fun z hz => ht (Set.mem_iUnion.2 ⟨z, hadm, hz⟩)
      have := isMinOn_iff.1 hmin (c t) ⟨hadm, Set.mem_iInter.2 fun z => ⟨hadm, hng z⟩⟩
      exact absurd hlt' (not_lt.2 this)
    have := hl.deriv_eq_zero
    rw [hc] at this
    exact this
  -- so it is flat, and it is good
  obtain ⟨z, g, hg, h1⟩ := hvac V hV1 hV2 hcrit
  refine hV4 z ⟨g, hg, fun i x => by rw [h1]; simp, ?_, ?_⟩
  · have i1 : (1 : ℍ[ℝ]).im = 0 := by ext <;> simp
    simp [qua, h1, i1]
  · have i1 : (1 : ℍ[ℝ]).im = 0 := by ext <;> simp
    simp only [h1, i1]
    funext x
    simp [dv, D₂, nabInv, tauInv]

end Vide.Data
