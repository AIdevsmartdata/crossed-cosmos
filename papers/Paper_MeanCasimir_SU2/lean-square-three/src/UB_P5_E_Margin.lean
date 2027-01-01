import UB_P5_A_Deficits
import UB_P5_B_Transfer
import UB_P5_C_Short

/-! Conditional numerical closing step for the 3 by 3 Wilson disk.
The measure, tree transfer and IBP arguments live on paper. In the statements
below K is ALREADY multiplied by 9 / |T|. The finite index enumerates mixed
faces, with weights summing to one. -/
namespace P5

theorem slack (b : ℝ) (hb : 0 < b) :
    (69/20)*b/(b+83/100) + (27/4)*(min b 1 / 20000)
    ≤ (34507/10000)*b/(b+83/100) := by
  have H : min b 1 * (b+83/100) ≤ b * (1+83/100) := by
    linarith only [mul_le_mul_of_nonneg_right (min_le_right b 1) hb.le, min_le_left b 1]
  have h : 0 < b+83/100 := by positivity
  apply (mul_le_mul_iff_left₀ h).mp
  rw [add_mul, div_mul_cancel₀ _ h.ne', div_mul_cancel₀ _ h.ne']
  linarith only [H,hb]

structure Face (b : ℝ) where
  t : ℝ
  m : ℝ
  v : ℝ
  w : ℝ
  c : ℝ
  r : ℝ
  hr : r ≤ 1
  hy : 0 ≤ 3*m - b*w
  hc : c ≤ 1-(v+w)/2
  ht : t ≤ 3*c + r/4*(3*m - b*w)
  hv : t^2 ≤ b^2*v
  hw : 3*m^2 ≤ (19/8)*b*w

theorem Face.bound {b : ℝ} (f : Face b) (hb : 0 < b) :
    f.t < (69/20)*b/(b+83/100) :=
  transfer_lt b f.t hb
    (transfer b f.t f.m f.v f.w f.c f.r hb f.hr f.hy f.hc f.ht f.hv f.hw)

/-- Both periods have at least two sites. Inputs are the contact, moment
and single-face inequalities in the paper. -/
theorem long_margin {ι : Type} [Fintype ι] (b K mc ms m0 : ℝ) (hb : 0 < b)
    (hc : 3*mc^2 ≤ b*(35/11)*(1-mc^2))
    (hs : 3*ms^2 ≤ b*(199/79)*(1-ms^2))
    (h0 : 3*m0^2 ≤ b*(9/4)*(1-m0^2))
    (f : ι → Face b) (μ : ι → ℝ) (hp : ∀ i, 0 ≤ μ i) (hμ : ∑ i, μ i = 1)
    (contact : 9*K ≤ 9*b - 4*b*((1-mc)+(1-ms)) - b*(1-m0)/2 +
      (4/3)*∑ i, μ i * (f i).t) :
    K ≤ b - min b 1 / 20000 := by
  have hh : (∑ i, μ i * (f i).t) ≤ (69/20)*b/(b+83/100) := by
    calc
      _ ≤ ∑ i, μ i * ((69/20)*b/(b+83/100)) :=
        Finset.sum_le_sum fun i _ =>
          mul_le_mul_of_nonneg_left ((f i).bound hb).le (hp i)
      _ = _ := by rw [← Finset.sum_mul, hμ, one_mul]
  linarith only [hh, contact, (slack b hb).trans (deficits b mc ms m0 hb hc hs h0)]

/-- At least one period has just one site. -/
theorem short_margin (b K mc ms t : ℝ) (hb : 0 < b)
    (hc : 3*mc^2 ≤ b*(17/6)*(1-mc^2))
    (hs : 3*ms^2 ≤ b*(47/20)*(1-ms^2))
    (h1 : t ≤ b) (h2 : t ≤ (b+3/2)/2) (h3 : t ≤ 21/8)
    (contact : 9*K ≤ 9*b - 4*b*((1-mc)+(1-ms)) + (4/3)*t) :
    K ≤ b - min b 1 / 20000 := by
  linarith only [contact, short b mc ms t hb hc hs h1 h2 h3 deficit]

#print axioms long_margin
#print axioms short_margin
end P5
