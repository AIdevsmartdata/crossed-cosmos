import NuitWilsonSigne
import Interface

/-! Change the index of a trace-class spectral expansion to ℕ. This
construction removes exactly one top eigenvalue, even in a degenerate row. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns
open Tension
open scoped BigOperators

lemma enumerate {I : Type} {y : I → ℝ} {r : ℕ → ℝ}
    (hy : ∀ i, 0 ≤ y i ∧ y i ≤ 1) (hs : ∀ t, 1 ≤ t → HasSum (fun i => y i ^ t) (r t)) :
    ∃ z : ℕ → ℝ, (∀ i, z i ∈ Set.Icc (0:ℝ) 1) ∧
      ∀ t, 1 ≤ t → HasSum (fun i => z i ^ t) (r t) := by
  classical
  have hsum : Summable y := by simpa using (hs 1 le_rfl).summable
  let J := ↥(Function.support y)
  haveI : Countable J := hsum.countable_support.to_subtype
  obtain ⟨e,he⟩ := Countable.exists_injective_nat J
  let z := Function.extend e (fun i => y i.val) (fun _ => 0)
  have hz (n) (hn : n ∉ Set.range e) : z n = 0 :=
    Function.extend_apply' _ _ _ hn
  have hz' (i) : z (e i) = y i.val := he.extend_apply _ _ _
  refine ⟨z,fun n => ?_,fun t ht => ?_⟩
  · by_cases hn : n ∈ Set.range e
    · obtain ⟨i,rfl⟩ := hn
      rw [hz']
      exact hy _
    · rw [hz _ hn]
      exact ⟨le_rfl,zero_le_one⟩
  · have hh : Function.support (fun i => y i ^ t) ⊆ Function.support y := by
      intro i hi heq
      exact hi (by simp [heq,zero_pow (show t ≠ 0 by omega)])
    have hu := (hasSum_subtype_iff_of_support_subset hh).mpr (hs t ht)
    apply (he.hasSum_iff (f := fun i => z i ^ t) (by
      intro i hi
      rw [hz _ hi,zero_pow (by omega)])).mp
    exact hu.congr_fun (fun i => by simp only [Function.comp_apply, hz'])

def Powers (Y : ℕ → ℕ → ℝ) : Prop :=
  ∀ M, 1 ≤ M → ∃ (I : Type) (x : I → ℝ), (∀ i, 0 ≤ x i) ∧
    ∀ t, 1 ≤ t → HasSum (fun i => x i ^ t) (Y M t)

lemma sector_of_powers (Y : ℕ → ℕ → ℝ) (sym : ∀ M t, 1 ≤ M → 1 ≤ t → Y M t = Y t M)
    (hp : ∀ M, 1 ≤ M → 0 < Y M 1) (p : Powers Y) :
    ∃ s : Sector, s.Y = Y := by
  have h (M : ℕ) : ∃ (radius : ℝ) (z : ℕ → ℝ), 1 ≤ M →
      0 < radius ∧ (∀ i, z i ∈ Set.Icc (0:ℝ) 1) ∧
      ∀ t, 1 ≤ t → HasSum (fun i => z i ^ t) (Y M t / radius ^ t - 1) := by
    by_cases hM : 1 ≤ M
    · obtain ⟨I,x,hx,hs⟩ := p M hM
      obtain ⟨T,y,hT,hy,h'⟩ := split_top hx hs (hp M hM)
      obtain ⟨z,hz,hh⟩ := enumerate hy h'
      exact ⟨T,z,fun _ => ⟨hT,hz,hh⟩⟩
    · exact ⟨0,fun _ => 0, fun h => (hM h).elim⟩
  choose L z hh using h
  refine ⟨⟨Y,L,fun M t => Y M t / L M ^ t - 1,z,sym,fun M hm => (hh M hm).1,
    fun M i hm => (hh M hm).2.1 i, fun M t hm ht => (hh M hm).2.2 t ht,?_⟩,rfl⟩
  intro M t hM _
  have hp := pow_pos (hh M hM).1 t
  rw [add_sub_cancel, mul_div_cancel₀ _ hp.ne']

end YM.Copies.TwoSigns
