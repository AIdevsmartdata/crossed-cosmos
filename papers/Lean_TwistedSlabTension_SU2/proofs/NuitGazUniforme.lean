import NuitGazProfils

/-!
Comparison in the actual Wilson normalization.  First bound the physical
floor and the leakage, then the three terms of gasBound81, and finally
identify the difference of the two buckets with the flagged integral.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR.NuitGaz
open Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
open Legato Vac
set_option maxRecDepth 8192
set_option maxHeartbeats 2600000

structure Uniform (T : Stage) (C M δ x : ℝ) (k : ℕ) : Prop where
  pos : 0 < x
  large : 1 + G81.slopeConstant ≤ x
  delta : 0 < δ
  log : -Real.log δ ≤ Real.log x
  profile : ∀ t : ℝ, x ≤ t → t ≤ x^2 → LoopReady t ∧ fiat G81 T t ≤ (Real.log x)^2
  forced : ∀ b : ℝ, 0 ≤ b → b ≤ C * (Real.log x)^k →
      b^4 * (Real.log x)^2 + Real.log x ≤ T.clip.linear / 2 * (Numbers.P x)^2
  volume : ∀ V : ℝ, 0 ≤ V → V ≤ C*x/Numbers.P x → V ≤ x ∧ V*(Real.log x)^2 ≤ x/4
  leakage : 14*M*x * Real.exp (-x/2) ≤ Real.exp (-x/4)/2
  noise : ∀ V W : ℝ, 0 ≤ V → V ≤ x → W ≤ x * Real.exp (x/4) →
    (2+W) * (4*V*noiseConstant G81*Real.exp (-100*x)) ≤ δ
  fees : ∀ V : ℝ, V*(Real.log x)^2 ≤ x/4 → V / (32*x^((11:ℝ)/10)) ≤ δ

lemma uniform (T : Stage) (C M δ : ℝ) (k : ℕ) (hd : 0 < δ) :
    ∀ᶠ x : ℝ in atTop, Uniform T C M δ x k := by
  filter_upwards [eventually_gt_atTop (0:ℝ),
    eventually_ge_atTop (1+G81.slopeConstant),
    Real.tendsto_log_atTop.eventually (eventually_ge_atTop (-Real.log δ)),
    profiles G81 T, forcedSmall C (T.clip.linear/2) k (half_pos T.clip.tail_pos),
    capVolume C, expLeak M, sumNoise _ δ (noiseConstant_pos G81).le hd, credit δ hd]
    with x hx h1 h2 h3 h4 h5 h6 h7 h8
  exact ⟨hx,h1,hd,h2,h3,h4,h5,h6,h7,h8⟩

structure Box (a : Levels G81) (T : Stage) (C x : ℝ) (k h : ℕ) : Prop where
  bar : a.clock.bar = x
  period : ((a.S.period 0).val : ℝ) ≤ C * (Real.log x)^k
  volume : gasVolume a.S 0 h ≤ C*x/Numbers.P x
  stage : ∀ i ≤ h, a.params i = T

variable {T : Stage} {C M δ x : ℝ} {k h i N : ℕ}

lemma boxOfWait {s : Sheet G81} {D : Rolls s} {θ : Protection D}
    {H : History G81} {b : ℕ} (E : GasEngine H.levels H)
    (wait : GasWaitResult θ x b (h+1) H)
    (bnd : (b:ℝ) ≤ C*(Real.log x)^k)
    (vol : ((b:ℝ)*((D.L s.first).val:ℝ)^h)^4 ≤ C*x/Numbers.P x) :
    Box E.A.B.a (s.profile s.first) C x k h := by
  rw [E.levels]
  refine ⟨wait.bar, ?_, ?_, ?_⟩
  · rw [show (H.levels.S.period 0).val = b from wait.period]
    exact bnd
  · rw [volumeEq, show (H.levels.S.period 0).val = b from wait.period,
      wait.initial.denominator h (Nat.le_succ h), Nat.cast_pow]
    exact vol
  · intro j hj
    change H.levels.clock.stage (H.levels.clock.J j) = _
    rw [wait.stage, wait.initial.stage j (hj.trans (Nat.le_succ h))]

lemma volZero (S : Schedule) : gasVolume S 0 0 = ((S.period 0).val:ℝ)^4 := by
  rw [volumeEq, Schedule.den_zero]; simp

