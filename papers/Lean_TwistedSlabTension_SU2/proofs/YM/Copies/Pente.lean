import YM.Copies.Groupe

/-!
# NEW FILE. The Casimir constant and the slope of the coupling for the copies group

`casimir = 8 |Ω|` and `slopeConstant = 11 |Ω| / (3 π²)`: one copy runs with the slope `11/(3π²)` of SU(2).
The trace of `(ad x)²` is computed for one explicit element `x`, supported by one copy: minus one quarter of
this operator is the projection on a plane.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open Matrix Function
open scoped Matrix.Norms.Frobenius InnerProductSpace

/-- The three quaternion units, in the matrix type of the structure `Gauge`. -/
def qa : M2 := SU2.A
def qb : M2 := SU2.B
def qc : M2 := SU2.C
lemma qa_in : qa ∈ S.lie := SU2.a_in
lemma qb_in : qb ∈ S.lie := SU2.b_in
lemma qc_in : qc ∈ S.lie := SU2.c_in
lemma qab : qa * qb - qb * qa = (2:ℝ) • qc := SU2.ab
lemma qac : qa * qc - qc * qa = -((2:ℝ) • qb) := (SU2.negs SU2.C SU2.A).trans (congr_arg Neg.neg SU2.ca)
lemma express {x : M2} (hx : x ∈ S.lie) : ∃ a b c : ℝ, x = a • qa + b • qb + c • qc := SU2.express x hx
lemma entry_bc (a b c : ℝ) : (a • qa + b • qb + c • qc : M2) (0 : Fin 2) (1 : Fin 2) = (b : ℂ) + (c : ℂ) * Complex.I := by
  change (a • SU2.A + b • SU2.B + c • SU2.C : SU2.M) 0 1 = _
  simp [SU2.A, SU2.B, SU2.C, Complex.real_smul]

lemma coords {a b c b' c' : ℝ} (h : (a • qa + b • qb + c • qc : M2) = (0:ℝ) • qa + b' • qb + c' • qc) :
    b = b' ∧ c = c' := by
  have h1 := congr_fun (congr_fun h (0 : Fin 2)) (1 : Fin 2)
  rw [entry_bc, entry_bc] at h1
  have hr := congr_arg Complex.re h1
  have hi := congr_arg Complex.im h1
  simp at hr hi
  exact ⟨hr, hi⟩

lemma qsq : qa * qa = (-1 : ℝ) • (1 : M2) := by
  change (SU2.A * SU2.A : SU2.M) = (-1:ℝ) • (1 : SU2.M)
  ext i j; fin_cases i <;> fin_cases j <;> simp [SU2.A]

section general
variable {G : Gauge} {Ω : Type} [Fintype Ω] [DecidableEq Ω] (D : CopyData G Ω)

/-- the colour vector of the matrix `y` placed in copy `i` -/
def col (i : Ω) (y : M2) : G.Color := G.projectColor (D.J (Pi.single i y))

lemma colorMat_col (i : Ω) {y : M2} (hy : y ∈ S.lie) : G.colorMat (col D i y) = D.J (Pi.single i y) :=
  G.colorMat_project_self (D.lie_of (CopyData.single_lie i hy))

omit [Fintype Ω] in
lemma comm_single (i : Ω) (z : M2) (x : Ω → M2) :
    (Pi.single i z : Ω → M2) * x - x * Pi.single i z = Pi.single i (z * x i - x i * z) := by
  funext j
  by_cases hj : j = i
  · subst hj; simp
  · simp [Pi.single_eq_of_ne hj]

lemma J_comm (i : Ω) (z : M2) (x : Ω → M2) :
    D.J (Pi.single i z) * D.J x - D.J x * D.J (Pi.single i z) = D.J (Pi.single i (z * x i - x i * z)) := by
  rw [← map_mul, ← map_mul, ← map_sub, comm_single]

lemma J_smul (r : ℝ) (i : Ω) (z : M2) : r • D.J (Pi.single i z) = D.J (Pi.single i (r • z)) := by
  have h : (Pi.single i (r • z) : Ω → M2) = r • Pi.single i z := by
    funext j
    by_cases hj : j = i
    · subst hj; simp
    · simp [Pi.single_eq_of_ne hj]
  rw [h]; exact ((D.J.toLinearMap.restrictScalars ℝ).map_smul r _).symm

