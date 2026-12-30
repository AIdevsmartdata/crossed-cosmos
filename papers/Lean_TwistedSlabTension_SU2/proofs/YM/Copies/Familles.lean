import YM.Copies.Spectre
import YM.Copies.Triplement
import YM.Copies.Plaquette

/-!
# NEW FILE. SU(2) lattice gauge theory on the boxes `N × N × M × t` with one unit of flux, and the tripling test

`boxZ β N s M t` is the Wilson partition function of SU(2) in dimension four on the periodic box with the sides
`t, M` (long) and `N, N` (short), one unit of 't Hooft flux through the short plane, and the flux `s` through the
plane of the two long sides. `Yf β N M t = (boxZ false + boxZ true)/2` is the trace of the power `t` of the transfer
operator of the section `N × N × M` on the states without electric flux along the side `M`.
`spectral` : it is a sum of powers. `gap_of_test` : the tripling test, for the real traces and even sides.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open MeasureTheory PlanLean2 Matrix
open scoped BigOperators Topology Matrix.Norms.Frobenius

/-! ### The group SU(2), its centre, the weight -/

lemma S_det_neg : (-(1 : GaugeU 1).val : Matrix (Fin 2) (Fin 2) ℂ).det = 1 := by
  change (-(1 : Matrix (Fin 2) (Fin 2) ℂ)).det = 1
  rw [Matrix.det_neg]; simp

/-- The matrix `-1`. -/
def negOne : S.El := ⟨-1, by
  change (-(1 : GaugeU 1)).val.det = 1
  exact S_det_neg⟩

lemma mat_negOne : S.mat negOne = -1 := rfl
lemma mat_neg_mul (u : S.El) : S.mat (negOne * u) = -S.mat u := by rw [S.mat_mul, mat_negOne, neg_one_mul]
lemma negOne_comm (u : S.El) : negOne * u = u * negOne := by
  apply S.mat_injective; rw [S.mat_mul, S.mat_mul, mat_negOne, neg_one_mul, mul_neg_one]
lemma negOne_sq : negOne * negOne = 1 := by
  apply S.mat_injective; rw [S.mat_mul, mat_negOne, S.mat_one]; simp

lemma priceZ_neg (u : S.El) : priceZ (-1) u = S.price (negOne * u) := by
  rw [← priceZ_one]; unfold priceZ; rw [mat_neg_mul, Matrix.trace_neg, Complex.neg_re]; push_cast; ring

/-- The weight of a plaquette. -/
def wt (β : ℝ) (u : S.El) : ℝ := Real.exp (-β * S.price u)

lemma wt_poids (β : ℝ) : Poids (wt β) where
  cont := by unfold wt; exact Real.continuous_exp.comp (continuous_const.mul S.continuous_price)
  pos _ := Real.exp_pos _
  centrale g h := by unfold wt; rw [S.price_conj]
  inv g := by unfold wt; rw [S.price_inv]

lemma haar_same : haarP S.El = S.probHaar := by
  unfold haarP Gauge.probHaar; congr 1

/-! ### The boxes -/

/-- One unit of flux through the plane `(2,3)`; and through the plane `(0,1)` if `s`. -/
def flux (s : Bool) (i j : Fin 4) : Bool :=
  (decide (i = 2) && decide (j = 3)) || (decide (i = 3) && decide (j = 2)) ||
    (s && ((decide (i = 0) && decide (j = 1)) || (decide (i = 1) && decide (j = 0))))

lemma flux_symm : ∀ s i j, flux s i j = flux s j i := by decide
lemma flux_swap : ∀ s i j, flux s (Equiv.swap (0 : Fin 4) 1 i) (Equiv.swap (0 : Fin 4) 1 j) = flux s i j := by decide

/-- The sides of the box: `t`, `M`, `N`, `N`. -/
abbrev sides (N M t : ℕ) : Fin 4 → ℕ := ![t, M, N, N]

lemma sides_pos {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) (i : Fin 4) : NeZero (sides N M t i) := by
  constructor
  fin_cases i <;> simp [sides] <;> omega

