import YM.PhysicalNext.RG_NEXT_COMPLETE_REPEATABLE_NONLINEAR_STEP.Pane.Divisors

/-!
# NEW FILE. A paid level system whose smallest torus is as small as the volume bills allow

`Wait.engine` (same folder, `Divisors.lean`) takes for the first period `4(M+1)`, where `M` contains the
maximum of the bills of the whole first plateau. The length of that plateau depends on requests made
after the bar, so `M` is not controlled by `bar` alone. Here the side at depth `m` is used in full:
a bill at physical scale `s` only has to be at most `period * exp s`. The proof is that of
`Wait.engine`, adapted; the statement about the first period is new.
-/

set_option autoImplicit false
noncomputable section
namespace YM.RG.Supply

open Wilson Lattice Set Filter Function Asymptotics Finset Real
open scoped Matrix.Norms.Frobenius Topology BigOperators ContDiff

variable {G : Gauge} {p : Sheet G} {w : Rolls p} {T : Protection w} {W : Delays T} {Y : Bar W}
/-- NEW. Every large enough real number is the value of a bar. (Same computation as in
`Bar.exists_above`, which only states that there are arbitrarily large bars.) -/
lemma Bar.every (W : Delays T) : ∃ x₁ : ℝ, ∀ x : ℝ, x₁ ≤ x → ∃ Z : Bar W, Z.value = x := by
  have he : ∀ᶠ x : ℝ in atTop, (Real.sqrt x)⁻¹*Real.exp (Real.log (Real.log x)^2) ≤ 1 := by
    have hx := (Real.isLittleO_pow_log_id_atTop (n:=2)).def (c:=(1/2:ℝ)) (by norm_num)
    filter_upwards [Real.tendsto_log_atTop.eventually hx,eventually_gt_atTop 1] with x hh hp
    have hg := Real.log_pos hp
    simp only [id_eq,norm_of_nonneg hg.le, norm_of_nonneg (sq_nonneg _)] at hh
    have ht : Real.exp (Real.log (Real.log x)^2) ≤ Real.sqrt x := calc
      _ ≤ Real.exp ((1/2)*Real.log x) := Real.exp_monotone hh
      _ = _ := by rw [show (1/2:ℝ)*Real.log x=Real.log (Real.sqrt x) by rw [Real.log_sqrt (by linarith)]; ring, Real.exp_log (Real.sqrt_pos.2 (by linarith))]
    calc
      _ ≤ _ := mul_le_mul_of_nonneg_left ht (inv_nonneg.mpr (Real.sqrt_nonneg x))
      _ = _ := inv_mul_cancel₀ (Real.sqrt_pos.2 (by linarith)).ne'
  obtain ⟨P,hP⟩ := eventually_atTop.1 he
  refine ⟨max (max 2 P) (W.betaEntry p.first), fun x hx => ⟨⟨x, ?_, ?_, fun y hy => ?_⟩, rfl⟩⟩
  · exact lt_of_lt_of_le (by norm_num : (1:ℝ) < 2) ((le_max_left _ _).trans ((le_max_left _ _).trans hx))
  · exact (le_max_right _ _).trans hx
  · exact hP y (((le_max_right _ _).trans ((le_max_left _ _).trans hx)).trans hy)

