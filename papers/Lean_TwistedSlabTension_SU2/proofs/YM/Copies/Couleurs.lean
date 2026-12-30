import YM.Copies.Plaquette
import YM.RG.PathActions

/-!
# NEW FILE. Transported curvatures in the copies group, copy by copy

`jot` sends the colours of the copies to the colours of the copies group. For fields with values in `SU(2)^Ω` a row of
transported curvatures is the image of the rows of the copies, and its square norm is the mean over the copies (`ligneG_emb`).
`ligneG_gauge` : a gauge transformation on `ℤ⁴` acts on a row by a rotation.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Matrix
open scoped Matrix.Norms.Frobenius InnerProductSpace BigOperators

attribute [local instance] Gauge.frobInner

variable (Ω : Type) [Fintype Ω] [DecidableEq Ω] [AddCommGroup Ω]

/-- The colours of the copies, seen in the colours of the copies group. -/
def jot : (Ω → S.Color) →ₗ[ℝ] (groupe Ω).Color :=
  (groupe Ω).projectColor.comp (((donnees Ω).J.toLinearMap.restrictScalars ℝ).comp
    (LinearMap.pi fun i => S.colorMat.comp (LinearMap.proj i)))

lemma mat_jot (v : Ω → S.Color) : (groupe Ω).colorMat (jot Ω v) = (donnees Ω).J fun i => S.colorMat (v i) :=
  (groupe Ω).colorMat_project_self ((donnees Ω).lie_of fun i => S.colorMat_mem (v i))

lemma mat_emb (g : Ω → S.El) : (groupe Ω).mat (emb Ω g) = (donnees Ω).J fun i => S.mat (g i) := T_plain Ω g

lemma star_J (a : Ω → M2) : star ((donnees Ω).J a) = (donnees Ω).J fun i => star (a i) := by
  change star (ρ Ω (J0 a)) = ρ Ω (J0 fun i => star (a i))
  rw [star_ρ, star_J0]

lemma trace_JJ (a b : Ω → M2) : ((donnees Ω).J a * star ((donnees Ω).J b)).trace.re = 4 * ∑ i, (a i * star (b i)).trace.re := by
  rw [star_J, ← map_mul]
  change (ρ Ω (J0 (a * fun i => star (b i)))).trace.re = _
  rw [trace_J, show (4:ℂ) = ((4:ℝ):ℂ) by norm_num, Complex.re_ofReal_mul, Complex.re_sum]; rfl

lemma norm_J (a : Ω → M2) : ‖(donnees Ω).J a‖^2 = 4 * ∑ i, ‖a i‖^2 := by
  have h1 : ‖(donnees Ω).J a‖^2 = ((donnees Ω).J a * star ((donnees Ω).J a)).trace.re := Gauge.frob_sq _
  rw [h1, trace_JJ]
  congr 1
  exact Finset.sum_congr rfl fun i _ => (Gauge.frob_sq _).symm

/-- The square norm is the mean over the copies. -/
lemma norm_jot (v : Ω → S.Color) : ‖jot Ω v‖^2 = (Fintype.card Ω : ℝ)⁻¹ * ∑ i, ‖v i‖^2 := by
  have hc : (0:ℝ) < Fintype.card Ω := by
    haveI : Nonempty Ω := ⟨0⟩
    exact_mod_cast Fintype.card_pos
  have h1 := congr_arg (·^2) ((groupe Ω).colorMat_norm (jot Ω v))
  simp only [mul_pow, Gauge.colorScale_sq] at h1
  rw [mat_jot, norm_J, repDim_groupe] at h1
  have h2 (i : Ω) : ‖S.colorMat (v i)‖^2 = 2 * ‖v i‖^2 := by
    have := congr_arg (·^2) (S.colorMat_norm (v i))
    simp only [mul_pow, Gauge.colorScale_sq] at this
    rw [this]; norm_num [show S.repDim = 2 from rfl]
  simp only [h2, ← Finset.mul_sum] at h1
  push_cast at h1
  field_simp
  linarith