open Classical in
/-- **The partition function** of SU(2) on the box `t × M × N × N`, one unit of flux through the short plane, flux `s`
through the plane of the long sides, coupling `β`. -/
def boxZ (β : ℝ) (N : ℕ) (s : Bool) (M t : ℕ) : ℝ :=
  if h : 0 < N ∧ 0 < M ∧ 0 < t then
    haveI := sides_pos h.1 h.2.1 h.2.2
    Zt (wt β) negOne (flux s) (sides N M t)
  else 0

/-- The trace of the power `t` of the transfer operator, on the states without electric flux along `M`. -/
def Yf (β : ℝ) (N M t : ℕ) : ℝ := (boxZ β N false M t + boxZ β N true M t) / 2

lemma boxZ_pos (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) (s : Bool) : 0 < boxZ β N s M t := by
  unfold boxZ; rw [dif_pos ⟨hN,hM,ht⟩]
  haveI := sides_pos hN hM ht
  exact Zt_pos (wt_poids β) _ _ _

lemma Yf_pos (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) : 0 < Yf β N M t := by
  unfold Yf; linarith [boxZ_pos β hN hM ht false, boxZ_pos β hN hM ht true]

lemma sides_swap (N M t : ℕ) : sides N M t ∘ (Equiv.swap (0 : Fin 4) 1) = sides N t M := by
  funext i; fin_cases i <;> rfl

lemma boxZ_symm (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) (s : Bool) : boxZ β N s M t = boxZ β N s t M := by
  unfold boxZ; rw [dif_pos ⟨hN,hM,ht⟩, dif_pos ⟨hN,ht,hM⟩]
  haveI h1 := sides_pos hN hM ht
  haveI h2 := sides_pos hN ht hM
  haveI h3 : ∀ i, NeZero ((sides N M t ∘ (Equiv.swap (0 : Fin 4) 1)) i) := by rw [sides_swap]; exact h2
  have h := symetrie_des_axes S.El (wt β) negOne (wt_poids β) negOne_comm negOne_sq 4 (Equiv.swap 0 1) (flux s)
    (flux_symm s) (sides N M t)
  have hf : (fun i j => flux s (Equiv.swap (0 : Fin 4) 1 i) (Equiv.swap (0 : Fin 4) 1 j)) = flux s :=
    funext fun i => funext fun j => flux_swap s i j
  rw [hf] at h
  rw [← h]
  congr 1
  exact sides_swap N M t

lemma Yf_symm (β : ℝ) {N M t : ℕ} (hN : 0 < N) (hM : 0 < M) (ht : 0 < t) : Yf β N M t = Yf β N t M := by
  unfold Yf; rw [boxZ_symm β hN hM ht, boxZ_symm β hN hM ht]

/-- **The trace formula.** For a section `N × N × M` there are numbers `x i ≥ 0` with `Yf β N M a = ∑ x i ^ a` for all
even `a > 0`. -/
theorem spectral (β : ℝ) {N M : ℕ} (hN : 0 < N) (hM : 0 < M) :
    ∃ (I : Type) (x : I → ℝ), (∀ i, 0 ≤ x i) ∧ ∀ a : ℕ, Even a → 0 < a → HasSum (fun i => x i ^ a) (Yf β N M a) := by
  let L : Fin 3 → ℕ := ![M, N, N]
  haveI hL : ∀ i, NeZero (L i) := by
    intro i; constructor; fin_cases i <;> simp [L] <;> omega
  let m : Fin 3 → Fin 3 → Bool := fun i j => flux false i.succ j.succ
  let s₁ : Fin 3 → Bool := ![true, false, false]
  let μ : Measure (Lien L → S.El) := Measure.pi fun _ => haarP S.El
  haveI : IsProbabilityMeasure μ := by unfold μ; infer_instance
  have hw := wt_poids β
  obtain ⟨I,x,hx,h⟩ := trace_projected μ (K := noyau (wt β) negOne m) (noyau_continu hw.cont negOne m) (noyau_sym hw negOne m)
    (J := torsion negOne s₁) (torsion_continue negOne s₁) (torsion_mesure negOne s₁) (torsion_involutive negOne_sq s₁)
    (noyau_torsion (wt β) negOne_comm s₁ m)
  refine ⟨I,x,hx,fun a ha h0 => ?_⟩
  haveI : NeZero a := ⟨h0.ne'⟩
  haveI hs := sides_pos hN hM h0
  haveI hs' : ∀ i, NeZero ((Fin.cons a L : Fin 4 → ℕ) i) := hs
  have e0 : boxZ β N false M a = traceTordue μ (noyau (wt β) negOne m) id a := by
    unfold boxZ; rw [dif_pos ⟨hN,hM,h0⟩]
    have h1 := Zt_trace (L := L) hw negOne_comm negOne_sq (a := a) (κ := flux false) (s := fun _ => false) (m := m)
      (by decide) (fun i j => rfl)
    have h2 : torsion (L := L) negOne (fun _ => false) = id := funext fun X => torsion_nulle negOne X
    rw [h2] at h1; exact h1
  have e1 : boxZ β N true M a = traceTordue μ (noyau (wt β) negOne m) (torsion negOne s₁) a := by
    unfold boxZ; rw [dif_pos ⟨hN,hM,h0⟩]
    exact Zt_trace (L := L) hw negOne_comm negOne_sq (a := a) (κ := flux true) (s := s₁) (m := m)
      (by decide) (by decide)
  unfold Yf; rw [e0, e1]; exact h a ha h0

