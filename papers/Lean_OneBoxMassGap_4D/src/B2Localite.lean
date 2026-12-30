/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Paquets
import YM.Slice.Resident

/-! A physical strip of fixed width contains the whole support of the
stem, including both endpoints of every link. We use the public stencil
locality and the strict support estimate of Extraction.Banks. -/
noncomputable section
namespace YM.OSGap
open MeasureTheory Filter Set Function Word OS Spec Extraction Table.Pairing
open Slice Lattice Wilson Cells
open scoped NNReal Topology InnerProductSpace ContDiff Matrix.Norms.Frobenius
variable {G : Gauge} {L : Register G} (C : Family G)

def fits (Q : ProbeT L) (d : ℕ) :=
  ∀ x ∈ tsupport Q.f, ∀ i, x i timeAxis < (d:ℝ)

lemma some_width (Q : ProbeT C.book) : ∃ d : ℕ, 0 < d ∧ fits Q d := by
  obtain ⟨p,hp⟩ := (reading C.S Q.f).exists
  refine ⟨(C.S.period p).val,(C.S.period p).property,fun x hx i => ?_⟩
  have ht := (hp hx i timeAxis).2
  unfold Schedule.radius at ht
  linarith [Q.past x hx i]

lemma margin {d : ℕ} (Q : ProbeT L) (f : fits Q d) (i : Fin Q.n) :
    ∃ r : ℝ, 0 < r ∧ ∀ x ∈ tsupport Q.f, r ≤ x i timeAxis ∧
      x i timeAxis ≤ (d:ℝ) - r := by
  rcases (tsupport Q.f).eq_empty_or_nonempty with h|h
  · exact ⟨1,one_pos,by simp [h]⟩
  have hc : ContinuousOn (fun x : Points Q.n => x i timeAxis) (tsupport Q.f) :=
    (show Continuous _ from by fun_prop).continuousOn
  obtain ⟨x,hx,H⟩ := Q.f.hasCompactSupport.exists_isMinOn h hc
  obtain ⟨y,hy,hy'⟩ := Q.f.hasCompactSupport.exists_isMaxOn h hc
  let r := min (x i timeAxis) (d-y i timeAxis)
  refine ⟨r,lt_min (Q.past x hx i) (sub_pos.mpr (f y hy i)),?_⟩
  intro z hz
  exact ⟨(min_le_left ..).trans (H hz),
    le_trans (hy' hz) (by dsimp only; linarith [show r ≤ d-y i timeAxis from min_le_right ..])⟩

lemma digit_bound {D d : ℕ} {a r : ℝ} {x u : ℤ}
    (hD : 0 < D) (ha : a = (D:ℝ)⁻¹)
    (hx : r ≤ a*(x:ℝ) ∧ a*(x:ℝ) ≤ d - r)
    (hu : a * |(u:ℝ)| < r) : 0 < x+u ∧ x+u < (↑(d*D) : ℤ) := by
  have hp : (0:ℝ) < a := ha.symm ▸ (by positivity)
  have he : a * ((d:ℝ)*D) = d := by
    rw [ha]; have hd : (D:ℝ) ≠ 0 := by positivity
    field_simp
  rw [← abs_of_pos hp,← abs_mul,abs_lt] at hu
  have h : (0:ℝ) < (x:ℝ)+u ∧ (x:ℝ)+u < (d:ℝ)*D := by
    constructor
    · exact pos_of_mul_pos_right (by rw [mul_add]; linarith : 0 < a*((x:ℝ)+u)) hp.le
    apply lt_of_mul_lt_mul_left _ hp.le
    rw [mul_add]; linarith
  exact_mod_cast h

lemma narrow (Q : ProbeT C.book) {d : ℕ} (fit : fits Q d) (i : Fin Q.n) :
    ∀ᶠ j in atTop, ∀ p : ℕ, d < (C.S.period p).val →
    ∀ r, Banks.weightValue C Q j p r ≠ 0 →
    LocalOn {x : Site (C.side j p) | (x timeAxis - 0).val < d*(C.S.denominator j).val}
      (C.seen (Q.v i) (r i)) := by
  obtain ⟨t,ht,hg⟩ := margin Q fit i
  have hh (u : Cover) : ∀ᶠ j in atTop, C.S.a j * |(u timeAxis:ℝ)| < t := by
    have hu := C.S.shrinks.mul_const |(u timeAxis:ℝ)|
    exact (show Tendsto (fun j => C.S.a j * |(u timeAxis:ℝ)|) atTop (𝓝 0)
      from by simpa using hu).eventually (gt_mem_nhds ht)
  let A := C.localSection (Q.v i).1
  filter_upwards [eventually_all_finset A.stencil |>.mpr (fun u _ => hh u)] with j hj
  intro p hp r hr U V huv
  apply C.localO j p (Q.v i).1 _ (r i) U V (agrees_mono huv ?_)
  intro q hq
  obtain ⟨u,hu,rfl⟩ := Finset.mem_image.mp hq
  let o := r i
  let z : ℤ := lift o timeAxis + u timeAxis
  have hw : 0 < z ∧ z < (↑(d*(C.S.denominator j).val) : ℤ) :=
    digit_bound (C.S.denominator j).property rfl (hg (Order.cells C j p r) (subset_closure hr)) (hj u hu)
  have hsize : d*(C.S.denominator j).val < (C.side j p).val :=
    Nat.mul_lt_mul_of_pos_right hp (C.S.denominator j).property
  have hy : ((wrap (C.side j p) u + o) timeAxis - 0) = (↑z.toNat : Per (C.side j p)) := by
    rw [← Int.cast_natCast,Int.toNat_of_nonneg hw.1.le]
    change (u timeAxis:Per (C.side j p))+o timeAxis-0=(z:ℤ)
    unfold z
    simp only [Int.cast_add,lift,ZMod.coe_valMinAbs,sub_zero]
    abel
  change ((wrap (C.side j p) u + o) timeAxis - 0).val < _
  rw [hy,ZMod.val_natCast_of_lt]
  all_goals omega

def stem0 (C : Family G) (Q : ProbeT C.book) (j p : ℕ) (U : Config G (C.side j p)) :=
  Banks.stem C Q j p U - moment (C.beta j p) (Banks.stem C Q j p)

lemma brick_exists (Q : ProbeT C.book) {d : ℕ} (hd : 0 < d) (fit : fits Q d) :
    ∀ᶠ j in atTop, ∀ p : ℕ, d < (C.S.period p).val →
    ∃ B : Brick timeAxis G (C.side j p), B.width=d*(C.S.denominator j).val ∧
      stem0 C Q j p = B.value 0 := by
  filter_upwards [eventually_all.mpr (narrow C Q fit)] with j hj
  intro p hp
  let w := d*(C.S.denominator j).val
  have hw : 0 < w := Nat.mul_pos hd (C.S.denominator j).property
  have hsize : w < (C.side j p).val := Nat.mul_lt_mul_of_pos_right hp (C.S.denominator j).property
  have he : w-1+1=w := by omega
  have hc : Continuous (stem0 C Q j p) :=
    (continuous_finsetSum _ (fun r _ => Banks.elementary C Q r)).sub continuous_const
  have h := Time.selects (m:=w-1) (a:=timeAxis) _ hc 0 (he ▸ hsize)
  rw [he] at h
  apply h
  intro U V huv
  unfold stem0 Banks.stem
  congr 1
  apply Finset.sum_congr rfl
  intro r _
  unfold Banks.base
  by_cases hz : Banks.weightValue C Q j p r = 0
  · simp [hz]
  exact congrArg (_ * ·) (Finset.prod_congr rfl (fun i _ => hj i p hp r hz U V huv))

#print axioms brick_exists
end YM.OSGap
