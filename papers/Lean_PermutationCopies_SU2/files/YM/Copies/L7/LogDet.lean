import Mathlib

/-!
Lemme 8, variante à six dérivées.

La normalisation se fait deux fois. On divise la matrice par le scalaire de
Wilson, puis on multiplie à droite par l'inverse de cette matrice normalisée
au centre réel. Le lemme de Schwarz rétrécit tous les disques dans le même
rapport. On peut ainsi prendre le logarithme près de 1, même loin du mode nul.

Le théorème `logDet_six_uniform` part des données locales sur deux symboles.
Le théorème `logDet_six` établit ces données pour le symbole de Wilson perturbé
à partir de la borne dans la bande et de l'ellipticité sur les faces. Il
reste à fournir ce symbole commun à partir des rangées du revêtement.
-/

set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7
open scoped Matrix.Norms.Frobenius Topology
open Filter Metric

abbrev LDMatrix := Matrix (Fin 4) (Fin 4) ℂ

/-- La quantité réelle à différencier sur une droite de fréquences. -/
def ldReal (L : ℂ → LDMatrix) (w : ℂ → ℂ) (t : ℝ) : ℝ :=
  Real.log ‖(L t).det‖ - 4 * Real.log ‖w t‖

/-- Disque en dernière fréquence. `r` est la norme du représentant centré.
`a` et `K` sont uniformes. La dernière condition ne porte qu'au centre réel. -/
structure LogDetDisc (L : ℂ → LDMatrix) (w : ℂ → ℂ) (x r a K : ℝ) : Prop where
  radius_pos : 0 < r
  radius_le : r ≤ 8
  matrix_diff : ∀ z ∈ ball (x : ℂ) (a*r), DifferentiableAt ℂ L z
  scalar_diff : ∀ z ∈ ball (x : ℂ) (a*r), DifferentiableAt ℂ w z
  lower : ∀ z ∈ ball (x : ℂ) (a*r), r^2 / 8 ≤ ‖w z‖
  cubic : ∀ z ∈ ball (x : ℂ) (a*r), ‖L z - w z • (1 : LDMatrix)‖ ≤ K * r^3
  elliptic : ∃ J : LDMatrix, ((w x)⁻¹ • L x) * J = 1 ∧ ‖J‖ ≤ K

/-! Restriction réelle et estimation de Cauchy. -/

private lemma ld_holomorphic {s : Set ℂ} (hs : IsOpen s) {F : ℂ → ℂ}
    (hF : DifferentiableOn ℂ F s) (j : ℕ) :
    DifferentiableOn ℂ (iteratedDeriv j F) s := by
  induction j with
  | zero => simpa only [iteratedDeriv_zero] using hF
  | succ j ih =>
    rw [iteratedDeriv_succ]
    exact ih.deriv hs

/-- Une constante réelle additive disparaît dès la première dérivée. -/
theorem ld_real_jet {s : Set ℂ} (hs : IsOpen s) {F : ℂ → ℂ}
    (hF : DifferentiableOn ℂ F s) {g : ℝ → ℝ} {a : ℝ}
    (hg : ∀ t : ℝ, (t : ℂ) ∈ s → g t = (F t).re + a)
    (j : ℕ) {x : ℝ} (hx : (x : ℂ) ∈ s) :
    HasDerivAt (iteratedDeriv j g) (iteratedDeriv (j+1) F x).re x := by
  induction j generalizing x with
  | zero =>
    rw [iteratedDeriv_zero, iteratedDeriv_succ, iteratedDeriv_zero]
    have hd := (hF.differentiableAt (hs.mem_nhds hx)).hasDerivAt.real_of_complex
    apply (hd.add_const a).congr_of_eventuallyEq
    exact (Complex.continuous_ofReal.continuousAt.eventually (hs.eventually_mem hx)).mono hg
  | succ j ih =>
    have hd := ((ld_holomorphic hs hF (j+1)).differentiableAt
      (hs.mem_nhds hx)).hasDerivAt.real_of_complex
    rw [iteratedDeriv_succ (n := j+1)]
    apply hd.congr_of_eventuallyEq
    filter_upwards [Complex.continuous_ofReal.continuousAt.eventually (hs.eventually_mem hx)]
      with t ht
    rw [iteratedDeriv_succ]
    exact (ih ht).deriv

theorem ld_cauchy_six {x d r B : ℝ} (hd : 0 < d) (hr : 0 < r)
    {F : ℂ → ℂ} (hF : ∀ z ∈ closedBall (x : ℂ) (d*r), DifferentiableAt ℂ F z)
    (hb : ∀ z ∈ sphere (x : ℂ) (d*r), ‖F z‖ ≤ B * r)
    {g : ℝ → ℝ} {a : ℝ}
    (hg : ∀ t : ℝ, (t : ℂ) ∈ ball (x : ℂ) (d*r) → g t = (F t).re + a) :
    (∀ j : ℕ, DifferentiableAt ℝ (iteratedDeriv j g) x) ∧
    |iteratedDeriv 6 g x| ≤ ((Nat.factorial 6 : ℝ) * B / d^6) / r^5 := by
  have hp := mul_pos hd hr
  have ho : DifferentiableOn ℂ F (ball (x : ℂ) (d*r)) :=
    fun z hz => (hF z (ball_subset_closedBall hz)).differentiableWithinAt
  have hc : DiffContOnCl ℂ F (ball (x : ℂ) (d*r)) :=
    DiffContOnCl.mk_ball ho (fun z hz => (hF z hz).continuousAt.continuousWithinAt)
  have hj := fun j => ld_real_jet isOpen_ball ho hg j (mem_ball_self hp)
  refine ⟨fun j => (hj j).differentiableAt, ?_⟩
  have he : iteratedDeriv 6 g x = (iteratedDeriv 6 F x).re := by
    rw [iteratedDeriv_succ (n := 5) (f := g)]
    exact (hj 5).deriv
  rw [he]
  refine (Complex.abs_re_le_norm _).trans ?_
  refine (Complex.norm_iteratedDeriv_le_of_forall_mem_sphere_norm_le 6 hp hc hb).trans ?_
  apply le_of_eq
  field_simp

/-! Le même voisinage matriciel de 0 convient à tous les modes. -/