/-! ### The largest term of a sum of powers -/

lemma exists_top {I : Type} {x : I → ℝ} (h0 : ∀ i, 0 ≤ x i) {S : ℝ} (hs : HasSum x S) (hp : 0 < S) :
    ∃ i₀, 0 < x i₀ ∧ ∀ i, x i ≤ x i₀ := by
  obtain ⟨i₁, hi₁⟩ : ∃ i, 0 < x i := by
    by_contra hn
    push Not at hn
    have hz : x = fun _ => 0 := funext fun i => le_antisymm (hn i) (h0 i)
    rw [hz] at hs
    exact hp.ne' (hs.unique hasSum_zero)
  have hfin : {i | x i₁ ≤ x i}.Finite := by
    have h1 := hs.summable.tendsto_cofinite_zero.eventually (gt_mem_nhds hi₁)
    have h2 := Filter.eventually_cofinite.mp h1
    refine h2.subset fun i hi => ?_
    exact not_lt.mpr hi
  obtain ⟨i₀, hi₀, hmax⟩ := hfin.toFinset.exists_max_image x ⟨i₁, by simp⟩
  have h1 : x i₁ ≤ x i₀ := by simpa using hi₀
  refine ⟨i₀, hi₁.trans_le h1, fun i => ?_⟩
  by_cases hi : x i₁ ≤ x i
  · exact hmax i (by simpa using hi)
  · exact (not_le.mp hi).le.trans h1

