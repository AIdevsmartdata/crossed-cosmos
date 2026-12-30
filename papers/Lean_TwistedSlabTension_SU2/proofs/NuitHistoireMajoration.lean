import NuitHistoireMasse

/-! The density and exponent errors for the sector of disjoint sheets. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson YM.RG Function Set MeasureTheory Filter
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius BigOperators Topology

theorem upper (st : Stage) (θ C : ℝ) (A : ℕ) (hθ : θ ≤ 1/4) :
    ∀ᶠ x in atTop, ∀ b : Side, 4 ∣ b.val → (b.val : ℝ) ≤ C * (Real.log x)^A →
      ∀ R : Rep (groupe Om) b, LevelZero st θ x R →
      let V := R.v * Fintype.card (Site b)
      massOf R (holo false) ≤
        2 * (facteur b * Real.exp V *
          integrale (x/81) st.clip.direct R.path.row false (cube b.val) (9 * seuil x) ^ 81) +
        Real.exp V * Real.exp (-(st.clip.linear * mon x^2 / 2)) := by
  have hl := st.clip.tail_pos
  let e₀ := min (st.clip.linear/2) (Real.log 2)
  have he₀ : 0 < e₀ := lt_min (by positivity) (Real.log_pos (by norm_num))
  have lim : Tendsto (fun x : ℝ => C^4 * (3 + 2*st.paths) * Real.exp (-(Real.log x)/4)) atTop (𝓝 0) := by
    have h1 : Tendsto (fun x : ℝ => -(Real.log x)/4) atTop atBot :=
      (tendsto_neg_atTop_atBot.comp Real.tendsto_log_atTop).atBot_div_const (by norm_num)
    simpa using (Real.tendsto_exp_atBot.comp h1).const_mul (C^4 * (3 + 2*st.paths))
  filter_upwards [lim.eventually (gt_mem_nhds he₀),croissance A,eventually_ge_atTop (1:ℝ)] with x hlim hcr hx1
  intro b h4 hb R hR
  have hx0 : 0 < x := by linarith
  have hη := (petit hR hθ hx1 hb hcr).trans hlim.le
  let η := (Fintype.card (Site b) : ℝ) * R.exCost st.paths (2 * mon x ^ θ) ((Real.sqrt x)⁻¹ ^ ((11:ℝ)/5))
  have η3 : η ≤ st.clip.linear/2 := hη.trans (min_le_left _ _)
  have η4 : η ≤ Real.log 2 := hη.trans (min_le_right _ _)
  have hb0 : 0 ≤ R.beta := by rw [hR.beta]; exact hx0.le
  have hw : Real.exp (-(mon x ^ ((1:ℝ)/5))) ≤ 1 :=
    Real.exp_le_one_iff.mpr (neg_nonpos.mpr (Real.rpow_nonneg (by linarith [mon_ge x]) _))
  have hn : 2 ≤ b.val := le_trans (by norm_num) (Nat.le_of_dvd b.property h4)
  have hbt : R.beta * (R.clip.linear * R.p.threshold^2) = st.clip.linear * mon x^2 := by
    rw [hR.beta, hR.clip, hR.threshold, mul_pow, inv_pow, Real.sq_sqrt hx0.le]
    field_simp
  let V := R.v * Fintype.card (Site b)
  have hE : Real.exp (V + η - R.beta * (R.clip.linear * R.p.threshold^2)) ≤
      Real.exp V * Real.exp (-(st.clip.linear * mon x ^ 2 / 2)) := by
    rw [hbt,← Real.exp_add]
    apply Real.exp_le_exp.mpr
    have : (1:ℝ) ≤ mon x^2 := one_le_pow₀ (mon_ge x)
    nlinarith
  have hup : Real.exp (V + η) ≤ 2 * Real.exp V := by
    rw [Real.exp_add, mul_comm]
    refine mul_le_mul_of_nonneg_right ?_ (Real.exp_pos _).le
    exact (Real.exp_le_exp.mpr η4).trans_eq (Real.exp_log (by norm_num))
  have hI : 0 ≤ integrale (x/81) st.clip.direct R.path.row false (cube b.val) (9 * seuil x) := by
    unfold integrale; exact integral_nonneg fun U => (Real.exp_pos _).le
  have hf := facteur_nonneg (n := b)
  have hs : R.p.threshold = seuil x := hR.threshold
  have h1 := masse_max hR.good hw hb0 hn false
  rw [card_Om_nat] at h1
  refine h1.trans (add_le_add ?_ hE)
  rw [hR.beta,hR.clip,hs]
  calc
    _ ≤ _ := mul_le_mul_of_nonneg_right hup (mul_nonneg hf (pow_nonneg hI 81))
    _ = _ := by dsimp only [V]; ring

theorem absorb {f v l t p q e D : ℝ} (hf : 0 ≤ f) (hv : 0 ≤ v) (hl : 0 ≤ l)
    (hD : 0 < D) (hq : (1-1/1000:ℝ)*(f*v*((1-1/1000:ℝ)*l)) ≤ q)
    (hp : p ≤ 2*(f*v*t^81) + v*e) (hc : t^81 ≤ 2^81 * (D*l))
    (he : e ≤ (1/10^16:ℝ)*(f*l)) : p ≤ (2*(2^82*D + 1))*q := by
  have hz : f*v*l ≤ 2*q := by linarith only [hq,mul_nonneg (mul_nonneg hf hv) hl]
  have h1 := mul_le_mul_of_nonneg_left hc (mul_nonneg hf hv)
  have h2 := mul_le_mul_of_nonneg_left he hv
  have h3 := mul_le_mul_of_nonneg_left hz (by positivity : 0 ≤ 2^82*D + 1)
  linarith only [h1,h2,h3,hp,mul_nonneg (mul_nonneg hf hv) hl]

#print axioms upper
#print axioms absorb
end YM.Copies.Carre
