import NuitAireACouleurs
import NuitAireADeplie
import NuitAireBRotPack

/-! The unprojected numerator differs from the even insertion by
the cycle with a negative sign at every step. -/
set_option autoImplicit false
noncomputable section
namespace Area.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 480000
set_option maxRecDepth 4096

variable {N M u v t : ℕ} [NeZero t]

lemma pack_surjective : Function.Surjective (pack (N := N) (M := M) (t := t)) := by
  intro b
  let U : Field N M t := fun l =>
    let q := (liensTemps (sides N M t)).symm l
    let j := (tick t).symm q.1
    Sum.elim (b.1 j) (b.2 j) q.2
  refine ⟨U,Prod.ext (funext fun i => funext fun l => ?_)
    (funext fun i => funext fun y => ?_)⟩
  · change U (liensTemps (sides N M t) (tick t i, Sum.inl l)) = _
    simp only [U,Equiv.symm_apply_apply]
    rfl
  · change U (liensTemps (sides N M t) (tick t i, Sum.inr y)) = _
    simp only [U,Equiv.symm_apply_apply]
    rfl

lemma colors_bound (a : Short N) (u : ℕ) (ht : v < t) (b : Pair N M t) :
    |colors a u ht b| ≤ 1 := by
  obtain ⟨U,rfl⟩ := pack_surjective b
  rw [colors_pack]
  exact half_bound _

variable [NeZero N] [NeZero M]

theorem odd_w_cycle (β : ℝ) (a : Short N) (hm : u < M) (ht : v < t) :
    weighted β N M t false (rectangle a u v) - even β N M t (rectangle a u v) =
      ∫ b, cycle β (fun _ => -1) b * colors a u ht b ∂vol N M t := by
  have he := physical β (fun _ : Fin t => -1) (fun _ => by norm_num)
    (rectangle (M := M) a u v) (colors a u ht) (continuous_colors a u ht)
    (colors_parity a hm ht (-1) (by norm_num)) (colors_pack a u ht)
  rw [← he,even]
  ring

#print axioms odd_w_cycle
end Area.Wilson
