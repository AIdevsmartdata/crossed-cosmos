import YM.Copies.L7.DeveloppementOndes

/-! The averaged signed-channel Gram matrix, with bounds independent of the side. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Dev
open YM.Lattice YM.Wilson YM.RG
open scoped ComplexOrder
variable {G : Gauge} {P : PathData G} {p : Clip} {w C Λ : ℝ}

theorem card_signed : Fintype.card Signed = 384 := by
  let e : Signed ≃ Equiv.Perm Axis × (Axis → Bool) :=
    ⟨fun s => (s.perm,s.flip),fun x => ⟨x.1,x.2⟩,fun _ => rfl,fun _ => rfl⟩
  rw [Fintype.card_congr e,Fintype.card_prod,Fintype.card_perm,Fintype.card_fun]
  norm_num [Axis,Nat.factorial]

theorem row_zero (P : PathData G) (σ : Signed) (q i : PlaqAxes) :
    rowSymbol P.row σ 0 q (i.rotate σ) = ((P.symbol0 q i * faceSign σ i : ℝ) : ℂ) := by
  unfold rowSymbol PathData.symbol0
  rw [← tsum_mul_right,Complex.ofReal_tsum]
  refine tsum_congr fun n => ?_
  by_cases hi : (P.row q n).2.plaq = i
  · simp [input,coeff,hi]
  · have hn : (P.row q n).2.plaq.rotate σ ≠ i.rotate σ :=
      (PlaqAxes.transform σ).injective.ne hi
    simp [input,hi,hn]