/-- NEW. The bills of a fixed stage are at most a power of `log bar` times `exp s`. The constant depends
only on data chosen before the bar. -/
lemma Bar.bill_poly (W : Delays T) (hk : 0 < G.slopeConstant) (j : ℕ) :
    ∃ C : ℝ, 0 < C ∧ ∀ Y : Bar W, Real.exp 1 ≤ Y.value → ∀ s : ℝ, 0 ≤ s →
      (Y.bill j s : ℝ) ≤ C * (Real.log Y.value)^(2*(W.growth j+1)) * Real.exp s := by
  let κ := G.slopeConstant
  let l := Real.log (w.L j).val
  have hl : 0 ≤ l := Real.log_nonneg (by exact_mod_cast (w.L j).property)
  let a := 1 + κ*(l+1)
  have ha : 1 ≤ a := le_add_of_nonneg_right (mul_nonneg hk.le (by linarith))
  let g := W.growth j
  let M : ℝ := W.shells j * 5^g + 300 + 100*(((j:ℝ)+3)*(w.L j).val+1)
  have hM : 0 < M := by positivity
  refine ⟨M * a^(2*(g+1)) * (Nat.factorial (2*(g+1)) : ℝ) * Real.exp 1, by positivity, fun Y hY s hs => ?_⟩
  let x := Y.value
  have hx1 : 1 ≤ x := (Real.one_le_exp zero_le_one).trans hY
  have hx0 : 0 < x := lt_of_lt_of_le zero_lt_one hx1
  let q := Real.log x
  have hq : 1 ≤ q := by
    rw [show (1:ℝ) = Real.log (Real.exp 1) from (Real.log_exp 1).symm]
    exact Real.log_le_log (Real.exp_pos _) hY
  let P := q*(a*(1+s))
  have hP : 1 ≤ P := by
    have h1 : 1 ≤ a*(1+s) := one_le_mul_of_one_le_of_one_le ha (by linarith)
    exact one_le_mul_of_one_le_of_one_le hq h1
  have key (u : ℝ) (hu : 0 ≤ u) (hus : u ≤ s + l) : (Nat.ceil (Real.log (x+κ*u)^2) : ℝ) ≤ P^2 + 1 := by
    have h0 : 0 ≤ κ*u := mul_nonneg hk.le hu
    have hlog0 : 0 ≤ Real.log (x+κ*u) := Real.log_nonneg (by linarith)
    have h1 : Real.log (x+κ*u) ≤ P := by
      have e1 : x+κ*u ≤ x*(1+κ*u) := by nlinarith
      have e2 : Real.log (x*(1+κ*u)) = q + Real.log (1+κ*u) := Real.log_mul hx0.ne' (by linarith)
      have e3 : Real.log (1+κ*u) ≤ κ*u := by
        have := Real.log_le_sub_one_of_pos (show 0 < 1+κ*u by linarith); linarith
      have e4 : κ*u ≤ κ*(s+l) := mul_le_mul_of_nonneg_left hus hk.le
      have e5 : 1+κ*(s+l) ≤ a*(1+s) := by
        change 1+κ*(s+l) ≤ (1+κ*(l+1))*(1+s)
        have : 0 ≤ κ*l*s := by positivity
        have : 0 ≤ κ := hk.le
        nlinarith
      have e6 : q + κ*(s+l) ≤ q*(1+κ*(s+l)) := by
        have : 0 ≤ κ*(s+l) := mul_nonneg hk.le (by linarith)
        nlinarith
      calc
        _ ≤ Real.log (x*(1+κ*u)) := Real.log_le_log (by linarith) e1
        _ ≤ q + κ*(s+l) := by rw [e2]; linarith
        _ ≤ q*(1+κ*(s+l)) := e6
        _ ≤ P := mul_le_mul_of_nonneg_left e5 (by linarith)
    have h2 : Real.log (x+κ*u)^2 ≤ P^2 := pow_le_pow_left₀ hlog0 h1 2
    exact (Nat.ceil_lt_add_one (sq_nonneg _)).le.trans (by linarith)
  have hc := key s hs (by linarith)
  have hc' := key (s+l) (by linarith) le_rfl
  have hP2 : 1 ≤ P^2 := one_le_pow₀ hP
  have hbill : (Y.bill j s : ℝ) = W.shells j * (1+(Nat.ceil (Real.log (x+κ*s)^2):ℝ)+(Nat.ceil (Real.log (x+κ*(s+l))^2):ℝ))^g +
      100*((Nat.ceil (Real.log (x+κ*s)^2):ℝ)+1) + 100*(((j:ℝ)+3)*(w.L j).val+1) := by
    unfold Bar.bill; push_cast; rfl
  have hpow : (P^2)^g ≤ P^(2*(g+1)) := by rw [← pow_mul]; exact pow_le_pow_right₀ hP (by omega)
  have hpow1 : P^2 ≤ P^(2*(g+1)) := pow_le_pow_right₀ hP (by omega)
  have hpow0 : 1 ≤ P^(2*(g+1)) := one_le_pow₀ hP
  have hmain : (Y.bill j s : ℝ) ≤ M * P^(2*(g+1)) := by
    rw [hbill]
    have t1 : (W.shells j:ℝ) * (1+(Nat.ceil (Real.log (x+κ*s)^2):ℝ)+(Nat.ceil (Real.log (x+κ*(s+l))^2):ℝ))^g ≤
        W.shells j * 5^g * P^(2*(g+1)) := by
      rw [mul_assoc]
      refine mul_le_mul_of_nonneg_left ?_ (Nat.cast_nonneg _)
      calc
        _ ≤ (5*P^2)^g := pow_le_pow_left₀ (by positivity) (by linarith) g
        _ = 5^g*(P^2)^g := mul_pow ..
        _ ≤ _ := mul_le_mul_of_nonneg_left hpow (by positivity)
    have t2 : 100*((Nat.ceil (Real.log (x+κ*s)^2):ℝ)+1) ≤ 300 * P^(2*(g+1)) := by linarith
    have t3 : 100*(((j:ℝ)+3)*(w.L j).val+1) ≤ 100*(((j:ℝ)+3)*(w.L j).val+1) * P^(2*(g+1)) :=
      le_mul_of_one_le_right (by positivity) hpow0
    have : M * P^(2*(g+1)) = W.shells j * 5^g * P^(2*(g+1)) + 300 * P^(2*(g+1)) +
        100*(((j:ℝ)+3)*(w.L j).val+1) * P^(2*(g+1)) := by simp only [M]; ring
    linarith
  have hexp : (1+s)^(2*(g+1)) ≤ (Nat.factorial (2*(g+1)) : ℝ) * (Real.exp 1 * Real.exp s) := by
    have h := Real.pow_div_factorial_le_exp (1+s) (by linarith) (2*(g+1))
    rw [div_le_iff₀ (by positivity), Real.exp_add] at h
    linarith
  calc
    _ ≤ M * P^(2*(g+1)) := hmain
    _ = M * a^(2*(g+1)) * q^(2*(g+1)) * (1+s)^(2*(g+1)) := by simp only [P]; rw [mul_pow, mul_pow]; ring
    _ ≤ M * a^(2*(g+1)) * q^(2*(g+1)) * ((Nat.factorial (2*(g+1)) : ℝ) * (Real.exp 1 * Real.exp s)) :=
      mul_le_mul_of_nonneg_left hexp (by positivity)
    _ = _ := by simp only [q, x]; ring