variable {X : Metals G81} {D : Rolls X.p} {A : Alloy X D}
variable {r : ℕ → ℝ} {R : PostRep A 0 i}

lemma volBound {a : Levels G81} (u : Uniform T C M δ x k)
    (b : Box a T C x k h) (hi : i ≤ h) :
    gasVolume a.S 0 i ≤ x ∧ gasVolume a.S 0 i * (Real.log x)^2 ≤ x/4 :=
  u.volume _ (Nat.cast_nonneg _) ((volumeMono a.S hi).trans b.volume)

lemma bill (u : Uniform T C M δ x k) (b : Box A.B.a T C x k h)
    (hi : i ≤ h) (safe : SafePost A N 0 r i R) :
    gasExError A 0 i R + gasVolume A.B.a.S 0 i * A.B.a.clock.forcedAllowance i +
      gasTubeCost A 0 i R (gasRadius81 A i) ≤ gasVolume A.B.a.S 0 i * (Real.log x)^2 := by
  have ht := hatRange b.bar u.large (volBound u b hi).1
  obtain ⟨hr,he⟩ := u.profile _ ht.1 ht.2
  refine (safeBill safe hr).trans ?_
  rw [b.stage i hi]
  exact mul_le_mul_of_nonneg_left he (Nat.cast_nonneg _)

lemma floor (u : Uniform T C M δ x k) (b : Box A.B.a T C x k h)
    (B : Org.Bolt A) (N : ℕ) :
    Real.exp (-x/4) ≤ gasFloor81 B N (gasRadius81 A 0) := by
  have hl := (bill u b (Nat.zero_le h) (gasFloorSafe81 B N)).trans
    (volBound u b (Nat.zero_le h)).2
  unfold gasFloor81 gasForced81
  unfold gasVolume at hl
  exact Real.exp_monotone (by linarith only [hl])

lemma leak (u : Uniform T C M δ x k) (b : Box A.B.a T C x k h) (hm : 0 < M)
    (B : Org.Bolt A) (N j : ℕ) :
    let H := A.B.bake.make B.history
    0 ≤ gasLeak81 H N j M ∧ gasLeak81 H N j M ≤ gasFloor81 B N (gasRadius81 A 0)/2 := by
  let V := ((A.B.a.S.period 0).val:ℝ)^4
  have hv : V ≤ x := by
    rw [show V = gasVolume A.B.a.S 0 0 from (volZero _).symm]
    exact (volBound u b (Nat.zero_le h)).1
  have hv0 : 0 ≤ V := by unfold V; positivity
  have hx := u.pos
  have hz : Real.exp (-401*x/2) ≤ Real.exp (-x/2) := Real.exp_monotone (by linarith)
  have hs (m : ℕ) : (1/3:ℝ)^m ≤ 1 := pow_le_one₀ (by norm_num) (by norm_num)
  let e := 6*M * (V * Real.exp (-x/2)) * (1/3)^N +
    8*M * (V * Real.exp (-401*x/2)) * (1/3)^j
  have he : gasLeak81 (A.B.bake.make B.history) N j M = e := by
    unfold gasLeak81
    change 6*M * (V * Real.exp (-A.B.a.clock.bar/2)) * (1/3)^N +
      8*M * (V * Real.exp (-401*A.B.a.clock.bar/2)) * (1/3)^j = e
    rw [b.bar]
  dsimp only
  rw [he]
  refine ⟨by unfold e; positivity, ?_⟩
  calc
    _ ≤ 6*M * (x * Real.exp (-x/2)) * 1 + 8*M * (x * Real.exp (-x/2)) * 1 := by
      unfold e
      exact add_le_add
        (mul_le_mul (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right hv
          (Real.exp_pos _).le) (by positivity)) (hs N) (by positivity) (by positivity))
        (mul_le_mul (mul_le_mul_of_nonneg_left (mul_le_mul hv hz (Real.exp_pos _).le hx.le)
          (by positivity)) (hs j) (by positivity) (by positivity))
    _ = 14*M*x * Real.exp (-x/2) := by ring
    _ ≤ _ := u.leakage.trans (div_le_div_of_nonneg_right (floor u b B N) (by norm_num))

