import NuitDisqueWilson

/-! Move the signed long-plane stacks to the origin by a sum of paths
on the dual torus. All arithmetic of the boundaries is in ZMod 2. -/
set_option autoImplicit false
noncomputable section
namespace Disk.Wilson.Central
open MeasureTheory PlanLean2 YM.Copies
open scoped BigOperators
set_option maxHeartbeats 850000

def bit (a : Bool) : Bit := if a then 1 else 0
def realSign (a : Bit) : ℝ := if a = 0 then 1 else -1

lemma realSign_add (a b : Bit) : realSign (a+b) = realSign a * realSign b := by
  have two : ∀ a : Bit, a = 0 ∨ a = 1 := by decide
  rcases two a with rfl | rfl <;> rcases two b with rfl | rfl <;>
    simp [realSign,bit_twice]

lemma realSign_sum {I : Type} (s : I → Bool) (A : Finset I) :
    realSign (∑ p ∈ A, bit (s p)) = ∏ p ∈ A, (if s p then -1 else 1 : ℝ) := by
  classical
  induction A using Finset.induction_on with
  | empty => simp [realSign]
  | @insert i A hi ih =>
    rw [Finset.sum_insert hi, Finset.prod_insert hi, realSign_add, ih]
    cases s i <;> simp [realSign, bit]

variable {L : Shape} [∀ i, NeZero (L i)]

def total (s : Point L → Bool) :=
  decide ((∏ p, (if s p then -1 else 1 : ℝ)) = -1)

lemma bit_total (s : Point L → Bool) :
    bit (total s) = ∑ p, bit (s p) := by
  rw [total, ← realSign_sum]
  have two : ∀ a : Bit, a = 0 ∨ a = 1 := by decide
  rcases two (∑ p, bit (s p)) with h | h <;> rw [h] <;> norm_num [realSign, bit]

def paths (s : Point L → Bool) (e : Lien L) : Bit :=
  ∑ p, bit (s p) * ray p e

def localSign (s : Point L → Bool) (x : Site L) (i j : Fin 4) :=
  if i = 0 ∧ j = 1 then s (x 0,x 1) else false

lemma weighted_column (s : Point L → Bool) (x : Site L) (i j : Fin 4) :
    (∑ p, bit (s p) * column p x i j) = bit (localSign s x i j) := by
  rw [Finset.sum_eq_single_of_mem (x 0,x 1) (Finset.mem_univ _)]
  · by_cases hi : i = 0 ∧ j = 1 <;> simp [localSign, column, delta, hi, bit]
  · rintro ⟨p,q⟩ _ h
    by_cases hp : x 0 = p
    · have hq : x 1 ≠ q := fun hq => h (Prod.ext hp.symm hq.symm)
      simp [column, delta, hq]
    · simp [column, delta, hp]

lemma paths_face (s : Point L → Bool) (x : Site L) (i j : Fin 4) (hij : i < j) :
    seam (total s) x i j + bitFace (paths s) x i j =
      seam false x i j + bit (localSign s x i j) := by
  have hf : bitFace (paths s) x i j = ∑ p, bit (s p) * bitFace (ray p) x i j := by
    simp only [bitFace, paths, mul_add, Finset.sum_add_distrib]
  have hs : (if total s then column 0 x i j else 0) = bit (total s) * column 0 x i j := by
    cases total s <;> simp [bit]
  rw [seam_bit _ _ _ _ hij, hs, hf]
  simp_rw [ray_face _ x i j hij, mul_add]
  rw [Finset.sum_add_distrib, weighted_column, ← Finset.sum_mul, ← bit_total,
    add_add_add_comm, bit_twice, add_zero]

lemma rotate_paths (s : Point L → Bool) (q : Field L 1) (x : Site L) (i j : Fin 4)
    (hij : i < j) :
    center (seam (total s) x i j) * plaq (rotate (paths s) q 0) x i j =
      center (bit (localSign s x i j)) *
        (center (seam false x i j) * plaq (q 0) x i j) := by
  rw [plaq_rotate, ← mul_assoc, ← center_add, paths_face _ _ _ _ hij, add_comm (seam false x i j),
    center_add, mul_assoc]

#print axioms rotate_paths
end Disk.Wilson.Central