open Classical in
/-- Divide by the largest term and take it away. -/
lemma split_top {I : Type} {x : I → ℝ} (h0 : ∀ i, 0 ≤ x i) {f : ℕ → ℝ}
    (h : ∀ t, 1 ≤ t → HasSum (fun i => x i ^ t) (f t)) (hp : 0 < f 1) :
    ∃ (T : ℝ) (y : I → ℝ), 0 < T ∧ (∀ i, 0 ≤ y i ∧ y i ≤ 1) ∧ ∀ t, 1 ≤ t → HasSum (fun i => y i ^ t) (f t / T ^ t - 1) := by
  have h1 := h 1 le_rfl
  simp only [pow_one] at h1
  obtain ⟨i₀, hi, hmax⟩ := exists_top h0 h1 hp
  refine ⟨x i₀, fun i => if i = i₀ then 0 else x i / x i₀, hi, fun i => ?_, fun t ht => ?_⟩
  · dsimp only; split
    · exact ⟨le_rfl, zero_le_one⟩
    · exact ⟨div_nonneg (h0 i) hi.le, (div_le_one hi).mpr (hmax i)⟩
  · have h2 := hasSum_ite_sub_hasSum ((h t ht).div_const (x i₀ ^ t)) i₀
    rw [div_self (pow_pos hi t).ne'] at h2
    refine h2.congr_fun fun i => ?_
    dsimp only; split
    · rw [zero_pow (by omega)]
    · rw [div_pow]

/-- Data of one section, in the time unit `2`. -/
lemma section_data (β : ℝ) {N : ℕ} (hN : 0 < N) (M : ℕ) (hM : 1 ≤ M) :
    ∃ (I : Type) (T : ℝ) (y : I → ℝ), 0 < T ∧ (∀ i, 0 ≤ y i ∧ y i ≤ 1) ∧
      ∀ t, 1 ≤ t → HasSum (fun i => y i ^ t) (Yf β N (2*M) (2*t) / T ^ t - 1) := by
  obtain ⟨I,x,hx,h⟩ := spectral β hN (show 0 < 2*M by omega)
  obtain ⟨T,y,h1,h2,h3⟩ := split_top (x := fun i => x i ^ 2) (f := fun t => Yf β N (2*M) (2*t)) (fun i => sq_nonneg _)
    (fun t ht => by simpa only [← pow_mul] using h (2*t) (even_two_mul t) (by omega))
    (Yf_pos β hN (by omega) (by norm_num))
  exact ⟨I,T,y,h1,h2,h3⟩

def secI (β : ℝ) {N : ℕ} (hN : 0 < N) (M : ℕ) (hM : 1 ≤ M) : Type := (section_data β hN M hM).choose
def secT (β : ℝ) {N : ℕ} (hN : 0 < N) (M : ℕ) (hM : 1 ≤ M) : ℝ := (section_data β hN M hM).choose_spec.choose
def secY (β : ℝ) {N : ℕ} (hN : 0 < N) (M : ℕ) (hM : 1 ≤ M) : secI β hN M hM → ℝ :=
  (section_data β hN M hM).choose_spec.choose_spec.choose
lemma sec_spec (β : ℝ) {N : ℕ} (hN : 0 < N) (M : ℕ) (hM : 1 ≤ M) : 0 < secT β hN M hM ∧
    (∀ i, 0 ≤ secY β hN M hM i ∧ secY β hN M hM i ≤ 1) ∧
      ∀ t, 1 ≤ t → HasSum (fun i => secY β hN M hM i ^ t) (Yf β N (2*M) (2*t) / secT β hN M hM ^ t - 1) :=
  (section_data β hN M hM).choose_spec.choose_spec.choose_spec

lemma cube_sum {I : Type} {z : I → ℝ} (h0 : ∀ i, 0 ≤ z i) {S S₃ : ℝ} (h : HasSum z S) (h3 : HasSum (fun i => z i ^ 3) S₃) :
    S₃ ≤ S ^ 3 := by
  have hS : 0 ≤ S := h.nonneg h0
  have h1 : HasSum (fun i => z i * S ^ 2) (S * S ^ 2) := h.mul_right _
  have := hasSum_le (fun i => ?_) h3 h1
  · calc S₃ ≤ S * S ^ 2 := this
      _ = S ^ 3 := by ring
  · have hz : z i ≤ S := le_hasSum h i fun j _ => h0 j
    calc z i ^ 3 = z i * z i ^ 2 := by ring
      _ ≤ z i * S ^ 2 := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (h0 i) hz 2) (h0 i)

open Classical in
/-- **The real SU(2) traces**, in the unit `2` for the lengths and the times. -/
def famille (β : ℝ) {N : ℕ} (hN : 0 < N) : Triplement.Traces where
  Y M t := Yf β N (2*M) (2*t)
  top M := if hM : 1 ≤ M then secT β hN M hM else 1
  r M t := if hM : 1 ≤ M then Yf β N (2*M) (2*t) / secT β hN M hM ^ t - 1 else 0
  sym M t hM ht := Yf_symm β hN (by omega) (by omega)
  top_pos M hM := by rw [dif_pos hM]; exact (sec_spec β hN M hM).1
  r_nonneg M t hM ht := by
    rw [dif_pos hM]
    exact ((sec_spec β hN M hM).2.2 t ht).nonneg fun i => pow_nonneg ((sec_spec β hN M hM).2.1 i).1 t
  form M t hM ht := by
    rw [dif_pos hM, dif_pos hM]
    have := pow_pos (sec_spec β hN M hM).1 t
    field_simp; ring
  anti M s t hM hs hst := by
    rw [dif_pos hM, dif_pos hM]
    obtain ⟨-,h1,h2⟩ := sec_spec β hN M hM
    exact hasSum_le (fun i => pow_le_pow_of_le_one (h1 i).1 (h1 i).2 hst) (h2 t (hs.trans hst)) (h2 s hs)
  cube M t hM ht := by
    rw [dif_pos hM, dif_pos hM]
    obtain ⟨-,h1,h2⟩ := sec_spec β hN M hM
    refine cube_sum (fun i => pow_nonneg (h1 i).1 t) (h2 t ht) ?_
    simpa only [← pow_mul, mul_comm t 3] using h2 (3*t) (by omega)

