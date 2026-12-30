/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Choix
import B2BoxExact

/-! A finite positive superposition of Wilson tests. It suffices to find
one such superposition arbitrarily far along each of the two limits,
in the stated order. No mixing between periods is allowed here. -/
noncomputable section
namespace YM.OSGap
open Filter MeasureTheory Word OS Spec Extraction
open scoped NNReal Topology InnerProductSpace ContDiff
set_option autoImplicit false
set_option maxHeartbeats 500000
variable {G : Gauge} (C : Family G)

def boxExcess (p j r : ℕ) : ℝ :=
  WilsonAll.partition G (C.beta j p) ![3*r/2,2*r,2*r,2*r] ^ 4 -
    1.01402 * WilsonAll.partition G (C.beta j p) ![2*r,2*r,2*r,2*r] ^ 3

def Window (b p J : ℕ) : Prop :=
  ∃ (s : Finset (ℕ × ℕ)) (w : ℕ × ℕ → ℝ),
    (∀ x ∈ s, J ≤ x.1 ∧ 0 < x.2 ∧ 4 ∣ x.2 ∧
        x.2 ≤ 2*b*(C.S.denominator x.1).val ∧ 0 ≤ w x) ∧
    (∃ x ∈ s, 0 < w x) ∧ (∑ x ∈ s, w x * boxExcess C p x.1 x.2) ≤ 0

def Windows (b : ℕ) : Prop :=
  ∀ P : ℕ, ∃ p ≥ P, ∀ J : ℕ, Window C b p J

theorem window_iff (b p J : ℕ) :
    Window C b p J ↔ ∃ j ≥ J, Box C b j p := by
  constructor
  · rintro ⟨s,w,H,⟨a,ha,hw⟩,le⟩
    by_contra hf
    have pos (x : ℕ × ℕ) (hx : x ∈ s) : 0 < boxExcess C p x.1 x.2 := by
      obtain ⟨hj,hr,h4,hb,_⟩ := H x hx
      by_contra! h
      exact hf ⟨x.1,hj,(WilsonAll.box_iff_partitions G C b x.1 p).2
        ⟨x.2,hr,h4,hb,sub_nonpos.mp h⟩⟩
    exact (not_lt.mpr le) (Finset.sum_pos'
      (fun x hx => mul_nonneg (H x hx).2.2.2.2 (pos x hx).le)
      ⟨a,ha,mul_pos hw (pos a ha)⟩)
  · rintro ⟨j,hj,h⟩
    obtain ⟨r,hr,h4,hb,hc⟩ := (WilsonAll.box_iff_partitions G C b j p).1 h
    refine ⟨{(j,r)}, fun _ => 1, ?_, ⟨(j,r),by simp,one_pos⟩, ?_⟩
    · intro x hx
      rw [Finset.mem_singleton] at hx
      subst x
      exact ⟨hj,hr,h4,hb,zero_le_one⟩
    · simpa only [Finset.sum_singleton,one_mul,boxExcess] using (sub_nonpos.mpr hc)

theorem windows_iff (b : ℕ) :
    Windows C b ↔ CofinalBox C b := by
  simp only [Windows, CofinalBox, frequently_atTop, window_iff]

variable {C}

theorem gap_of_windows
    (makes : C.Makes)
    (extra : ∀ (o g : Extraction.Order) (S : Table C.book), Final C (o.refine g) S → Prop)
    (construction : ∀ o : Extraction.Order, ∃ (g : Extraction.Order) (S : Table C.book)
      (F : Final C (o.refine g) S),
      (Extraction.Order.mk .full (o.refine g).per).Ordered C S ∧ extra o g S F)
    {b : ℕ} (hb : 0 < b) (test : Windows C b) :
    ∃ (o g : Extraction.Order) (S : Table C.book) (F : Final C (o.refine g) S),
      (Extraction.Order.mk .full (o.refine g).per).Ordered C S ∧ extra o g S F ∧
      (∀ x : F.action.operators.H, F.action.momentum.region zero x =
        inner ℂ F.action.operators.vacuum x • F.action.operators.vacuum) ∧
      F.action.momentum.region (band (mass b)) = 0 :=
  exists_gap_of_cofinal makes extra construction hb ((windows_iff C b).1 test)

#print axioms window_iff
#print axioms windows_iff
#print axioms gap_of_windows
end YM.OSGap