variable (B : Wait Y) (hh : G.Simple)
include hh B

/-- Issue all the requests, with a prescribed small first period. `K` is any bound of the bills of the
first stage divided by the length unit `exp s`. -/
theorem Wait.engineSmall (K : ℕ) (hK : ∀ x : ℝ, 0 ≤ x → (Y.bill p.first x : ℝ) ≤ K * Real.exp x) :
    ∃ a : Levels G, Paid B a ∧ AsDivisors a.S ∧ (a.S.period 0).val = 4*(B.minLength+K+1) ∧
      a.clock.bar = Y.value := by
  have h (j : ℕ) : p.first < p.first+(j+1) := by omega
  choose b Hb using fun j => Y.enters hh (h j)
  choose c Hc using fun i => B.lead (p.first+i)
  obtain ⟨E,HA,HB⟩ := Program.exhaust (fun i => b (i-1)) c
  let s := E.extent w
  have big (i : ℕ) (ha : E.J (i+1) > 0) :
      let j:=p.first+E.J (i+1)
      W.betaEntry j ≤ Y.value+G.slopeConstant*s i ∧ W.scaleEntry j Y.value ≤ s i ∧
      0 < s i ∧ Real.log (w.L j).val ≤ (j:ℝ)⁻¹*s i ∧ (Y.bill j (s i):ℝ) ≤ Real.exp (s i) := by
    intro j; have hk := HA i ha
    unfold j; cases he : E.J (i+1) with
    | zero => omega
    | succ j => exact Hb _ _ (by simpa only [he,Nat.add_sub_cancel] using hk) _ (E.scaled_lower w i)
  obtain ⟨n,hn⟩ := eventually_atTop.1 (E.forever.eventually (eventually_ge_atTop 1))
  let M := B.minLength + K
  let A := E.book M Y
  have e (i) : A.schedule.scale i = s i := E.extent_scale ..
  have h0 (j) : 3 ≤ (A.schedule.block j).val := A.schedule.block_large j
  have hge (j) : Y.value ≤ A.hatBeta j := by
    unfold Calendar.hatBeta
    rw [e]
    have h₁ := (E.scaled_lower w j)
    have h₂ : 0 ≤ s j := le_trans (mul_nonneg (by positivity) (Real.log_nonneg (by norm_num))) h₁
    exact le_add_of_nonneg_right (mul_nonneg (Gauge.slopeConstant_pos hh).le h₂)
  have vol (i k) :
      let F := W.shells (A.J (i+1)) * (1+A.coverSize i+A.coverSize (i+1))^(W.growth (A.J (i+1)))
      F ≤ (A.schedule.side i k).val ∧ 100*(A.coverSize i+1) ≤ (A.schedule.side i k).val ∧
      100*((A.op i k).patch.radius+1) ≤ (A.schedule.side (i+1) k).val := by
    intro F
    have e1 : Nat.ceil (Real.log (Y.value+G.slopeConstant*s i)^2) = A.coverSize i := by
      unfold Calendar.coverSize Calendar.hatBeta; rw [e]; rfl
    have e2 : Nat.ceil (Real.log (Y.value+G.slopeConstant*(s i+Real.log (w.L (A.J (i+1))).val))^2) = A.coverSize (i+1) := by unfold Calendar.coverSize Calendar.hatBeta; rw [e]; rfl
    have bill : Y.bill (A.J (i+1)) (s i) = F+100*(A.coverSize i+1)+100*((A.op i k).patch.radius+1) := by rw [Bar.bill,e1,e2]; rfl
    have hi : Y.bill (A.J (i+1)) (s i) ≤ (A.schedule.side i k).val := by
      by_cases he : E.J (i+1)=0
      · have hz : A.J (i+1)=p.first := by change _+E.J (i+1)=_; rw [he,Nat.add_zero]
        rw [hz]
        have hs0 : 0 ≤ s i := le_trans (mul_nonneg (by positivity) (Real.log_nonneg (by norm_num))) (E.scaled_lower w i)
        have hp : Real.exp (s i) = (A.schedule.denominator i).val := by
          rw [← e]; unfold Schedule.scale Schedule.a
          rw [inv_inv, Real.exp_log (by positivity)]
        have hx := hK (s i) hs0
        rw [hp] at hx
        have hy : Y.bill p.first (s i) ≤ K*(A.schedule.denominator i).val := by exact_mod_cast hx
        change _ ≤ 4*(M+k+1)*(A.schedule.denominator i).val
        exact hy.trans (Nat.mul_le_mul_right _ (by omega))
      have he := (big i (Nat.pos_of_ne_zero he)).2.2.2.2
      have hp : Real.exp (s i) = (A.schedule.denominator i).val := by
        rw [← e]; unfold Schedule.scale Schedule.a
        rw [inv_inv, Real.exp_log (by positivity)]
      rw [hp] at he
      apply le_trans (b := (A.schedule.denominator i).val) (by exact_mod_cast he)
      exact Nat.le_mul_of_pos_left _ (A.schedule.period k).property
    have hl : (A.schedule.side i k).val ≤ (A.schedule.side (i+1) k).val := Nat.mul_le_mul_left _ (A.schedule.den_strict.monotone (Nat.le_succ i))
    omega
  have hJ : Monotone A.J := fun i j hij => Nat.add_le_add_left (E.mono hij) p.first
  have hJ' : Tendsto A.J atTop atTop := tendsto_atTop_mono (fun i => Nat.le_add_left ..) E.forever
  have hj (i) : p.first ≤ A.J i := Nat.le_add_right ..
  have hb : A.Fits :=
    { delayed := fun m => Y.good.trans_le (hge m)
      smallField := fun m => Y.threshold _ (hge m)
      sizeT := fun m i => (vol m i).2.1
      fitsPatch := fun m i => (vol m i).2.2
      sameFactor := fun _ => rfl
      monotoneL := w.grow
      mono := hJ
      stepSlow := fun i => by change p.first+_ ≤ p.first+_+_; rw [Nat.add_assoc]; exact Nat.add_le_add_left (E.up i) _
      deep := hJ'
      deepOrder := p.orders.comp hJ
      deepPower := p.powers.comp hJ
      deepExp := p.prices.comp hJ
      driftSmall := fun m => (w.large (A.J (m+1))).slow (hj _)
      logCost := fun m => (w.large (A.J (m+1))).fits (hj _)
      thetaRange := fun m => ⟨T.pos _,T.small _ (hj _)⟩
      thetaMono := T.dec
      mesh := by
        refine squeeze_zero' ?_ ?_
          (tendsto_inv_atTop_zero.comp (tendsto_natCast_atTop_atTop.comp (hJ'.comp (tendsto_add_atTop_nat 1))))
        · filter_upwards [A.schedule.divergent.eventually (eventually_ge_atTop (0:ℝ))] with i hi
          exact div_nonneg (Real.log_nonneg (by exact_mod_cast (show 1 ≤ (A.schedule.block i).val from le_trans (by norm_num) (h0 i)))) hi
        filter_upwards [eventually_ge_atTop n] with i hi
        have h := big i (Nat.succ_le_iff.mp (hn _ (by omega : n ≤ i+1)))
        change Real.log ((A.schedule.block i).val:ℝ)/ A.schedule.scale i ≤ ((A.J (i+1):ℝ))⁻¹
        rw [e,div_le_iff₀ h.2.2.1]; exact h.2.2.2.1 }
  refine ⟨⟨A,hb,A.blocks_go p.has⟩, ⟨rfl,rfl,rfl,by change p.first+E.J 0=_; rw [E.starts,Nat.add_zero],
    by change p.first+E.J 1=_; rw [E.one,Nat.add_zero],rfl,rfl,?_,?_,?_,fun m i => (vol m i).1,?_⟩,?_,rfl,rfl⟩
  · intro m; change W.betaEntry (A.J (m+1)) ≤ A.hatBeta m
    by_cases he : E.J (m+1)=0
    · have hx : A.J (m+1)=p.first := by change p.first+E.J (m+1)=_; rw [he,Nat.add_zero]
      change W.betaEntry (A.J _ ) ≤ _; rw [hx]; exact Y.ready.trans (hge m)
    unfold Calendar.hatBeta; rw [e]; exact (big _ (Nat.pos_of_ne_zero he)).1
  · intro m hm; change W.scaleEntry _ _ ≤ A.schedule.scale m; rw [e]; apply (big m ?_).2.1; change p.first < p.first + E.J (m+1) at hm; omega
  · intro i; change B.minLength ≤ 4*(M+i+1); have : B.minLength ≤ M := Nat.le_add_right ..; omega
  · intro j hj
    obtain ⟨i,rfl⟩ := Nat.exists_eq_add_of_le hj
    obtain ⟨k,hk,H⟩ := HB i
    have hg : E.J k=i := H _ (by omega) (by omega)
    have he := E.scaled_upper w k; rw [hg] at he
    have ht := Hc i k hk (s k) (E.scaled_lower w k) he
    refine ⟨k,?_,?_,?_⟩
    · rw [show Levels.S _=A.schedule from rfl,e]; exact ht.1
    · rw [show Levels.S _=A.schedule from rfl,e]; exact ht.2.trans (Nat.div_le_self ..)
    rw [show Levels.S _=A.schedule from rfl,e]
    intro a ha hh; change p.first+E.J a=_; exact congr_arg _ (H _ (by have := ht.2; omega) (hh.trans (Nat.add_le_add_left ht.2 _)))
  intro c z
  let p := c.val * (M+z+1)-(M+1)
  have hc : 1 ≤ c.val:= c.property
  have hf : M+z+1≤ c.val*(M+z+1) := Nat.le_mul_of_pos_left _ hc
  refine ⟨p,by unfold p; omega,?_⟩
  change c.val ∣ 4*(M+p+1)
  rw [show M+p+1=c.val*(M+z+1) by unfold p; omega]; exact dvd_mul_of_dvd_right (dvd_mul_right ..) _
end YM.RG.Supply