/-! ### The gap -/

/-- **The gap of the section `N × N × M` at the coupling `β`, on the states without electric flux along `M`.**
For some `lam > 0` and some family `x i` of numbers in `[0, e^{-g}]`,
`Yf β N M t = lam ^ t * (1 + ∑ x i ^ t)` for every even `t > 0`: the largest eigenvalue `lam` of the transfer
operator is simple, and all the others are at most `lam e^{-g}` in absolute value. -/
def GapAt (β : ℝ) (N M : ℕ) (g : ℝ) : Prop :=
  ∃ (lam : ℝ) (I : Type) (x : I → ℝ), 0 < lam ∧ (∀ i, 0 ≤ x i ∧ x i ≤ Real.exp (-g)) ∧
    ∀ t : ℕ, Even t → 0 < t → HasSum (fun i => x i ^ t) (Yf β N M t / lam ^ t - 1)

lemma scale_between {n M : ℕ} (hn : 1 ≤ n) (h : 3*n ≤ M) : ∃ j : ℕ, 3^(j+1)*n ≤ M ∧ M ≤ 3^(j+2)*n := by
  have hex : ∃ j : ℕ, M ≤ 3^(j+2)*n := by
    refine ⟨M, ?_⟩
    have h1 : M < 3^M := Nat.lt_pow_self (by norm_num)
    calc M ≤ 3^M := h1.le
      _ ≤ 3^(M+2) := Nat.pow_le_pow_right (by norm_num) (by omega)
      _ ≤ 3^(M+2)*n := Nat.le_mul_of_pos_right _ hn
  classical
  let j := Nat.find hex
  have hj : M ≤ 3^(j+2)*n := Nat.find_spec hex
  refine ⟨j, ?_, hj⟩
  rcases Nat.eq_zero_or_pos j with h0 | h0
  · rw [h0]; simpa using h
  · have h1 := Nat.find_min hex (m := j-1) (by omega)
    rw [show j - 1 + 2 = j + 1 by omega] at h1
    omega

