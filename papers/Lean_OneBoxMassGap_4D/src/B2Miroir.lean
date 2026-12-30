/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Localite

/-! Reflection in a physical strip. We keep the original ordering of all labels.
The shifted reflection is an involution even at the periodic seam.
Only nonzero test values need a lift in the open strip. -/
set_option autoImplicit false
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Extraction Table.Pairing
open Slice Lattice Wilson Cells
open scoped NNReal Topology InnerProductSpace ContDiff Matrix.Norms.Frobenius
variable {G : Gauge} {L : Register G} {n : ℕ}
set_option maxHeartbeats 800000
set_option maxRecDepth 8192

def timeFlip (n : ℕ) : Points n ≃ₗᵢ[ℝ] Points n where
  toFun x := points fun i => Table.Pairing.ride timeAxis (x i)
  invFun x := points fun i => Table.Pairing.ride timeAxis (x i)
  left_inv x := by ext1 i; simp
  right_inv x := by ext1 i; simp
  map_add' x y := by ext1 i; simp [-Ortho.motion_at,Table.Pairing.ride]
  map_smul' c x := by ext1 i; simp [-Ortho.motion_at,Table.Pairing.ride]

  norm_map' x := by
    rw [← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)]
    rw [PiLp.norm_sq_eq_of_L2, PiLp.norm_sq_eq_of_L2]
    simp [-Ortho.motion_at,Table.Pairing.ride]

def turn (d : ℕ) (x : Points n) : Points n := timeFlip n x + offset4 n d

lemma turn_apply (d : ℕ) (x : Points n) (i : Fin n) :
    turn d x i = Table.Pairing.ride timeAxis (x i) + (d:ℝ) • basis timeAxis := rfl

lemma turn_here (d : ℕ) (x : Points n) (i : Fin n) :
    turn d x i timeAxis = (d:ℝ) - x i timeAxis := by
  rw [turn_apply]
  simp [Table.Pairing.ride]
  ring

lemma turn_there (d : ℕ) (x : Points n) (i : Fin n) {a : Axis} (h : a ≠ timeAxis) :
    turn d x i a = x i a := by
  rw [turn_apply]
  simp [Table.Pairing.ride,h]

lemma turn_twice (d : ℕ) (x : Points n) : turn d (turn d x) = x := by
  ext i a
  by_cases e : a = timeAxis
  · subst a; rw [turn_here,turn_here]; ring
  · rw [turn_there _ _ _ e, turn_there _ _ _ e]

lemma turn_smooth (n d : ℕ) : ContDiff ℝ ∞ (turn d : Points n → Points n) :=
  (timeFlip n).toContinuousLinearEquiv.contDiff.add contDiff_const

def turnHomeo (n d : ℕ) : Points n ≃ₜ Points n where
  toFun := turn d
  invFun := turn d
  left_inv := turn_twice d
  right_inv := turn_twice d
  continuous_toFun := (turn_smooth n d).continuous
  continuous_invFun := (turn_smooth n d).continuous

def reflectedRead (Q : ProbeT L) (d : ℕ) (x : Points Q.n) : ℂ := star (Q.f (turn d x))

lemma turn_support (Q : ProbeT L) (d : ℕ) (x : Points Q.n)
    (hx : x ∈ tsupport (reflectedRead Q d)) : turn d x ∈ tsupport Q.f := by
  have he : tsupport (reflectedRead Q d) = tsupport (Q.f ∘ turn d) := by
    unfold tsupport
    congr 1
    ext z
    simp [Function.support,reflectedRead]
  rw [he] at hx
  exact tsupport_comp_subset_preimage Q.f (turn_smooth Q.n d).continuous hx

def mirrorQ (Q : ProbeT L) (d : ℕ) (h : fits Q d) : ProbeT L := by
  have hs : ∀ x ∈ tsupport (reflectedRead Q d), single x timeAxis := by
    intro x hx
    have hu := turn_support Q d x hx
    constructor
    · intro i j e
      apply Q.f.tsupport_subset hu
      rw [turn_apply,turn_apply,e]
    · intro i
      have hv := h _ hu i
      rw [turn_here] at hv
      linarith
  exact ⟨Q.n, L.reflectedToken timeAxis ∘ Q.v,
    ⟨reflectedRead Q d, Complex.conjCLE.contDiff.comp (Q.f.contDiff.comp (turn_smooth Q.n d)),
      by
        have he : tsupport (reflectedRead Q d) = tsupport (Q.f ∘ turn d) := by
          unfold tsupport
          congr 1
          ext z
          simp [Function.support,reflectedRead]
        unfold HasCompactSupport
        rw [he]
        exact Q.f.hasCompactSupport.comp_homeomorph (turnHomeo Q.n d),
      fun x hx => (hs x hx).1⟩, fun x hx => (hs x hx).2⟩

