import NuitDisqueTrial

/-!
The four inward boxes and their maps to the original Wilson links.
Both endpoints of a read edge are inside one open quadrant. The proof
covers edges that are read backwards after reflection.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 3200000
variable {L : Shape} [∀ i, NeZero (L i)] {N k : ℕ}

lemma neg_val_nat {n a : ℕ} [NeZero n] (ha : 0 < a) (hn : a ≤ n) :
    (-(a : ZMod n)).val = n - a := by
  have he : (-(a : ZMod n)) = ((n - a : ℕ) : ZMod n) := by
    rw [Nat.cast_sub hn, ZMod.natCast_self, zero_sub]
  rw [he, ZMod.val_natCast, Nat.mod_eq_of_lt (by omega)]

lemma center_half {n : ℕ} [NeZero n] (hN : 4 ≤ N) (hn : N ≤ n) (r : Bool) :
    half (if r then -((N / 4 : ℕ) : ZMod n) - 1 else ((N / 4 : ℕ) : ZMod n)) = r := by
  cases r
  · simp only [Bool.false_eq_true, if_false, half, ZMod.val_natCast]
    rw [Nat.mod_eq_of_lt (by omega)]
    simp only [decide_eq_false_iff_not]
    omega
  · simp only [if_true, half]
    rw [show -((N / 4 : ℕ) : ZMod n) - 1 = -((N / 4 + 1 : ℕ) : ZMod n) by
      push_cast; ring, neg_val_nat (by omega) (by omega)]
    exact decide_eq_true (by omega)

lemma center_quadrant (hN : 4 ≤ N) (ht : N ≤ L 0) (hm : N ≤ L 1) (i : Tile) :
    quadrant (tileCenter N L i) = (rev i 0, rev i 1) := by
  exact Prod.ext (center_half hN ht (rev i 0)) (center_half hN hm (rev i 1))

lemma centers_injective (hN : 4 ≤ N) (ht : N ≤ L 0) (hm : N ≤ L 1) :
    Function.Injective (quadrant ∘ tileCenter N L) := by
  have he : Function.Injective (fun i => (rev i 0, rev i 1)) := by
    change ∀ ⦃i j : Tile⦄, (rev i 0, rev i 1) = (rev j 0, rev j 1) → i = j
    decide
  intro i j hij
  exact he (by simpa only [Function.comp_apply, center_quadrant hN ht hm] using hij)

lemma inner_half {n : ℕ} [NeZero n] {a : ZMod n} (ha : 0 < a.val)
    (hn : 2 * a.val < n) (r : Bool) :
    (if r then -a else a) ≠ 0 ∧ half (if r then -a else a) = r := by
  have hv : a ≠ 0 := mt (ZMod.val_eq_zero a).mpr ha.ne'
  cases r
  · simp [hv, half, not_le.mpr hn]
  · have hn' : (-a).val = n - a.val := by
      convert neg_val_nat (n := n) ha (by omega) using 2
      rw [ZMod.natCast_zmod_val]
    simp [half, hn', hv, show n ≤ 2*(n - a.val) by omega]

variable [∀ i, NeZero (Square N i)]

lemma reflect_inside {x : Site (Square N)} (hx : inside N x) (i : Tile) :
    reflect i x 0 ≠ 0 ∧ quadrant (L := Square N) (reflect i x 0, reflect i x 1) =
      (rev i 0, rev i 1) := by
  have hx0 := inner_half (a := x 0) hx.1 hx.2.1 (rev i 0)
  have hx1 := inner_half (a := x 1) hx.2.2.1 hx.2.2.2 (rev i 1)
  exact ⟨hx0.1, Prod.ext hx0.2 hx1.2⟩

lemma source_inside (e : Box N) (i : Tile) :
    ∃ x : Site (Square N), inside N x ∧ (source (Square N) i e).1 = reflect i x := by
  have hx : expandSite (Square N) e.val.1 = e.val.1 := by
    funext d
    exact ZMod.natCast_zmod_val _
  simp only [source, hx]
  by_cases hr : rev i e.val.2 = true
  · refine ⟨_, e.property.2, ?_⟩
    rw [if_pos hr]
    funext d
    by_cases hd : d = e.val.2
    · subst d
      simp only [Pi.sub_apply, Pi.single_eq_same, reflect, hr, if_true, Pi.add_apply]
      abel
    · simp [Pi.single_eq_of_ne hd, reflect]
  · exact ⟨_, e.property.1, if_neg hr⟩

lemma project_rays (hN : 4 ≤ N) (i : Tile) {E : Mark} (hi : i ∈ E)
    (U : Field (Square N) k) :
    let P := tileCenter N (Square N)
    project N i (translate (rays P E) k U) =
      project N i (translate (outgoing (P i)) k U) := by
  let P := tileCenter N (Square N)
  have hinj : Function.Injective (quadrant ∘ P) :=
    centers_injective hN le_rfl le_rfl
  have he (e : Box N) : rays P E (source (Square N) i e) =
      outgoing (P i) (source (Square N) i e) := by
    obtain ⟨x,hx,hsrc⟩ := source_inside e i
    have q := reflect_inside hx i
    apply rays_on_tile P E hinj.injOn hi (source (Square N) i e).1 (source (Square N) i e).2
    · rw [hsrc]
      exact q.1
    · rw [hsrc, q.2]
      exact (center_quadrant hN le_rfl le_rfl i).symm
  have hv (a : Fin k) (e : Box N) :
      translate (rays P E) k U a (source (Square N) i e) =
        translate (outgoing (P i)) k U a (source (Square N) i e) := by
    change center (rays P E _) * U a _ = center (outgoing (P i) _) * U a _
    rw [he]
  funext a e
  dsimp only [P] at hv
  simp only [project, hv]

lemma project_product_int (β : ℝ) (N : ℕ) (E : Mark) {C : ℝ} {f : View N k → ℝ}
    (hm : Measurable f) (hcap : ∀ z, 0 ≤ f z ∧ f z ≤ C)
    (μ : Measure (Field L k)) [IsFiniteMeasure μ] :
    Integrable (prodOn (fun i U => stack β (tileCenter N L i) U * f (project N i U)) E) μ := by
  let g := fun U : Field L k => ∏ i ∈ E, (stack β (tileCenter N L i) U * C)
  have hcg : Continuous g := continuous_finsetProd _ fun i _ =>
    (stack_cont β (tileCenter N L i)).mul continuous_const
  have hg := hcg.integrable_of_hasCompactSupport (μ := μ) (HasCompactSupport.of_compactSpace _)
  have hm' : Measurable (prodOn
      (fun i U => stack β (tileCenter N L i) U * f (project N i U)) E) :=
    Finset.measurable_prod _ fun i _ =>
      (stack_cont β (tileCenter N L i)).measurable.mul (hm.comp (project_meas N i))
  refine hg.mono' hm'.aestronglyMeasurable (Filter.Eventually.of_forall fun U => ?_)
  rw [Real.norm_eq_abs]
  unfold prodOn
  rw [Finset.abs_prod]
  refine Finset.prod_le_prod (fun _ _ => abs_nonneg _) fun i _ => ?_
  rw [abs_mul, abs_of_pos (stack_pos _ _ _), abs_of_nonneg (hcap _).1]
  exact mul_le_mul_of_nonneg_left (hcap _).2 (stack_pos _ _ _).le

#print axioms project_rays
#print axioms project_product_int
end Disk.Wilson