/-- **The tripling test for SU(2).** If `Yf(n,3n)³ ≤ (1 + 3x) Yf(3n,3n)` for one even `n`, with `x ≤ 1/20`, then every
section `N × N × M` with `M ≥ 3n` even has the gap `g`, for every `g` with `√27 (1+x)^12 x ≤ e^{-g n}`. -/
theorem gap_of_test (β : ℝ) {N n : ℕ} (hN : 0 < N) (hn : 0 < n) (hne : Even n) {x g : ℝ} (hx : x ≤ 1/20)
    (h : Yf β N n (3*n) ^ 3 ≤ (1 + 3*x) * Yf β N (3*n) (3*n)) (hg : Real.sqrt 27 * (1+x)^12 * x ≤ Real.exp (-(g*n)))
    {M : ℕ} (hM : 3*n ≤ M) (hMe : Even M) : GapAt β N M g := by
  obtain ⟨m, rfl⟩ : ∃ m, n = 2*m := by obtain ⟨m,hm⟩ := hne; exact ⟨m, by omega⟩
  obtain ⟨K, rfl⟩ : ∃ K, M = 2*K := by obtain ⟨m,hm⟩ := hMe; exact ⟨m, by omega⟩
  have hm : 1 ≤ m := by omega
  have hK : 3*m ≤ K := by omega
  have hK1 : 1 ≤ K := by omega
  let F := famille β hN
  let xb : ℝ := (F.Y m (3*m) ^ 3 / F.Y (3*m) (3*m) - 1) / 3
  have hY : 0 < F.Y (3*m) (3*m) := Yf_pos β hN (by omega) (by omega)
  have hxb : F.Y m (3*m) ^ 3 = (1 + 3*xb) * F.Y (3*m) (3*m) := by simp only [xb]; field_simp; ring
  have h' : F.Y m (3*m) ^ 3 ≤ (1 + 3*x) * F.Y (3*m) (3*m) := by
    change Yf β N (2*m) (2*(3*m)) ^ 3 ≤ (1 + 3*x) * Yf β N (2*(3*m)) (2*(3*m))
    rwa [show 2*(3*m) = 3*(2*m) by ring]
  have hxx : xb ≤ x := by
    rw [hxb] at h'
    linarith [le_of_mul_le_mul_right h' hY]
  have h0 : 0 ≤ xb := by
    have h1 := Triplement.trace_cube F (3*m) m (by omega) hm
    rw [F.sym (3*m) m (by omega) hm, hxb] at h1
    have : 1 * F.Y (3*m) (3*m) ≤ (1 + 3*xb) * F.Y (3*m) (3*m) := by rw [one_mul]; exact h1
    linarith [le_of_mul_le_mul_right this hY]
  obtain ⟨j,hj1,hj2⟩ := scale_between hm hK
  have ht := Triplement.test F hm xb hxb (hxx.trans hx) h0 j K hj1 hj2
  have hq0 : 0 ≤ Real.sqrt 27 * (1+xb)^12 * xb := by positivity
  have hq : Real.sqrt 27 * (1+xb)^12 * xb ≤ Real.exp (-(g*((2*m : ℕ):ℝ))) := by
    refine le_trans ?_ hg
    refine mul_le_mul (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) (by linarith) 12) (Real.sqrt_nonneg _)) hxx h0 ?_
    have : 0 ≤ 1 + x := by linarith
    positivity
  obtain ⟨hT,hy,hs⟩ := sec_spec β hN K hK1
  let T := secT β hN K hK1
  let y := secY β hN K hK1
  refine ⟨Real.sqrt T, secI β hN K hK1, fun i => Real.sqrt (y i), Real.sqrt_pos.mpr hT, fun i => ⟨Real.sqrt_nonneg _, ?_⟩, fun t ht2 ht0 => ?_⟩
  · -- one eigenvalue is bounded by the whole excited trace
    let L := 3^(j+1)*m
    have hL : 1 ≤ L := Nat.mul_pos (pow_pos (by norm_num) _) hm
    have h1 : y i ^ L ≤ F.r K L := by
      have h2 := le_hasSum (hs L hL) i fun l _ => pow_nonneg (hy l).1 L
      change y i ^ L ≤ (if hM : 1 ≤ K then Yf β N (2*K) (2*L) / secT β hN K hM ^ L - 1 else 0)
      rw [dif_pos hK1]; exact h2
    have h2 : (y i ^ m) ^ (3^(j+1)) ≤ (Real.exp (-(g*((2*m : ℕ):ℝ)))) ^ (3^(j+1)) := by
      calc (y i ^ m) ^ (3^(j+1)) = y i ^ L := by rw [← pow_mul]; congr 1; exact mul_comm _ _
        _ ≤ _ := h1.trans (ht.trans (pow_le_pow_left₀ hq0 hq _))
    have h3 : y i ^ m ≤ Real.exp (-(g*((2*m : ℕ):ℝ))) :=
      le_of_pow_le_pow_left₀ (pow_pos (by norm_num) _).ne' (Real.exp_pos _).le h2
    have h4 : (Real.sqrt (y i)) ^ (2*m) ≤ (Real.exp (-g)) ^ (2*m) := by
      rw [pow_mul, Real.sq_sqrt (hy i).1, ← Real.exp_nat_mul]
      refine h3.trans (le_of_eq ?_); congr 1; ring
    exact le_of_pow_le_pow_left₀ (by omega) (Real.exp_pos _).le h4
  · obtain ⟨u, rfl⟩ : ∃ u, t = 2*u := by obtain ⟨u,hu⟩ := ht2; exact ⟨u, by omega⟩
    have h1 := hs u (by omega)
    have e1 : (Real.sqrt T) ^ (2*u) = T ^ u := by rw [pow_mul, Real.sq_sqrt hT.le]
    rw [e1]
    refine h1.congr_fun fun i => ?_
    rw [pow_mul, Real.sq_sqrt (hy i).1]
end YM.Copies