/-- `(ad a)²` on an arbitrary colour vector, `a` the diagonal unit in copy `i`. -/
lemma ad_ad (i : Ω) (y : G.Color) : ∃ b c : ℝ,
    G.ad (col D i qa) (G.ad (col D i qa) y) = (-4:ℝ) • (b • col D i qb + c • col D i qc) ∧
    (y = col D i qb → b = 1 ∧ c = 0) ∧ (y = col D i qc → b = 0 ∧ c = 1) := by
  obtain ⟨x,hx,hl⟩ := D.of_lie (G.colorMat_mem y)
  obtain ⟨a,b,c,he⟩ := express (hl i)
  refine ⟨b,c,?_,?_,?_⟩
  · apply G.colorMat_injective
    rw [G.colorMat_ad, G.colorMat_ad, colorMat_col D i qa_in, hx, map_smul, map_add, map_smul, map_smul,
      colorMat_col D i qb_in, colorMat_col D i qc_in, J_comm, J_comm, Pi.single_eq_same,
      J_smul, J_smul, ← map_add, ← Pi.single_add, J_smul]
    congr 2
    have e1 : qa * x i - x i * qa = b • ((2:ℝ) • qc) - c • ((2:ℝ) • qb) := by
      calc
        _ = b • (qa * qb - qb * qa) + c • (qa * qc - qc * qa) := by
          rw [he]; simp only [mul_add, add_mul, mul_smul_comm, smul_mul_assoc, smul_sub]; abel
        _ = _ := by rw [qab, qac, smul_neg, sub_eq_add_neg]
    rw [e1]
    calc
      _ = (b*2) • (qa * qc - qc * qa) - (c*2) • (qa * qb - qb * qa) := by
        simp only [mul_sub, sub_mul, mul_smul_comm, smul_mul_assoc, smul_sub, smul_smul]; abel
      _ = _ := by rw [qab, qac]; module
  · rintro rfl
    rw [colorMat_col D i qb_in] at hx
    have h := congr_fun (D.inj hx) i
    rw [Pi.single_eq_same, he] at h
    exact coords (h.symm.trans (by module : qb = (0:ℝ) • qa + (1:ℝ) • qb + (0:ℝ) • qc))
  · rintro rfl
    rw [colorMat_col D i qc_in] at hx
    have h := congr_fun (D.inj hx) i
    rw [Pi.single_eq_same, he] at h
    exact coords (h.symm.trans (by module : qc = (0:ℝ) • qa + (0:ℝ) • qb + (1:ℝ) • qc))

