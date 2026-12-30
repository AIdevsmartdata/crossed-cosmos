import KP_Reseau

/-! # Pinning for a chain of walls: the block `[0,m+1] × [0,2]^d` with its walls `x₀ = 1..m`

Wall spins `σ (s,w)`, `s : Fin m` the wall, `w : Wl d` the link. Between consecutive walls sits
an integrated transverse link with field `C_i = Σ_w β σ_{i+1,w} M_{i,w} σ_{i,w}⁻¹`, the spins of
the two ends `x₀ = 0, m+1` being `1` (the boundary field is in the staples `M`, `L`).
`chain_pinning`: `Φ_{L,M}(B) · Z_{1,1} ≤ Φ_{1,1}(1) · Z_{L,M}`. -/

open MeasureTheory

namespace YM.MK

attribute [local irreducible] haarG zz
set_option maxHeartbeats 1000000

/-- **One integrated link between two walls.** `K` are the twisted staples, `c` a unit making the
real parts add up to the norm (`c = 1`, or the second spins are all `1`). -/
lemma site_ineq2 {ι : Type*} (s : Finset ι) (b : ι → ℝ) (hb : ∀ n, 0 ≤ b n) (X Y K : ι → G)
    (c : G) (hc : c = 1 ∨ ∀ n ∈ s, Y n = 1)
    (hK : ∑ n ∈ s, b n * ((K n * c : G) : Q).re = ‖∑ n ∈ s, b n • (K n : Q)‖) :
    Lam ‖∑ n ∈ s, b n • ((X n * (Y n)⁻¹ : G) : Q)‖ + Lam ‖∑ n ∈ s, b n • (K n : Q)‖
        - Lam (∑ n ∈ s, b n)
      ≤ ∫ r : G, Lam ‖∑ n ∈ s, b n • ((r * X n * r⁻¹ * K n * (r * Y n * r⁻¹)⁻¹ : G) : Q)‖
          ∂haarG := by
  set C : Q := ∑ n ∈ s, b n • (K n : Q) with hC
  set A : Q := ∑ n ∈ s, b n • ((X n * (Y n)⁻¹ : G) : Q) with hA
  set β := ∑ n ∈ s, b n with hβ
  obtain ⟨v, hv⟩ := exists_left_align A
  set κ : ι → ℝ := fun n => ((K n * c : G) : Q).re with hκ
  set f : G → G → ℝ := fun r u => ∑ n ∈ s,
    b n * ((r * ((Y n)⁻¹ * u * X n) * r⁻¹ * (K n * c) : G) : Q).re with hf
  have cfu : Continuous (Function.uncurry f) := by
    refine continuous_finset_sum _ (fun n _ => continuous_const.mul ?_)
    exact Quaternion.continuous_re.comp (continuous_coeG.comp
      (((continuous_fst.mul ((continuous_const.mul continuous_snd).mul continuous_const)).mul
        continuous_fst.inv).mul continuous_const))
  set w : Q := ∑ n ∈ s, (b n * κ n) • ((X n * (Y n)⁻¹ : G) : Q) with hw
  have mean : ∀ u : G, ∫ r, f r u ∂haarG = ((u : Q) * w).re := by
    intro u
    have I : ∀ n ∈ s, Integrable (fun r : G =>
        b n * ((r * ((Y n)⁻¹ * u * X n) * r⁻¹ * (K n * c) : G) : Q).re) haarG := by
      intro n _
      refine integrable_of_cont haarG (continuous_const.mul ?_)
      exact Quaternion.continuous_re.comp (continuous_coeG.comp
        (((continuous_id.mul continuous_const).mul continuous_id.inv).mul continuous_const))
    simp only [hf]
    rw [integral_finset_sum _ I, hw, Finset.mul_sum, ← reL_apply, map_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    rw [integral_const_mul]
    have e : ∀ r : G, ((r * ((Y n)⁻¹ * u * X n) * r⁻¹ * (K n * c) : G) : Q).re
        = (((r : Q) * (((Y n)⁻¹ * u * X n : G) : Q) * star (r : Q))
            * ((K n * c : G) : Q)).re := by
      intro r; simp only [cm, ci]
    simp_rw [e]
    rw [integral_conj_mul_re, mul_smul_comm, map_smul, smul_eq_mul, reL_apply]
    have t : (((Y n)⁻¹ * u * X n : G) : Q).re = ((u : Q) * ((X n * (Y n)⁻¹ : G) : Q)).re := by
      rw [mul_assoc, cm, re_mul_comm', ← cm, ← cm, mul_assoc]
    rw [t]; simp only [hκ]; ring
  have fact : ∀ r : G, ∫ u : G, Real.exp (f r u) ∂haarG
      = zz ‖∑ n ∈ s, b n • ((r * X n * r⁻¹ * K n * (r * Y n * r⁻¹)⁻¹ : G) : Q)‖ := by
    intro r
    set D : Q := ∑ n ∈ s, b n • ((r * X n * r⁻¹ * K n * (r * Y n * r⁻¹)⁻¹ : G) : Q) with hD
    have nD : ‖D * (c : Q)‖ = ‖D‖ := by rw [norm_mul, norm_coe, mul_one]
    rw [← nD, ← integral_exp_mul_re]
    have sub : ∫ g : G, Real.exp ((g : Q) * (D * (c : Q))).re ∂haarG
        = ∫ u : G, Real.exp (((r * u * r⁻¹ : G) : Q) * (D * (c : Q))).re ∂haarG := by
      have h1 := integral_mul_right_eq_self (μ := haarG)
        (fun g : G => Real.exp ((g : Q) * (D * (c : Q))).re) r⁻¹
      have h2 := integral_mul_left_eq_self (μ := haarG)
        (fun g : G => Real.exp (((g * r⁻¹ : G) : Q) * (D * (c : Q))).re) r
      exact (h2.trans h1).symm
    rw [sub]
    congr 1; funext u; congr 1
    simp only [hf]
    rw [hD, Finset.sum_mul, Finset.mul_sum, ← reL_apply, map_sum]
    refine Finset.sum_congr rfl (fun n hn => ?_)
    rw [smul_mul_assoc, mul_smul_comm, map_smul, smul_eq_mul, reL_apply]
    congr 1
    have g : ((r * u * r⁻¹) * ((r * X n * r⁻¹ * K n * (r * Y n * r⁻¹)⁻¹) * c) : G).val.re
        = (r * ((Y n)⁻¹ * u * X n) * r⁻¹ * (K n * c) : G).val.re := by
      change rg _ = rg _
      rcases hc with hc | hc
      · subst hc
        refine rg_conj (r * Y n * r⁻¹) ?_
        group
      · rw [hc n hn]; congr 1; group
    simp only [cm] at g ⊢
    exact g.symm
  have J1 := gibbs_J1 haarG haarG f cfu
  simp_rw [mean, integral_exp_mul_re, fact] at J1
  change Lam ‖w‖ ≤ ∫ r : G, Lam ‖∑ n ∈ s, b n •
    ((r * X n * r⁻¹ * K n * (r * Y n * r⁻¹)⁻¹ : G) : Q)‖ ∂haarG at J1
  have normb : ∀ Z : ι → G, ‖∑ n ∈ s, b n • (Z n : Q)‖ ≤ β := by
    intro Z
    refine (norm_sum_le _ _).trans (le_of_eq (Finset.sum_congr rfl (fun n _ => ?_)))
    rw [norm_smul, norm_coe, mul_one, Real.norm_of_nonneg (hb n)]
  have Ab : ‖A‖ ≤ β := normb (fun n => X n * (Y n)⁻¹)
  have Cb : ‖C‖ ≤ β := normb K
  have low : ‖A‖ + ‖C‖ - β ≤ ‖w‖ := by
    have h1 : ((v : Q) * w).re ≤ ‖w‖ := by
      have := re_le_norm' ((v : Q) * w)
      rwa [norm_mul, norm_coe, one_mul] at this
    have h2 : ((v : Q) * w).re
        = ∑ n ∈ s, (b n * κ n) * ((v * (X n * (Y n)⁻¹) : G) : Q).re := by
      rw [hw, Finset.mul_sum, ← reL_apply, map_sum]
      refine Finset.sum_congr rfl (fun n _ => ?_)
      rw [mul_smul_comm, map_smul, smul_eq_mul, reL_apply, ← cm]
    have h3 : ∑ n ∈ s, b n * ((v * (X n * (Y n)⁻¹) : G) : Q).re = ‖A‖ := by
      have h0 : ((v : Q) * A).re = ‖A‖ := by rw [hv]; simp
      rw [← h0, hA, Finset.mul_sum, ← reL_apply, map_sum]
      refine Finset.sum_congr rfl (fun n _ => ?_)
      rw [mul_smul_comm, map_smul, smul_eq_mul, reL_apply, ← cm]
    have h4 : ∑ n ∈ s, (b n * κ n + b n * ((v * (X n * (Y n)⁻¹) : G) : Q).re - b n)
        ≤ ∑ n ∈ s, (b n * κ n) * ((v * (X n * (Y n)⁻¹) : G) : Q).re := by
      refine Finset.sum_le_sum (fun n _ => ?_)
      have p := reG_le_one (v * (X n * (Y n)⁻¹))
      have q : κ n ≤ 1 := reG_le_one (K n * c)
      have := mul_nonneg (hb n) (mul_nonneg (sub_nonneg.2 p) (sub_nonneg.2 q))
      nlinarith
    have sumκ : ∑ n ∈ s, b n * κ n = ‖C‖ := hK
    rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, sumκ, h3, ← h2] at h4
    linarith
  have m : Lam (max 0 (‖A‖ + ‖C‖ - β)) ≤ Lam ‖w‖ :=
    Lam_mono (le_max_left _ _) (max_le (norm_nonneg _) low)
  have cmp := Lam_comparison (norm_nonneg A) (norm_nonneg C) Ab Cb
  linarith

section
variable {m d : ℕ}

/-- Wall spins extended by `1` on the two ends `x₀ = 0` and `x₀ = m+1`. -/
noncomputable def extw (σ : Fin m × Wl d → G) (j : Fin (m+2)) (w : Wl d) : G :=
  if h : 0 < j.val ∧ j.val < m+1 then σ (⟨j.val - 1, by omega⟩, w) else 1

/-- The field of the transverse link between the walls `i` and `i+1`. -/
noncomputable def Cc (β : ℝ) (M : Fin (m+1) → Wl d → G) (σ : Fin m × Wl d → G)
    (i : Fin (m+1)) : Q :=
  ∑ w, β • ((extw σ i.succ w * M i w * (extw σ i.castSucc w)⁻¹ : G) : Q)

/-- The weight of the walls, the transverse links being integrated. -/
noncomputable def chainPhi (β : ℝ) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G)
    (σ : Fin m × Wl d → G) : ℝ :=
  (∏ i, zz ‖Cc β M σ i‖) *
    Real.exp (∑ s, ∑ p : Pr d, β * rg (σ (s, p.1.1) * L s p * (σ (s, p.1.2))⁻¹))