theorem ld_det_diff : Differentiable ℂ (fun A : LDMatrix => A.det) := by
  simp_rw [Matrix.det_apply']
  fun_prop

private def ldBranch (A : LDMatrix) := Complex.log (1 + A).det

private lemma ld_chart :
    ∃ ε : ℝ, 0 < ε ∧ ∃ B : ℝ, 0 < B ∧ ∀ A : LDMatrix, ‖A‖ < ε →
      DifferentiableAt ℂ ldBranch A ∧ ‖ldBranch A‖ ≤ B * ‖A‖ ∧ (1+A).det ≠ 0 := by
  let D := fun A : LDMatrix => (1+A).det
  have hd : Differentiable ℂ D :=
    ld_det_diff.comp (differentiable_id.const_add (1 : LDMatrix))
  have h₀ : D 0 ∈ Complex.slitPlane := by simp [D]
  have hlog (A : LDMatrix) (h : D A ∈ Complex.slitPlane) :
      DifferentiableAt ℂ ldBranch A :=
    (Complex.differentiableAt_log h).comp A (hd A)
  obtain ⟨C, hC⟩ := (hlog 0 h₀).isBigO_sub.bound
  have hD : ∀ᶠ A in 𝓝 (0 : LDMatrix), D A ∈ Complex.slitPlane :=
    (hd 0).continuousAt.eventually (Complex.isOpen_slitPlane.eventually_mem h₀)
  obtain ⟨ε, hε, hball⟩ := Metric.eventually_nhds_iff.mp (hD.and hC)
  refine ⟨ε, hε, |C| + 1, by positivity, ?_⟩
  intro A hA
  obtain ⟨hs, hc⟩ := hball (y := A) (by simpa only [dist_zero_right] using hA)
  refine ⟨hlog A hs, ?_, Complex.slitPlane_ne_zero hs⟩
  have hb : ldBranch 0 = 0 := by simp [ldBranch]
  simp only [hb, sub_zero] at hc
  exact hc.trans (mul_le_mul_of_nonneg_right (by linarith [le_abs_self C]) (norm_nonneg A))

/-- L'écart réel est la partie réelle du logarithme complexe local plus
une constante. On ne décompose jamais le logarithme complexe d'un produit. -/
theorem ld_normalise (A J : LDMatrix) (w : ℂ)
    (hne : ((w⁻¹ • A) * J).det ≠ 0) :
    Real.log ‖A.det‖ - 4 * Real.log ‖w‖ =
      (Complex.log ((w⁻¹ • A) * J).det).re + (-Real.log ‖J.det‖) := by
  rw [Matrix.det_mul, Matrix.det_smul, Fintype.card_fin] at hne ⊢
  obtain ⟨h₁, h₂⟩ := mul_ne_zero_iff.mp hne
  obtain ⟨h₃, h₄⟩ := mul_ne_zero_iff.mp h₁
  rw [Complex.log_re, norm_mul, Real.log_mul (norm_ne_zero_iff.mpr h₁)
    (norm_ne_zero_iff.mpr h₂), norm_mul, Real.log_mul (norm_ne_zero_iff.mpr h₃)
    (norm_ne_zero_iff.mpr h₄), norm_pow, norm_inv, Real.log_pow, Real.log_inv]
  push_cast
  ring

/-! Rétrécissement d'un disque et normalisation par l'inverse au centre. -/

private theorem ld_shrink {a M ε : ℝ} (ha : 0 < a) (hM : 0 < M) (hε : 0 < ε) :
    ∃ d : ℝ, 0 < d ∧ ∀ {r : ℝ}, 0 < r → r ≤ 8 → ∀ {x : ℂ} {E : ℂ → LDMatrix},
      E x = 0 → DifferentiableOn ℂ E (ball x (a*r)) →
      (∀ z ∈ ball x (a*r), ‖E z‖ ≤ M*r) →
      ∀ z ∈ closedBall x (d*r), z ∈ ball x (a*r) ∧ ‖E z‖ < ε := by
  let c := M / a
  have hc : 0 < c := div_pos hM ha
  let d := min (a/2) (ε / (16*c))
  have hd : 0 < d := by unfold d; positivity
  have hda : d < a := (min_le_left _ _).trans_lt (by linarith)
  have he : d * (16*c) ≤ ε := (le_div_iff₀ (by positivity : 0 < 16*c)).mp (min_le_right _ _)
  refine ⟨d, hd, ?_⟩
  intro r hr hr' x E h₀ hE hbound z hz
  have hz' := mem_closedBall.mp hz
  have hzball : z ∈ ball x (a*r) :=
    mem_ball.mpr (hz'.trans_lt (mul_lt_mul_of_pos_right hda hr))
  refine ⟨hzball, ?_⟩
  have hmaps : Set.MapsTo E (ball x (a*r)) (closedBall (E x) (M*r)) := by
    intro y hy
    rw [mem_closedBall, h₀, dist_zero_right]
    exact hbound y hy
  have h := Complex.dist_le_div_mul_dist_of_mapsTo_ball hE hmaps hzball
  rw [h₀, dist_zero_right, show M*r / (a*r) = c by unfold c; field_simp] at h
  calc
    ‖E z‖ ≤ c * dist z x := h
    _ ≤ c * (d*r) := mul_le_mul_of_nonneg_left hz' hc.le
    _ ≤ c * (d*8) := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hr' hd.le) hc.le
    _ < ε := by linarith

private lemma ld_scaled_bound {L : ℂ → LDMatrix} {w : ℂ → ℂ} {x r a K : ℝ}
    (H : LogDetDisc L w x r a K) (hK : 0 < K) {z : ℂ} (hz : z ∈ ball (x : ℂ) (a*r)) :
    ‖(w z)⁻¹ • L z - (1 : LDMatrix)‖ ≤ 8*K*r := by
  have hr := H.radius_pos
  have hw : 0 < ‖w z‖ := lt_of_lt_of_le (by positivity) (H.lower z hz)
  have hw' : w z ≠ 0 := norm_pos_iff.mp hw
  have he : (w z)⁻¹ • L z - (1 : LDMatrix) =
      (w z)⁻¹ • (L z - w z • (1 : LDMatrix)) := by
    rw [smul_sub, inv_smul_smul₀ hw']
  rw [he, norm_smul, norm_inv, inv_mul_eq_div, div_le_iff₀ hw]
  calc
    _ ≤ K * r^3 := H.cubic z hz
    _ = 8*K*r * (r^2/8) := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left (H.lower z hz) (by positivity)

private lemma ld_center_bound {L : ℂ → LDMatrix} {w : ℂ → ℂ} {x r a K : ℝ}
    (H : LogDetDisc L w x r a K) (ha : 0 < a) (hK : 0 < K)
    {J : LDMatrix} (hJ : ((w x)⁻¹ • L x) * J = 1) (hJK : ‖J‖ ≤ K)
    {z : ℂ} (hz : z ∈ ball (x : ℂ) (a*r)) :
    ‖((w z)⁻¹ • L z) * J - 1‖ ≤ (16*K*K)*r := by
  let N := fun t => (w t)⁻¹ • L t
  have hr := H.radius_pos
  have hx : (x : ℂ) ∈ ball (x : ℂ) (a*r) := mem_ball_self (mul_pos ha hr)
  have h₁ : ‖N z - 1‖ ≤ 8*K*r := ld_scaled_bound H hK hz
  have h₂ : ‖N x - 1‖ ≤ 8*K*r := ld_scaled_bound H hK hx
  have he : N z * J - 1 = ((N z - 1) - (N x - 1)) * J := by
    change N x * J = 1 at hJ
    rw [sub_sub_sub_cancel_right, sub_mul, hJ]
  change ‖N z * J - 1‖ ≤ _
  rw [he]
  refine (norm_mul_le _ _).trans ?_
  calc
    _ ≤ (8*K*r + 8*K*r)*K :=
      mul_le_mul ((norm_sub_le _ _).trans (add_le_add h₁ h₂)) hJK (norm_nonneg _) (by positivity)
    _ = _ := by ring

/-- Borne uniforme du lemme 8. La constante ne dépend que de `a` et de `K`.
Aucune condition de parité du symbole ou de sa trace n'est requise. -/
theorem logDet_six_uniform {a K : ℝ} (ha : 0 < a) (hK : 0 < K) :
    ∃ C : ℝ, 0 < C ∧ ∀ {L : ℂ → LDMatrix} {w : ℂ → ℂ} {x r : ℝ},
      LogDetDisc L w x r a K →
      (∀ j : ℕ, DifferentiableAt ℝ (iteratedDeriv j (ldReal L w)) x) ∧
        |iteratedDeriv 6 (ldReal L w) x| ≤ C / r^5 := by
  obtain ⟨ε, hε, B, hB, chart⟩ := ld_chart
  let M := 16*K*K
  have hM : 0 < M := by unfold M; positivity
  obtain ⟨d, hd, shrink⟩ := ld_shrink ha hM hε
  refine ⟨(Nat.factorial 6 : ℝ) * (B*M) / d^6, by positivity, ?_⟩
  intro L w x r H
  have hr := H.radius_pos
  obtain ⟨J, hJ, hJK⟩ := H.elliptic
  let E := fun z : ℂ => ((w z)⁻¹ • L z) * J - (1 : LDMatrix)
  have h₀ : E x = 0 := sub_eq_zero.mpr hJ
  have he : ∀ z ∈ ball (x : ℂ) (a*r), DifferentiableAt ℂ E z := by
    intro z hz
    have hw : w z ≠ 0 := norm_pos_iff.mp (lt_of_lt_of_le (by positivity) (H.lower z hz))
    have hn := ((H.scalar_diff z hz).inv hw).smul (H.matrix_diff z hz)
    exact (hn.mul_const J).sub_const 1
  have hE : DifferentiableOn ℂ E (ball (x : ℂ) (a*r)) :=
    fun z hz => (he z hz).differentiableWithinAt
  have hb : ∀ z ∈ ball (x : ℂ) (a*r), ‖E z‖ ≤ M*r :=
    fun z hz => ld_center_bound H ha hK hJ hJK hz
  have hs := shrink hr H.radius_le h₀ hE hb
  let F := fun z : ℂ => ldBranch (E z)
  refine ld_cauchy_six (F := F) (a := -Real.log ‖J.det‖) hd hr ?_ ?_ ?_
  · intro z hz
    obtain ⟨ha', hε'⟩ := hs z hz
    exact (chart _ hε').1.comp z (he z ha')
  · intro z hz
    obtain ⟨ha', hε'⟩ := hs z (sphere_subset_closedBall hz)
    rw [mul_assoc B M r]
    exact (chart _ hε').2.1.trans (mul_le_mul_of_nonneg_left (hb z ha') hB.le)
  · intro t ht
    have hne := (chart _ (hs t (ball_subset_closedBall ht)).2).2.2
    have hid : 1 + E t = ((w t)⁻¹ • L t) * J := by
      unfold E
      rw [add_comm, sub_add_cancel]
    change Real.log ‖(L t).det‖ - 4 * Real.log ‖w t‖ =
      (Complex.log (1 + E t).det).re + (-Real.log ‖J.det‖)
    rw [hid] at hne ⊢
    exact ld_normalise (L t) J (w t) hne

/-! Inverse borné par la minoration de la forme quadratique. -/
section
open Finset

/-- Une minoration de la forme quadratique suffit pour construire l'inverse
utilisé dans `LogDetDisc.elliptic`. La norme de Frobenius coûte un facteur 2. -/
theorem ld_inverse {A : LDMatrix} {c : ℝ} (hc : 0 < c)
    (hA : ∀ v : Fin 4 → ℂ, c * (∑ i, ‖v i‖ ^ 2) ≤
      (∑ i, star (v i) * (A.mulVec v) i).re) :
    ∃ J : LDMatrix, A * J = 1 ∧ ‖J‖ ≤ 2 / c := by
  have coord (v : Fin 4 → ℂ) (i : Fin 4) : ‖v i‖ ^ 2 ≤ ∑ j, ‖v j‖ ^ 2 :=
    single_le_sum (f := fun j => ‖v j‖ ^ 2) (fun _ _ => sq_nonneg _) (mem_univ i)
  have hi : Function.Injective A.mulVecLin := by
    refine (injective_iff_map_eq_zero _).mpr ?_
    intro v hv
    change A.mulVec v = 0 at hv
    have h := hA v
    rw [hv] at h
    simp only [Pi.zero_apply, mul_zero, sum_const_zero, Complex.zero_re] at h
    funext i
    have hu := (mul_le_mul_of_nonneg_left (coord v i) hc.le).trans h
    by_contra hne
    change v i ≠ 0 at hne
    exact (mul_pos hc (pow_pos (norm_pos_iff.mpr hne) 2)).not_ge hu
  have hs := LinearMap.injective_iff_surjective.mp hi
  have col (j : Fin 4) : ∃ v, A.mulVec v = fun i => if i = j then 1 else 0 :=
    hs (fun i => if i = j then 1 else 0)
  choose V hV using col
  let J : LDMatrix := fun i j => V j i
  have hcol (j : Fin 4) : ∑ i, ‖V j i‖ ^ 2 ≤ (1/c)^2 := by
    have hu : c * (∑ i, ‖V j i‖ ^ 2) ≤ ‖V j j‖ := by
      refine (hA (V j)).trans ?_
      rw [hV j]
      simpa [mul_ite] using Complex.re_le_norm (V j j)
    have hdiag : ‖V j j‖ ≤ 1/c := by
      rw [le_div_iff₀ hc]
      by_contra! h
      have hp : 0 < ‖V j j‖ := pos_of_mul_pos_left (by linarith : 0 < ‖V j j‖ * c) hc.le
      have hw := (mul_le_mul_of_nonneg_left (coord (V j) j) hc.le).trans hu
      linarith [mul_lt_mul_of_pos_right h hp]
    calc
      _ ≤ (1/c)/c := (le_div_iff₀ hc).mpr (by rw [mul_comm]; exact hu.trans hdiag)
      _ = _ := by ring
  refine ⟨J, ?_, ?_⟩
  · ext i j
    rw [Matrix.one_apply]
    exact congrFun (hV j) i
  · rw [Matrix.frobenius_norm_def, ← Real.sqrt_eq_rpow, sum_comm]
    apply Real.sqrt_le_iff.mpr
    refine ⟨by positivity, ?_⟩
    simp only [Real.rpow_two]
    refine (sum_le_sum (s := univ) (fun j _ => hcol j)).trans ?_
    simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
    push_cast
    exact le_of_eq (by ring)

end

/-! Contrôle cubique et minoration du symbole scalaire. -/

/-- Les deux facteurs de différence extérieure et la perturbation de la
métrique des faces fournissent chacun une puissance de la fréquence. -/
theorem ld_cubic {ι : Type} [Fintype ι] [DecidableEq ι] {r K : ℝ} (hr : 0 < r) (hK : 0 < K)
    (U : Matrix (Fin 4) ι ℂ) (Q : Matrix ι ι ℂ) (V : Matrix ι (Fin 4) ℂ)
    (hU : ‖U‖ ≤ K * r) (hQ : ‖Q - 1‖ ≤ K * r) (hV : ‖V‖ ≤ K * r) :
    ‖U * (Q - 1) * V‖ ≤ K^3 * r^3 := by
  calc
    _ ≤ ‖U * (Q - 1)‖ * ‖V‖ := Matrix.frobenius_norm_mul _ _
    _ ≤ ‖U‖ * ‖Q - 1‖ * ‖V‖ :=
      mul_le_mul_of_nonneg_right (Matrix.frobenius_norm_mul _ _) (norm_nonneg _)
    _ ≤ (K*r)*(K*r)*(K*r) := by gcongr
    _ = _ := by ring

/-- Le contrôle analytique d'un facteur nul à l'origine est linéaire en la
fréquence. La boule de rayon `a` est une sous-boule de la bande commune. -/
theorem ld_first_order {E F : Type} [NormedAddCommGroup E] [NormedSpace ℂ E]
    [NormedAddCommGroup F] [NormedSpace ℂ F] {f : E → F} {a B : ℝ}
    (ha : 0 < a) (hB : 0 < B) (hf : DifferentiableOn ℂ f (ball 0 a))
    (hbound : ∀ z ∈ ball (0 : E) a, ‖f z‖ ≤ B) (z : E) (hz : ‖f z‖ ≤ B) :
    ‖f z - f 0‖ ≤ (2*B/a) * ‖z‖ := by
  have haux : ∀ y, ‖f y‖ ≤ B → ‖f y - f 0‖ ≤ 2*B := by
    intro y hy
    refine (norm_sub_le _ _).trans ?_
    linarith [hbound 0 (mem_ball_self ha)]
  by_cases h : ‖z‖ < a
  · have hm : Set.MapsTo f (ball 0 a) (closedBall (f 0) (2*B)) := by
      intro y hy
      rw [mem_closedBall, dist_eq_norm]
      exact haux y (hbound y hy)
    have h' : z ∈ ball (0 : E) a := by simpa [mem_ball] using h
    simpa only [dist_zero_right, dist_eq_norm, sub_zero] using
      Complex.dist_le_div_mul_dist_of_mapsTo_ball hf hm h'
  · refine (haux z hz).trans ?_
    calc
      _ = 2*B/a * a := (div_mul_cancel₀ _ ha.ne').symm
      _ ≤ _ := mul_le_mul_of_nonneg_left (le_of_not_gt h) (by positivity)

private lemma ld_sin_strip {z : ℂ} (hz : |z.im| ≤ 1) : ‖Complex.sin z‖ ≤ 3 := by
  have h (u : ℂ) (hu : |u.im| ≤ 1) : ‖Complex.exp (u * Complex.I)‖ ≤ 3 := by
    rw [Complex.norm_exp, Complex.mul_I_re]
    refine (Real.exp_le_exp.mpr ((neg_le_abs _).trans hu)).trans ?_
    linarith [Real.exp_one_lt_d9]
  have hp := h z hz
  have hn := h (-z) (by simpa using hz)
  rw [Complex.sin, norm_div, norm_mul, Complex.norm_I, mul_one, Complex.norm_ofNat]
  linarith [norm_sub_le (Complex.exp (-z * Complex.I)) (Complex.exp (z * Complex.I))]

private lemma ld_sin_linear {z : ℂ} (hz : |z.im| ≤ 1) : ‖Complex.sin z‖ ≤ 6 * ‖z‖ := by
  have h := ld_first_order (f := Complex.sin) (a := 1) (B := 3)
    (by norm_num) (by norm_num) (by fun_prop)
    (fun w hw => ld_sin_strip ((Complex.abs_im_le_norm w).trans
      (by simpa [Metric.mem_ball] using (Metric.mem_ball.mp hw).le))) z (ld_sin_strip hz)
  norm_num at h
  exact h

theorem ld_cos_perturb {t r : ℝ} {s : ℂ}
    (ht : |t| ≤ r) (hr : r ≤ 8) (hs : ‖s‖ ≤ r/1000) :
    ‖2 * Complex.cos t - 2 * Complex.cos ((t:ℂ)+s)‖ ≤ r^2/8 := by
  have hr' : 0 ≤ r := (abs_nonneg _).trans ht
  have hh : ‖s/2‖ ≤ r/2000 := by
    rw [norm_div, Complex.norm_ofNat]
    linarith
  have hi : |(s/2).im| ≤ 1 := (Complex.abs_im_le_norm _).trans (by linarith)
  have hi' : |((t : ℂ) + s/2).im| ≤ 1 := by simpa using hi
  have hleft : ‖Complex.sin ((t : ℂ) + s/2)‖ ≤ 9*r := by
    refine (ld_sin_linear hi').trans ?_
    have h := norm_add_le (t : ℂ) (s/2)
    rw [Complex.norm_real, Real.norm_eq_abs] at h
    linarith
  have hright : ‖Complex.sin (s/2)‖ ≤ 6*(r/2000) :=
    (ld_sin_linear hi).trans (mul_le_mul_of_nonneg_left hh (by norm_num))
  rw [← mul_sub, Complex.cos_sub_cos, show ((t:ℂ)+(t+s))/2 = (t:ℂ)+s/2 by ring,
    show ((t:ℂ)-(t+s))/2 = -(s/2) by ring, Complex.sin_neg]
  simp only [norm_mul, norm_neg, Complex.norm_ofNat]
  calc
    _ ≤ 2 * (2 * (9*r) * (6*(r/2000))) := by gcongr
    _ ≤ r^2/8 := by nlinarith [sq_nonneg r]

/-- Minoration de Wilson au centre réel, dans la cellule centrée. -/
theorem ld_wilson_center (k : Fin 4 → ℝ) (hk : ∀ i, |k i| ≤ Real.pi) :
    (∑ i, (k i)^2) / 4 ≤ ∑ i, (2 - 2*Real.cos (k i)) := by
  rw [Finset.sum_div]
  refine Finset.sum_le_sum fun i _ => ?_
  have hi := hk i
  have hs : |k i|/4 ≤ Real.sin (|k i|/2) := by
    calc
      _ ≤ |k i|/Real.pi := div_le_div_of_nonneg_left (abs_nonneg _) Real.pi_pos
        Real.pi_lt_four.le
      _ = 2/Real.pi * (|k i|/2) := by ring
      _ ≤ _ := Real.mul_le_sin (by positivity) (by linarith)
  have hsq := pow_le_pow_left₀ (by positivity) hs 2
  have hcos := Real.cos_two_mul (|k i|/2)
  rw [show 2*(|k i|/2) = |k i| by ring, Real.cos_abs] at hcos
  nlinarith [Real.cos_sq_add_sin_sq (|k i|/2), sq_abs (k i)]

/-- Le symbole scalaire dans le disque peut être calculé en déplaçant
uniquement la quatrième coordonnée d'un représentant centré. -/
theorem ld_wilson_lower (k : Fin 4 → ℝ) (hk : ∀ i, |k i| ≤ Real.pi)
    {r : ℝ} (hr : 0 < r) (hr' : r ≤ 8) (he : r^2 = ∑ i, (k i)^2)
    {s : ℂ} (hs : ‖s‖ ≤ r/1000) :
    r^2/8 ≤ ‖((∑ i, (2 - 2*Real.cos (k i))) : ℝ) +
      (2 * Complex.cos (k 3) - 2 * Complex.cos ((k 3 : ℂ) + s))‖ := by
  have ht : |k 3| ≤ r := by
    have hu : (k 3)^2 ≤ ∑ i, (k i)^2 := Finset.single_le_sum (f := fun i => (k i)^2)
      (fun i _ => sq_nonneg _) (Finset.mem_univ _)
    nlinarith [sq_abs (k 3)]
  have h := (Complex.abs_re_le_norm _).trans (ld_cos_perturb ht hr' hs)
  have hlo := (neg_le_abs _).trans h
  refine le_trans ?_ (Complex.re_le_norm _)
  rw [Complex.add_re, Complex.ofReal_re]
  linarith [ld_wilson_center k hk]

/-! De la métrique sur les faces à la forme sur les liens. -/
open Matrix

private lemma ld_self {ι : Type} [Fintype ι] (v : ι → ℂ) :
    (star v ⬝ᵥ v).re = ∑ i, ‖v i‖ ^ 2 := by
  have he (z : ℂ) : (star z * z).re = ‖z‖^2 := by
    rw [mul_comm, Complex.star_def, Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]
  simp only [dotProduct, Pi.star_apply, Complex.re_sum, he]

private lemma ld_quad {ι : Type} [Fintype ι] (D : Matrix ι (Fin 4) ℂ) (v : Fin 4 → ℂ) :
    (star v ⬝ᵥ ((Dᴴ * D) *ᵥ v)).re = ∑ i, ‖(D *ᵥ v) i‖^2 := by
  rw [← mulVec_mulVec, dotProduct_mulVec, ← star_mulVec, ld_self]

private lemma ld_quad_Q {ι : Type} [Fintype ι] (D : Matrix ι (Fin 4) ℂ) (Q : Matrix ι ι ℂ)
    (v : Fin 4 → ℂ) : star v ⬝ᵥ ((Dᴴ * Q * D) *ᵥ v) =
      star (D *ᵥ v) ⬝ᵥ (Q *ᵥ (D *ᵥ v)) := by
  rw [← mulVec_mulVec, ← mulVec_mulVec, dotProduct_mulVec, ← star_mulVec]

/-- Le terme longitudinal peut être représenté par une seule ligne.
L'ellipticité n'est demandée que sur les faces, à fréquence réelle. -/
theorem ld_form_inverse {ι κ : Type} [Fintype ι] [Fintype κ] {w c : ℝ} (hw : 0 < w)
    (hc : 0 < c) (D : Matrix ι (Fin 4) ℂ) (P : Matrix κ (Fin 4) ℂ) (Q : Matrix ι ι ℂ)
    (hflat : Dᴴ * D + Pᴴ * P = (w : ℂ) • (1 : LDMatrix))
    (hell : ∀ u : ι → ℂ, c * (∑ i, ‖u i‖ ^ 2) ≤ (star u ⬝ᵥ (Q *ᵥ u)).re) :
    ∃ J : LDMatrix, ((w : ℂ)⁻¹ • (Dᴴ * Q * D + Pᴴ * P)) * J = 1 ∧ ‖J‖ ≤ 2 / min c 1 := by
  apply ld_inverse (lt_min hc zero_lt_one)
  intro v
  have hreal (b : ℝ) (z : ℂ) : ((b : ℂ) * z).re = b * z.re := by simp
  have he := congrArg (fun M : LDMatrix => (star v ⬝ᵥ (M *ᵥ v)).re) hflat
  rw [add_mulVec, dotProduct_add, Complex.add_re, ld_quad, ld_quad, smul_mulVec, one_mulVec,
    dotProduct_smul, smul_eq_mul, hreal, ld_self] at he
  change min c 1 * _ ≤ (star v ⬝ᵥ (((w : ℂ)⁻¹ • (Dᴴ * Q * D + Pᴴ * P)) *ᵥ v)).re
  rw [smul_mulVec, dotProduct_smul, smul_eq_mul, ← Complex.ofReal_inv, hreal,
    inv_mul_eq_div, le_div_iff₀ hw, add_mulVec, dotProduct_add, Complex.add_re, ld_quad_Q, ld_quad]
  have h₁ := (mul_le_mul_of_nonneg_right (min_le_left c 1)
    (show 0 ≤ ∑ i, ‖(D *ᵥ v) i‖^2 by positivity)).trans (hell (D *ᵥ v))
  have h₂ := mul_le_mul_of_nonneg_right (min_le_right c 1)
    (show 0 ≤ ∑ i, ‖(P *ᵥ v) i‖^2 by positivity)
  linarith only [h₁, h₂, congrArg (fun t => min c 1 * t) he]

/-- Raccord à une écriture du logarithme avec partie réelle du déterminant.
L'hermiticité suffit pour remplacer la norme par la valeur absolue réelle. -/
theorem ld_real_eq {L : ℂ → LDMatrix} {w : ℂ → ℂ} {t v : ℝ}
    (hL : (L t).IsHermitian) (hw : w t = (v : ℂ)) :
    ldReal L w t = Real.log (L t).det.re - 4 * Real.log v := by
  have hdet : star (L t).det = (L t).det := by rw [← Matrix.det_conjTranspose, hL.eq]
  have him : (L t).det.im = 0 := by
    have h := congrArg Complex.im hdet
    simp only [Complex.star_def, Complex.conj_im] at h
    linarith
  have he : ‖(L t).det‖ = |(L t).det.re| := by
    have h : ((L t).det.re : ℂ) = (L t).det := by apply Complex.ext <;> simp [him]
    exact (congrArg norm h).symm.trans (by rw [Complex.norm_real, Real.norm_eq_abs])
  unfold ldReal
  rw [he, hw, Complex.norm_real, Real.norm_eq_abs, Real.log_abs, Real.log_abs]

abbrev LDFace := {p : Fin 4 × Fin 4 // p.1 < p.2}

def ldCurl (g : Fin 4 → ℂ) : Matrix LDFace (Fin 4) ℂ :=
  fun p i => (if i = p.val.2 then g p.val.1 else 0) -
             (if i = p.val.1 then g p.val.2 else 0)

def ldRow (g : Fin 4 → ℂ) : Matrix Unit (Fin 4) ℂ := fun _ i => star (g i)

set_option maxHeartbeats 1500000 in
/-- Identité algébrique de Wilson, valable pour tout vecteur de différences. -/
theorem ld_flat (g : Fin 4 → ℂ) :
    (ldCurl g)ᴴ * ldCurl g + (ldRow g)ᴴ * ldRow g =
      (∑ i, star (g i) * g i) • (1 : LDMatrix) := by
  have hf : (Finset.univ : Finset LDFace) =
      {⟨(0,1), by decide⟩, ⟨(0,2), by decide⟩, ⟨(0,3), by decide⟩,
       ⟨(1,2), by decide⟩, ⟨(1,3), by decide⟩, ⟨(2,3), by decide⟩} := by decide
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, ldCurl, ldRow, hf, Fin.sum_univ_succ] <;> ring

def ldGrad (k : Fin 4 → ℝ) (i : Fin 4) := Complex.exp (Complex.I * (k i : ℂ)) - 1
def ldLam (k : Fin 4 → ℝ) := ∑ i, (2 - 2*Real.cos (k i))

private lemma ld_grad_norm (t : ℝ) :
    star (Complex.exp (Complex.I * (t : ℂ)) - 1) * (Complex.exp (Complex.I * (t : ℂ)) - 1)
      = ((2 - 2 * Real.cos t : ℝ) : ℂ) := by
  rw [mul_comm Complex.I, Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  simp only [Complex.star_def, map_sub, map_add, map_one, map_mul, Complex.conj_ofReal, Complex.conj_I]
  push_cast
  have h := Complex.cos_sq_add_sin_sq (t : ℂ)
  linear_combination h - Complex.sin (t : ℂ)^2 * Complex.I_sq

theorem ld_wilson_identity (k : Fin 4 → ℝ) :
    (ldCurl (ldGrad k))ᴴ * ldCurl (ldGrad k) + (ldRow (ldGrad k))ᴴ * ldRow (ldGrad k) =
      (ldLam k : ℂ) • (1 : LDMatrix) := by
  rw [ld_flat]
  unfold ldGrad ldLam
  rw [Complex.ofReal_sum]
  simp only [ld_grad_norm]

theorem ld_wilson_inverse {c : ℝ} (hc : 0 < c) (k : Fin 4 → ℝ) (hk : 0 < ldLam k)
    (Q : Matrix LDFace LDFace ℂ)
    (hell : ∀ u : LDFace → ℂ, c * (∑ i, ‖u i‖ ^ 2) ≤ (star u ⬝ᵥ (Q *ᵥ u)).re) :
    ∃ J : LDMatrix, ((ldLam k : ℂ)⁻¹ • ((ldCurl (ldGrad k))ᴴ * Q * ldCurl (ldGrad k) +
      (ldRow (ldGrad k))ᴴ * ldRow (ldGrad k))) * J = 1 ∧ ‖J‖ ≤ 2 / min c 1 :=
  ld_form_inverse hk hc _ _ Q (ld_wilson_identity k) hell

/-! Prolongement dans une bande complexe. -/

abbrev LDMom := Fin 4 → ℝ
abbrev LDCMom := Fin 4 → ℂ
abbrev LDSymbol := LDMom → Matrix LDFace LDFace ℂ
abbrev LDExt := LDCMom → Matrix LDFace LDFace ℂ

def ldTube (σ : ℝ) : Set LDCMom := {z | ∀ i, |(z i).im| < σ}

def ldLine (k : LDMom) (z : ℂ) : LDCMom := fun i => if i = 3 then z else k i
def ldSlice (k : LDMom) (t : ℝ) : LDMom := fun i => if i = 3 then t else k i
def ldV (z : LDCMom) : Matrix LDFace (Fin 4) ℂ :=
  ldCurl (fun i => Complex.exp (Complex.I * z i) - 1)
def ldW (k : LDMom) (z : ℂ) : ℂ := (ldLam k : ℂ) +
  (2 * Complex.cos (k 3) - 2 * Complex.cos z)
def ldL (E : LDExt) (k : LDMom) (z : ℂ) : LDMatrix :=
  ldW k z • (1 : LDMatrix) +
  (ldV (-ldLine k z))ᵀ * (E (ldLine k z) - 1) * ldV (ldLine k z)
def ldOneForm (Q : LDSymbol) (k : LDMom) : LDMatrix :=
  (ldCurl (ldGrad k))ᴴ * Q k * ldCurl (ldGrad k) +
    Matrix.of (fun i j => ldGrad k i * star (ldGrad k j))
def ldRelative (Q : LDSymbol) (k : LDMom) : ℝ :=
  Real.log (ldOneForm Q k).det.re - 4 * Real.log (ldLam k)

private lemma ld_tube_linear {ι κ : Type} [Fintype ι] [Fintype κ]
    (hi : Fintype.card ι ≤ 16) (hj : Fintype.card κ ≤ 16)
    {σ B r : ℝ} (hσ : 0 < σ) (hB : 0 < B) (hr : 0 < r)
    (F : LDCMom → Matrix ι κ ℂ)
    (hd : ∀ i j, DifferentiableOn ℂ (fun z => F z i j) (ldTube σ))
    (hb : ∀ z ∈ ldTube σ, ∀ i j, ‖F z i j‖ ≤ B)
    {z : LDCMom} (hz : z ∈ ldTube σ) (hz' : ‖z‖ ≤ 2*r) :
    ‖F z - F 0‖ ≤ (64*B/σ)*r := by
  have sub : ball (0 : LDCMom) σ ⊆ ldTube σ := by
    intro w hw i
    exact (Complex.abs_im_le_norm _).trans_lt ((norm_le_pi_norm w i).trans_lt
      (by simpa [mem_ball] using hw))
  let M := (2*B/σ)*(2*r)
  have he (i : ι) (j : κ) : ‖(F z - F 0) i j‖ ^ 2 ≤ M^2 := by
    apply pow_le_pow_left₀ (norm_nonneg _)
    refine (ld_first_order hσ hB ((hd i j).mono sub)
      (fun w hw => hb w (sub hw) i j) z (hb z hz i j)).trans ?_
    exact mul_le_mul_of_nonneg_left hz' (by positivity)
  rw [Matrix.frobenius_norm_def, ← Real.sqrt_eq_rpow]
  apply Real.sqrt_le_iff.mpr
  refine ⟨by positivity, ?_⟩
  simp only [Real.rpow_two]
  refine (Finset.sum_le_sum (s := Finset.univ) (fun i _ =>
    Finset.sum_le_sum (s := Finset.univ) (fun j _ => he i j))).trans ?_
  simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  have hi' : (Fintype.card ι : ℝ) ≤ 16 := by exact_mod_cast hi
  have hj' : (Fintype.card κ : ℝ) ≤ 16 := by exact_mod_cast hj
  calc
    _ ≤ 16 * (16 * M^2) := by gcongr
    _ = _ := by unfold M; ring

private lemma ld_v_entry (i : LDFace) (j : Fin 4) :
    Differentiable ℂ (fun z => ldV z i j) := by
  unfold ldV ldCurl
  split_ifs <;> fun_prop

private lemma ld_v_bound {σ : ℝ} (z : LDCMom) (hz : z ∈ ldTube σ)
    (i : LDFace) (j : Fin 4) : ‖ldV z i j‖ ≤ 2*(Real.exp σ + 1) := by
  have h (k l : Fin 4) :
      ‖if j = k then Complex.exp (Complex.I * z l) - 1 else 0‖ ≤ Real.exp σ + 1 := by
    split_ifs
    · refine (norm_sub_le _ _).trans ?_
      rw [norm_one, Complex.norm_exp, Complex.I_mul_re]
      exact add_le_add_left (Real.exp_le_exp.mpr ((neg_le_abs _).trans (hz l).le)) 1
    · rw [norm_zero]
      positivity
  unfold ldV ldCurl
  rw [two_mul]
  exact (norm_sub_le _ _).trans (add_le_add (h _ _) (h _ _))

private lemma ld_v_zero : ldV 0 = 0 := by
  ext i j
  simp [ldV, ldCurl]

private lemma ld_face_card : Fintype.card LDFace ≤ 16 := by decide

private lemma ld_v_small {σ B r : ℝ} (hσ : 0 < σ) (hB : 0 < B) (hr : 0 < r)
    (hbig : 2*(Real.exp σ + 1) ≤ B) {z : LDCMom} (hz : z ∈ ldTube σ) (hz' : ‖z‖ ≤ 2*r) :
    ‖ldV z‖ ≤ (64*B/σ)*r := by
  have h := ld_tube_linear ld_face_card (by simp : Fintype.card (Fin 4) ≤ 16)
    hσ hB hr ldV (fun i j => (ld_v_entry i j).differentiableOn)
    (fun w hw i j => (ld_v_bound w hw i j).trans hbig) hz hz'
  simpa only [ld_v_zero, sub_zero] using h

/-! Holomorphie le long de la fréquence variable et géométrie des disques. -/

private lemma ld_tube_open (σ : ℝ) : IsOpen (ldTube σ) := by
  rw [show ldTube σ = ⋂ i, {w : LDCMom | |(w i).im| < σ} by ext w; simp [ldTube]]
  exact isOpen_iInter_of_finite (fun i => isOpen_lt (by fun_prop) continuous_const)

private lemma ld_line_diff (k : LDMom) : Differentiable ℂ (ldLine k) := by
  apply differentiable_pi.mpr
  intro i
  by_cases hi : i = 3 <;> simp [ldLine, hi]

private lemma ld_diff_mat {F : ℂ → LDMatrix} {z : ℂ}
    (h : ∀ i j, DifferentiableAt ℂ (fun w => F w i j) z) :
    DifferentiableAt ℂ F z := by
  let M : (Fin 4 → Fin 4 → ℂ) →ₗ[ℂ] LDMatrix :=
    { toFun := fun A => fun i j => A i j
      map_add' := by intros; rfl
      map_smul' := by intros; rfl }
  have hf : DifferentiableAt ℂ (fun w i j => F w i j) z :=
    differentiableAt_pi.mpr (fun i => differentiableAt_pi.mpr (h i))
  exact M.toContinuousLinearMap.differentiableAt.comp z hf

private lemma ld_diff_L {E : LDExt} {σ : ℝ}
    (hd : ∀ i j, DifferentiableOn ℂ (fun z => E z i j) (ldTube σ))
    (k : LDMom) {z : ℂ} (hz : ldLine k z ∈ ldTube σ) :
    DifferentiableAt ℂ (ldL E k) z := by
  have he (i j : LDFace) : DifferentiableAt ℂ (fun w => E (ldLine k w) i j) z :=
    ((hd i j).differentiableAt ((ld_tube_open σ).mem_nhds hz)).comp z (ld_line_diff k z)
  have hv (i : LDFace) (j : Fin 4) :
      DifferentiableAt ℂ (fun w => ldV (ldLine k w) i j) z :=
    (ld_v_entry i j _).comp z (ld_line_diff k z)
  have hu (i : LDFace) (j : Fin 4) :
      DifferentiableAt ℂ (fun w => ldV (-ldLine k w) i j) z :=
    (ld_v_entry i j _).comp z (ld_line_diff k z).neg
  apply ld_diff_mat
  intro i j
  simp only [ldL, ldW, Matrix.add_apply, Matrix.smul_apply, Matrix.mul_apply,
    Matrix.transpose_apply, Matrix.sub_apply]
  apply DifferentiableAt.fun_add
  · fun_prop
  · apply DifferentiableAt.fun_sum
    intro l _
    apply DifferentiableAt.fun_mul
    · apply DifferentiableAt.fun_sum
      intro m _
      exact (hu m i).mul ((he m l).sub_const _)
    · exact hv l j

private lemma ld_rho {k : LDMom} (hk : ∀ i, |k i| ≤ Real.pi)
    {r : ℝ} (he : r^2 = ∑ i, (k i)^2) : r ≤ 8 := by
  have h : ∑ i, (k i)^2 ≤ ∑ _ : Fin 4, (4 : ℝ)^2 := by
    refine Finset.sum_le_sum fun i _ => ?_
    have hi := (hk i).trans Real.pi_lt_four.le
    nlinarith [sq_abs (k i), pow_le_pow_left₀ (abs_nonneg _) hi 2]
  norm_num at h
  nlinarith

private lemma ld_coord {k : LDMom} {r : ℝ} (hr : 0 < r)
    (he : r^2 = ∑ i, (k i)^2) (i : Fin 4) : |k i| ≤ r := by
  have hu : (k i)^2 ≤ ∑ j, (k j)^2 := Finset.single_le_sum (f := fun j => (k j)^2)
    (fun j _ => sq_nonneg _) (Finset.mem_univ _)
  nlinarith [sq_abs (k i)]

private lemma ld_line_ball {k : LDMom} (hk : ∀ i, |k i| ≤ Real.pi) {σ d r : ℝ} (hσ : 0 < σ)
    (hr : 0 < r) (hr' : r ≤ 8) (he : r^2 = ∑ i, (k i)^2)
    (hdσ : d ≤ σ/8) (hd : d ≤ 1/1000) {z : ℂ} (hz : z ∈ ball (k 3 : ℂ) (d*r)) :
    ldLine k z ∈ ldTube σ ∧ ‖ldLine k z‖ ≤ 2*r ∧ r^2/8 ≤ ‖ldW k z‖ := by
  have hz' : ‖z - (k 3 : ℂ)‖ < d*r := by simpa [mem_ball, dist_eq_norm] using hz
  have hs : ‖z - (k 3 : ℂ)‖ ≤ r/1000 := by
    linarith [mul_le_mul_of_nonneg_right hd hr.le]
  refine ⟨?_, ?_, ?_⟩
  · intro i
    by_cases hi : i = 3
    · have h := (Complex.abs_im_le_norm _).trans_lt hz'
      rw [Complex.sub_im, Complex.ofReal_im, sub_zero] at h
      simp [ldLine, hi]
      linarith [mul_le_mul_of_nonneg_right hdσ hr.le, mul_le_mul_of_nonneg_left hr' hσ.le]
    · simpa [ldLine, hi] using hσ
  · apply (pi_norm_le_iff_of_nonneg (by positivity : 0 ≤ 2*r)).mpr
    intro i
    have hu := ld_coord hr he i
    by_cases hi : i = 3
    · subst i
      simp [ldLine]
      have h := norm_add_le (z - (k 3 : ℂ)) (k 3 : ℂ)
      rw [sub_add_cancel, Complex.norm_real, Real.norm_eq_abs] at h
      linarith
    · simp [ldLine, hi]
      linarith
  · have h := ld_wilson_lower k hk hr hr' he hs
    rw [show (k 3 : ℂ) + (z - k 3) = z by ring] at h
    exact h
/-! Identification sur l'axe réel. -/

private lemma ld_line_real (k : LDMom) (t : ℝ) :
    ldLine k t = fun i => (ldSlice k t i : ℂ) := by
  funext i
  by_cases h : i = 3 <;> simp [ldLine, ldSlice, h]

private lemma ld_w_real (k : LDMom) (t : ℝ) :
    ldW k t = (ldLam (ldSlice k t) : ℂ) := by
  norm_num [ldW, ldLam, ldSlice, Fin.sum_univ_succ, show (2 : Fin 3).succ = (3 : Fin 4) by decide,
    show (0 : Fin 4) ≠ 3 by decide, show (1 : Fin 4) ≠ 3 by decide, show (2 : Fin 4) ≠ 3 by decide]
  ring

private lemma ld_u_real (k : LDMom) :
    (ldV (-(fun i => (k i : ℂ))))ᵀ = (ldCurl (ldGrad k))ᴴ := by
  have he (t : ℝ) : Complex.exp (Complex.I * -(t : ℂ)) - 1 =
      star (Complex.exp (Complex.I * (t : ℂ)) - 1) := by
    rw [Complex.star_def, map_sub, map_one, ← Complex.exp_conj, map_mul, Complex.conj_I,
        Complex.conj_ofReal, neg_mul, mul_neg]
  ext i j
  simp only [transpose_apply, conjTranspose_apply, ldV, ldCurl, ldGrad, Pi.neg_apply, he, star_sub]
  split_ifs <;> simp

private lemma ld_row_real (k : LDMom) :
    Matrix.of (fun i j => ldGrad k i * star (ldGrad k j)) =
      (ldRow (ldGrad k))ᴴ * ldRow (ldGrad k) := by
  ext i j
  simp [mul_apply, ldRow]

private lemma ld_one_form (Q : LDSymbol) (k : LDMom) :
    ldOneForm Q k = (ldCurl (ldGrad k))ᴴ * Q k * ldCurl (ldGrad k) +
      (ldRow (ldGrad k))ᴴ * ldRow (ldGrad k) := by
  unfold ldOneForm
  rw [ld_row_real]

private lemma ld_l_real {E : LDExt} {Q : LDSymbol}
    (he : ∀ k : LDMom, E (fun i => (k i : ℂ)) = Q k) (k : LDMom) (t : ℝ) :
    ldL E k t = ldOneForm Q (ldSlice k t) := by
  rw [ldL, ld_line_real, ld_w_real, he, ld_u_real, ld_one_form, ← ld_wilson_identity]
  have hv : ldV (fun i => (ldSlice k t i : ℂ)) = ldCurl (ldGrad (ldSlice k t)) := rfl
  rw [hv, Matrix.mul_sub, Matrix.mul_one, Matrix.sub_mul]
  abel

theorem ld_relative_line {E : LDExt} {Q : LDSymbol}
    (he : ∀ k : LDMom, E (fun i => (k i : ℂ)) = Q k)
    (hh : ∀ k, (Q k).IsHermitian) (k : LDMom) :
    (fun t => ldRelative Q (ldSlice k t)) = ldReal (ldL E k) (ldW k) := by
  funext t
  have ht : (ldL E k t).IsHermitian := by
    rw [ld_l_real he, ld_one_form]
    unfold IsHermitian
    simp only [conjTranspose_add, conjTranspose_mul, conjTranspose_conjTranspose, (hh _).eq, Matrix.mul_assoc]
  rw [ld_real_eq ht (ld_w_real k t), ld_l_real he]
  rfl
/-! Borne uniforme à partir des hypothèses sur les faces. -/

private lemma ld_symbol_cubic {σ B r : ℝ} (hσ : 0 < σ) (hB : 0 < B) (hr : 0 < r)
    (hbig : 2*(Real.exp σ + 1) ≤ B) {E : LDExt} (h₀ : E 0 = 1)
    (hd : ∀ i j, DifferentiableOn ℂ (fun z => E z i j) (ldTube σ))
    (hb : ∀ z ∈ ldTube σ, ∀ i j, ‖E z i j‖ ≤ B)
    {w : LDCMom} (hw : w ∈ ldTube σ) (hw' : ‖w‖ ≤ 2*r) :
    ‖(ldV (-w))ᵀ * (E w - 1) * ldV w‖ ≤ (64*B/σ)^3*r^3 := by
  have hn : -w ∈ ldTube σ := by
    intro i
    simpa using hw i
  have hQ := ld_tube_linear ld_face_card ld_face_card hσ hB hr E hd hb hw hw'
  rw [h₀] at hQ
  apply ld_cubic hr (by positivity) _ _ _ _ hQ (ld_v_small hσ hB hr hbig hw hw')
  rw [Matrix.frobenius_norm_transpose]
  exact ld_v_small hσ hB hr hbig hn (by simpa using hw')

/-- Lemme 8 à l'ordre six dans la cellule centrée. Les arguments sur `Q`
sont exactement la normalisation à zéro, l'hermiticité, la minoration sur les
faces et le prolongement borné. La périodicité ne sert qu'au repliement. -/
theorem logDet_six {σ C c : ℝ} (hσ : 0 < σ) (hC : 0 < C) (hc : 0 < c) :
    ∃ M : ℝ, 0 < M ∧ ∀ {Q : LDSymbol}, Q 0 = 1 → (∀ k, (Q k).IsHermitian) →
      (∀ k (u : LDFace → ℂ), c * (∑ i, ‖u i‖ ^ 2) ≤
        (∑ i, star (u i) * (∑ j, Q k i j * u j)).re) →
      (∃ E : LDExt, (∀ k : LDMom, E (fun i => (k i : ℂ)) = Q k) ∧
        (∀ i j, DifferentiableOn ℂ (fun z => E z i j) (ldTube σ)) ∧
        (∀ z ∈ ldTube σ, ∀ i j, ‖E z i j‖ ≤ C)) →
      ∀ (k : LDMom), (∀ i, |k i| ≤ Real.pi) → ∀ {r : ℝ}, 0 < r → r^2 = ∑ i, (k i)^2 →
      (∀ j : ℕ, DifferentiableAt ℝ (iteratedDeriv j (fun t => ldRelative Q (ldSlice k t))) (k 3)) ∧
      |iteratedDeriv 6 (fun t => ldRelative Q (ldSlice k t)) (k 3)| ≤ M/r^5 := by
  let B := max C (2*(Real.exp σ + 1))
  have hB : 0 < B := hC.trans_le (le_max_left _ _)
  let a := min (σ/8) (1/1000)
  have ha : 0 < a := by unfold a; positivity
  let K := max ((64*B/σ)^3) (2/min c 1)
  have hK : 0 < K := by unfold K; positivity
  obtain ⟨M, hM, hmain⟩ := logDet_six_uniform ha hK
  refine ⟨M, hM, ?_⟩
  intro Q hQ hh hell hext k hk r hr he
  obtain ⟨E, hE, hd, hb⟩ := hext
  have hr' := ld_rho hk he
  have hb' : ∀ z ∈ ldTube σ, ∀ i j, ‖E z i j‖ ≤ B :=
    fun z hz i j => (hb z hz i j).trans (le_max_left _ _)
  have h₀ : E 0 = 1 := by
    have hu : (fun i => ((0 : LDMom) i : ℂ)) = (0 : LDCMom) := by funext i; simp
    rw [← hu, hE, hQ]
  have hline := @ld_line_ball k hk σ a r hσ hr hr' he (min_le_left _ _) (min_le_right _ _)
  rw [ld_relative_line hE hh k]
  apply hmain
  refine ⟨hr, hr', ?_, ?_, ?_, ?_, ?_⟩
  · intro z hz
    exact ld_diff_L hd k (hline hz).1
  · intro z _
    unfold ldW
    fun_prop
  · intro z hz
    exact (hline hz).2.2
  · intro z hz
    obtain ⟨h₁, h₂, _⟩ := hline hz
    rw [ldL, add_sub_cancel_left]
    exact (ld_symbol_cubic hσ hB hr (le_max_right _ _) h₀ hd hb' h₁ h₂).trans
      (mul_le_mul_of_nonneg_right (le_max_left _ _) (by positivity))
  · have hs : ldSlice k (k 3) = k := by
      funext i
      by_cases hi : i = 3 <;> simp [ldSlice, hi]
    have hpos : 0 < ldLam k := by
      unfold ldLam
      exact lt_of_lt_of_le (by rw [← he]; positivity) (ld_wilson_center k hk)
    rw [ld_w_real, ld_l_real hE, hs, ld_one_form]
    obtain ⟨J, hJ, hJK⟩ := ld_wilson_inverse hc k hpos (Q k) (hell k)
    exact ⟨J, hJ, hJK.trans (le_max_right _ _)⟩

/-! Transport des estimations de la cellule centrée aux relèvements réels. -/

def ldShift (k : LDMom) (n : Fin 4 → ℤ) : LDMom :=
  fun i => k i + 2 * Real.pi * (n i : ℝ)

theorem ld_relative_shift {Q : LDSymbol}
    (hp : ∀ (k : LDMom) (n : Fin 4 → ℤ), Q (ldShift k n) = Q k)
    (k : LDMom) (n : Fin 4 → ℤ) :
    ldRelative Q (ldShift k n) = ldRelative Q k := by
  have hg : ldGrad (ldShift k n) = ldGrad k := by
    funext i
    unfold ldGrad ldShift
    push_cast
    rw [show Complex.I * ((k i : ℂ) + 2 * Real.pi * (n i : ℂ)) =
        Complex.I * k i + (n i : ℂ) * (2 * Real.pi * Complex.I) by ring,
      Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]
  have hw : ldLam (ldShift k n) = ldLam k := by
    unfold ldLam ldShift
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [mul_comm (2 * Real.pi), Real.cos_add_int_mul_two_pi]
  unfold ldRelative ldOneForm
  rw [hg, hp k n, hw]

theorem ld_relative_periodic {Q : LDSymbol}
    (hp : ∀ (k : LDMom) (n : Fin 4 → ℤ), Q (ldShift k n) = Q k)
    (k : LDMom) : Function.Periodic (fun t => ldRelative Q (ldSlice k t)) (2*Real.pi) := by
  intro t
  let n : Fin 4 → ℤ := fun i => if i = 3 then 1 else 0
  have he : ldSlice k (t + 2 * Real.pi) = ldShift (ldSlice k t) n := by
    funext i
    by_cases hi : i = 3 <;> simp [ldSlice, ldShift, hi, n]
  exact (congrArg (ldRelative Q) he).trans (ld_relative_shift hp _ _)

private lemma ld_translate_deriv (f : ℝ → ℝ) (p : ℝ) (j : ℕ) :
    iteratedDeriv j (fun t => f (t-p)) = fun t => iteratedDeriv j f (t-p) := by
  induction j with
  | zero => simp
  | succ j ih =>
    rw [iteratedDeriv_succ, ih, iteratedDeriv_succ]
    funext t
    by_cases hd : DifferentiableAt ℝ (iteratedDeriv j f) (t-p)
    · have h := hd.hasDerivAt.comp_of_eq t ((hasDerivAt_id' t).sub_const p) rfl
      rw [mul_one] at h
      exact h.deriv
    · have hbad : ¬ DifferentiableAt ℝ (fun u => iteratedDeriv j f (u-p)) t := by
        intro h
        have h' := h.hasDerivAt.comp_of_eq (t-p) ((hasDerivAt_id' (t-p)).add_const p)
          (by simp)
        apply hd
        simpa [Function.comp_def] using h'.differentiableAt
      exact (deriv_zero_of_not_differentiableAt hbad).trans
        (deriv_zero_of_not_differentiableAt hd).symm

/-- Pour le repliement, on peut centrer les quatre coordonnées indépendamment
à chaque point du segment. La translation conserve toutes les dérivées. -/
theorem ld_relative_translate {Q : LDSymbol}
    (hp : ∀ (k : LDMom) (n : Fin 4 → ℤ), Q (ldShift k n) = Q k)
    (k : LDMom) (n : Fin 4 → ℤ) (j : ℕ) (x : ℝ)
    (hd : DifferentiableAt ℝ (iteratedDeriv j (fun t => ldRelative Q (ldSlice k t))) x) :
    let F := iteratedDeriv j (fun t => ldRelative Q (ldSlice (ldShift k n) t))
    DifferentiableAt ℝ F (x + 2 * Real.pi * n 3) ∧
    F (x + 2 * Real.pi * n 3) = iteratedDeriv j (fun t => ldRelative Q (ldSlice k t)) x := by
  let p := 2 * Real.pi * (n 3 : ℝ)
  let f := fun t => ldRelative Q (ldSlice k t)
  have he : (fun t => ldRelative Q (ldSlice (ldShift k n) t)) = fun t => f (t-p) := by
    funext t
    have hs : ldSlice (ldShift k n) t = ldShift (ldSlice k (t-p)) n := by
      funext i
      by_cases hi : i = 3 <;> simp [ldSlice, ldShift, hi, p]
    exact (congrArg (ldRelative Q) hs).trans (ld_relative_shift hp _ _)
  dsimp only
  rw [he, ld_translate_deriv]
  constructor
  · have h := hd.hasDerivAt.comp_of_eq (x+p) ((hasDerivAt_id' (x+p)).sub_const p)
      (by simp)
    exact h.differentiableAt
  · change iteratedDeriv j f (x+p-p) = iteratedDeriv j f x
    rw [add_sub_cancel_right]

#print axioms YM.Copies.L7.ld_cauchy_six
#print axioms YM.Copies.L7.ld_normalise
#print axioms YM.Copies.L7.logDet_six_uniform
#print axioms YM.Copies.L7.ld_wilson_inverse
#print axioms YM.Copies.L7.ld_relative_line
#print axioms YM.Copies.L7.logDet_six
#print axioms YM.Copies.L7.ld_relative_periodic
#print axioms YM.Copies.L7.ld_relative_translate

end YM.Copies.L7
