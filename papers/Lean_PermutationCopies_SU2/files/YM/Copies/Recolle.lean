import YM.Copies.Orbites
import YM.Copies.Familles
import YM.Copies.Chiffres
import YM.Copies.Arrivee

/-!
# NEW FILE. The covering of the small torus is a union of rectangular tori

For the finite parts `holo s t` (translations `(1,0)` and `(0,t)` of the 81 copies along the two long axes), the SU(2)
theory on the covering is the product, over the components, of the SU(2) theory on the box `N × N × 9N × rN`, with one
unit of flux through the short plane, and the flux `s` through the long plane.
The numbers of sheets are odd, so the many signs of the covering can be moved to one plaquette (`signs`).
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson Function Set MeasureTheory
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology

/-! ### Signs -/

def alt {m : ℕ} (k : ZMod m) : ℤ := if k.val % 2 = 0 then 1 else -1

/-- `±1` in SU(2). -/
def el (z : ℤ) : S.El := if z = -1 then negOne else 1
lemma el_mul {z z' : ℤ} (hz : z = 1 ∨ z = -1) (hz' : z' = 1 ∨ z' = -1) : el z * el z' = el (z*z') := by
  rcases hz with rfl | rfl <;> rcases hz' with rfl | rfl <;> simp [el, negOne_sq]
lemma el_comm (z : ℤ) (u : S.El) : el z * u = u * el z := by
  unfold el; split
  · exact negOne_comm u
  · rw [one_mul, mul_one]
lemma el_inv (z : ℤ) : (el z)⁻¹ = el z := by
  unfold el; split
  · exact inv_eq_of_mul_eq_one_right negOne_sq
  · exact inv_one
lemma priceZ_el {z : ℤ} (hz : z = 1 ∨ z = -1) (u : S.El) : priceZ z u = S.price (el z * u) := by
  rcases hz with rfl | rfl
  · rw [priceZ_one]; simp [el]
  · rw [priceZ_neg]; simp [el]
lemma el_four (a b c d : ℤ) (ha : a = 1 ∨ a = -1) (hb : b = 1 ∨ b = -1) (hc : c = 1 ∨ c = -1) (hd : d = 1 ∨ d = -1)
    (p q u v : S.El) : (el a * p) * (el b * q) * (el c * u)⁻¹ * (el d * v)⁻¹ = el (a*b*c*d) * (p*q*u⁻¹*v⁻¹) := by
  have hab : a*b = 1 ∨ a*b = -1 := by rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;> simp
  have habc : a*b*c = 1 ∨ a*b*c = -1 := by rcases hab with h | h <;> rcases hc with rfl | rfl <;> simp [h]
  rw [← el_mul habc hd, ← el_mul hab hc, ← el_mul ha hb, mul_inv_rev, mul_inv_rev, el_inv, el_inv]
  calc
    _ = el a * (p * el b) * q * u⁻¹ * el c * v⁻¹ * el d := by group
    _ = el a * (el b * p) * q * u⁻¹ * el c * v⁻¹ * el d := by rw [el_comm b p]
    _ = el a * el b * ((p * q * u⁻¹) * el c) * v⁻¹ * el d := by group
    _ = el a * el b * (el c * (p * q * u⁻¹)) * v⁻¹ * el d := by rw [el_comm c (p * q * u⁻¹)]
    _ = (el a * el b * el c) * ((p * q * u⁻¹ * v⁻¹) * el d) := by group
    _ = (el a * el b * el c) * (el d * (p * q * u⁻¹ * v⁻¹)) := by rw [el_comm d (p * q * u⁻¹ * v⁻¹)]
    _ = _ := by group

/-! ### The sheets of the last axis -/

/-- The 81 copies: `ℤ/9` for the third axis; on the second factor the translation `t` has the orbits `ℤ/r × {c}`. -/
structure Feuilles (r : ℕ) (C : Type) (t : ZMod 9) where
  ψ : ZMod r × C ≃ ZMod 9
  shift : ∀ j c, ψ (j - 1, c) = ψ (j,c) - t
  signs : ∀ (p q : Bool) (k : ZMod 9) (j : ZMod r),
    (if p && q then (-1:ℤ) else 1) * ((if p && decide (k=0) then alt j else 1) * (if q then alt (if p then k-1 else k) else 1) *
      (if p && decide (k=0) then alt (if q then j-1 else j) else 1) * (if q then alt k else 1)) =
      if (p && decide (k=0)) && (q && decide (j=0)) then -1 else 1