/-- The partition function of the block. -/
noncomputable def chainZ (β : ℝ) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G) : ℝ :=
  ∫ σ, chainPhi β L M σ ∂(muS (Fin m × Wl d))

lemma cont_extw (j : Fin (m+2)) (w : Wl d) :
    Continuous (fun σ : Fin m × Wl d → G => extw σ j w) := by
  unfold extw
  split_ifs
  · exact continuous_apply _
  · exact continuous_const

lemma cont_Cc (β : ℝ) (M : Fin (m+1) → Wl d → G) (i : Fin (m+1)) :
    Continuous (fun σ : Fin m × Wl d → G => Cc β M σ i) := by
  refine continuous_finset_sum _ (fun w _ => Continuous.const_smul ?_ β)
  exact continuous_coeG.comp (((cont_extw _ w).mul continuous_const).mul (cont_extw _ w).inv)

lemma cont_wallE (L : Fin m → Pr d → G) (s : Fin m) (p : Pr d) :
    Continuous (fun σ : Fin m × Wl d → G => rg (σ (s, p.1.1) * L s p * (σ (s, p.1.2))⁻¹)) :=
  cont_rg.comp (((continuous_apply _).mul continuous_const).mul (continuous_apply _).inv)

lemma cont_chainPhi (β : ℝ) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G) :
    Continuous (chainPhi β L M) := by
  refine Continuous.mul (continuous_finset_prod _ (fun i _ => ?_))
    (Real.continuous_exp.comp (continuous_finset_sum _ (fun s _ =>
      continuous_finset_sum _ (fun p _ => continuous_const.mul (cont_wallE L s p)))))
  exact cont_zz.comp (cont_Cc β M i).norm