lemma start (u : Uniform T C M δ x k) (b : Box A.B.a T C x k h)
    (Q : ∀ j, j ≤ h → PostRep A 0 j)
    (safe : SafePost A N 0 r 0 (Q 0 (Nat.zero_le h))) :
    gasStart81 A h Q ≤ δ := by
  have he := bill u b (Nat.zero_le h) safe
  have hp := clipLower safe
  have h0 : A.B.a.clock.hatBeta 0 = x := by
    simp [Calendar.hatBeta, b.bar]
  rw [b.stage 0 (Nat.zero_le h), h0] at hp
  have hu := u.forced _ (Nat.cast_nonneg _) b.period
  rw [← volZero] at hu
  unfold gasStart81 gasBadError
  rw [← Real.exp_log u.delta]
  apply Real.exp_monotone
  unfold gasVolume at he hu
  linarith only [he,hp,hu,u.log]

lemma weights (u : Uniform T C M δ x k) (b : Box A.B.a T C x k h)
    (Q : ∀ j, j ≤ h → PostRep A 0 j)
    (safe : ∀ j (hj : j ≤ h), SafePost A N 0 r j (Q j hj)) :
    gasW81 A h Q ≤ x * Real.exp (x/4) := by
  have hp (j : Fin (h+1)) : gasWeight81 A h Q j ≤ Real.exp (x/4) := by
    have hj : j.val ≤ h := Nat.le_of_lt_succ j.isLt
    have ht := (bill u b hj (safe j.val hj)).trans (volBound u b hj).2
    have hf : 0 ≤ gasVolume A.B.a.S 0 j.val * A.B.a.clock.forcedAllowance j.val :=
      mul_nonneg (Nat.cast_nonneg _) (Real.exp_pos _).le
    unfold gasWeight81
    exact Real.exp_monotone (by linarith only [ht,hf])
  unfold gasW81
  calc
    _ ≤ ∑ _j : Fin (h+1), Real.exp (x/4) := Finset.sum_le_sum fun j _ => hp j
    _ = ((h:ℝ)+1) * Real.exp (x/4) := by simp
    _ ≤ _ := mul_le_mul_of_nonneg_right
      ((lengthVolume _ h).trans (volBound u b le_rfl).1) (Real.exp_pos _).le

lemma bound (u : Uniform T C M δ x k) (b : Box A.B.a T C x k h)
    (Q : ∀ j, j ≤ h → PostRep A 0 j)
    (safe : ∀ j (hj : j ≤ h), SafePost A N 0 r j (Q j hj)) :
    gasBound81 A h Q (noiseConstant G81) ≤ 3*δ := by
  have hv := volBound u b le_rfl
  have ha := start u b Q (safe 0 (Nat.zero_le h))
  have hb := u.fees _ hv.2
  have hc := u.noise _ _ (Nat.cast_nonneg _) hv.1 (weights u b Q safe)
  unfold gasBound81
  dsimp only
  rw [b.bar]
  linarith only [ha,hb,hc]

lemma flagged (B : Org.Bolt A) (N h : ℕ) (u v : Om)
    (Q : ∀ j, j ≤ h → PostRep A 0 j)
    (hq : Q h le_rfl = sharpRep (B.history N 0 h))
    (safe : SafePost A N 0 r h (Q h le_rfl)) :
    bucket (tag81 A u v) Q h - bucket (marked (tag81 A u v)) Q h =
      ∫ U in tag81 A u v h \ goodSites A 0 h, (sharpRep (B.history N 0 h)).eval U
        ∂prior G81 (A.B.a.S.side h 0) := by
  let S := tag81 A u v
  have ht : MeasurableSet (S h) := sec_meas (fibers Om) _
  have sub : marked S h ⊆ S h := fun _ hU => hU.2
  have hm : MeasurableSet (marked S h) := (goodSites_measurable A 0 h).inter ht
  have hf : IntegrableOn (Q h le_rfl).eval (S h) (prior G81 (A.B.a.S.side h 0)) :=
    safe.integrable.integrableOn
  have hs : S h \ marked S h = S h \ goodSites A 0 h := by
    ext y
    simp only [marked,Set.mem_sdiff,Set.mem_inter_iff]
    tauto
  simp only [bucket,dif_pos (le_refl h)]
  rw [← setIntegral_sdiff hm hf sub, hs, hq]

end YM.PhysicalNext.Repeat.ClearanceR.NuitGaz
