import NuitGazCopiesBande
import NuitRaccordD

/-! The three required cuts reduce to the time direction with marks
restricted to the front of the strip. This includes the exchanged cut,
whose reading is transported by a fixed relabelling of its links. -/
set_option autoImplicit false
noncomputable section
namespace Tension.Strip
open MeasureTheory PlanLean2 YM.Copies TwoSigns TwoSigns.Bare Disk Disk.Wilson
set_option maxHeartbeats 840000
set_option maxRecDepth 4096

def FrontGlued (k : ℕ) : Prop :=
  ∀ (β : ℝ) (N M : ℕ), 0 < β → 4 ≤ N → Even N → N ≤ M →
    ∀ B : ℝ, ∀ f : View N k → ℝ, Measurable f → (∀ z, 0 ≤ f z ∧ f z ≤ B) →
    ∀ E : Mark, Front E →
    Nonempty (Glued N (fun v => boxZ β N false M v ^ k)
      (marked β f E M) (marked β f (E ∪ mirrorMarks E) M))

lemma replaceAbove {N : ℕ} {Z A Q A' Q' : ℕ → ℝ}
    (g : Glued N Z A Q) (hA : ∀ v, N ≤ v → A v = A' v)
    (hQ : ∀ v, N ≤ v → Q v = Q' v) : Nonempty (Glued N Z A' Q') := by
  exact ⟨{ g with
    one := fun v hv => (g.one v hv).trans (hA v hv)
    two := fun v hv => (g.two v hv).trans (hQ v hv) }⟩

lemma all_of_front {k : ℕ} (ht : FrontGlued k) : AllGlued k := by
  intro β N hb hn hd B f hm hcap
  have hN := Nat.le_of_dvd hn hd
  have he : Even N := even_iff_two_dvd.mpr (dvd_trans (by decide : 2 ∣ 4) hd)
  refine ⟨fun M hM => ?_,fun t ht' => ?_,fun M hM => ?_⟩
  · have g := ht β N M hb hN he hM B f hm hcap _ front_zero
    rw [mirror_zero] at g
    exact g
  · obtain ⟨g⟩ := ht β N t hb hN he ht' B (flipRead f) (flipRead_meas hm)
      (fun z => hcap (flipView z)) _ front_two
    apply replaceAbove g
    · intro v hv
      rw [marked_swap (M := v) hn (hn.trans hv) (hn.trans ht'),flip_two]
    · intro v hv
      rw [marked_swap (M := v) hn (hn.trans hv) (hn.trans ht'),flip_all,mirror_two]
  · have g := ht β N M hb hN he hM B f hm hcap _ front_two
    rw [mirror_two] at g
    exact g

lemma step_bound (k : ℕ) (L : Fin 3 → ℕ) [∀ i, NeZero (L i)] (β : ℝ) :
    ∃ C : ℝ, ∀ x u y, |step k L β x u y| ≤ C := by
  obtain ⟨C,hC⟩ := (isCompact_range (step_cont k L β).abs).bddAbove
  exact ⟨C,fun x u y => hC (Set.mem_range_self ((x,y),u))⟩

#print axioms all_of_front
#print axioms step_bound
end Tension.Strip