lemma mirrorQ_fits (Q : ProbeT L) (d : ℕ) (h : fits Q d) : fits (mirrorQ Q d h) d := by
  intro x hx i
  have hv := Q.past _ (turn_support Q d x hx) i
  rw [turn_here] at hv
  change x i timeAxis < (d:ℝ)
  linarith


variable (C : Family G) (j p d : ℕ)

def reflectedSite (x : Site (C.side j p)) : Site (C.side j p) :=
  (Banks.plane C j p timeAxis).reflect x +
    Time.offset timeAxis ((d*(C.S.denominator j).val : ℕ) : Per (C.side j p))

lemma reflected_here (x : Site (C.side j p)) :
    reflectedSite C j p d x timeAxis =
      ((d*(C.S.denominator j).val : ℕ) : Per (C.side j p)) - x timeAxis := by
  let P := Banks.plane C j p timeAxis
  have he : P.reflect x timeAxis = -x timeAxis := by
    change P.reflect x P.pos = -x P.pos
    rw [Cut.reflect_here]
    simp [P,Banks.plane,Kind.shift]
  unfold reflectedSite
  rw [Pi.add_apply, he]
  simp
  abel

lemma reflected_there (x : Site (C.side j p)) {a : Axis} (e : a ≠ timeAxis) :
    reflectedSite C j p d x a = x a := by
  unfold reflectedSite
  rw [Pi.add_apply, Cut.reflect_there _ _ e]
  simp [e]

lemma reflected_twice (x : Site (C.side j p)) :
    reflectedSite C j p d (reflectedSite C j p d x) = x := by
  funext a
  by_cases e : a = timeAxis
  · subst a; rw [reflected_here,reflected_here]; abel
  · rw [reflected_there _ _ _ _ _ e, reflected_there _ _ _ _ _ e]


lemma place_reflected (x : Site (C.side j p))
    (h0 : 0 < C.S.place x timeAxis) (hd : C.S.place x timeAxis < (d:ℝ))
    (hp : 2*d < (C.S.period p).val) :
    C.S.place (reflectedSite C j p d x) timeAxis =
      (d:ℝ) - C.S.place x timeAxis := by
  let k := (d : ℤ)*((C.S.denominator j).val:ℤ) - lift x timeAxis
  have he : C.S.a j * (k:ℝ) = d - C.S.place x timeAxis := by
    change C.S.a j * (k:ℝ) = d - C.S.a j * (lift x timeAxis : ℝ)
    have hD : 0 < ((C.S.denominator j).val : ℝ) := by
      exact_mod_cast (C.S.denominator j).property
    unfold k
    push_cast
    rw [mul_sub]
    congr 1
    rw [Schedule.a]
    field_simp
  have hk : 0 < (k:ℝ) :=
    pos_of_mul_pos_right (he.symm ▸ sub_pos.mpr hd) (C.S.a_pos j).le
  have hm : 2 * (k:ℝ) < ((C.side j p).val:ℝ) := by
    apply lt_of_mul_lt_mul_left _ (C.S.a_pos j).le
    rw [show (C.side j p) = C.S.side j p from rfl, C.S.span_side]
    have ht : (2:ℝ)*d < (C.S.period p).val := by exact_mod_cast hp
    linarith
  have hh : lift (reflectedSite C j p d x) timeAxis = k := by
    apply (ZMod.valMinAbs_spec _ _).mpr
    constructor
    · rw [reflected_here]
      simp [k,lift,ZMod.coe_valMinAbs]
    · have a : (0:ℤ) < k := by exact_mod_cast hk
      have b : 2 * k < ((C.side j p).val:ℤ) := by exact_mod_cast hm
      rw [mul_comm]
      constructor <;> omega
  change C.S.a j * (lift (reflectedSite C j p d x) timeAxis:ℝ) = _
  rw [hh,he]

lemma cells_reflected (r : Fin n → Site (C.side j p))
    (h0 : ∀ i, 0 < Order.cells C j p r i timeAxis)
    (hd : ∀ i, Order.cells C j p r i timeAxis < (d:ℝ))
    (hp : 2*d < (C.S.period p).val) :
    Order.cells C j p (reflectedSite C j p d ∘ r) = turn d (Order.cells C j p r) := by
  ext i a
  by_cases e : a = timeAxis
  · subst a
    rw [turn_here]
    exact place_reflected C j p d (r i) (h0 i) (hd i) hp
  · rw [turn_there _ _ _ e]
    change C.S.a j * (lift (reflectedSite C j p d (r i)) a : ℝ) =
      C.S.a j * (lift (r i) a : ℝ)
    unfold lift
    rw [reflected_there _ _ _ _ _ e]


