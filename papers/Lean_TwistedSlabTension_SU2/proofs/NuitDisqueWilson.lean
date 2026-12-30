import YM.Copies.Familles
import NuitDisqueSeize

/-!
Moving long-plane stacks on the concrete t × M × N × N Wilson torus.
Axes 0 and 1 are the two long axes in YM.Copies.Familles. The common
endpoint is the (0,0) column of the flux convention of PlanLean2.dens.
-/

set_option autoImplicit false
noncomputable section
namespace Disk.Wilson
open MeasureTheory PlanLean2 YM.Copies
open scoped BigOperators
set_option maxHeartbeats 3000000

abbrev Shape := Fin 4 → ℕ
abbrev Field (L : Shape) (k : ℕ) := Fin k → Lien L → S.El
abbrev Point (L : Shape) := ZMod (L 0) × ZMod (L 1)
abbrev Bit := ZMod 2

def du (L : Shape) [∀ i, NeZero (L i)] (k : ℕ) : Measure (Field L k) :=
  Measure.pi (fun _ : Fin k => Measure.pi fun _ : Lien L => haarP S.El)

variable {L : Shape} [∀ i, NeZero (L i)] {k : ℕ}

def density (β : ℝ) (s : Bool) (U : Field L k) : ℝ :=
  ∏ a : Fin k, dens (wt β) negOne (flux s) (U a)

def center (b : Bit) : S.El := if b = 0 then 1 else negOne

lemma bit_twice (b : Bit) : b + b = 0 := by
  have h : (2 : Bit) = 0 := by decide
  rw [← two_mul, h, zero_mul]

lemma bit_sign (b : Bit) : -b = b := neg_eq_of_add_eq_zero_right (bit_twice b)

lemma center_zero : center 0 = 1 := if_pos rfl
lemma center_one : center 1 = negOne := if_neg one_ne_zero

lemma center_comm (b : Bit) (u : S.El) : center b * u = u * center b := by
  unfold center
  split
  · simp
  · exact negOne_comm u

lemma center_add (a b : Bit) : center (a+b) = center a * center b := by
  have h : ∀ a : Bit, a = 0 ∨ a = 1 := by decide
  rcases h a with rfl | rfl <;> rcases h b with rfl | rfl
  · simp [center_zero]
  · simp [center_zero]
  · simp [center_zero]
  · rw [bit_twice, center_zero, center_one, negOne_sq]

lemma center_inv (b : Bit) : (center b)⁻¹ = center b := by
  exact inv_eq_of_mul_eq_one_right (by rw [← center_add, bit_twice, center_zero])

def bitFace (c : Lien L → Bit) (x : Site L) (i j : Fin 4) : Bit :=
  c (x,i) + c (x + Pi.single i 1,j) + c (x + Pi.single j 1,i) + c (x,j)

def rotate (c : Lien L → Bit) (U : Field L k) : Field L k :=
  fun a e => center (c e) * U a e

omit [∀ i, NeZero (L i)] in
lemma plaq_rotate (c : Lien L → Bit) (U : Field L k) (a : Fin k) (x : Site L)
    (i j : Fin 4) :
    plaq (rotate c U a) x i j = center (bitFace c x i j) * plaq (U a) x i j := by
  have mul (b d : Bit) (u v : S.El) :
      center b * u * (center d * v) = center (b+d) * (u*v) := by
    rw [center_add, mul_assoc (center b), ← mul_assoc u, ← center_comm d u]
    simp only [mul_assoc]
  have inv (b : Bit) (u : S.El) : (center b * u)⁻¹ = center b * u⁻¹ := by
    rw [mul_inv_rev, center_inv, center_comm]
  unfold plaq rotate bitFace
  rw [inv, inv, mul, mul, mul]

def translate (c : Lien L → Bit) (k : ℕ) : Field L k ≃ᵐ Field L k :=
  let twice : Function.Involutive (rotate (k := k) c) := by
    intro U
    funext a e
    simp only [rotate, ← mul_assoc, ← center_add, bit_twice, center_zero, one_mul]
  let meas : Measurable (rotate (k := k) c) := by
    exact measurable_pi_lambda _ fun a => measurable_pi_lambda _ fun e =>
      measurable_const.mul ((measurable_pi_apply e).comp (measurable_pi_apply a))
  { toFun := rotate c
    invFun := rotate c
    left_inv := twice
    right_inv := twice
    measurable_toFun := meas
    measurable_invFun := meas }

