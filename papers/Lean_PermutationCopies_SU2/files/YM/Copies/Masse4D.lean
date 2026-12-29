import YM.Copies.Raccord
import YM.Copies.Limite
import YM.Copies.Course

/-!
# NEW FILE. The four-dimensional chain, with the middle (M4) as the only hypothesis

The copies group has 768 copies of SU(2), permuted by `ℤ/12 × (ℤ/4)³`. In ONE theory, at ONE bare coupling, on ONE cubic
torus of side `l`, the sector `aS` is four boxes `3l × 4l × 4l × 4l` and the sector `aC` is three boxes `4l × 4l × 4l × 4l`.
Along the histories of the public renormalization the two sector probabilities have limits when the cutoff is removed.
`M4` : for one history and one period, the first limit is less than `1.014` times the second.
`chaine_4D` : M4 and the one-box theorem give a gap of the SU(2) transfer operator which is uniform in the volume and
in the lattice spacing: at least `1/(10 b)` in the unit where the lattice spacing is `1/D J`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology

/-! ### The probability of a rectangular sector -/

section prob
variable {Ω : Type} [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

lemma orbits_pos (n : Side) (hn : 2 ≤ n.val) : 0 < orbits Ω n := by
  unfold orbits
  refine Finset.card_pos.mpr ⟨fun e => cls Ω (seam n (0 : Axis → Fin3 Ω) e), ?_⟩
  have h := seam_flats (n := n) (0 : Axis → Fin3 Ω) hn
  have h1 : (fun i => cls Ω ((0 : Axis → Fin3 Ω) i)) = 1 := funext fun i => cls_zero Ω
  rw [h1] at h
  simpa using h

variable (Ω) in
lemma massK_pos : 0 < massK Ω := by
  unfold massK
  refine ENNReal.toNNReal_pos ?_ (measure_ne_top _ _)
  exact ((open_K Ω).measure_pos (groupe Ω).probHaar ⟨1, (K Ω).one_mem⟩).ne'

variable (Ω) in
/-- The factor which is common to all the sectors. -/
def commun (n : Side) (β : ℝ) : ℝ :=
  orbits Ω n * (massK Ω : ℝ) ^ Fintype.card (Edge (Site n)) / partition (groupe Ω) n β

lemma commun_pos (n : Side) (hn : 2 ≤ n.val) (β : ℝ) : 0 < commun Ω n β := by
  unfold commun
  have h1 : (0:ℝ) < orbits Ω n := by exact_mod_cast orbits_pos n hn
  have h2 : (0:ℝ) < massK Ω := by exact_mod_cast massK_pos Ω
  exact div_pos (mul_pos h1 (pow_pos h2 _)) (partition_pos β)

/-- **L1 for rectangular sectors without flux.** -/
theorem sector_prob {a : Axis → Ω} {r : Axis → ℕ} [∀ μ, NeZero (r μ)] {C : Type} [Fintype C] (Na : Nappe a r C)
    (n : Side) (hn : 2 ≤ n.val) (β : ℝ) :
    (law (groupe Ω) n β).real (Sec (proj Ω) n {fun μ => cls Ω (transl a μ)}) =
      commun Ω n β * boxW (β / Fintype.card Ω) (longs n r) ^ Fintype.card C := by
  rw [law_real β (sec_meas (fibers Ω) _), sector_mass (transl a) hn (fun t U => bare_gauge β U t) (bare_integrable β),
    over_cover (seam_flat (transl a)) β]
  have h := rect_cover (n := n) Na (β / Fintype.card Ω)
  simp only [neg_mul] at h ⊢
  rw [h]; unfold commun; ring
end prob

/-! ### The two sectors -/

/-- The 768 copies. -/
abbrev Om4 := ZMod 12 × ZMod 4 × ZMod 4 × ZMod 4

/-- Translations: `t` on the first factor, the generators of the other factors. -/
abbrev axes4 (t : ZMod 12) : Axis → Om4 := ![(t,0,0,0), (0,1,0,0), (0,0,1,0), (0,0,0,1)]
abbrev feuillets (r : ℕ) : Axis → ℕ := ![r,4,4,4]

instance feuillets_ne (r : ℕ) [NeZero r] (μ : Axis) : NeZero (feuillets r μ) := by
  fin_cases μ <;> (dsimp [feuillets]; infer_instance)

def nappeOf {r : ℕ} {C : Type} {t : ZMod 12} (ψ : ZMod r × C ≃ ZMod 12) (h : ∀ j c, ψ (j - 1, c) = ψ (j,c) - t) :
    Nappe (axes4 t) (feuillets r) C where
  ψ :=
    { toFun := fun p => (ψ (p.1 0, p.2), p.1 1, p.1 2, p.1 3)
      invFun := fun x => (fun μ => match μ with
        | 0 => (ψ.symm x.1).1
        | 1 => x.2.1
        | 2 => x.2.2.1
        | 3 => x.2.2.2, (ψ.symm x.1).2)
      left_inv := by
        rintro ⟨j,c⟩
        refine Prod.ext (funext fun μ => ?_) ?_
        · fin_cases μ
          · change (ψ.symm (ψ (j 0, c))).1 = j 0; rw [Equiv.symm_apply_apply]
          · rfl
          · rfl
          · rfl
        · change (ψ.symm (ψ (j 0, c))).2 = c; rw [Equiv.symm_apply_apply]
      right_inv := by
        rintro ⟨x0,x1,x2,x3⟩
        exact Prod.ext (ψ.apply_symm_apply x0) rfl }
  shift := by
    intro j c μ
    let j' : (μ : Axis) → ZMod (feuillets r μ) := j - Pi.single μ 1
    have hs (ν : Axis) : j' ν = if ν = μ then j ν - 1 else j ν := by
      by_cases hν : ν = μ
      · subst hν; simp [j']
      · simp [j', hν]
    have e0 := hs 0; have e1 := hs 1; have e2 := hs 2; have e3 := hs 3
    change ((ψ (j' 0, c), j' 1, j' 2, j' 3) : Om4) = ((ψ (j 0, c), j 1, j 2, j 3) : Om4) - axes4 t μ
    rw [e0, e1, e2, e3]
    let x0 : ZMod r := j 0
    let x1 : ZMod 4 := j 1
    let x2 : ZMod 4 := j 2
    let x3 : ZMod 4 := j 3
    fin_cases μ
    · change ((ψ (x0 - 1, c), x1, x2, x3) : Om4) = (ψ (x0, c) - t, x1 - 0, x2 - 0, x3 - 0)
      rw [h, sub_zero, sub_zero, sub_zero]
    · change ((ψ (x0, c), x1 - 1, x2, x3) : Om4) = (ψ (x0, c) - 0, x1 - 1, x2 - 0, x3 - 0)
      rw [sub_zero, sub_zero, sub_zero]
    · change ((ψ (x0, c), x1, x2 - 1, x3) : Om4) = (ψ (x0, c) - 0, x1 - 0, x2 - 1, x3 - 0)
      rw [sub_zero, sub_zero, sub_zero]
    · change ((ψ (x0, c), x1, x2, x3 - 1) : Om4) = (ψ (x0, c) - 0, x1 - 0, x2 - 0, x3 - 1)
      rw [sub_zero, sub_zero, sub_zero]

/-- Four orbits of three sheets. -/
def psiS : ZMod 3 × Fin 4 ≃ ZMod 12 := Equiv.ofBijective (fun p => ((4 * p.1.val + p.2.val : ℕ) : ZMod 12)) (by decide)
/-- Three orbits of four sheets. -/
def psiC : ZMod 4 × Fin 3 ≃ ZMod 12 := Equiv.ofBijective (fun p => ((3 * p.1.val + p.2.val : ℕ) : ZMod 12)) (by decide)
lemma psiS_shift : ∀ j c, psiS (j - 1, c) = psiS (j,c) - 4 := by decide
lemma psiC_shift : ∀ j c, psiC (j - 1, c) = psiC (j,c) - 3 := by decide

def nappeS : Nappe (axes4 4) (feuillets 3) (Fin 4) := nappeOf psiS psiS_shift
def nappeC : Nappe (axes4 3) (feuillets 4) (Fin 3) := nappeOf psiC psiC_shift

/-- The sectors: four boxes `3l × (4l)³`, and three boxes `(4l)⁴`. -/
def secS (n : Side) : Set (Config (groupe Om4) n) := Sec (proj Om4) n {fun μ => cls Om4 (transl (axes4 4) μ)}
def secC (n : Side) : Set (Config (groupe Om4) n) := Sec (proj Om4) n {fun μ => cls Om4 (transl (axes4 3) μ)}

lemma card_Om4 : Fintype.card Om4 = 768 := by
  simp only [Fintype.card_prod, ZMod.card]

lemma boxW_congr (β : ℝ) {L L' : Fin 4 → ℕ} (h : L = L') [h1 : ∀ i, NeZero (L i)] [h2 : ∀ i, NeZero (L' i)] :
    boxW β L = boxW β L' := by subst h; rfl

lemma prob_S (n : Side) (hn : 2 ≤ n.val) (β : ℝ) :
    (law (groupe Om4) n β).real (secS n) = commun Om4 n β *
      OneSmallBox.Z (β/768) (3*n.val) (4*n.val) (4*n.val) (4*n.val) ^ 4 := by
  have h := sector_prob nappeS n hn β
  rw [card_Om4, Fintype.card_fin] at h
  haveI h3 : NeZero (3*n.val) := ⟨Nat.mul_ne_zero (by norm_num) n.property.ne'⟩
  haveI h4 : NeZero (4*n.val) := ⟨Nat.mul_ne_zero (by norm_num) n.property.ne'⟩
  rw [← boxW_eq, boxW_congr _ (show (![3*n.val,4*n.val,4*n.val,4*n.val] : Fin 4 → ℕ) = longs n (feuillets 3) from by
    funext i; fin_cases i <;> rfl)]
  exact_mod_cast h

lemma prob_C (n : Side) (hn : 2 ≤ n.val) (β : ℝ) :
    (law (groupe Om4) n β).real (secC n) = commun Om4 n β *
      OneSmallBox.Z (β/768) (4*n.val) (4*n.val) (4*n.val) (4*n.val) ^ 3 := by
  have h := sector_prob nappeC n hn β
  rw [card_Om4, Fintype.card_fin] at h
  haveI h4 : NeZero (4*n.val) := ⟨Nat.mul_ne_zero (by norm_num) n.property.ne'⟩
  rw [← boxW_eq, boxW_congr _ (show (![4*n.val,4*n.val,4*n.val,4*n.val] : Fin 4 → ℕ) = longs n (feuillets 4) from by
    funext i; fin_cases i <;> rfl)]
  exact_mod_cast h

/-! ### The histories -/

/-- The renormalization histories in use: selected (public files), with the noise at penalty one, starting at the
effective coupling `x` on the smallest torus, and whose densities at fixed level converge when the cutoff is removed. -/
structure Good (x : ℝ) (H : History (groupe Om4)) : Prop where
  selected : H.Selected
  bar : H.levels.clock.bar = x
  penalty : H.levels.clock.kernel.penalty = 1
  settles : Settles H

/-- Such histories exist for every large `x`. -/
theorem good_exists : ∃ x₁ : ℝ, ∀ x : ℝ, x₁ ≤ x → ∃ H : History (groupe Om4), Good x H := by
  obtain ⟨s,D,θ,C,x₁,A,-,-,h⟩ := YM.PhysicalNext.Repeat.Legato.smallTorusWith (P := Settles) (groupe_simple Om4)
    (YM.PhysicalNext.Repeat.Legato.everyPaidLevelLimit (groupe_simple Om4) one_pos)
  refine ⟨x₁, fun x hx => ?_⟩
  obtain ⟨H,h1,h2,h3,h4,-⟩ := h x hx
  exact ⟨H,⟨h1,h3,h4,h2⟩⟩

/-- The probability of a set of sectors at the finest of `J` levels, on the torus of period `p`. -/
def probS (H : History (groupe Om4)) (p J : ℕ) : ℝ := (law (groupe Om4) (H.S.side J p) (H.β J p J)).real (secS _)
def probC (H : History (groupe Om4)) (p J : ℕ) : ℝ := (law (groupe Om4) (H.S.side J p) (H.β J p J)).real (secC _)

lemma sector_converges {x : ℝ} (hx : 1 ≤ x) {H : History (groupe Om4)} (h : Good x H) (p : ℕ) :
    (∃ ℓ : ℝ, Tendsto (probS H p) atTop (𝓝 ℓ)) ∧ ∃ ℓ : ℝ, Tendsto (probC H p) atTop (𝓝 ℓ) := by
  have hprice : ∀ u : (groupe Om4).El, proj Om4 u ≠ 1 → 1 ≤ (groupe Om4).price u :=
    fun u hu => (price_one Om4 u fun h => hu ((proj_one Om4 u).mpr h)).ge
  have hs := slope_large Om4 (by rw [card_Om4]; norm_num)
  have hb : 1 ≤ H.levels.clock.bar := by rw [h.bar]; exact hx
  exact ⟨sector_limits (detects Om4) (fibers Om4) hprice hs H h.selected hb h.penalty h.settles p _,
    sector_limits (detects Om4) (fibers Om4) hprice hs H h.selected hb h.penalty h.settles p _⟩

/-- **M4 is an inequality between two numbers which exist.** For every large `x` there is a history `Good x H`, and for
every period both limits exist. -/
theorem m4_well_posed : ∃ x₁ : ℝ, ∀ x : ℝ, x₁ ≤ x → ∃ H : History (groupe Om4), Good x H ∧ ∀ p : ℕ,
    (∃ pS : ℝ, Tendsto (probS H p) atTop (𝓝 pS)) ∧ ∃ pC : ℝ, Tendsto (probC H p) atTop (𝓝 pC) := by
  obtain ⟨x₁,h⟩ := good_exists
  refine ⟨max x₁ 1, fun x hx => ?_⟩
  obtain ⟨H,hH⟩ := h x ((le_max_left _ _).trans hx)
  exact ⟨H, hH, fun p => sector_converges ((le_max_right _ _).trans hx) hH p⟩

/-- **The middle (M4).** For some history and some period, the limit of the probability of the four boxes
`3l × (4l)³` is less than `1.014` times the limit of the probability of the three boxes `(4l)⁴`.
This is NOT proved. -/
def M4 : Prop := ∃ x : ℝ, 1 ≤ x ∧ ∃ H : History (groupe Om4), Good x H ∧ ∃ (p : ℕ) (pS pC : ℝ),
  Tendsto (probS H p) atTop (𝓝 pS) ∧ Tendsto (probC H p) atTop (𝓝 pC) ∧ pS < 1.014 * pC

/-- The one-box theorem of the project, first test, gap part (statement). -/
def OneBox : Prop := ∀ β : ℝ, 0 ≤ β → ∀ n : ℕ, 0 < n → 4 ∣ n → OneSmallBox.OneBoxRatio β n → OneSmallBox.GapConclusion β n

/-- **The conclusion: a gap uniform in the volume and in the lattice spacing.** There are a number `b`, lattice spacings
`1/D J → 0` and bare couplings `β J` which follow asymptotic freedom, such that for all large `J` and all even sides
`M₁, M₂, M₃ ≥ 4 b D J` (in lattice units) the transfer operator of SU(2) lattice gauge theory at the coupling `β J` has a
simple largest eigenvalue and the gap `1/(10 b D J)`, that is `1/(10 b)` in the unit where the lattice spacing is `1/D J`.

`OneSmallBox.Gap` is the published definition of `StatementGrand.lean`: a continuous, strictly positive eigenfunction, and a
bound for the operator on its orthogonal complement. These are statements about lattice theories, for all large `J`.
Nothing is said here about a theory without lattice, nor about its fields. -/
def UniformGap : Prop := ∃ (b : ℕ) (D : ℕ → ℕ) (β : ℕ → ℝ), 0 < b ∧ StrictMono D ∧ D 0 = 1 ∧
  Tendsto (fun J => β J / Real.log (D J)) atTop (𝓝 (11 / (3 * Real.pi^2))) ∧
  ∀ᶠ J in atTop, ∀ M₁ M₂ M₃ : ℕ, Even M₁ → Even M₂ → Even M₃ → 4*b*D J ≤ M₁ → 4*b*D J ≤ M₂ → 4*b*D J ≤ M₃ →
    OneSmallBox.Gap (β J) M₁ M₂ M₃ (1 / (10 * (b:ℝ) * (D J : ℝ)))

/-- **The chain.** -/
theorem chaine_4D (hbox : OneBox) (h4 : M4) : UniformGap := by
  obtain ⟨x,hx,H,hH,p,pS,pC,hS,hC,hlt⟩ := h4
  let b : ℕ := (H.S.period p).val
  let D : ℕ → ℕ := fun J => (H.S.denominator J).val
  let β : ℕ → ℝ := fun J => H.β J p J / 768
  have hb : 0 < b := (H.S.period p).property
  have hside (J : ℕ) : (H.S.side J p).val = b * D J := PNat.mul_coe _ _
  have hs := slope_large Om4 (by rw [card_Om4]; norm_num)
  refine ⟨b, D, β, hb, H.S.den_strict, rfl, ?_, ?_⟩
  · -- the running of the coupling
    have h := coupling_law hH.selected p
    rw [card_Om4] at h
    exact_mod_cast h
  · -- the test
    have hC' : Tendsto (fun J => 1.014 * probC H p J) atTop (𝓝 (1.014 * pC)) := hC.const_mul _
    filter_upwards [hS.eventually_lt hC' hlt] with J hJ
    have hn : 2 ≤ (H.S.side J p).val := le_trans (by norm_num) (Nat.le_of_dvd (H.S.side J p).property (H.S.side_four J p))
    unfold probS probC at hJ
    rw [prob_S _ hn, prob_C _ hn, mul_left_comm] at hJ
    have h1 := lt_of_mul_lt_mul_left hJ (commun_pos _ hn _).le
    have hβ : 0 ≤ β J := by
      have h2 := grows H hH.selected J p J le_rfl
      have h3 : 0 ≤ ((groupe Om4).slopeConstant - 1/16) * H.S.scale J :=
        mul_nonneg (by linarith) ((mul_nonneg (Nat.cast_nonneg J) (Real.log_nonneg (by norm_num))).trans (scale_large H J))
      rw [hH.bar] at h2
      have : 0 ≤ H.β J p J := by linarith
      exact div_nonneg this (by norm_num)
    let n : ℕ := 2 * (H.S.side J p).val
    have h4 : 4 ∣ n := by
      obtain ⟨c,hc⟩ := H.S.side_four J p
      exact ⟨2*c, by simp only [n]; rw [hc]; ring⟩
    have hR : OneSmallBox.OneBoxRatio (β J) n := by
      unfold OneSmallBox.OneBoxRatio
      rw [show 3 * n / 2 = 3 * (H.S.side J p).val by simp only [n]; omega, show 2 * n = 4 * (H.S.side J p).val by simp only [n]; ring]
      exact h1.le
    intro M₁ M₂ M₃ e1 e2 e3 l1 l2 l3
    have hw : 2 * n = 4 * b * D J := by simp only [n]; rw [hside]; ring
    have := hbox (β J) hβ n (by simp only [n]; omega) h4 hR M₁ M₂ M₃ e1 e2 e3 (hw ▸ l1) (hw ▸ l2) (hw ▸ l3)
    have hr : (1:ℝ) / (5 * (n:ℝ)) = 1 / (10 * (b:ℝ) * (D J : ℝ)) := by
      have : (n:ℝ) = 2 * ((b:ℝ) * (D J : ℝ)) := by simp only [n]; rw [hside]; push_cast; ring
      rw [this]; ring_nf
    rw [← hr]; exact this
end YM.Copies