lemma weight_mirror (Q : ProbeT C.book) (h : fits Q d) (hp : 2*d < (C.S.period p).val)
    (r : Fin Q.n → Site (C.side j p)) :
    Banks.weightValue C (mirrorQ Q d h) j p (reflectedSite C j p d ∘ r) =
      star (Banks.weightValue C Q j p r) := by
  let R := reflectedSite C j p d
  let x := Order.cells C j p r
  let y := Order.cells C j p (R ∘ r)
  change star (Q.f (turn d y)) = star (Q.f x)
  apply congrArg star
  by_cases hx : Q.f x = 0
  · rw [hx]
    by_contra hn
    have hu : turn d y ∈ tsupport Q.f := subset_closure hn
    have hstrip (i : Fin Q.n) : 0 < y i timeAxis ∧ y i timeAxis < (d:ℝ) := by
      have h₁ := Q.past _ hu i
      have h₂ := h _ hu i
      rw [turn_here] at h₁ h₂
      constructor <;> linarith
    have he := cells_reflected C j p d (R ∘ r)
      (fun i => (hstrip i).1) (fun i => (hstrip i).2) hp
    have hr : reflectedSite C j p d ∘ (R ∘ r) = r := by
      funext i
      exact reflected_twice _ _ _ _ _
    rw [hr] at he
    exact hn ((congrArg (fun z => Q.f z) he.symm).trans hx)
  · have hu : x ∈ tsupport Q.f := subset_closure hx
    have he : y = turn d x :=
      cells_reflected C j p d r (Q.past _ hu) (h _ hu) hp
    rw [he,turn_twice]

lemma base_mirror (H : C.Makes) (Q : ProbeT C.book) (h : fits Q d)
    (hp : 2*d < (C.S.period p).val) (hj : C.sufficient j Q.v)
    (r : Fin Q.n → Site (C.side j p)) (U : Config G (C.side j p)) :
    Banks.base C (mirrorQ Q d h) j p (reflectedSite C j p d ∘ r) U =
      star (Banks.base C Q j p r ((Banks.plane C j p timeAxis).pullC G
        (translate (Time.offset timeAxis ((d*(C.S.denominator j).val : ℕ) :
          Per (C.side j p))) U))) := by
  let b := Time.offset timeAxis ((d*(C.S.denominator j).val : ℕ) : Per (C.side j p))
  let P := Banks.plane C j p timeAxis
  have he (i : Fin Q.n) :
      C.seen (C.book.reflectedToken timeAxis (Q.v i)) (reflectedSite C j p d (r i)) U =
      star (C.seen (Q.v i) (r i) (P.pullC G (translate b U))) := by
    have hm := Banks.reflectedK C (r i) H (Q.v i) (K := P) (hj i) (translate b U)
    exact (C.translation (P.reflect (r i)) b
      (C.book.reflectedToken P.pos (Q.v i)).2 U).symm.trans hm
  unfold Banks.base
  rw [weight_mirror C j p d Q h hp]
  change ((C.S.a j:ℂ)^(4*Q.n) * star (Banks.weightValue C Q j p r)) *
    (∏ i, C.seen (C.book.reflectedToken timeAxis (Q.v i)) (reflectedSite C j p d (r i)) U) = _
  simp_rw [he]
  simp only [star_prod,star_mul',star_pow,Complex.star_def,Complex.conj_ofReal]
  rfl


theorem stem_mirror (H : C.Makes) (f : Extraction.Order)
    (Q : ProbeT C.book) (d : ℕ) (h : fits Q d) :
    f.late fun j p => ∀ U : Config G (C.side j p),
      Banks.stem C (mirrorQ Q d h) j p U =
        star (Banks.stem C Q j p ((Banks.plane C j p timeAxis).pullC G
          (translate (Time.offset timeAxis ((d*(C.S.denominator j).val : ℕ) :
            Per (C.side j p))) U))) := by
  have hv := (Order.fused f (fun w => C.sufficient w.1 Q.v)).mp (Order.witnesses Q.v f)
  have he : ∀ᶠ p : ℕ in atTop, 2*d < (C.S.period p).val :=
    C.S.period_strict.tendsto_atTop.eventually (eventually_gt_atTop (2*d))
  unfold Order.late at *
  filter_upwards [hv,f.per.cofinal.eventually he] with p hj hp
  filter_upwards [hj] with j hj
  intro U
  let R := reflectedSite C (f.mesh j) (f.per p) d
  let e : (Fin Q.n → Site (C.side (f.mesh j) (f.per p))) ≃
      (Fin Q.n → Site (C.side (f.mesh j) (f.per p))) :=
    ⟨fun r => R ∘ r, fun r => R ∘ r,
      fun r => funext (fun i => reflected_twice _ _ _ _ _),
      fun r => funext (fun i => reflected_twice _ _ _ _ _)⟩
  unfold Banks.stem
  rw [star_sum]
  refine Eq.trans (e.sum_comp (fun r => Banks.base C (mirrorQ Q d h)
    (f.mesh j) (f.per p) r U)).symm ?_
  exact Finset.sum_congr rfl fun r _ =>
    base_mirror C (f.mesh j) (f.per p) d H Q h hp hj r U

#print axioms YM.OSGap.mirrorQ_fits
#print axioms YM.OSGap.stem_mirror

end YM.OSGap
