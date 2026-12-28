import Torus.Chains

/-!
Codes of chains: a chain of `m` jumps from a net point is determined by a word of `m` letters
in the alphabet `NetCode`, which has `5625` letters.
-/

namespace OAI

noncomputable section
open scoped Classical
namespace ClassicalON.Torus
variable {L₁ L₂ : ℕ}

abbrev ChainCode (m : ℕ) := Fin m → NetCode

def chainSite (N : ℕ) (z : TorusSite L₁ L₂) {m : ℕ} (c : ChainCode m) :
    Fin (m+1) → TorusSite L₁ L₂ :=
  Fin.induction (motive := fun _ => TorusSite L₁ L₂) z (fun i v => netStep N v (c i))

theorem chainSite_zero (N : ℕ) (z : TorusSite L₁ L₂) {m : ℕ} (c : ChainCode m) :
    chainSite N z c 0 = z := rfl

theorem chainSite_succ (N : ℕ) (z : TorusSite L₁ L₂) {m : ℕ} (c : ChainCode m) (i : Fin m) :
    chainSite N z c i.succ = netStep N (chainSite N z c i.castSucc) (c i) :=
  Fin.induction_succ _ _ _

theorem chainCode_exists [NeZero L₁] [NeZero L₂] (N : ℕ) (hN : 0 < N) {m : ℕ}
    (p : Fin (m+1) → TorusSite L₁ L₂) (hnet : ∀ i, ∃ v, netPoint N v = p i)
    (hstep : ∀ i : Fin m, radius (p i.castSucc) (p i.succ) ≤ 11*N) :
    ∃ c : ChainCode m, chainSite N (p 0) c = p := by
  have h (i : Fin m) : ∃ c, netStep N (p i.castSucc) c = p i.succ := by
    obtain ⟨v, hv⟩ := hnet i.succ
    have hs := hstep i
    rw [← hv] at hs ⊢
    exact netStep_surj N hN _ v hs
  choose c hc using h
  refine ⟨c, funext fun i => ?_⟩
  induction i using Fin.induction with
  | zero => rfl
  | succ i ih => rw [chainSite_succ, ih, hc]

/-- Codes whose sites are more than `4N` apart. -/
abbrev SpreadCode (N : ℕ) (z : TorusSite L₁ L₂) (m : ℕ) :=
  {c : ChainCode m // ∀ i j, i ≠ j → 4*(N:ℤ) < radius (chainSite N z c i) (chainSite N z c j)}

theorem card_spreadCode (N : ℕ) (z : TorusSite L₁ L₂) (m : ℕ) :
    Fintype.card (SpreadCode N z m) ≤ 5625^m := by
  calc
    _ ≤ Fintype.card (ChainCode m) := Fintype.card_subtype_le _
    _ = 5625^m := by rw [Fintype.card_fun, card_netCode, Fintype.card_fin]

/-- A long open connection crosses all the rings of some spread code. -/
theorem connected_code_crossings [NeZero L₁] [NeZero L₂] (N : ℕ) (hN : 0 < N)
    (η : TorusEdge L₁ L₂ → Bool) (x y : TorusSite L₁ L₂) (m : ℕ)
    (hfar : (N:ℤ)*(11*m + 10) ≤ radius x y) (hxy : bondConnected edgeStart edgeEnd η x y) :
    ∃ c : SpreadCode N (netPoint N x) m, ∀ i,
      ringIndicator edgeStart edgeEnd (radius (chainSite N (netPoint N x) c.val i)) N η = 1 := by
  obtain ⟨p, h0, hv, hs, hj⟩ := chain_exists N hN η x y m hfar hxy
  obtain ⟨c, hc⟩ := chainCode_exists N hN p (fun i => (hv i).imp (fun _ h => h.2)) hj
  rw [h0] at hc
  refine ⟨⟨c, by rw [hc]; exact hs⟩, ?_⟩
  intro i
  rw [hc]
  obtain ⟨w, hw, he⟩ := hv i
  have hclose : radius (p i) w ≤ N := he ▸ netPoint_close N hN w
  have hNz : (0:ℤ) < N := by exact_mod_cast hN
  have hd : 4*(N:ℤ) ≤ radius x y := by nlinarith [mul_nonneg hNz.le (Int.natCast_nonneg m)]
  have ht := radius_triangle x (p i) y
  rw [radius_symm x (p i)] at ht
  have hout : 2*(N:ℤ) ≤ radius (p i) x ∨ 2*(N:ℤ) ≤ radius (p i) y := by omega
  rcases hout with h | h
  · exact ring_crossed _ _ _ N hNz (radius_lipschitz _) η w x hclose h
      (bondConnected_symm _ _ _ hw)
  · exact ring_crossed _ _ _ N hNz (radius_lipschitz _) η w y hclose h
      (bondConnected_trans _ _ _ (bondConnected_symm _ _ _ hw) hxy)

end ClassicalON.Torus

end

end OAI
