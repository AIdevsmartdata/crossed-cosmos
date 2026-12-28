import Torus.Net

/-!
From a long open connection to a chain of far apart net points. Among the net points of the
cells met by the cluster of `x`, take a largest set `S` that contains the net point of `x` and
whose points are more than `4N` apart. Every site of the cluster is within `5N` of `S`, so `S`
is connected by jumps of length at most `11N`.
-/

namespace OAI

universe uE

noncomputable section
open scoped Classical
namespace ClassicalON.Torus
variable {L₁ L₂ : ℕ} [NeZero L₁] [NeZero L₂]

def Spread (N : ℤ) (S : Finset (TorusSite L₁ L₂)) : Prop :=
  ∀ a ∈ S, ∀ b ∈ S, a ≠ b → 4*N < radius a b

/-- Sites of the cluster of `x`. -/
def inCluster (η : TorusEdge L₁ L₂ → Bool) (x v : TorusSite L₁ L₂) : Prop :=
  bondConnected edgeStart edgeEnd η x v

theorem spread_set_exists (N : ℕ) (hN : 0 < N) (η : TorusEdge L₁ L₂ → Bool)
    (x : TorusSite L₁ L₂) :
    ∃ S : Finset (TorusSite L₁ L₂), netPoint N x ∈ S ∧ Spread N S ∧
      (∀ a ∈ S, ∃ v, inCluster η x v ∧ netPoint N v = a) ∧
      ∀ v, inCluster η x v → ∃ a ∈ S, radius a v ≤ 5*N := by
  let F : Finset (Finset (TorusSite L₁ L₂)) := Finset.univ.filter (fun S =>
    netPoint N x ∈ S ∧ Spread N S ∧ ∀ a ∈ S, ∃ v, inCluster η x v ∧ netPoint N v = a)
  have hF : F.Nonempty := by
    refine ⟨{netPoint N x}, Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp, ?_, ?_⟩⟩
    · intro a ha b hb hab
      rw [Finset.mem_singleton] at ha hb
      exact False.elim (hab (ha.trans hb.symm))
    · intro a ha
      rw [Finset.mem_singleton] at ha
      exact ⟨x, fun _ _ => rfl, ha.symm⟩
  obtain ⟨S, hS, hmax⟩ := Finset.exists_max_image F Finset.card hF
  obtain ⟨_, hx, hs, hv⟩ := Finset.mem_filter.mp hS
  refine ⟨S, hx, hs, hv, ?_⟩
  intro v hc
  have hq := netPoint_close N hN v
  suffices h : ∃ a ∈ S, radius a (netPoint N v) ≤ 4*N by
    obtain ⟨a, ha, h⟩ := h
    have := radius_triangle a (netPoint N v) v
    exact ⟨a, ha, by omega⟩
  by_contra hn
  push Not at hn
  have hnot : netPoint N v ∉ S := by
    intro h
    have := hn _ h
    rw [radius_self] at this
    omega
  have hm : insert (netPoint N v) S ∈ F := by
    refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, Finset.mem_insert_of_mem hx, ?_, ?_⟩
    · intro a ha b hb hab
      rcases Finset.mem_insert.mp ha with rfl | ha
      · rcases Finset.mem_insert.mp hb with rfl | hb
        · exact False.elim (hab rfl)
        · rw [radius_symm]; exact hn b hb
      · rcases Finset.mem_insert.mp hb with rfl | hb
        · exact hn a ha
        · exact hs a ha b hb hab
    · intro a ha
      rcases Finset.mem_insert.mp ha with rfl | ha
      · exact ⟨v, hc, rfl⟩
      · exact hv a ha
  have hcard := hmax _ hm
  rw [Finset.card_insert_of_notMem hnot] at hcard
  omega

/-- Jumps of length at most `11N` inside `S`. -/
def jumpGraph (N : ℤ) (S : Finset (TorusSite L₁ L₂)) : SimpleGraph (TorusSite L₁ L₂) where
  Adj a b := a ≠ b ∧ a ∈ S ∧ b ∈ S ∧ radius a b ≤ 11*N
  symm := ⟨by
    intro a b ⟨h, ha, hb, hr⟩
    exact ⟨h.symm, hb, ha, by rw [radius_symm]; exact hr⟩⟩
  loopless := ⟨by intro a; simp⟩