lemma preserves (c : Lien L → Bit) (k : ℕ) :
    MeasurePreserving (translate c k) (du L k) (du L k) := by
  change MeasurePreserving (fun U : Field L k => fun a e => center (c e) * U a e) (du L k) (du L k)
  simp only [du, haar_same]
  exact measurePreserving_pi _ _ fun (_ : Fin k) =>
    measurePreserving_pi _ _ fun (e : Lien L) => measurePreserving_mul_left S.probHaar (center (c e))


def delta {n : ℕ} (x a : ZMod n) : Bit := if x = a then 1 else 0

def interval {n : ℕ} (x a : ZMod n) : Bit := if 0 < x.val ∧ x.val ≤ a.val then 1 else 0

/-- Count a consecutive arc on the dual cycle, including wrap-around. -/
lemma boundary {n : ℕ} [NeZero n] (x a : ZMod n) :
    interval x a + interval (x + 1) a = delta x 0 + delta x a := by
  have hx := ZMod.val_lt x
  have ha := ZMod.val_lt a
  have hs : (x + 1).val = (x.val + 1) % n := by
    conv_lhs => rw [← ZMod.natCast_zmod_val x, ← Nat.cast_add_one, ZMod.val_natCast]
  unfold interval delta
  simp only [hs, ← ZMod.val_eq_zero x, ← (ZMod.val_injective n).eq_iff (a := x) (b := a)]
  by_cases hv : x.val + 1 < n
  · rw [Nat.mod_eq_of_lt hv]
    split_ifs <;> first | decide | omega
  · rw [show x.val + 1 = n by omega, Nat.mod_self]
    split_ifs <;> first | decide | omega

def ray (p : Point L) (e : Lien L) : Bit :=
  if e.2 = 0 then delta (e.1 0) 0 * interval (e.1 1) p.2
  else if e.2 = 1 then interval (e.1 0) p.1 * delta (e.1 1) p.2
  else 0

def column (p : Point L) (x : Site L) (i j : Fin 4) : Bit :=
  if i = 0 ∧ j = 1 then delta (x 0) p.1 * delta (x 1) p.2 else 0

lemma ray_face (p : Point L) (x : Site L) (i j : Fin 4) (hij : i < j) :
    bitFace (ray p) x i j = column p x i j + column 0 x i j := by
  by_cases h : j = 1
  · subst j
    have hi : i = 0 := by omega
    subst i
    simp [bitFace, ray, column]
    let r := delta (x 0) 0 * delta (x 1) p.2
    calc
      _ = delta (x 0) 0 * (interval (x 1) p.2 + interval (x 1 + 1) p.2) +
          (interval (x 0) p.1 + interval (x 0 + 1) p.1) * delta (x 1) p.2 := by ring
      _ = _ := by
        rw [boundary, boundary]
        linear_combination bit_twice r
  · have hj : j ≠ 0 := by omega
    have h0 : (0 : Fin 4) ≠ j := Ne.symm hj
    have h1 : (1 : Fin 4) ≠ j := Ne.symm h
    have he : ray p (x + Pi.single j 1, i) = ray p (x,i) := by
      simp only [ray, Pi.add_apply, Pi.single_eq_of_ne h0, Pi.single_eq_of_ne h1, add_zero]
    have hz (y : Site L) : ray p (y,j) = 0 := by simp [ray, h, hj]
    rw [bitFace, he, hz, hz, add_zero, add_zero, bit_twice]
    simp [column, h]

def seam (s : Bool) (x : Site L) (i j : Fin 4) : Bit :=
  if flux s i j = true ∧ x i = 0 ∧ x j = 0 then 1 else 0

omit [∀ i, NeZero (L i)] in
lemma seam_bit (s : Bool) (x : Site L) (i j : Fin 4) (hij : i < j) :
    seam s x i j = seam false x i j + (if s then column 0 x i j else 0) := by
  cases s
  · simp
  by_cases hi : i = 0 ∧ j = 1
  · obtain ⟨rfl,rfl⟩ := hi
    by_cases h : x 0 = 0 <;> simp [seam, flux, column, delta, h]
  · have hj : ¬(i = 1 ∧ j = 0) := by omega
    simp [seam, flux, column, hi, hj]

