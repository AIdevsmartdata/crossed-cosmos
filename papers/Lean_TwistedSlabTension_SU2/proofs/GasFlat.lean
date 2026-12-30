import GasStair
import YM.Copies.Chaine

set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR

open Lattice Wilson RG.Supply Org

variable {G : Gauge} {X : Metals G} {D : Rolls X.p}

/-- Every unflagged plaquette has price at most one half, so its image is trivial. -/
theorem goodSites_flat (A : Alloy X D) (n i : ℕ) {Q : Type*} [Group Q] [Finite Q]
    {π : G.El →* Q} (hp : ∀ u : G.El, π u ≠ 1 → 1 ≤ G.price u)
    {U : Config G (A.B.a.S.side i n)} (hu : U ∈ goodSites A n i) :
    U ∈ YM.Copies.Plat π (A.B.a.S.side i n) := by
  intro p
  have hc : G.chord (faceValue U p) ≤ 1 :=
    (Pane.lucid (A.B.a.budget i) U hu p).trans (A.B.a.budget i).threshold_le
  have hs := pow_le_pow_left₀ (G.chord_nonneg _) hc 2
  rw [G.chord_price, one_pow] at hs
  by_contra h
  linarith only [hs, hp (faceValue U p) h]

#check goodSites_flat
#print axioms goodSites_flat
end YM.PhysicalNext.Repeat.ClearanceR