lemma chainPhi_pos (β : ℝ) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G)
    (σ : Fin m × Wl d → G) : 0 < chainPhi β L M σ :=
  mul_pos (Finset.prod_pos (fun _ _ => zz_pos _)) (Real.exp_pos _)

lemma log_chainPhi (β : ℝ) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G)
    (σ : Fin m × Wl d → G) :
    Real.log (chainPhi β L M σ) = (∑ i, Lam ‖Cc β M σ i‖) +
      ∑ s, ∑ p : Pr d, β * rg (σ (s, p.1.1) * L s p * (σ (s, p.1.2))⁻¹) := by
  unfold chainPhi
  rw [Real.log_mul (Finset.prod_pos (fun _ _ => zz_pos _)).ne' (Real.exp_pos _).ne',
    Real.log_exp, Real.log_prod (fun i _ => (zz_pos _).ne')]
  simp only [Lam]

/-- A gauge along the chain makes the fields `C_i`, `i ≥ 1`, real and nonnegative; it does not
change the weight. -/
lemma exists_gauge (β : ℝ) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G)
    (B : Fin m × Wl d → G) :
    ∃ B' : Fin m × Wl d → G, chainPhi β L M B' = chainPhi β L M B ∧
      ∀ i : Fin (m+1), i ≠ 0 → Cc β M B' i = ((‖Cc β M B' i‖ : ℝ) : Q) := by
  have al : ∀ C : Q, ∃ a : G, (star (a : Q)) * C = ((‖C‖ : ℝ) : Q) ∧ True := by
    intro C
    obtain ⟨v, hv⟩ := exists_left_align C
    exact ⟨v⁻¹, by rw [ci, star_star]; exact hv, trivial⟩
  choose al hal _ using al
  set a : Fin (m+2) → G := Fin.reverseInduction (motive := fun _ => G) 1
    (fun i prev => if i = 0 then 1 else al ((prev : Q) * Cc β M B i)) with ha
  have alast : a (Fin.last (m+1)) = 1 := by rw [ha, Fin.reverseInduction_last]
  have astep : ∀ i : Fin (m+1), a i.castSucc
      = if i = 0 then 1 else al ((a i.succ : Q) * Cc β M B i) := by
    intro i; rw [ha]; simp only [Fin.reverseInduction_castSucc]
  have a0 : a 0 = 1 := by
    have := astep 0
    rwa [if_pos rfl, Fin.castSucc_zero] at this
  set B' : Fin m × Wl d → G := fun q => a q.1.succ.castSucc * B q with hB'
  have extB : ∀ j w, extw B' j w = a j * extw B j w := by
    intro j w
    unfold extw
    split_ifs with h
    · simp only [hB']
      congr 2
      ext; simp; omega
    · have : j = 0 ∨ j = Fin.last (m+1) := by
        rcases Nat.eq_zero_or_pos j.val with h0 | h0
        · exact Or.inl (Fin.ext h0)
        · have := j.isLt
          exact Or.inr (Fin.ext (by simp; omega))
      rcases this with rfl | rfl
      · simp [a0]
      · simp [alast]
  have CB : ∀ i : Fin (m+1), Cc β M B' i
      = (a i.succ : Q) * Cc β M B i * star (a i.castSucc : Q) := by
    intro i
    unfold Cc
    rw [Finset.mul_sum, Finset.sum_mul]
    refine Finset.sum_congr rfl (fun w _ => ?_)
    rw [mul_smul_comm, smul_mul_assoc, extB, extB]
    congr 1
    rw [← ci, ← cm, ← cm]
    congr 1
    group
  refine ⟨B', ?_, ?_⟩
  · unfold chainPhi
    congr 1
    · refine Finset.prod_congr rfl (fun i _ => ?_)
      rw [CB, norm_mul, norm_mul, norm_star, norm_coe, norm_coe, one_mul, mul_one]
    · congr 1
      refine Finset.sum_congr rfl (fun s _ => Finset.sum_congr rfl (fun p _ => ?_))
      congr 1
      refine rg_conj (a s.succ.castSucc) ?_
      simp only [hB']; group
  · intro i hi
    have n : ‖Cc β M B' i‖ = ‖(a i.succ : Q) * Cc β M B i‖ := by
      rw [CB, norm_mul, norm_star, norm_coe, mul_one]
    rw [n, CB, astep, if_neg hi]
    have h := hal ((a i.succ : Q) * Cc β M B i)
    set z : G := al ((a i.succ : Q) * Cc β M B i) with hz
    set D : Q := (a i.succ : Q) * Cc β M B i with hD
    have e : D = (z : Q) * ((‖D‖ : ℝ) : Q) := by
      rw [← h, ← mul_assoc, mul_star_G, one_mul]
    conv_lhs => rw [e]
    rw [← Quaternion.coe_commutes, mul_assoc, mul_star_G, mul_one]

/-- The mean over `r` of the log-weight of the twisted walls. -/
lemma chain_mean (β : ℝ) (hβ : 0 ≤ β) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G)
    (H B : Fin m × Wl d → G)
    (hB : ∀ i : Fin (m+1), i ≠ 0 → Cc β M B i = ((‖Cc β M B i‖ : ℝ) : Q)) :
    Real.log (chainPhi β 1 1 H) + Real.log (chainPhi β L M B)
        - Real.log (chainPhi β 1 1 (1 : Fin m × Wl d → G))
      ≤ ∫ r, Real.log (chainPhi β L M (tw r H B)) ∂haarG := by
  have ctw : Continuous (fun r : G => tw r H B) := cont_tw_r H B
  have Is : ∀ i, Integrable (fun r : G => Lam ‖Cc β M (tw r H B) i‖) haarG :=
    fun i => integrable_of_cont haarG (cont_Lam.comp ((cont_Cc β M i).comp ctw).norm)
  have Ie : ∀ s p, Integrable (fun r : G => β *
      rg (tw r H B (s, p.1.1) * L s p * (tw r H B (s, p.1.2))⁻¹)) haarG :=
    fun s p => integrable_of_cont haarG (continuous_const.mul ((cont_wallE L s p).comp ctw))
  have Ie' : ∀ s, Integrable (fun r : G => ∑ p : Pr d, β *
      rg (tw r H B (s, p.1.1) * L s p * (tw r H B (s, p.1.2))⁻¹)) haarG :=
    fun s => integrable_finset_sum _ (fun p _ => Ie s p)
  simp only [log_chainPhi]
  rw [integral_add (integrable_finset_sum _ (fun i _ => Is i))
    (integrable_finset_sum _ (fun s _ => Ie' s)), integral_finset_sum _ (fun i _ => Is i),
    integral_finset_sum _ (fun s _ => Ie' s)]
  have extt : ∀ (r : G) j w, extw (tw r H B) j w = r * extw H j w * r⁻¹ * extw B j w := by
    intro r j w
    unfold extw
    split_ifs
    · rfl
    · group
  have hs : ∀ i, Lam ‖Cc β 1 H i‖ + Lam ‖Cc β M B i‖ - Lam ‖Cc β 1 (1 : Fin m × Wl d → G) i‖
      ≤ ∫ r : G, Lam ‖Cc β M (tw r H B) i‖ ∂haarG := by
    intro i
    set K : Wl d → G := fun w => extw B i.succ w * M i w * (extw B i.castSucc w)⁻¹ with hK
    have CK : Cc β M B i = ∑ w, β • (K w : Q) := rfl
    have key : ∃ c : G, (c = 1 ∨ ∀ w ∈ Finset.univ, extw H i.castSucc w = 1) ∧
        ∑ w, β * ((K w * c : G) : Q).re = ‖∑ w, β • (K w : Q)‖ := by
      have sm : ∀ c : G, ∑ w, β * ((K w * c : G) : Q).re = (Cc β M B i * (c : Q)).re := by
        intro c
        rw [CK, Finset.sum_mul, ← reL_apply, map_sum]
        refine Finset.sum_congr rfl (fun w _ => ?_)
        rw [smul_mul_assoc, map_smul, smul_eq_mul, reL_apply, cm]
      rw [← CK]
      by_cases hi : i = 0
      · obtain ⟨c, hc⟩ := exists_right_align (Cc β M B i)
        refine ⟨c, Or.inr (fun w _ => ?_), ?_⟩
        · subst hi; simp [extw]
        · rw [sm, hc]; simp
      · refine ⟨1, Or.inl rfl, ?_⟩
        rw [sm, c1, mul_one]
        conv_lhs => rw [hB i hi]
        simp
    obtain ⟨c, hc, hsum⟩ := key
    have h := site_ineq2 Finset.univ (fun _ => β) (fun _ => hβ) (fun w => extw H i.succ w)
      (fun w => extw H i.castSucc w) K c hc hsum
    have e1 : Cc β 1 H i = ∑ w, β • ((extw H i.succ w * (extw H i.castSucc w)⁻¹ : G) : Q) := by
      unfold Cc; simp
    have e2 : ‖Cc β 1 (1 : Fin m × Wl d → G) i‖ = ∑ _w : Wl d, β := by
      have x1 : ∀ j w, extw (1 : Fin m × Wl d → G) j w = 1 := by
        intro j w; unfold extw; split_ifs <;> rfl
      have : Cc β 1 (1 : Fin m × Wl d → G) i = (∑ _w : Wl d, β) • (1 : Q) := by
        rw [Finset.sum_smul]; unfold Cc; simp [x1, c1]
      rw [this, norm_smul, norm_one, mul_one,
        Real.norm_of_nonneg (Finset.sum_nonneg (fun _ _ => hβ))]
    have e3 : ∀ r : G, Cc β M (tw r H B) i = ∑ w, β •
        ((r * extw H i.succ w * r⁻¹ * K w * (r * extw H i.castSucc w * r⁻¹)⁻¹ : G) : Q) := by
      intro r
      unfold Cc
      refine Finset.sum_congr rfl (fun w _ => ?_)
      rw [extt, extt]
      congr 2
      simp only [hK]; group
    rw [e1, e2, CK]
    simp_rw [e3]
    exact h
  have he : ∀ s, (∑ p : Pr d, β * rg (H (s, p.1.1) * (1 : Fin m → Pr d → G) s p * (H (s, p.1.2))⁻¹))
      + (∑ p : Pr d, β * rg (B (s, p.1.1) * L s p * (B (s, p.1.2))⁻¹))
      - (∑ p : Pr d, β * rg ((1 : Fin m × Wl d → G) (s, p.1.1) * (1 : Fin m → Pr d → G) s p
          * ((1 : Fin m × Wl d → G) (s, p.1.2))⁻¹))
      ≤ ∫ r : G, ∑ p : Pr d, β * rg (tw r H B (s, p.1.1) * L s p * (tw r H B (s, p.1.2))⁻¹)
          ∂haarG := by
    intro s
    rw [integral_finset_sum _ (fun p _ => Ie s p), ← Finset.sum_add_distrib,
      ← Finset.sum_sub_distrib]
    refine Finset.sum_le_sum (fun p _ => ?_)
    rw [integral_const_mul]
    unfold rg
    simp only [tw]
    rw [edge_mean]
    simp only [Pi.one_apply, mul_one, inv_one]
    have x := reG_le_one (H (s, p.1.1) * (H (s, p.1.2))⁻¹)
    have y := reG_le_one (B (s, p.1.1) * L s p * (B (s, p.1.2))⁻¹)
    rw [c1, Quaternion.re_one]
    have := mul_nonneg hβ (mul_nonneg (sub_nonneg.2 x) (sub_nonneg.2 y))
    nlinarith
  have S1 := Finset.sum_le_sum (s := Finset.univ) (fun i _ => hs i)
  have S2 := Finset.sum_le_sum (s := Finset.univ) (fun s _ => he s)
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib] at S1 S2
  linarith

attribute [local irreducible] chainPhi tw cfg

/-- **Pinning on the chain of walls**, at every `β ≥ 0`, for all staples `L, M` and every wall
field `B`. -/
theorem chain_pinning (β : ℝ) (hβ : 0 ≤ β) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G)
    (B : Fin m × Wl d → G) :
    chainPhi β L M B * chainZ (m := m) (d := d) β 1 1
      ≤ chainPhi β 1 1 (1 : Fin m × Wl d → G) * chainZ β L M := by
  obtain ⟨B', hΦ, hC⟩ := exists_gauge β L M B
  rw [← hΦ]
  have twist : ∀ (r : G) (g : (Fin m × Wl d → G) → ℝ), Continuous g →
      ∫ h, g (tw r h B') ∂(muS (Fin m × Wl d)) = ∫ h, g h ∂(muS (Fin m × Wl d)) := by
    intro r g hg
    have h := integral_twist (fun _ : Fin m × Wl d => False) B' B' (fun _ x => x.elim) r g hg
    have e : ∀ ω h : Fin m × Wl d → G, cfg (fun _ => False) ω h = h := by
      intro ω h; funext s; unfold cfg; simp
    simpa only [e] using h
  have ctw2 : Continuous (fun p : G × (Fin m × Wl d → G) => tw p.1 p.2 B') := by
    refine continuous_pi (fun s => ?_)
    have c : Continuous (fun p : G × (Fin m × Wl d → G) => p.2 s) :=
      (continuous_apply s : Continuous (fun f : Fin m × Wl d → G => f s)).comp continuous_snd
    unfold tw
    exact ((continuous_fst.mul c).mul continuous_fst.inv).mul continuous_const
  have cφ : Continuous (Function.uncurry
      (fun (r : G) (h : Fin m × Wl d → G) => Real.log (chainPhi β L M (tw r h B')))) :=
    ((cont_chainPhi β L M).comp ctw2).log (fun p => (chainPhi_pos β L M _).ne')
  have J2 := jensen_J2 haarG (muS (Fin m × Wl d)) _ cφ
  have rhs : ∫ r, ∫ h, Real.exp (Real.log (chainPhi β L M (tw r h B')))
      ∂(muS (Fin m × Wl d)) ∂haarG = chainZ β L M := by
    have : ∀ r, ∫ h, Real.exp (Real.log (chainPhi β L M (tw r h B'))) ∂(muS (Fin m × Wl d))
        = chainZ β L M := by
      intro r
      simp_rw [fun h => Real.exp_log (chainPhi_pos β L M (tw r h B'))]
      exact twist r _ (cont_chainPhi β L M)
    simp [this]
  rw [rhs] at J2
  set k : ℝ := chainPhi β L M B' / chainPhi β 1 1 (1 : Fin m × Wl d → G) with hk
  have P1pos : 0 < chainPhi β 1 1 (1 : Fin m × Wl d → G) := chainPhi_pos _ _ _ _
  have pt : ∀ h, chainPhi β 1 1 h * k
      ≤ Real.exp (∫ r, Real.log (chainPhi β L M (tw r h B')) ∂haarG) := by
    intro h
    have mm := chain_mean β hβ L M h B' hC
    have a1 : 0 < chainPhi β 1 1 h := chainPhi_pos _ _ _ _
    have a2 : 0 < chainPhi β L M B' := chainPhi_pos _ _ _ _
    have e : chainPhi β 1 1 h * k = Real.exp (Real.log (chainPhi β 1 1 h)
        + Real.log (chainPhi β L M B')
        - Real.log (chainPhi β 1 1 (1 : Fin m × Wl d → G))) := by
      rw [Real.exp_sub, Real.exp_add, Real.exp_log a1, Real.exp_log a2, Real.exp_log P1pos,
        hk, mul_div_assoc]
    rw [e]
    exact Real.exp_le_exp.2 mm
  have I1 : Integrable (fun h => chainPhi β 1 1 h * k) (muS (Fin m × Wl d)) :=
    integrable_of_cont _ ((cont_chainPhi β 1 1).mul continuous_const)
  have I2 : Integrable (fun h => Real.exp (∫ r, Real.log (chainPhi β L M (tw r h B')) ∂haarG))
      (muS (Fin m × Wl d)) :=
    integrable_of_cont _ (Real.continuous_exp.comp (cont_int_right _ cφ))
  have h := (integral_mono I1 I2 pt).trans J2
  rw [integral_mul_const] at h
  change chainZ (m := m) (d := d) β 1 1 * k ≤ chainZ β L M at h
  rw [hk, mul_div_assoc', div_le_iff₀ P1pos] at h
  linarith

lemma chainZ_pos (β : ℝ) (L : Fin m → Pr d → G) (M : Fin (m+1) → Wl d → G) :
    0 < chainZ β L M := by
  have c := cont_chainPhi β L M
  unfold chainZ
  apply (integral_pos_iff_support_of_nonneg (fun B => (chainPhi_pos β L M B).le)
    (integrable_of_cont _ c)).2
  rw [show Function.support (chainPhi β L M) = Set.univ from
    Set.eq_univ_of_forall (fun B => (chainPhi_pos β L M B).ne'), measure_univ]
  exact zero_lt_one

/-- The same as a statement on densities: `p_{L,M}(B) ≤ p_{1,1}(1)`. -/
theorem chain_density_le (β : ℝ) (hβ : 0 ≤ β) (L : Fin m → Pr d → G)
    (M : Fin (m+1) → Wl d → G) (B : Fin m × Wl d → G) :
    chainPhi β L M B / chainZ β L M
      ≤ chainPhi β 1 1 (1 : Fin m × Wl d → G) / chainZ (m := m) (d := d) β 1 1 := by
  rw [div_le_div_iff₀ (chainZ_pos β L M) (chainZ_pos β 1 1)]
  exact chain_pinning β hβ L M B

end

end YM.MK

#print axioms YM.MK.chain_pinning
#print axioms YM.MK.chain_density_le