theorem gram_zero (h : P.metric_zero p) (σ : Signed) :
    (rowSymbol P.row σ 0).conjTranspose * rowSymbol P.row σ 0 =
      1 - (p.direct : ℂ) • (1 : Matrix PlaqAxes PlaqAxes ℂ) := by
  apply Matrix.ext
  intro i j
  obtain ⟨i,rfl⟩ := (PlaqAxes.transform σ).surjective i
  obtain ⟨j,rfl⟩ := (PlaqAxes.transform σ).surjective j
  rw [Matrix.mul_apply,Matrix.sub_apply,Matrix.smul_apply,Matrix.one_apply]
  simp only [Equiv.apply_eq_iff_eq]
  simp only [Matrix.conjTranspose_apply, show ⇑(PlaqAxes.transform σ) = PlaqAxes.rotate σ from rfl,
    row_zero,Complex.star_def,Complex.conj_ofReal,← Complex.ofReal_mul,← Complex.ofReal_sum]
  have hs : (∑ k, P.symbol0 k i * faceSign σ i * (P.symbol0 k j * faceSign σ j)) =
      (∑ k, P.symbol0 k i * P.symbol0 k j) * (faceSign σ i * faceSign σ j) := by
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun _ _ => by ring
  rw [hs]
  have hz := h i j
  by_cases hij : i = j
  · subst j
    have hu : faceSign σ i * faceSign σ i = 1 := by
      rw [← sq,← sq_abs,faceSign_abs,one_pow]
    simp only [if_true] at hz
    rw [hu,mul_one,eq_sub_of_add_eq' hz]
    simp
  · simp [hij] at hz
    simp [hij,hz]

theorem metric_zero (h : P.metric_zero p) : symbol p.direct P.row 0 = 1 := by
  unfold symbol
  simp only [gram_zero h,Finset.sum_const,Finset.card_univ,card_signed]
  rw [← Nat.cast_smul_eq_nsmul ℂ,smul_smul,
    show (1/384:ℂ)* ((384:ℕ):ℂ) = 1 by norm_num,one_smul]
  abel

theorem hermitian (c : ℝ) (row : Rangs) (k : Mom) : (symbol c row k).IsHermitian := by
  simp [Matrix.IsHermitian,symbol,Matrix.conjTranspose_sum]

theorem elliptic (c : ℝ) (row : Rangs) (k : Mom) (v : PlaqAxes → ℂ) :
    c * (∑ i, ‖v i‖ ^ 2) ≤ (star v ⬝ᵥ (symbol c row k).mulVec v).re := by
  have hn : (star v ⬝ᵥ v).re = ∑ i, ‖v i‖ ^ 2 := by
    rw [dotProduct,Complex.re_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Pi.star_apply,mul_comm,Complex.star_def,Complex.mul_conj,Complex.ofReal_re,
      Complex.normSq_eq_norm_sq]
  have hp (σ : Signed) : 0 ≤ star v ⬝ᵥ
      ((rowSymbol row σ k).conjTranspose * rowSymbol row σ k).mulVec v :=
    (Matrix.posSemidef_conjTranspose_mul_self _).dotProduct_mulVec_nonneg _
  have hs := Complex.re_le_re (Finset.sum_nonneg (s := Finset.univ) fun σ _ => hp σ)
  rw [Complex.zero_re] at hs
  rw [symbol,Matrix.add_mulVec,Matrix.smul_mulVec,Matrix.one_mulVec,Matrix.smul_mulVec,
    Matrix.sum_mulVec,dotProduct_add,dotProduct_smul,dotProduct_smul,dotProduct_sum,
    smul_eq_mul,smul_eq_mul,Complex.add_re,Complex.mul_re,hn,Complex.ofReal_re,Complex.ofReal_im,
    zero_mul,sub_zero]
  refine le_add_of_nonneg_right ?_
  rw [show (1/384 : ℂ) = ((1/384 : ℝ) : ℂ) by norm_num,Complex.mul_re,
    Complex.ofReal_re,Complex.ofReal_im,zero_mul,sub_zero]
  exact mul_nonneg (by norm_num) hs

def extended (c : ℝ) (row : Rangs) : CSymbol :=
  fun z => (c:ℂ) • (1 : Matrix PlaqAxes PlaqAxes ℂ) +
    (1/384:ℂ) • ∑ σ : Signed, (waves row σ (-z)).transpose * waves row σ z

theorem extended_real (c : ℝ) (row : Rangs) (k : Mom) :
    extended c row (embed k) = symbol c row k := by
  simp only [extended,symbol,waves_conj,waves_real]

theorem tube_neg {t : ℝ} {z : CMom} (hz : z ∈ tube t) : -z ∈ tube t :=
  fun i => by simpa using hz i

theorem extended_diff (h : P.Bounds p w C Λ) (i j : PlaqAxes) :
    DifferentiableOn ℂ (fun z => extended p.direct P.row z i j) (tube (w/2)) := by
  have hd (σ : Signed) (q : PlaqAxes) :
      DifferentiableOn ℂ (fun z => waves P.row σ (-z) q i) (tube (w/2)) :=
    (waves_diff (row := P.row) (q := q) h.width (h.rows q) σ i).comp
      differentiableOn_id.neg (fun _ hz => tube_neg hz)
  simp only [extended,Matrix.add_apply,Matrix.smul_apply,smul_eq_mul,Matrix.sum_apply,
    Matrix.mul_apply,Matrix.transpose_apply]
  refine (differentiableOn_const _).add ((differentiableOn_const _).mul ?_)
  exact DifferentiableOn.fun_sum fun σ _ => DifferentiableOn.fun_sum fun q _ =>
    (hd σ q).mul (waves_diff (row := P.row) (q := q) h.width (h.rows q) σ j)

theorem extended_estimate (h : P.Bounds p w C Λ) {z : CMom} (hz : z ∈ tube (w/2))
    (i j : PlaqAxes) : ‖extended p.direct P.row z i j‖ ≤
      p.direct + (Fintype.card PlaqAxes : ℝ) * C^2 := by
  have hd : ∀ q, Budget P.row w C q := h.rows
  have hc : 0 ≤ C := (norm_nonneg _).trans (waves_estimate h.width (hd i) 1 i hz).2
  have hm (σ : Signed) : ‖((waves P.row σ (-z)).transpose * waves P.row σ z) i j‖ ≤
      (Fintype.card PlaqAxes : ℝ) * C^2 := by
    rw [Matrix.mul_apply]
    apply (norm_sum_le _ _).trans
    have hu : (Fintype.card PlaqAxes : ℝ) * C^2 = ∑ _ : PlaqAxes, C^2 := by simp
    rw [hu]
    refine Finset.sum_le_sum fun q _ => ?_
    rw [Matrix.transpose_apply,norm_mul,sq]
    exact mul_le_mul (waves_estimate h.width (hd q) σ i (tube_neg hz)).2
      (waves_estimate h.width (hd q) σ j hz).2 (norm_nonneg _) hc
  rw [extended,Matrix.add_apply,Matrix.smul_apply,Matrix.smul_apply,Matrix.sum_apply]
  refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
  · rw [norm_smul,Complex.norm_real,Real.norm_eq_abs,abs_of_pos p.quadratic_pos,
      Matrix.one_apply]
    split <;> simp [p.quadratic_pos.le]
  · rw [norm_smul,norm_div,norm_one]
    refine (mul_le_mul_of_nonneg_left ((norm_sum_le _ _).trans
      (Finset.sum_le_sum fun σ _ => hm σ)) (by positivity)).trans ?_
    simp only [Finset.sum_const,Finset.card_univ,card_signed,nsmul_eq_mul]
    norm_num
    linarith

theorem admissible (h : P.Bounds p w C Λ) :
    Admissible (symbol p.direct P.row) (w/2)
      (p.direct + (Fintype.card PlaqAxes : ℝ) * C^2) p.direct := by
  have hp := p.quadratic_pos
  refine ⟨half_pos h.width,by positivity,hp,metric_zero h.metric,?_,hermitian _ _,
    elliptic _ _,extended _ _,extended_real _ _,extended_diff h,fun _ hz => extended_estimate h hz⟩
  intro k l
  simp only [symbol,row_periodic]

theorem entry_bound {Q : Symbol} {a : ℝ} (h : Admissible Q w C a)
    (k : Mom) (i j : Face) : ‖Q k i j‖ ≤ C := by
  obtain ⟨E,hR,_,hE⟩ := h.extension
  rw [← hR]
  exact hE _ (fun d => by simpa using h.strip_pos) i j

section level
variable {st : Stage} {θ x : ℝ} {b : Side} {R : Rep (groupe Om) b}

theorem level_bounds (h : LevelZero st θ x R) :
    R.path.Bounds st.clip st.width st.paths (2 * mon x ^ θ) := by
  rw [← h.clip]
  exact h.good.paths

theorem level_admissible (h : LevelZero st θ x R) :
    Admissible (symbol st.clip.direct R.path.row) (st.width/2)
      (st.clip.direct + (Fintype.card PlaqAxes : ℝ) * st.paths^2) st.clip.direct :=
  admissible (level_bounds h)

end level

#print axioms admissible
#print axioms level_admissible
end YM.Copies.L7.Dev
