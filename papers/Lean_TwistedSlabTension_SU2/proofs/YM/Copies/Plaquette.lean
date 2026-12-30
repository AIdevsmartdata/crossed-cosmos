import YM.Copies.Classe
import YM.Copies.Pente

/-!
# NEW FILE. The Wilson action of the copies theory in SU(2) variables

A field `elt (x e) (s e)` with SU(2) variables `x` and finite parts `s`. If the finite part is flat at a face, the
price of the plaquette is the mean over the copies `k` of the SU(2) prices of the lifted plaquettes, with the
sign `twist` coming from the Pauli matrices. The copy index is translated when the path crosses a link with
a nonzero translation: this is the parallel transport on the covering.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius BigOperators Topology

variable {Ω : Type} [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

def sg (b b' : Fin3 Ω) : ℤ := sgn b.2.2 b'.2.1
omit [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω] in
lemma sg_or (b b' : Fin3 Ω) : sg b b' = 1 ∨ sg b b' = -1 := sgn_or _ _
omit [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω] in
lemma sg_sq (b b' : Fin3 Ω) : sg b b' * sg b b' = 1 := sgn_sq _ _

lemma T_T (g g' : Ω → S.El) (b b' : Fin3 Ω) :
    T Ω g b.1 b.2.1 b.2.2 * T Ω g' b'.1 b'.2.1 b'.2.2 =
      (sg b b' : ℂ) • (ρ Ω (J0 fun i => S.mat (g i * g' (i - b.1))) * T Ω 1 (b+b').1 (b+b').2.1 (b+b').2.2) := by
  rw [T_pauli]
  unfold T
  rw [← map_mul, ← map_mul, ← map_smul]
  congr 1
  calc
    _ = J0 (fun i => S.mat (g i)) * (B b.1 b.2.1 b.2.2 * J0 (fun i => S.mat (g' i))) * B b'.1 b'.2.1 b'.2.2 := by simp only [mul_assoc]
    _ = J0 (fun i => S.mat (g i)) * J0 (fun i => S.mat (g' (i - b.1))) * (B b.1 b.2.1 b.2.2 * B b'.1 b'.2.1 b'.2.2) := by
      rw [B_J]; simp only [mul_assoc]
    _ = _ := by
      rw [B_B, mul_smul_comm, ← map_mul]
      congr 3

/-- The lifted plaquette of copy `k`. -/
def liftPlaq (g₁ g₂ g₃ g₄ : Ω → S.El) (b₁ b₄ : Fin3 Ω) (k : Ω) : S.El :=
  g₁ k * g₂ (k - b₁.1) * (g₃ (k - b₄.1))⁻¹ * (g₄ k)⁻¹

lemma face_mt (g₁ g₂ g₃ g₄ : Ω → S.El) (b₁ b₂ b₃ b₄ : Fin3 Ω) (hb : b₁ + b₂ = b₄ + b₃) :
    mt Ω (elt g₁ b₁ * elt g₂ b₂ * (elt g₃ b₃)⁻¹ * (elt g₄ b₄)⁻¹) =
      ((sg b₁ b₂ * sg b₄ b₃ : ℤ) : ℂ) • ρ Ω (J0 fun k => S.mat (liftPlaq g₁ g₂ g₃ g₄ b₁ b₄ k)) := by
  -- compare with the product of the other two links
  have h1 : mt Ω (elt g₁ b₁ * elt g₂ b₂) = (sg b₁ b₂ : ℂ) •
      (ρ Ω (J0 fun i => S.mat (g₁ i * g₂ (i - b₁.1))) * T Ω 1 (b₁+b₂).1 (b₁+b₂).2.1 (b₁+b₂).2.2) := by
    rw [mt_mul, mt_elt, mt_elt, T_T]
  have h2 : mt Ω (elt g₄ b₄ * elt g₃ b₃) = (sg b₄ b₃ : ℂ) •
      (ρ Ω (J0 fun i => S.mat (g₄ i * g₃ (i - b₄.1))) * T Ω 1 (b₁+b₂).1 (b₁+b₂).2.1 (b₁+b₂).2.2) := by
    rw [mt_mul, mt_elt, mt_elt, T_T, hb]
  let W := T Ω 1 (b₁+b₂).1 (b₁+b₂).2.1 (b₁+b₂).2.2
  have hW : W * star W = 1 := Matrix.mem_unitaryGroup_iff.mp (T_mem Ω 1 _ _ _)
  have h3 : mt Ω (elt g₁ b₁ * elt g₂ b₂ * (elt g₃ b₃)⁻¹ * (elt g₄ b₄)⁻¹) =
      mt Ω (elt g₁ b₁ * elt g₂ b₂) * star (mt Ω (elt g₄ b₄ * elt g₃ b₃)) := by
    rw [← mt_inv, ← mt_mul, mul_inv_rev]; simp only [mul_assoc]
  rw [h3, h1, h2, star_smul, star_mul, smul_mul_assoc, mul_smul_comm, smul_smul]
  have h4 : ∀ X Y : Matrix (Fin (dimIdx Ω + 1)) (Fin (dimIdx Ω + 1)) ℂ, X * W * (star W * Y) = X * Y := by
    intro X Y; rw [mul_assoc, ← mul_assoc W, hW, one_mul]
  rw [h4, star_ρ, star_J0, ← map_mul, ← map_mul]
  congr 1
  · push_cast; simp
  · congr 2
    funext k
    change S.mat (g₁ k * g₂ (k - b₁.1)) * star (S.mat (g₄ k * g₃ (k - b₄.1))) = _
    rw [← S.mat_inv, ← S.mat_mul, mul_inv_rev]
    unfold liftPlaq
    congr 1; group

lemma trace_J (y : Ω → M2) : (ρ Ω (J0 y)).trace = 4 * ∑ k, (y k).trace := by
  rw [trace_ρ, Matrix.trace, Fintype.sum_prod_type]
  simp only [Matrix.diag_apply, J0_apply, if_true]
  rw [Finset.sum_comm, Fintype.sum_prod_type]
  simp only [Finset.sum_const, Finset.card_univ]
  rw [show Fintype.card V = 4 by decide, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [nsmul_eq_mul]; rfl

lemma rep_groupe : ((groupe Ω).repDim : ℝ) = 8 * Fintype.card Ω := by
  have h : (groupe Ω).repDim = Fintype.card (Idx Ω) := dimIdx_succ Ω
  rw [h, Fintype.card_prod, Fintype.card_prod, show Fintype.card V = 4 by decide, Fintype.card_fin]
  have : S.repDim = 2 := rfl
  rw [this]; push_cast; ring

/-- The SU(2) price with a sign. -/
def priceZ (z : ℤ) (u : S.El) : ℝ := 1 - (z:ℝ) * (S.mat u).trace.re / 2

lemma priceZ_one (u : S.El) : priceZ 1 u = S.price u := by
  unfold priceZ Gauge.price
  have : (S.repDim : ℝ) = 2 := by norm_num [show S.repDim = 2 from rfl]
  rw [this]; simp

/-- **The price of a plaquette is the mean of the SU(2) prices of its lifts.** -/
theorem price_lift (g₁ g₂ g₃ g₄ : Ω → S.El) (b₁ b₂ b₃ b₄ : Fin3 Ω) (hb : b₁ + b₂ = b₄ + b₃) :
    (groupe Ω).price (elt g₁ b₁ * elt g₂ b₂ * (elt g₃ b₃)⁻¹ * (elt g₄ b₄)⁻¹) =
      (Fintype.card Ω : ℝ)⁻¹ * ∑ k, priceZ (sg b₁ b₂ * sg b₄ b₃) (liftPlaq g₁ g₂ g₃ g₄ b₁ b₄ k) := by
  have hc : (0:ℝ) < Fintype.card Ω := by
    haveI : Nonempty Ω := ⟨0⟩
    exact_mod_cast Fintype.card_pos
  have ht : ((groupe Ω).mat (elt g₁ b₁ * elt g₂ b₂ * (elt g₃ b₃)⁻¹ * (elt g₄ b₄)⁻¹)).trace.re =
      ((sg b₁ b₂ * sg b₄ b₃ : ℤ) : ℝ) * (4 * ∑ k, (S.mat (liftPlaq g₁ g₂ g₃ g₄ b₁ b₄ k)).trace.re) := by
    change (mt Ω _).trace.re = _
    rw [face_mt _ _ _ _ _ _ _ _ hb, Matrix.trace_smul, trace_J, smul_eq_mul, ← Complex.ofReal_intCast, Complex.re_ofReal_mul]
    congr 1
    rw [show (4:ℂ) = ((4:ℝ):ℂ) by norm_num, Complex.re_ofReal_mul, Complex.re_sum]
  unfold Gauge.price
  rw [ht, rep_groupe]
  simp only [priceZ, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one, ← Finset.sum_div, ← Finset.mul_sum]
  field_simp
  ring

variable {n : Side}

/-- The finite part `s` is flat at every face. -/
def FlatPart (s : Edge (Site n) → Fin3 Ω) : Prop := ∀ p : Face (Per n),
  s (p.1, p.2.val.1) + s (p.1 + step p.2.val.1, p.2.val.2) = s (p.1, p.2.val.2) + s (p.1 + step p.2.val.2, p.2.val.1)

/-- The sign of a face. -/
def twist (s : Edge (Site n) → Fin3 Ω) (p : Face (Per n)) : ℤ :=
  sg (s (p.1, p.2.val.1)) (s (p.1 + step p.2.val.1, p.2.val.2)) * sg (s (p.1, p.2.val.2)) (s (p.1 + step p.2.val.2, p.2.val.1))

/-- The SU(2) plaquette on the covering above the face `p`, starting at the copy `k`. -/
def coverPlaq (s : Edge (Site n) → Fin3 Ω) (x : Edge (Site n) → Ω → S.El) (p : Face (Per n)) (k : Ω) : S.El :=
  x (p.1, p.2.val.1) k * x (p.1 + step p.2.val.1, p.2.val.2) (k - (s (p.1, p.2.val.1)).1) *
    (x (p.1 + step p.2.val.2, p.2.val.1) (k - (s (p.1, p.2.val.2)).1))⁻¹ * (x (p.1, p.2.val.2) k)⁻¹

/-- The SU(2) Wilson action on the covering, with signs. -/
def coverEnergy (s : Edge (Site n) → Fin3 Ω) (x : Edge (Site n) → Ω → S.El) : ℝ :=
  ∑ p : Face (Per n), ∑ k, priceZ (twist s p) (coverPlaq s x p k)

/-- **The Wilson action is the SU(2) Wilson action on the covering, divided by the number of copies.** -/
theorem energy_cover {s : Edge (Site n) → Fin3 Ω} (hs : FlatPart s) (x : Edge (Site n) → Ω → S.El) :
    energy (G := groupe Ω) (fun e => elt (x e) (s e)) = (Fintype.card Ω : ℝ)⁻¹ * coverEnergy s x := by
  unfold energy coverEnergy
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun p _ => ?_
  unfold faceValue
  rw [face_eq]
  exact price_lift _ _ _ _ _ _ _ _ (hs p)

/-- **The covering formula for one finite part.** The integral of the Wilson weight of the copies theory over the
fields with finite part `s` is the SU(2) partition function on the covering, at the coupling `β / |Ω|`, for a measure
of the SU(2) variables which does not depend on `s`. -/
theorem over_cover {s : Edge (Site n) → Fin3 Ω} (hs : FlatPart s) (β : ℝ) :
    ∫ U in Over Ω s, bare β U ∂prior (groupe Ω) n =
      ∫ x, Real.exp (-(β / Fintype.card Ω) * coverEnergy s x) ∂haarE Ω n := by
  rw [field_measure]
  have hm : Measurable fun (x : Edge (Site n) → Ω → S.El) (e : Edge (Site n)) => elt (x e) (s e) := by
    refine measurable_pi_lambda _ fun e => ?_
    have : (fun x : Edge (Site n) → Ω → S.El => elt (x e) (s e)) = fun x => emb Ω (x e) * elt 1 (s e) :=
      funext fun x => elt_eq Ω (x e) (s e)
    rw [this]
    exact ((emb_cont Ω).mul continuous_const).measurable.comp (measurable_pi_apply e)
  rw [integral_map hm.aemeasurable (measurable_bare β).aestronglyMeasurable]
  refine integral_congr_ae (Eventually.of_forall fun x => ?_)
  change Real.exp (-β * energy (G := groupe Ω) fun e => elt (x e) (s e)) = _
  rw [energy_cover hs]; congr 1; ring
end YM.Copies
