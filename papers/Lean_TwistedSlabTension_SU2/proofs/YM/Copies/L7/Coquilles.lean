import YM.Copies.L7.Wilson
import YM.Copies.L7.Limite
noncomputable section
namespace YM.Copies.L7
open Finset _root_.L7

-- omega handles min in Nat and branches. The last equivalence encodes the orientation after folding.
theorem fold_decode (N x y : ℕ) (hx : x ≤ N) (hy : y ≤ N)
    (he : min x (N-x) = min y (N-y)) (hd : (x ≤ N-x) ↔ (y ≤ N-y)) : x = y := by
  omega
lemma shell_decode (a b c d : ℕ) (hr : max a b = max c d)
    (he : (if a ≤ b then a else b+a+1) = (if c ≤ d then c else d+c+1)) :
    a = c ∧ b = d := by
  split_ifs at he <;> omega

abbrev Waves (b : ℕ) := Colour × TransverseMode b 3
variable {b : ℕ}
def ux (p : Waves b) : ℕ := 2*p.2.1.val + (if p.1 = 0 then 0 else 1)
def uy (p : Waves b) : ℕ := 2*p.2.2.1.val + (if p.1 = 1 then 0 else 1)
def uz (p : Waves b) : ℕ := p.2.2.2.val

def foldAt (n x : ℕ) := min x (n-x)
def sx (p : Waves b) := foldAt (2*b) (ux p)
def sy (p : Waves b) := foldAt (2*b) (uy p)
def sz (p : Waves b) := foldAt (9*b) (uz p)
def rad (p : Waves b) := max (sx p) (sy p)

lemma raw_limits (p : Waves b) : ux p < 2*b ∧ uy p < 2*b ∧ uz p < 9*b := by
  have hx := p.2.1.isLt
  have hy := p.2.2.1.isLt
  have hz := p.2.2.2.isLt
  unfold ux uy uz
  split_ifs <;> omega

lemma raw_inj (p q : Waves b) (hx : ux p = ux q) (hy : uy p = uy q)
    (hz : uz p = uz q) : p = q := by
  rcases p with ⟨c,i,j,k⟩
  rcases q with ⟨d,l,m,n⟩
  have hk : k = n := Fin.ext hz
  simp only [ux,uy] at hx hy
  fin_cases c <;> fin_cases d <;> norm_num at hx hy <;>
    first | omega | (have hi : i = l := Fin.ext (by omega)
                     have hj : j = m := Fin.ext (by omega)
                     rw [hi,hj,hk])

lemma radius_limits (p : Waves b) : 1 ≤ rad p ∧ rad p ≤ b ∧ sz p < 9*b := by
  obtain ⟨hx,hy,hz⟩ := raw_limits p
  have hz' : sz p < 9*b := (min_le_left _ _).trans_lt hz
  refine ⟨?_,?_,hz'⟩
  · unfold rad sx sy foldAt
    simp only [ux, uy] at hx hy ⊢
    have h01 : ¬(p.1 = 0 ∧ p.1 = 1) := fun h => (by decide : (0:Colour) ≠ 1) (h.1.symm.trans h.2)
    split_ifs at * <;> first | omega | exact False.elim (h01 ⟨by assumption,by assumption⟩)
  · unfold rad sx sy foldAt
    omega

abbrev Orientation := Bool × Bool × Bool
abbrev Address := Σ _ : ℕ, ℕ × ℕ × Orientation

def address (p : Waves b) : Address :=
  ⟨rad p - 1, sz p, (if sx p ≤ sy p then sx p else sy p + sx p + 1),
    decide (ux p ≤ 2*b - ux p), decide (uy p ≤ 2*b - uy p), decide (uz p ≤ 9*b - uz p)⟩

lemma address_inj : Function.Injective (address (b:=b)) := by
  intro p q hh
  have hr : rad p = rad q := by
    have hu : rad p - 1 = rad q - 1 := congrArg Sigma.fst hh
    have h1 := (radius_limits p).1
    have h2 := (radius_limits q).1
    omega
  have h := congrArg (fun z : Address => z.2) hh
  simp only [address, Prod.mk.injEq, decide_eq_decide] at h
  obtain ⟨hz,he,hx,hy,hz'⟩ := h
  obtain ⟨hi,hj⟩ := shell_decode _ _ _ _ hr he
  obtain ⟨h1,h2,h3⟩ := raw_limits p
  obtain ⟨h4,h5,h6⟩ := raw_limits q
  exact raw_inj p q (fold_decode _ _ _ h1.le h4.le hi hx)
    (fold_decode _ _ _ h2.le h5.le hj hy) (fold_decode _ _ _ h3.le h6.le hz hz')

def slots (b : ℕ) : Finset Address :=
  (range b).sigma fun r => range (9*b) ×ˢ range (3*(r+1)) ×ˢ (univ : Finset Orientation)

lemma address_mem (p : Waves b) : address p ∈ slots b := by
  obtain ⟨hr,hu,hz⟩ := radius_limits p
  simp only [address, slots, mem_sigma, mem_product, mem_univ, mem_range, and_true]
  refine ⟨by omega,hz,?_⟩
  unfold rad at *
  split <;> omega

def tariff (a : Address) : ℝ := (1/3000:ℝ)^(a.1+1) * (1/2:ℝ)^a.2.1

theorem tariff_slots (b : ℕ) :
    ∑ a ∈ slots b, tariff a =
      24 * (∑ i ∈ range b, ((i:ℝ)+1)*(1/3000:ℝ)^(i+1)) *
        ∑ j ∈ range (9*b), (1/2:ℝ)^j := by
  have hc : Fintype.card Orientation = 8 := by simp [Orientation]
  rw [slots, sum_sigma, mul_sum (s:=range b), sum_mul]
  refine sum_congr rfl fun i _ => ?_
  rw [sum_product, mul_sum]
  refine sum_congr rfl fun j _ => ?_
  simp only [tariff, sum_const, card_product, card_range, card_univ, hc, nsmul_eq_mul]
  push_cast
  ring

theorem tariff_bound (b : ℕ) :
    (∑ p : Waves b, (1/3000:ℝ)^(rad p) * (1/2:ℝ)^(sz p)) ≤ 48 * (3000 / 2999^2:ℝ) := by
  have he (p : Waves b) : tariff (address p) = (1/3000:ℝ)^(rad p) * (1/2:ℝ)^(sz p) := by
    simp only [tariff,address,Nat.sub_add_cancel (radius_limits p).1]
  simp_rw [← he]
  rw [← sum_image (address_inj.injOn)]
  have hs : (univ : Finset (Waves b)).image address ⊆ slots b := by
    intro x hx
    obtain ⟨p,_,rfl⟩ := mem_image.mp hx
    exact address_mem p
  refine le_trans (sum_le_sum_of_subset_of_nonneg hs (fun a _ _ => ?_)) ?_
  · unfold tariff
    positivity
  rw [tariff_slots]
  have hv : (∑ j ∈ range (9*b), (1/2:ℝ)^j) ≤ 2 := by
    have hc := vertical_sum (9*b)
    simp_rw [pow_succ, ← sum_mul] at hc
    linarith
  calc
    _ ≤ 24 * (3000 / 2999^2:ℝ) * 2 :=
      mul_le_mul (mul_le_mul_of_nonneg_left (shell_sum b) (by norm_num)) hv (by positivity) (by norm_num)
    _ = _ := by ring

#print axioms tariff_bound
end YM.Copies.L7