theorem jump_reachable (N : ℕ) (hN : 0 < N) (η : TorusEdge L₁ L₂ → Bool) (x : TorusSite L₁ L₂)
    (S : Finset (TorusSite L₁ L₂))
    (hS : ∀ v, inCluster η x v → ∃ a ∈ S, radius a v ≤ 5*N) {v w : TorusSite L₁ L₂}
    (p : (bondGraph edgeStart edgeEnd η).Walk v w) (hv : inCluster η x v)
    (a : TorusSite L₁ L₂) (ha : a ∈ S) (hav : radius a v ≤ 5*N) :
    ∃ c ∈ S, radius c w ≤ 5*N ∧ (jumpGraph N S).Reachable a c := by
  induction p generalizing a with
  | nil => exact ⟨a, ha, hav, SimpleGraph.Reachable.refl _⟩
  | @cons v w u hvw p ih =>
    have hw : inCluster η x w :=
      bondConnected_trans _ _ _ hv ((bondConnected_iff_reachable _ _ _ _ _).mpr hvw.reachable)
    obtain ⟨c, hc, hcw⟩ := hS w hw
    obtain ⟨d, hd, hdu, hr⟩ := ih hw c hc hcw
    refine ⟨d, hd, hdu, SimpleGraph.Reachable.trans ?_ hr⟩
    by_cases hac : a = c
    · rw [hac]
    · apply SimpleGraph.Adj.reachable
      refine ⟨hac, ha, hc, ?_⟩
      have hone : radius v w ≤ 1 := by
        obtain ⟨_, e, _, he⟩ := hvw
        rcases he with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
        · exact radius_edge e
        · rw [radius_symm]; exact radius_edge e
      have h1 := radius_triangle a v c
      have h2 := radius_triangle v w c
      rw [radius_symm w c] at h2
      omega

theorem jump_walk_radius (N : ℕ) (S : Finset (TorusSite L₁ L₂)) {a c : TorusSite L₁ L₂}
    (p : (jumpGraph N S).Walk a c) : radius a c ≤ 11*N*p.length := by
  induction p with
  | nil => simp
  | @cons a d c h p ih =>
    have ht := radius_triangle a d c
    have hs := h.2.2.2
    rw [SimpleGraph.Walk.length_cons]
    push_cast
    nlinarith

omit [NeZero L₁] [NeZero L₂] in
theorem jump_walk_mem (N : ℕ) (S : Finset (TorusSite L₁ L₂)) {a c : TorusSite L₁ L₂}
    (p : (jumpGraph N S).Walk a c) (ha : a ∈ S) (i : ℕ) : p.getVert i ∈ S := by
  induction p generalizing i with
  | nil => exact ha
  | @cons a d c h p ih =>
    cases i with
    | zero => exact ha
    | succ i => exact ih h.2.2.1 i

theorem chain_exists (N : ℕ) (hN : 0 < N) (η : TorusEdge L₁ L₂ → Bool) (x y : TorusSite L₁ L₂)
    (m : ℕ) (hfar : (N:ℤ)*(11*m + 10) ≤ radius x y) (hxy : inCluster η x y) :
    ∃ p : Fin (m+1) → TorusSite L₁ L₂, p 0 = netPoint N x ∧
      (∀ i, ∃ v, inCluster η x v ∧ netPoint N v = p i) ∧
      (∀ i j, i ≠ j → 4*(N:ℤ) < radius (p i) (p j)) ∧
      ∀ i : Fin m, radius (p i.castSucc) (p i.succ) ≤ 11*N := by
  obtain ⟨S, hx, hs, hv, hcov⟩ := spread_set_exists N hN η x
  obtain ⟨w⟩ := (bondConnected_iff_reachable _ _ _ _ _).mp hxy
  have hqx := netPoint_close N hN x
  obtain ⟨c, hc, hcy, ⟨q⟩⟩ := jump_reachable N hN η x S hcov w (fun _ _ => rfl)
    (netPoint N x) hx (by omega)
  let r := q.toPath.val
  have hr : r.IsPath := q.toPath.property
  have hl : m ≤ r.length := by
    have h1 := jump_walk_radius N S r
    have h2 := radius_triangle x (netPoint N x) y
    have h3 := radius_triangle (netPoint N x) c y
    rw [radius_symm x (netPoint N x)] at h2
    by_contra hn
    have hln : (r.length:ℤ) + 1 ≤ (m:ℤ) := by exact_mod_cast (Nat.lt_of_not_ge hn)
    have hNz : (0:ℤ) < N := by exact_mod_cast hN
    nlinarith
  have hinj : ∀ i j : Fin (m+1), i ≠ j → r.getVert i.val ≠ r.getVert j.val := by
    intro i j hij h
    apply hij
    apply Fin.ext
    exact hr.getVert_injOn (by simp only [Set.mem_ofPred_eq]; omega)
      (by simp only [Set.mem_ofPred_eq]; omega) h
  refine ⟨fun i => r.getVert i.val, r.getVert_zero, ?_, ?_, ?_⟩
  · intro i
    exact hv _ (jump_walk_mem N S r hx i.val)
  · intro i j hij
    exact hs _ (jump_walk_mem N S r hx i.val) _ (jump_walk_mem N S r hx j.val) (hinj i j hij)
  · intro i
    exact (r.adj_getVert_succ (by omega : i.val < r.length)).2.2.2

end ClassicalON.Torus

end

end OAI
