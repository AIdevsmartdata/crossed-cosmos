import YM.Copies.L7.CompareCentre

/-!
Le codage entier est effectué couleur par couleur et à période fixe dans
chaque axe. Doubler les indices permet les demi-décalages sans distinction
dans l'estimation des coordonnées. La périodicité rend le codage injectif.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Compare
open Finset _root_.L7

def angle (L : ℕ) (e : ℤ) (i : ℕ) := 2 * Real.pi * ((i:ℝ) + (e:ℝ)/2) / L

def encode (L : ℕ) (e : ℤ) (i : ℕ) : ℤ :=
  2 * ((i:ℤ) - L * turn (angle L e i)) + e

theorem encode_eq {L : ℕ} (hL : 0 < L) (e : ℤ) (i : ℕ) :
    (encode L e i : ℝ) = ((L:ℝ) / Real.pi) * center (angle L e i) := by
  unfold encode center angle
  push_cast
  field_simp
  ring

theorem encode_injective {L i j : ℕ} {e : ℤ} (hi : i < L) (hj : j < L)
    (h : encode L e i = encode L e j) : i = j := by
  let a := turn (angle L e i)
  let b := turn (angle L e j)
  change 2 * ((i:ℤ) - L * a) + e = 2 * ((j:ℤ) - L * b) + e at h
  have he : (i:ℤ) - j = L * (a-b) := by linarith
  rcases lt_trichotomy a b with h' | h' | h'
  · have hh := mul_le_mul_of_nonneg_left (show a-b ≤ -1 by omega)
      (by positivity : 0 ≤ (L:ℤ))
    rw [← he, mul_neg_one] at hh
    omega
  · rw [h',sub_self,mul_zero] at he
    omega
  · have hh := mul_le_mul_of_nonneg_left (show 1 ≤ a-b by omega)
      (by positivity : 0 ≤ (L:ℤ))
    rw [← he,mul_one] at hh
    omega

variable {b m : ℕ}

def code (a : Colour) (pi : TransverseMode b m × ℕ) : Dir → ℤ :=
  ![encode b (if a = 0 then 0 else 1) pi.1.1.val,
    encode b (if a = 1 then 0 else 1) pi.1.2.1.val,
    encode (3*m*b) 0 pi.1.2.2.val, encode (3*(m*b)) 0 pi.2]

theorem code_injective (a : Colour) :
    Set.InjOn (code (b := b) (m := m) a) ↑((univ : Finset (TransverseMode b m)) ×ˢ range (3*(m*b))) := by
  rintro ⟨⟨u,v,w⟩,i⟩ hi ⟨⟨u',v',w'⟩,i'⟩ hi' he
  have hu : u = u' := Fin.ext (encode_injective (e := if a = 0 then 0 else 1)
    u.isLt u'.isLt (congrFun he 0))
  have hv : v = v' := Fin.ext (encode_injective (e := if a = 1 then 0 else 1)
    v.isLt v'.isLt (congrFun he 1))
  have hw : w = w' := Fin.ext (encode_injective (e := 0) w.isLt w'.isLt (congrFun he 2))
  have hx : i = i' := encode_injective (e := 0)
    (mem_range.mp (mem_product.mp hi).2) (mem_range.mp (mem_product.mp hi').2) (congrFun he 3)
  rw [hu,hv,hw,hx]

def largeSide (b m : ℕ) (j : Dir) : ℕ := if j = 0 ∨ j = 1 then b else 3*(m*b)

theorem code_eq (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m)
    (i : ℕ) (j : Dir) :
    (code a (p,i) j : ℝ) = ((largeSide b m j : ℝ) / Real.pi) *
      center (ldSlice (transverse a p) ((i:ℝ) * mesh (m*b)) j) := by
  fin_cases j
  · change (encode b (if a = 0 then 0 else 1) p.1.val : ℝ) =
      ((b:ℝ)/Real.pi) * center (2*Real.pi*(p.1.val + (if a = 0 then 0 else 1/2))/b)
    rw [encode_eq hb]
    by_cases h : a = 0 <;> simp [h,angle]
  · change (encode b (if a = 1 then 0 else 1) p.2.1.val : ℝ) =
      ((b:ℝ)/Real.pi) * center (2*Real.pi*(p.2.1.val + (if a = 1 then 0 else 1/2))/b)
    rw [encode_eq hb]
    by_cases h : a = 1 <;> simp [h,angle]
  · change (encode (3*m*b) 0 p.2.2.val : ℝ) =
      ((↑(3*(m*b)):ℝ)/Real.pi) * center (2*Real.pi*p.2.2.val/(3*m*b:ℕ))
    rw [encode_eq (by positivity)]
    simp [angle,Nat.mul_assoc]
  · change (encode (3*(m*b)) 0 i : ℝ) =
      ((↑(3*(m*b)):ℝ)/Real.pi) * center ((i:ℝ)*mesh (m*b))
    rw [encode_eq (by positivity)]
    have he : angle (3*(m*b)) 0 i = (i:ℝ) * mesh (m*b) := by
      unfold angle mesh
      push_cast
      ring
    rw [he]

def K (m : ℕ) := 3 * (m:ℝ) / Real.pi

theorem largeSide_le (hm : 0 < m) (b : ℕ) (j : Dir) :
    (largeSide b m j : ℝ) / Real.pi ≤ K m * b := by
  have he : largeSide b m j ≤ 3*(m*b) := by
    unfold largeSide
    split
    · exact le_trans (Nat.le_mul_of_pos_left b hm) (by omega)
    · exact le_rfl
  calc
    _ ≤ (↑(3*(m*b)) : ℝ) / Real.pi := div_le_div_of_nonneg_right
      (by exact_mod_cast he) Real.pi_pos.le
    _ = _ := by unfold K; push_cast; ring

theorem code_bound (hb : 0 < b) (hm : 0 < m) (a : Colour) (p : TransverseMode b m)
    (i : ℕ) (j : Dir) :
    |(code a (p,i) j : ℝ)| ≤ K m * b * radius (transverse a p) ((i:ℝ) * mesh (m*b)) := by
  rw [code_eq hb hm,abs_mul,abs_of_nonneg (by positivity : 0 ≤ (largeSide b m j : ℝ)/Real.pi)]
  have hK : 0 < K m := by unfold K; positivity
  exact mul_le_mul (largeSide_le hm b j) (component _ _ j) (abs_nonneg _) (by positivity)

theorem coded_sum (hb : 0 < b) (hm : 0 < m) (a : Colour) :
    (∑ p : TransverseMode b m, ∑ i ∈ range (3*(m*b)),
      1 / (radius (transverse a p) ((i:ℝ) * mesh (m*b)))^5) ≤
      (2592 * (K m)^5) * (b:ℝ)^5 := by
  have hK : 0 < K m := by unfold K; positivity
  let r (pi : TransverseMode b m × ℕ) := radius (transverse a pi.1) ((pi.2:ℝ) * mesh (m*b))
  have h1 (pi : TransverseMode b m × ℕ) : 1 ≤ K m * b * r pi := by
    calc
      _ ≤ (3:ℝ)*m := by linarith [show (1:ℝ) ≤ m by exact_mod_cast hm]
      _ = K m * b * (Real.pi / b) := by unfold K; field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_left (gap hb _ _ _) (by positivity)
  have he := grid_inverse_fifth_sum (univ ×ˢ range (3*(m*b))) (code a)
    (code_injective a) r hK (show (0:ℝ) < b by positivity) (fun pi _ => h1 pi)
      (fun pi _ j => code_bound hb hm a pi.1 pi.2 j)
  rw [sum_product] at he
  exact he

#print axioms coded_sum
end YM.Copies.L7.Compare
