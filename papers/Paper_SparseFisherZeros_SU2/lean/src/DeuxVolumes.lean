import DepuisA

/-! A purely finite-volume comparison. All four periods count pairs of
links. The two volumes in spatial have exactly the same time period.
The old 16 modules remain unmodified. -/
noncomputable section
namespace YM.TroisCylindres
open Filter Set OneSmallBox OneBox4
set_option autoImplicit false
set_option maxHeartbeats 1000000

def spatial (P : Partition) (n : ℕ) : ℝ :=
  Real.log (P (2*n) n n n) - Real.log (P (2*n) (2*n) (2*n) (2*n)) / 8

theorem entry195 {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {m : ℕ} (hm : 2 ≤ m) :
    8 * spatial P (4*m) ≤ 195 * (4 * Real.log (P (3*m) (4*m) (4*m) (4*m)) -
      3 * Real.log (P (4*m) (4*m) (4*m) (4*m))) := by
  have h₃ : 2 ≤ 3*m := by omega
  have h₄ : 2 ≤ 4*m := by omega
  have h₈ : 2 ≤ 8*m := by omega
  have stretch {i j : ℕ} (hi : 2 ≤ i) (hj : 2 ≤ j) :
      Real.log (P (3*m) (8*m) i j) ≤ 2 * Real.log (P (3*m) (4*m) i j) := by
    have e : P (8*m) (3*m) i j ^ (4*m) ≤ P (4*m) (3*m) i j ^ (8*m) :=
      (h.power (3*m) i j).pow_le h₄ (by omega)
    rw [h.symm01 (8*m) (3*m) i j, h.symm01 (4*m) (3*m) i j] at e
    have L := Real.log_le_log (pow_pos (hp _ _ _ _ h₃ h₈ hi hj) (4*m)) e
    rw [Real.log_pow, Real.log_pow] at L
    have hm' : 0 < m := by omega
    apply le_of_mul_le_mul_left _ (show 0 < ((4*m : ℕ) : ℝ) by positivity)
    push_cast at L ⊢
    linear_combination L
  have d₀ := stretch h₄ h₄
  have d₁ := stretch h₈ h₄
  have d₂ := stretch h₈ h₈
  rw [h.symm12 (3*m) (4*m) (8*m) (4*m)] at d₁
  rw [h.symm12 (3*m) (4*m) (8*m) (8*m),
    h.symm23 (3*m) (8*m) (4*m) (8*m)] at d₂
  have chord {i j k : ℕ} (hi : 2 ≤ i) (hj : 2 ≤ j) (hk : 2 ≤ k) :
      5 * Real.log (P (4*m) i j k) ≤
        Real.log (P (8*m) i j k) + 4 * Real.log (P (3*m) i j k) :=
    corde_cinq (h.power i j k) (fun u hu => hp u i j k hu hi hj hk) hm
  have c₀ := chord h₄ h₄ h₄
  have c₁ := chord h₈ h₄ h₄
  have c₂ := chord h₈ h₈ h₄
  have c₃ := chord h₈ h₈ h₈
  rw [h.symm01 (4*m) (8*m) (4*m) (4*m)] at c₁
  rw [h.symm01 (4*m) (8*m) (8*m) (4*m),
    h.symm12 (8*m) (4*m) (8*m) (4*m)] at c₂
  rw [h.symm01 (4*m) (8*m) (8*m) (8*m),
    h.symm12 (8*m) (4*m) (8*m) (8*m),
    h.symm23 (8*m) (8*m) (4*m) (8*m)] at c₃
  unfold spatial
  rw [show 2*(4*m) = 8*m by omega]
  linear_combination 117 * c₀ + 25 * c₁ + 5 * c₂ + c₃ + 156 * d₀ + 28 * d₁ + 4 * d₂

private theorem double_log {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {t a b c : ℕ} (ht : 2 ≤ t) (ha : 2 ≤ a) (hb : 2 ≤ b) (hc : 2 ≤ c) :
    Real.log (P (2*t) a b c) ≤ 2 * Real.log (P t a b c) := by
  have e : P (2*t) a b c ^ t ≤ P t a b c ^ (2*t) := (h.power a b c).pow_le ht (by omega)
  have L := Real.log_le_log (pow_pos (hp _ _ _ _ (by omega) ha hb hc) t) e
  rw [Real.log_pow, Real.log_pow] at L
  have ht' : 0 < t := by omega
  apply le_of_mul_le_mul_left _ (show (0:ℝ) < t by positivity)
  push_cast at L ⊢
  linear_combination L

theorem spatial_le_twoU {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) : spatial P n ≤ twoU P n := by
  have h₂ : 2 ≤ 2*n := by omega
  have e := double_log h hp h₂ h₂ h₂ h₂
  rw [show 2*(2*n) = 4*n by omega] at e
  unfold spatial twoU
  linarith only [e]

/-- First compare the midpoint in time. Next double two transverse sides. -/
theorem exit8 {P : Partition} (h : Boxes P) (hp : BoxPositive P)
    {n : ℕ} (hn : 2 ≤ n) (hev : 2 ∣ n) :
    4 * Real.log (P (3*n/2) (2*n) (2*n) (2*n)) -
      3 * Real.log (P (2*n) (2*n) (2*n) (2*n)) ≤ 8 * spatial P n := by
  have h₂ : 2 ≤ 2*n := by omega
  have hmid := power_midpoint (h.power (2*n) (2*n) (2*n))
    (fun t ht => hp t _ _ _ ht h₂ h₂ h₂) hn (n/2)
  rw [show n+n/2+n/2 = 2*n by omega, show n+n/2 = 3*n/2 by omega] at hmid
  have q₁ := double_log h hp hn h₂ hn hn
  have q₂ := double_log h hp hn h₂ h₂ hn
  rw [h.symm01 n (2*n) n n] at q₁
  rw [h.symm01 n (2*n) (2*n) n, h.symm12 (2*n) n (2*n) n] at q₂
  rw [h.symm01 n (2*n) (2*n) (2*n), h.symm12 (2*n) n (2*n) (2*n),
      h.symm23 (2*n) (2*n) n (2*n)] at hmid
  unfold spatial
  linear_combination 2 * hmid + 4 * q₁ + 2 * q₂

private theorem G_boxes {n t : ℕ} (hn : 0 < n) (ht : 0 < t)
    (eq : 4*t = 3*n) (β : ℝ) :
    G n β = 4 * Real.log (Grand.boite β t n n n) -
      3 * Real.log (Grand.boite β n n n n) := by
  have e₁ := congrFun (logBoite ht hn) β
  have e₂ := congrFun (logBoite hn hn) β
  have he : 3*n/2 = 2*t := by omega
  unfold G
  rw [e₁,e₂,he]
  unfold facesR
  push_cast
  have eq' : (4:ℝ) * t = 3 * n := by exact_mod_cast eq
  linear_combination -12 * β * (2*(n:ℝ))^3 * eq'

theorem spatial_sandwich {n : ℕ} (hn : 8 ≤ n) (h4 : 4 ∣ n) (β : ℝ) :
    G (2*n) β ≤ 8 * spatial (Grand.boite β) n ∧
      8 * spatial (Grand.boite β) n ≤ 195 * G n β := by
  constructor
  · rw [G_boxes (by omega : 0 < 2*n) (by omega : 0 < 3*n/2) (by omega)]
    exact exit8 (Grand.boites β) (wilson_pos β) (by omega) (by omega)
  · obtain ⟨m,rfl⟩ := h4
    rw [G_boxes (by omega : 0 < 4*m) (by omega : 0 < 3*m) (by omega)]
    exact entry195 (Grand.boites β) (wilson_pos β) (by omega)

#print axioms spatial_sandwich
#print axioms spatial_le_twoU
end YM.TroisCylindres
