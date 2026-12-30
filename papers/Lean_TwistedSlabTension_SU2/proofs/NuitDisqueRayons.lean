import NuitDisqueWilson

/-!
Select the outgoing direction in each tile. A ray in the second half
uses the complementary arc to reach the cut, differing by a closed
cochain on the whole torus. All statements apply separately on each grid.
-/

set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory PlanLean2 YM.Copies
set_option maxHeartbeats 3000000

variable {L : Shape} [∀ i, NeZero (L i)] {k : ℕ}

def half {n : ℕ} (x : ZMod n) : Bool := decide (n ≤ 2 * x.val)

def quadrant (p : Point L) : Bool × Bool := (half p.1, half p.2)

def along (p : Point L) (e : Lien L) : Bit :=
  if e.2 = 1 ∧ half p.1 then delta (e.1 1) p.2 else 0

def outgoing (p : Point L) (e : Lien L) : Bit := ray p e + along p e

def rays (P : Tile → Point L) (E : Mark) (e : Lien L) : Bit :=
  ∑ r ∈ E, outgoing (P r) e

omit [∀ i, NeZero (L i)] in
lemma along_face (p : Point L) (x : Site L) (i j : Fin 4) (hij : i < j) :
    bitFace (along p) x i j = 0 := by
  have invariant (a b : Fin 4) (h : a ≠ b) :
      along p (x + Pi.single a 1, b) = along p (x,b) := by
    by_cases hb : b = 1
    · subst b
      simp only [along, Pi.add_apply, Pi.single_eq_of_ne h.symm, add_zero]
    · simp [along, hb]
  rw [bitFace, invariant i j hij.ne, invariant j i hij.ne']
  linear_combination bit_twice (along p (x,i)) + bit_twice (along p (x,j))

omit [∀ i, NeZero (L i)] in
lemma rays_face (P : Tile → Point L) (E : Mark) (x : Site L)
    (i j : Fin 4) (hij : i < j) :
    bitFace (rays P E) x i j = bitFace (chain P E) x i j := by
  have h (r : Tile) :
      bitFace (outgoing (P r)) x i j = bitFace (ray (P r)) x i j := by
    have hz := along_face (P r) x i j hij
    unfold bitFace outgoing at *
    linear_combination hz
  have hsum := Finset.sum_congr (s₁ := E) rfl (fun r _ => h r)
  simpa only [bitFace, Finset.sum_add_distrib, rays, chain] using hsum

omit [∀ i, NeZero (L i)] in
lemma outgoing_off (p : Point L) (x : Site L) (i : Fin 4)
    (hx : x 0 ≠ 0) (h : quadrant (L := L) (x 0,x 1) ≠ quadrant p) :
    outgoing p (x,i) = 0 := by
  by_cases hi : i = 1
  · subst i
    by_cases hy : x 1 = p.2
    · have hq : half (x 0) ≠ half p.1 := by
        intro he
        exact h (Prod.ext he (congrArg half hy))
      have hpos : (x 0).val ≠ 0 := mt (ZMod.val_eq_zero _).mp hx
      simp only [half, ne_eq, decide_eq_decide] at hq
      by_cases hp : L 0 ≤ 2*p.1.val
      · have ht : 0 < (x 0).val ∧ (x 0).val ≤ p.1.val := by omega
        simp [outgoing, along, ray, interval, half, delta, hy, ht, hp, bit_twice]
      · have ht : ¬ (x 0).val ≤ p.1.val := by omega
        simp [outgoing, along, ray, interval, half, delta, hy, ht, hp]
    · simp [outgoing, along, ray, delta, hy]
  · simp [outgoing, along, ray, delta, hi, hx]

omit [∀ i, NeZero (L i)] in
/-- At every site away from the seam inside a marked quadrant, the global
change of variables is precisely the one used by the local reading. -/
lemma rays_on_tile (P : Tile → Point L) (E : Mark)
    (hP : Set.InjOn (quadrant ∘ P) ↑E) {r : Tile} (hr : r ∈ E)
    (x : Site L) (i : Fin 4) (hx : x 0 ≠ 0)
    (h : quadrant (L := L) (x 0,x 1) = quadrant (P r)) :
    rays P E (x,i) = outgoing (P r) (x,i) := by
  apply Finset.sum_eq_single_of_mem r hr
  intro r' hr' hne
  apply outgoing_off _ _ _ hx
  intro he
  exact hne (hP hr' hr (he.symm.trans h))

theorem rays_identity (β : ℝ) (P : Tile → Point L) (E : Mark)
    (hp : Set.InjOn (quadrant ∘ P) ↑E) (U : Field L k) :
    density β (parity E) (translate (rays P E) k U) =
      density β false U * prodOn (fun i => stack β (P i)) E U := by
  have h : Set.InjOn P ↑E := fun _ hi _ hj he => hp hi hj (congrArg quadrant he)
  rw [← stack_identity β P E h]
  unfold density
  refine Finset.prod_congr rfl fun a _ => ?_
  unfold dens
  refine Finset.prod_congr rfl fun x _ => Finset.prod_congr rfl fun i _ =>
    Finset.prod_congr rfl fun j _ => ?_
  by_cases hij : i < j
  · change (if i < j then wt β (_ * plaq (rotate (rays P E) U a) x i j) else 1) =
      (if i < j then wt β (_ * plaq (rotate (chain P E) U a) x i j) else 1)
    rw [plaq_rotate, plaq_rotate, rays_face P E x i j hij]
  · rw [if_neg hij, if_neg hij]

omit [∀ i, NeZero (L i)] in
lemma ratio_off (β : ℝ) (p : Point L) (U : Field L k) (a : Fin k)
    (x : Site L) (i j : Fin 4) (h : ¬ (i = 0 ∧ j = 1)) :
    face β U (a,x,i,j) (insertBit p (a,x,i,j)) / face β U (a,x,i,j) 0 = 1 := by
  simp only [insertBit, column, if_neg h]
  exact div_self (face_pos _ _ _ _).ne'

/-- The stack function depends only on the indicated 01 plaquettes. -/
theorem stack_column (β : ℝ) (p : Point L) (U : Field L k) :
    stack β p U = ∏ a : Fin k, ∏ x : Site L,
      if (x 0, x 1) = p then
        wt β (negOne * plaq (U a) x 0 1) / wt β (plaq (U a) x 0 1)
      else 1 := by
  simp only [stack, Cell, Fintype.prod_prod_type]
  refine Finset.prod_congr rfl fun a _ => Finset.prod_congr rfl fun x _ => ?_
  rw [Finset.prod_eq_single_of_mem 0 (Finset.mem_univ _)]
  · rw [Finset.prod_eq_single_of_mem 1 (Finset.mem_univ _)]
    · by_cases h : (x 0, x 1) = p
      · subst p
        simp [face, seam, flux, insertBit, column, delta, center_one, center_zero]
      · rw [if_neg h]
        have hz : insertBit p (a,x,0,1) = 0 := by
          by_contra he
          exact h (insert_ne he)
        rw [hz, div_self (face_pos _ _ _ _).ne']
    · intro j _ hj
      exact ratio_off _ _ _ _ _ _ _ (fun h => hj h.2)
  · intro i _ hi
    refine Finset.prod_eq_one fun j _ => ?_
    exact ratio_off _ _ _ _ _ _ _ (fun h => hi h.1)

#print axioms rays_identity
#print axioms rays_on_tile
#print axioms stack_column

end Disk.Wilson