/-- The projection on the Lie algebra is made copy by copy. -/
lemma proj_J (y : Ω → M2) :
    (groupe Ω).lie.starProjection ((donnees Ω).J y) = (donnees Ω).J fun i => S.lie.starProjection (y i) := by
  refine Submodule.eq_starProjection_of_mem_orthogonal ((donnees Ω).lie_of fun i => Submodule.starProjection_apply_mem _ _) ?_
  rw [Submodule.mem_orthogonal]
  intro X hX
  obtain ⟨x,rfl,hx⟩ := (donnees Ω).of_lie hX
  rw [← map_sub]
  change ((donnees Ω).J x * star ((donnees Ω).J _)).trace.re = 0
  rw [trace_JJ]
  refine mul_eq_zero_of_right _ (Finset.sum_eq_zero fun i _ => ?_)
  exact (Submodule.mem_orthogonal _ _).mp (Submodule.sub_starProjection_mem_orthogonal (K := S.lie) (y i)) (x i) (hx i)

lemma curvature_emb (g : Ω → S.El) : (groupe Ω).curvature (emb Ω g) = jot Ω fun i => S.curvature (g i) := by
  apply (groupe Ω).colorMat_injective
  rw [mat_jot]
  unfold Gauge.curvature
  simp only [Gauge.colorMat_project]
  rw [← proj_J]
  congr 1
  rw [← map_inv, mat_emb, mat_emb, ← map_sub]
  exact (((donnees Ω).J.toLinearMap.restrictScalars ℝ).map_smul (1/2 : ℝ) _).symm

lemma adjoint_emb (g : Ω → S.El) (v : Ω → S.Color) :
    (groupe Ω).adjoint (emb Ω g) (jot Ω v) = jot Ω fun i => S.adjoint (g i) (v i) := by
  apply (groupe Ω).colorMat_injective
  rw [Gauge.mat_adjoint, mat_jot, mat_jot]
  unfold Gauge.conjugate
  rw [mat_emb, star_J, ← map_mul, ← map_mul]
  congr 1; funext i
  rw [Gauge.mat_adjoint]; rfl

variable {Ω}