def chain (P : Tile → Point L) (E : Mark) (e : Lien L) : Bit :=
  ∑ r ∈ E, ray (P r) e

lemma parity_coeff (E : Mark) (b : Bit) :
    (∑ _i ∈ E, b) = if parity E then b else 0 := by
  rw [Finset.sum_const, nsmul_eq_mul, ← ZMod.natCast_mod]
  rcases Nat.mod_two_eq_zero_or_one E.card with h | h <;> simp [parity, h]

lemma chain_face (P : Tile → Point L) (E : Mark) (x : Site L)
    (i j : Fin 4) (hij : i < j) :
    seam (parity E) x i j + bitFace (chain P E) x i j =
      seam false x i j + ∑ r ∈ E, column (P r) x i j := by
  have he : bitFace (chain P E) x i j = ∑ r ∈ E, bitFace (ray (P r)) x i j := by
    simp only [bitFace, chain, Finset.sum_add_distrib]
  rw [he, seam_bit _ _ _ _ hij]
  simp_rw [ray_face _ x i j hij]
  rw [Finset.sum_add_distrib, parity_coeff]
  generalize (if parity E then column 0 x i j else 0) = b
  rw [add_add_add_comm, bit_twice, add_zero]


abbrev Cell (L : Shape) (k : ℕ) := Fin k × Site L × Fin 4 × Fin 4

def face (β : ℝ) (U : Field L k) (c : Cell L k) (b : Bit) : ℝ :=
  let (a,x,i,j) := c
  if i < j then wt β (center (seam false x i j + b) * plaq (U a) x i j) else 1

def insertBit (p : Point L) (c : Cell L k) : Bit := column p c.2.1 c.2.2.1 c.2.2.2

/-- Ratio for one long-plane column repeated in each copy. -/
def stack (β : ℝ) (p : Point L) (U : Field L k) : ℝ :=
  ∏ c : Cell L k, face β U c (insertBit p c) / face β U c 0

omit [∀ i, NeZero (L i)] in
lemma face_pos (β : ℝ) (U : Field L k) (c : Cell L k) (b : Bit) :
    0 < face β U c b := by
  rcases c with ⟨a,x,i,j⟩
  unfold face
  dsimp only
  split
  · exact (wt_poids β).pos _
  · exact zero_lt_one

lemma stack_pos (β : ℝ) (p : Point L) (U : Field L k) : 0 < stack β p U :=
  Finset.prod_pos fun _ _ => div_pos (face_pos _ _ _ _) (face_pos _ _ _ _)

omit [∀ i, NeZero (L i)] in
lemma insert_ne {p : Point L} {c : Cell L k} (h : insertBit p c ≠ 0) :
    (c.2.1 0, c.2.1 1) = p := by
  apply Prod.ext
  · by_contra he
    simp [insertBit, column, delta, he] at h
  · by_contra he
    simp [insertBit, column, delta, he] at h