set_option maxRecDepth 100000 in
/-- One component. -/
def feuille9 : Feuilles 9 Unit 1 where
  ψ := (Equiv.prodPUnit (ZMod 9))
  shift := by decide
  signs := by decide

set_option maxRecDepth 100000 in
/-- Three components. -/
def feuille3 : Feuilles 3 (Fin 3) 3 where
  ψ := Equiv.ofBijective (fun p : ZMod 3 × Fin 3 => ((3 * p.1.val + p.2.val : ℕ) : ZMod 9)) (by decide)
  shift := by decide
  signs := by decide

/-- The finite parts: Pauli `X₁`, `Z₁` on the short axes; translations `(1,0)`, `(0,t)` on the long axes, with `X₂`, `Z₂` if `s`. -/
def holo (s : Bool) (t : ZMod 9) : Axis → Fin3 Om :=
  ![(0,(1,0),0), (0,0,(1,0)), ((1,0), if s then (0,1) else 0, 0), ((0,t), 0, if s then (0,1) else 0)]

lemma holo_one : hol₁ = holo false 1 := by funext i; fin_cases i <;> rfl
lemma holo_two : hol₂ = holo false 3 := by funext i; fin_cases i <;> rfl
lemma holo_three : hol₃ = holo true 3 := by funext i; fin_cases i <;> rfl

/-- The planes with flux, in the order (short, short, long, long). -/
def kap (s : Bool) (i j : Fin 4) : Bool :=
  (decide (i = 0) && decide (j = 1)) || (decide (i = 1) && decide (j = 0)) ||
    (s && ((decide (i = 2) && decide (j = 3)) || (decide (i = 3) && decide (j = 2))))

lemma holo_comm (s : Bool) (t : ZMod 9) (i j : Axis) (hij : i < j) :
    sg (holo s t i) (holo s t j) * sg (holo s t j) (holo s t i) = if kap s i j then -1 else 1 := by
  cases s <;> fin_cases i <;> fin_cases j <;> (first | exact absurd hij (by decide) | rfl)

lemma sg_zero (b : Fin3 Om) : sg b 0 = 1 := by
  unfold sg; change sgn b.2.2 0 = 1; exact (by decide : ∀ γ : V, sgn γ 0 = 1) _
lemma zero_sg (b : Fin3 Om) : sg 0 b = 1 := sgn_zero _

variable {n : Side}

/-- The sign of a plaquette of the covering. -/
lemma twist_seam (h : Axis → Fin3 Om) (y : Site n) (i j : Axis) (hij : i < j) :
    twist (seam n h) (y,⟨(i,j),hij⟩) = if y i = -1 ∧ y j = -1 then sg (h i) (h j) * sg (h j) (h i) else 1 := by
  have h1 : (y + step i : Site n) j = y j := by simp [step_apply, (ne_of_lt hij).symm]
  have h2 : (y + step j : Site n) i = y i := by simp [step_apply, ne_of_lt hij]
  unfold twist seam
  simp only [h1, h2]
  by_cases a : y i = -1 <;> by_cases b : y j = -1 <;> simp [a, b, sg_zero, zero_sg]

section box
variable {r : ℕ} [NeZero r] {C : Type} [Fintype C] {t : ZMod 9} (Fe : Feuilles r C t)

/-- The sides of one component. -/
abbrev big (N r : ℕ) : Fin 4 → ℕ := ![N, N, 9*N, r*N]

instance big_pos (n : Side) (i : Fin 4) : NeZero (big n.val r i) := by
  constructor
  have h1 := n.property
  have h2 : 0 < r := Nat.pos_of_ne_zero (NeZero.ne r)
  have h3 : 0 < r * n.val := Nat.mul_pos h2 h1
  fin_cases i <;> simp [big] <;> omega

instance side_ne (n : Side) : NeZero n.val := ⟨n.property.ne'⟩