lemma travel_hom {K K' R : Type*} [Group K] [Group K'] [AddCommGroup R] [One R] (φ : K →* K') (U : Links R K) (x : Four R)
    (w : Walk) : travel (fun e => φ (U e)) x w = φ (travel U x w) := by
  induction w generalizing x with
  | nil => simp [travel]
  | cons d w ih =>
    rw [travel, travel, ih, map_mul]; congr 1
    rcases d with ⟨i,b|b⟩ <;> simp [Step.read, Step.used]

lemma slot_emb (a : Slot) (w : Links ℤ (Ω → S.El)) :
    a.eval (G := groupe Ω) (fun e => emb Ω (w e)) = jot Ω fun i => a.eval (G := S) fun e => w e i := by
  have h1 (x : Cover) (l : Walk) : travel (fun e => emb Ω (w e)) x l = emb Ω (travel w x l) := travel_hom (emb Ω) _ _ _
  have h2 (x : Cover) (l : Walk) (i : Ω) : travel (fun e => w e i) x l = travel w x l i :=
    travel_hom (Pi.evalMonoidHom (fun _ : Ω => S.El) i) _ _ _
  unfold Slot.eval faceValue
  rw [h1, h1, curvature_emb, adjoint_emb]
  simp only [h2]

section general
variable {G : Gauge} (row : PlaqAxes → ℕ → (ℝ × Slot))

/-- A row of transported curvatures in the signed channel `σ`. -/
def ligneG (σ : Signed) (W : CoverConfig G) (q : PlaqAxes) : G.Color :=
  ∑' i, (row q i).1 • (row q i).2.eval (pull σ 0 W)

/-- The rows are summable. -/
def Sommable : Prop := ∀ q : PlaqAxes, Summable fun i => |(row q i).1|

lemma Sommable.of_bounds {R : PathData G} {c : Clip} {σ C Λ : ℝ} (h : R.Bounds c σ C Λ) : Sommable R.row := by
  intro q
  obtain ⟨-,h1,-⟩ := h.rows q
  refine Summable.of_nonneg_of_le (fun i => abs_nonneg _) (fun i => ?_) h1
  exact le_mul_of_one_le_right (abs_nonneg _) (Real.one_le_exp (mul_nonneg h.width.le (by positivity)))

variable {row}

lemma ligne_summable (hr : Sommable row) (σ : Signed) (W : CoverConfig G) (q : PlaqAxes) :
    Summable fun i => (row q i).1 • (row q i).2.eval (pull σ 0 W) := by
  refine Summable.of_norm_bounded ((hr q).mul_right 2) fun i => ?_
  rw [norm_smul, Real.norm_eq_abs]
  exact mul_le_mul_of_nonneg_left (Slot.eval_norm _ _) (abs_nonneg _)

lemma pull_gauge_cover (σ : Signed) (t : Cover → G.El) (W : CoverConfig G) :
    pull σ 0 (Lattice.gauge t W) = Lattice.gauge (fun z => t (affine σ 0 z)) (pull σ 0 W) := by
  funext ⟨x,i⟩
  change ((posDir i).rotate σ).read (Lattice.gauge t W) (affine σ 0 x) = _
  rw [Step.gauge_read]
  simp only [Lattice.gauge, Step.vec_rotate, Step.vec_pos, pull, affine, Signed.act_add, add_zero]

/-- A gauge transformation acts on a row by a rotation. -/
lemma ligneG_gauge (hr : Sommable row) (σ : Signed) (t : Cover → G.El) (W : CoverConfig G) (q : PlaqAxes) :
    ligneG row σ (Lattice.gauge t W) q = G.adjoint (t (affine σ 0 0)) (ligneG row σ W q) := by
  unfold ligneG
  have h (a : Slot) : a.eval (pull σ 0 (Lattice.gauge t W)) = G.adjoint (t (affine σ 0 0)) (a.eval (pull σ 0 W)) := by
    rw [pull_gauge_cover]
    unfold Slot.eval
    simp only [travel_gauge, face_gauge, Gauge.curvature_conjugate]
    simp only [← G.adjoint_mul, Slot.offset, inv_mul_cancel_right]
  simp only [h]
  let F := (G.adjoint (t (affine σ 0 0))).toContinuousLinearMap
  have h2 := F.map_tsum (ligne_summable hr σ W q)
  change F _ = _ at h2
  change _ = F _
  rw [h2]
  exact tsum_congr fun i => (F.map_smul _ _).symm

lemma ligneG_norm (hr : Sommable row) (σ : Signed) (t : Cover → G.El) (W : CoverConfig G) (q : PlaqAxes) :
    ‖ligneG row σ (Lattice.gauge t W) q‖ = ‖ligneG row σ W q‖ := by rw [ligneG_gauge hr, G.norm_adjoint]
end general

variable {row : PlaqAxes → ℕ → (ℝ × Slot)}

/-- **A row on a field with values in `SU(2)^Ω`.** -/
theorem ligneG_emb (hr : Sommable row) (σ : Signed) (w : Links ℤ (Ω → S.El)) (q : PlaqAxes) :
    ‖ligneG (G := groupe Ω) row σ (fun e => emb Ω (w e)) q‖^2 =
      (Fintype.card Ω : ℝ)⁻¹ * ∑ i, ‖ligneG (G := S) row σ (fun e => w e i) q‖^2 := by
  have hp : pull σ 0 (fun e => emb Ω (w e)) = fun e => emb Ω (pull σ 0 w e) := by
    funext ⟨x,i⟩
    unfold pull
    generalize (posDir i).rotate σ = d
    rcases d with ⟨j,b|b⟩
    · rfl
    · exact (map_inv (emb Ω) _).symm
  have hq (k : Ω) : (fun e => pull σ 0 w e k) = pull σ 0 (fun e => w e k) := by
    funext ⟨x,i⟩
    unfold pull
    generalize (posDir i).rotate σ = d
    rcases d with ⟨j,b|b⟩ <;> rfl
  have h1 : ligneG (G := groupe Ω) row σ (fun e => emb Ω (w e)) q =
      jot Ω fun k => ligneG (G := S) row σ (fun e => w e k) q := by
    unfold ligneG
    rw [hp]
    have h (i : ℕ) : (row q i).1 • (row q i).2.eval (G := groupe Ω) (fun e => emb Ω (pull σ 0 w e)) =
        (jot Ω).toContinuousLinearMap fun k => (row q i).1 • (row q i).2.eval (G := S) (pull σ 0 fun e => w e k) := by
      rw [slot_emb]
      simp only [hq]
      exact ((jot Ω).map_smul _ _).symm
    rw [tsum_congr h]
    have hs : Summable fun i => fun k : Ω => (row q i).1 • (row q i).2.eval (G := S) (pull σ 0 fun e => w e k) :=
      Pi.summable.mpr fun k => ligne_summable hr σ _ q
    rw [← ContinuousLinearMap.map_tsum _ hs]
    change jot Ω _ = _
    congr 1; funext k
    exact tsum_apply hs
  rw [h1, norm_jot]
end YM.Copies