/-- The trace of `(ad a)²` is `-8`. -/
lemma trace_ad (i : Ω) : LinearMap.trace ℝ G.Color (G.ad (col D i qa) * G.ad (col D i qa)) = -8 := by
  let T : Module.End ℝ G.Color := G.ad (col D i qa) * G.ad (col D i qa)
  let v : Fin 2 → G.Color := ![col D i qb, col D i qc]
  let W : Submodule ℝ G.Color := Submodule.span ℝ (Set.range v)
  have hb : col D i qb ∈ W := Submodule.subset_span ⟨0, rfl⟩
  have hc : col D i qc ∈ W := Submodule.subset_span ⟨1, rfl⟩
  have hT (y : G.Color) : ∃ b c : ℝ, T y = (-4:ℝ) • (b • col D i qb + c • col D i qc) ∧
      (y = col D i qb → b = 1 ∧ c = 0) ∧ (y = col D i qc → b = 0 ∧ c = 1) := ad_ad D i y
  have hTb : T (col D i qb) = (-4:ℝ) • col D i qb := by
    obtain ⟨b,c,h,h1,-⟩ := hT (col D i qb)
    obtain ⟨rfl,rfl⟩ := h1 rfl
    rw [h, one_smul, zero_smul, add_zero]
  have hTc : T (col D i qc) = (-4:ℝ) • col D i qc := by
    obtain ⟨b,c,h,-,h1⟩ := hT (col D i qc)
    obtain ⟨rfl,rfl⟩ := h1 rfl
    rw [h, one_smul, zero_smul, zero_add]
  let P : Module.End ℝ G.Color := (-(1/4:ℝ)) • T
  have hP : LinearMap.IsProj W P := by
    constructor
    · intro y
      obtain ⟨b,c,h,-⟩ := hT y
      change (-(1/4:ℝ)) • T y ∈ W
      rw [h]
      exact W.smul_mem _ (W.smul_mem _ (W.add_mem (W.smul_mem _ hb) (W.smul_mem _ hc)))
    · intro y hy
      have hle : W ≤ LinearMap.eqLocus P LinearMap.id := by
        refine Submodule.span_le.mpr ?_
        rintro _ ⟨k,rfl⟩
        fin_cases k
        · change (-(1/4:ℝ)) • T (col D i qb) = col D i qb
          rw [hTb, smul_smul]; norm_num
        · change (-(1/4:ℝ)) • T (col D i qc) = col D i qc
          rw [hTc, smul_smul]; norm_num
      exact hle hy
  have hli : LinearIndependent ℝ v := by
    rw [LinearIndependent.pair_iff]
    intro s t hst
    have h := congr_arg G.colorMat hst
    rw [map_add, map_smul, map_smul, colorMat_col D i qb_in, colorMat_col D i qc_in, map_zero, J_smul, J_smul,
      ← map_add, ← Pi.single_add] at h
    have h' := congr_fun (D.inj (h.trans (map_zero D.J).symm)) i
    rw [Pi.single_eq_same] at h'
    have : (0:ℝ) • qa + s • qb + t • qc = (0:ℝ) • qa + (0:ℝ) • qb + (0:ℝ) • qc := by
      rw [show (0:ℝ) • qa + s • qb + t • qc = s • qb + t • qc by module, h']; simp
    exact coords this
  have hrank : Module.finrank ℝ W = 2 := by
    have := finrank_span_eq_card hli
    simpa using this
  have htr : LinearMap.trace ℝ G.Color P = 2 := by
    rw [hP.trace, hrank]; norm_num
  have : LinearMap.trace ℝ G.Color P = (-(1/4:ℝ)) * LinearMap.trace ℝ G.Color T := by
    change LinearMap.trace ℝ G.Color ((-(1/4:ℝ)) • T) = _
    rw [map_smul, smul_eq_mul]
  change LinearMap.trace ℝ G.Color T = -8
  rw [this] at htr
  linarith
end general

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

lemma repDim_groupe : (groupe Ω).repDim = 8 * Fintype.card Ω := by
  change dimIdx Ω + 1 = _
  rw [dimIdx_succ]
  have h2 : Fintype.card (Fin S.repDim) = 2 := Fintype.card_fin _
  rw [Fintype.card_prod, Fintype.card_prod, h2, Fintype.card_prod, ZMod.card]
  ring

lemma norm_col (i : Ω) : ⟪col (donnees Ω) i qa, col (donnees Ω) i qa⟫_ℝ = ((Fintype.card Ω : ℕ) : ℝ)⁻¹ := by
  have hk : (0:ℝ) < (Fintype.card Ω : ℕ) := by exact_mod_cast Fintype.card_pos_iff.mpr ⟨i⟩
  have h := (groupe Ω).trace_color (col (donnees Ω) i qa) (col (donnees Ω) i qa)
  rw [colorMat_col (donnees Ω) i qa_in, ← map_mul, ← Pi.single_mul, qsq] at h
  have ht : ((donnees Ω).J (Pi.single i ((-1:ℝ) • (1:M2)))).trace = -8 := by
    change (ρ Ω (J0 (Pi.single i ((-1:ℝ) • (1:M2))))).trace = -8
    rw [trace_ρ, Matrix.trace]
    simp only [Matrix.diag_apply, J0_apply, if_true]
    rw [Fintype.sum_prod_type]
    have hs (s : Fin S.repDim) : ∑ p : Ω × V, (Pi.single i ((-1:ℝ) • (1:M2)) : Ω → M2) p.1 s s = -4 := by
      rw [Fintype.sum_prod_type, Finset.sum_eq_single i]
      · simp only [Pi.single_eq_same, Finset.sum_const, Finset.card_univ]
        rw [show Fintype.card V = 4 from by rw [Fintype.card_prod, ZMod.card]]
        simp [Matrix.smul_apply]
      · intro j _ hj
        simp only [Pi.single_eq_of_ne hj]; simp
      · simp
    simp only [hs, Finset.sum_const, Finset.card_univ]
    rw [show Fintype.card (Fin S.repDim) = 2 from Fintype.card_fin _]
    norm_num
  have hd : (((groupe Ω).repDim : ℕ) : ℝ) = 8 * (Fintype.card Ω : ℕ) := by
    exact_mod_cast repDim_groupe Ω
  rw [ht, hd] at h
  have h8 : (8:ℝ) = 8 * (Fintype.card Ω : ℕ) * ⟪col (donnees Ω) i qa, col (donnees Ω) i qa⟫_ℝ := by
    have : -(-8 : ℂ).re = (8:ℝ) := by norm_num
    rw [← h, this]
  refine eq_inv_of_mul_eq_one_right ?_
  linarith

/-- **The Casimir constant of the copies group.** -/
theorem casimir_groupe : (groupe Ω).casimir = 8 * (Fintype.card Ω : ℕ) := by
  have hk : (0:ℝ) < (Fintype.card Ω : ℕ) := by exact_mod_cast Fintype.card_pos_iff.mpr ⟨(0:Ω)⟩
  have h := Gauge.trace_adjoint (groupe_simple Ω) (col (donnees Ω) 0 qa) (col (donnees Ω) 0 qa)
  rw [trace_ad (donnees Ω) 0, norm_col Ω 0] at h
  field_simp at h
  linarith

/-- **The slope of the coupling of the copies group**: `11/(3π²)` for each copy. -/
theorem slope_groupe : (groupe Ω).slopeConstant = (Fintype.card Ω : ℕ) * (11 / (3 * Real.pi^2)) := by
  unfold Gauge.slopeConstant
  rw [casimir_groupe]
  have := Real.pi_pos
  field_simp
  ring
end YM.Copies