/-- The site of the component above `y`. -/
def Phi (y : Site n) (k : ZMod 9) (j : ZMod r) : PlanLean2.Site (big n.val r) := fun i =>
  match i with
  | 0 => (y 0 + 1 : ZMod n.val)
  | 1 => (y 1 + 1 : ZMod n.val)
  | 2 => dig n.val 9 (y 2, k)
  | 3 => dig n.val r (y 3, j)

def idx (p : Site n × Om) : C × PlanLean2.Site (big n.val r) :=
  ((Fe.ψ.symm p.2.2).2, Phi p.1 p.2.1 (Fe.ψ.symm p.2.2).1)

lemma idx_bij : Bijective (idx (n := n) Fe) := by
  have hinj : Injective (idx (n := n) Fe) := by
    rintro ⟨y,k,l⟩ ⟨y',k',l'⟩ h
    have h1 := congr_arg Prod.fst h
    have h2 := congr_arg Prod.snd h
    have c0 : (y 0 + 1 : ZMod n.val) = y' 0 + 1 := congr_fun h2 0
    have c1 : (y 1 + 1 : ZMod n.val) = y' 1 + 1 := congr_fun h2 1
    have c2 : dig n.val 9 (y 2, k) = dig n.val 9 (y' 2, k') := congr_fun h2 2
    have c3 : dig n.val r (y 3, (Fe.ψ.symm l).1) = dig n.val r (y' 3, (Fe.ψ.symm l').1) := congr_fun h2 3
    have d2 := dig_inj c2
    have d3 := dig_inj c3
    have hy : y = y' := by
      funext i; fin_cases i
      · exact add_right_cancel c0
      · exact add_right_cancel c1
      · exact congr_arg Prod.fst d2
      · exact congr_arg Prod.fst d3
    have hl : l = l' := Fe.ψ.symm.injective (Prod.ext (congr_arg Prod.snd d3) h1)
    have hk : k = k' := congr_arg Prod.snd d2
    rw [hy, hk, hl]
  refine (Fintype.bijective_iff_injective_and_card _).mpr ⟨hinj, ?_⟩
  have hc : r * Fintype.card C = 9 := by
    have := Fintype.card_congr Fe.ψ
    rwa [Fintype.card_prod, ZMod.card, ZMod.card] at this
  have hs : Fintype.card (PlanLean2.Site (big n.val r)) = n.val * n.val * (9 * n.val) * (r * n.val) := by
    unfold PlanLean2.Site
    rw [Fintype.card_pi, Fin.prod_univ_four]
    simp only [ZMod.card]; rfl
  rw [Fintype.card_prod, Fintype.card_prod, Fintype.card_prod, hs, site_card, ZMod.card]
  calc n.val^4 * (9*9) = n.val^4 * (9 * (r * Fintype.card C)) := by rw [hc]
    _ = _ := by ring