omit [∀ i, NeZero (L i)] in
lemma single_ratio (β : ℝ) (U : Field L k) (c : Cell L k) (P : Tile → Point L)
    (E : Mark) (hp : Set.InjOn P ↑E) :
    face β U c (∑ i ∈ E, insertBit (P i) c) =
      face β U c 0 * ∏ i ∈ E, (face β U c (insertBit (P i) c) / face β U c 0) := by
  have hn := (face_pos β U c 0).ne'
  by_cases he : ∃ i ∈ E, insertBit (P i) c ≠ 0
  · obtain ⟨i,hi,hb⟩ := he
    have hz (j : Tile) (hj : j ∈ E) (hne : j ≠ i) : insertBit (P j) c = 0 := by
      by_contra hb'
      exact hne (hp hj hi ((insert_ne hb').symm.trans (insert_ne hb)))
    rw [Finset.sum_eq_single_of_mem i hi hz, Finset.prod_eq_single_of_mem i hi]
    · rw [mul_div_cancel₀ _ hn]
    · intro j hj hne
      rw [hz j hj hne, div_self hn]
  · push Not at he
    rw [Finset.sum_eq_zero he, Finset.prod_eq_one, mul_one]
    intro i hi
    rw [he i hi, div_self hn]

omit [∀ i, NeZero (L i)] in
lemma center_seam (s : Bool) (x : Site L) (i j : Fin 4) :
    center (seam s x i j) =
      if flux s i j = true ∧ x i = 0 ∧ x j = 0 then negOne else 1 := by
  unfold seam
  split <;> first | exact center_zero | exact center_one

lemma density_prod (β : ℝ) (s : Bool) (U : Field L k) :
    density β s U =
      ∏ c : Cell L k, if c.2.2.1 < c.2.2.2 then
        wt β (center (seam s c.2.1 c.2.2.1 c.2.2.2) *
          plaq (U c.1) c.2.1 c.2.2.1 c.2.2.2) else 1 := by
  simp only [density, dens, Cell, Fintype.prod_prod_type, center_seam]

lemma zero_prod (β : ℝ) (U : Field L k) :
    density β false U = ∏ c : Cell L k, face β U c 0 := by
  rw [density_prod]
  refine Finset.prod_congr rfl fun c _ => ?_
  rcases c with ⟨a,x,i,j⟩
  simp only [face, add_zero]


/-- The selected columns are distinct. Their paths may overlap freely.
The central signs are absorbed pointwise before applying the uniform
bound on the readings. -/
theorem stack_identity (β : ℝ) (P : Tile → Point L) (E : Mark) (hp : Set.InjOn P ↑E)
    (U : Field L k) :
    density β (parity E) (translate (chain P E) k U) =
      density β false U * prodOn (fun i => stack β (P i)) E U := by
  rw [density_prod, zero_prod]
  unfold prodOn stack
  rw [Finset.prod_comm (s := E), ← Finset.prod_mul_distrib]
  refine Finset.prod_congr rfl fun c _ => ?_
  rw [← single_ratio β U c P E hp]
  rcases c with ⟨a,x,i,j⟩
  change (if i < j then wt β (center (seam (parity E) x i j) *
    plaq (rotate (chain P E) U a) x i j) else 1) =
    if i < j then wt β (center (seam false x i j + ∑ r ∈ E, column (P r) x i j) *
      plaq (U a) x i j) else 1
  by_cases hij : i < j
  · rw [if_pos hij, if_pos hij, plaq_rotate, ← mul_assoc, ← center_add, chain_face _ _ _ _ _ hij]
  · rw [if_neg hij, if_neg hij]

lemma copies_partition (β : ℝ) (s : Bool) (L : Shape) [∀ i, NeZero (L i)] (k : ℕ) :
    (∫ U, density β s U ∂du L k) = Zt (wt β) negOne (flux s) L ^ k := by
  unfold density du Zt
  rw [integral_fintype_prod_eq_prod
    (fun (_ : Fin k) (U : Lien L → S.El) => dens (wt β) negOne (flux s) U)]
  simp

lemma stack_integral_raw (β : ℝ) (p : Point L) (k : ℕ) :
    (∫ U, density β false U * stack β p U ∂du L k) = Zt (wt β) negOne (flux true) L ^ k := by
  let P := fun _ : Tile => p
  let E : Mark := {0}
  have hp : Set.InjOn P ↑E := by simp [E]
  have he (U : Field L k) :
      density β true (translate (chain P E) k U) = density β false U * stack β p U := by
    simpa [parity, prodOn, P, E] using stack_identity β P E hp U
  simp_rw [← he]
  exact ((preserves (chain P E) k).integral_comp' (density β true)).trans
    (copies_partition β true L k)

theorem stack_integral (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t)
    (p : Point (sides N M t)) (k : ℕ) :
    letI := sides_pos hN hM ht
    (∫ U, density β false U * stack β p U ∂du (sides N M t) k) =
      boxZ β N true M t ^ k := by
  letI := sides_pos hN hM ht
  unfold boxZ
  rw [dif_pos ⟨hN,hM,ht⟩]
  exact stack_integral_raw β p k

#print axioms stack_identity
#print axioms stack_integral

end Disk.Wilson
