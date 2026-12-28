import Torus.TorusRadius
import Torus.Corner

/-!
The net of cell corners on the torus. A net point within `11N` of a given site is one of `75²`
explicit points.
-/

namespace OAI

noncomputable section
namespace ClassicalON.Torus
variable {L₁ L₂ : ℕ}

def netPoint (N : ℕ) (v : TorusSite L₁ L₂) : TorusSite L₁ L₂ := (corner N v.1, corner N v.2)

theorem netPoint_close [NeZero L₁] [NeZero L₂] (N : ℕ) (hN : 0 < N) (v : TorusSite L₁ L₂) :
    radius (netPoint N v) v ≤ N :=
  (radius_le_iff _ _ _).mpr ⟨corner_close N hN v.1, corner_close N hN v.2⟩

abbrev NetCode := CornerCode × CornerCode

def netStep (N : ℕ) (z : TorusSite L₁ L₂) (c : NetCode) : TorusSite L₁ L₂ :=
  (cornerStep N z.1 c.1, cornerStep N z.2 c.2)

theorem netStep_surj [NeZero L₁] [NeZero L₂] (N : ℕ) (hN : 0 < N) (z v : TorusSite L₁ L₂)
    (h : radius z (netPoint N v) ≤ 11*N) : ∃ c, netStep N z c = netPoint N v := by
  have hr := (radius_le_iff _ _ _).mp h
  obtain ⟨c₁, h₁⟩ := cornerStep_surj N hN z.1 v.1 hr.1
  obtain ⟨c₂, h₂⟩ := cornerStep_surj N hN z.2 v.2 hr.2
  exact ⟨(c₁, c₂), Prod.ext h₁ h₂⟩

theorem card_netCode : Fintype.card NetCode = 5625 := by
  simp [NetCode, CornerCode]

end ClassicalON.Torus

end

end OAI