/-- Crossing a link in the small torus with its translation of the copies is one step in the component. -/
lemma idx_step (s : Bool) (y : Site n) (μ : Axis) (k : Om) :
    idx Fe (y + step μ, k - (seam n (holo s t) (y,μ)).1) = ((idx Fe (y,k)).1, (idx Fe (y,k)).2 + Pi.single μ 1) := by
  obtain ⟨k,l⟩ := k
  obtain ⟨⟨j,c⟩,rfl⟩ := Fe.ψ.surjective l
  have hsh (q : Prop) [Decidable q] : Fe.ψ.symm (Fe.ψ (j,c) - if q then t else 0) = (if q then j - 1 else j, c) := by
    split
    · rw [← Fe.shift, Equiv.symm_apply_apply]
    · rw [sub_zero, Equiv.symm_apply_apply]
  have hne : ∀ (i m : Axis), i ≠ m → (y + step m : Site n) i = y i := fun i m h => by simp [step_apply, h]
  have heq : ∀ m : Axis, (y + step m : Site n) m = y m + 1 := fun m => by simp [step_apply]
  fin_cases μ
  · have ha : (seam n (holo s t) (y,0)).1 = 0 := by unfold seam; split <;> rfl
    change idx Fe (y + step 0, (k, Fe.ψ (j,c)) - (seam n (holo s t) (y,0)).1) = _
    rw [ha, sub_zero]
    unfold idx; dsimp only
    refine Prod.ext rfl (funext fun i => ?_)
    fin_cases i
    · change (y + step 0 : Site n) 0 + 1 = (y 0 + 1) + _; rw [heq]; (simp; try rfl)
    · change (y + step 0 : Site n) 1 + 1 = (y 1 + 1) + _; rw [hne 1 0 (by decide)]; (simp; try rfl)
    · change dig n.val 9 ((y + step 0 : Site n) 2, k) = dig n.val 9 (y 2, k) + _; rw [hne 2 0 (by decide)]; (simp; try rfl)
    · change dig n.val r ((y + step 0 : Site n) 3, _) = dig n.val r (y 3, _) + _; rw [hne 3 0 (by decide)]; (simp; try rfl)
  · have ha : (seam n (holo s t) (y,1)).1 = 0 := by unfold seam; split <;> rfl
    change idx Fe (y + step 1, (k, Fe.ψ (j,c)) - (seam n (holo s t) (y,1)).1) = _
    rw [ha, sub_zero]
    unfold idx; dsimp only
    refine Prod.ext rfl (funext fun i => ?_)
    fin_cases i
    · change (y + step 1 : Site n) 0 + 1 = (y 0 + 1) + _; rw [hne 0 1 (by decide)]; (simp; try rfl)
    · change (y + step 1 : Site n) 1 + 1 = (y 1 + 1) + _; rw [heq]; (simp; try rfl)
    · change dig n.val 9 ((y + step 1 : Site n) 2, k) = dig n.val 9 (y 2, k) + _; rw [hne 2 1 (by decide)]; (simp; try rfl)
    · change dig n.val r ((y + step 1 : Site n) 3, _) = dig n.val r (y 3, _) + _; rw [hne 3 1 (by decide)]; (simp; try rfl)
  · have ha : (seam n (holo s t) (y,2)).1 = (if y 2 = -1 then 1 else 0, 0) := by unfold seam; split <;> rfl
    change idx Fe (y + step 2, (k, Fe.ψ (j,c)) - (seam n (holo s t) (y,2)).1) = _
    rw [ha, Prod.mk_sub_mk, sub_zero]
    unfold idx; dsimp only
    refine Prod.ext rfl (funext fun i => ?_)
    fin_cases i
    · change (y + step 2 : Site n) 0 + 1 = (y 0 + 1) + _; rw [hne 0 2 (by decide)]; (simp; try rfl)
    · change (y + step 2 : Site n) 1 + 1 = (y 1 + 1) + _; rw [hne 1 2 (by decide)]; (simp; try rfl)
    · change dig n.val 9 ((y + step 2 : Site n) 2, _) = dig n.val 9 (y 2, k) + _
      rw [heq, show k - (if y 2 = -1 then 1 else 0) = if y 2 = -1 then k - 1 else k by split <;> simp, dig_step]; (simp; try rfl)
    · change dig n.val r ((y + step 2 : Site n) 3, _) = dig n.val r (y 3, _) + _; rw [hne 3 2 (by decide)]; (simp; try rfl)
  · have ha : (seam n (holo s t) (y,3)).1 = (0, if y 3 = -1 then t else 0) := by unfold seam; split <;> rfl
    change idx Fe (y + step 3, (k, Fe.ψ (j,c)) - (seam n (holo s t) (y,3)).1) = _
    rw [ha, Prod.mk_sub_mk, sub_zero]
    unfold idx; dsimp only
    rw [hsh]
    refine Prod.ext (by rw [Equiv.symm_apply_apply]) (funext fun i => ?_)
    fin_cases i
    · change (y + step 3 : Site n) 0 + 1 = (y 0 + 1) + _; rw [hne 0 3 (by decide)]; (simp; try rfl)
    · change (y + step 3 : Site n) 1 + 1 = (y 1 + 1) + _; rw [hne 1 3 (by decide)]; (simp; try rfl)
    · change dig n.val 9 ((y + step 3 : Site n) 2, k) = dig n.val 9 (y 2, k) + _; rw [hne 2 3 (by decide)]; (simp; try rfl)
    · change dig n.val r ((y + step 3 : Site n) 3, if y 3 = -1 then j - 1 else j) = dig n.val r (y 3, (Fe.ψ.symm (Fe.ψ (j,c))).1) + _
      rw [heq, dig_step, Equiv.symm_apply_apply]; (simp; try rfl)
end box
end YM.Copies
