import YM.Copies.L7.Developpement
import YM.Copies.L7.Carte

/-! The link estimate in the SU(2) chart. The square root chart, group,
colour norm, and actual rows are those of Carte and YM.Copies.Contrat. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Dev

open YM.Lattice YM.Wilson YM.RG
open scoped Matrix.Norms.Frobenius Quaternion
open PlanLean2 hiding Site
open ChartRepresentation

abbrev su : ChartGroup →* S.El := chartToSU2

def colour (x : ChartVec) : S.Color := S.projectColor (mat (imVec x))

theorem mat_imVec (x : ChartVec) : mat (imVec x) =
    x 0 • SU2.A + x 1 • SU2.B + x 2 • SU2.C := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
    simp [mat, imVec, SU2.A, SU2.B, SU2.C, Complex.real_smul]

theorem colour_mat (x : ChartVec) : S.colorMat (colour x) = mat (imVec x) := by
  apply S.colorMat_project_self
  rw [mat_imVec]
  exact S.lie.add_mem (S.lie.add_mem (S.lie.smul_mem _ SU2.a_in)
    (S.lie.smul_mem _ SU2.b_in)) (S.lie.smul_mem _ SU2.c_in)

theorem mat_sub (x y : ℍ[ℝ]) : mat (x-y) = mat x - mat y := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp [mat] <;> ring

theorem norm_mat_sq (x : ℍ[ℝ]) : ‖mat x‖^2 = 2*‖x‖^2 := by
  rw [Gauge.frob_sq, ← mat_star, ← mat_mul, Quaternion.self_mul_star, mat_trace]
  simp [Quaternion.normSq_eq_norm_mul_self, sq]

theorem colour_norm (x : ChartVec) : ‖colour x‖ = ‖x‖ := by
  have he := norm_mat_sq (imVec x)
  erw [← colour_mat, S.colorMat_norm, mul_pow, S.colorScale_sq] at he
  have hh : ‖imVec x‖^2 = ‖x‖^2 := by simpa using norm_sq_chartPair 0 x
  rw [show (S.repDim:ℝ) = 2 by change ((2:ℕ):ℝ) = 2; norm_num, hh] at he
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp (by linarith)

theorem chart_link (x : ChartVec) {R : ℝ} (hx : ‖x‖ ≤ R) (hR : R < 1) :
    Link S (su (chartW x)) (colour x) (2*R) := by
  let t := Real.sqrt (1 - ‖x‖^2)
  have ht : 0 ≤ t := Real.sqrt_nonneg _
  have hn := norm_nonneg x
  have hs : t^2 = 1 - ‖x‖^2 := Real.sq_sqrt (by nlinarith)
  have h1 : t ≤ 1 := by nlinarith [sq_nonneg ‖x‖]
  have h2 : (1-t)^2 ≤ ‖x‖^2 := by nlinarith [mul_nonneg ht (sub_nonneg.mpr h1)]
  have h3 : 1-t ≤ ‖x‖^2 := by nlinarith [mul_nonneg ht (sub_nonneg.mpr h1)]
  have hd : (chartW x : ℍ[ℝ]) - 1 = ((t-1:ℝ) : ℍ[ℝ]) + imVec x := by
    rw [chartW_coe (hx.trans_lt hR), Quaternion.coe_sub, Quaternion.coe_one]
    dsimp [t]; abel
  have hm : S.mat (su (chartW x)) - 1 = mat (((t-1:ℝ) : ℍ[ℝ]) + imVec x) := by
    rw [← hd, mat_sub, mat_one]
    rfl
  have h4 : 0 ≤ 2*R := mul_nonneg (by norm_num) (hn.trans hx)
  refine ⟨?_, ?_, ?_⟩
  · erw [hm, ← sq_le_sq₀ (norm_nonneg _) h4, norm_mat_sq, norm_sq_chartPair]
    nlinarith [pow_le_pow_left₀ hn hx 2]
  · erw [colour_mat, ← sq_le_sq₀ (norm_nonneg _) h4, norm_mat_sq]
    have hh : ‖imVec x‖^2 = ‖x‖^2 := by simpa using norm_sq_chartPair 0 x
    nlinarith [pow_le_pow_left₀ hn hx 2]
  · erw [hm, colour_mat, ← mat_sub, add_sub_cancel_right,
      ← sq_le_sq₀ (norm_nonneg _) (sq_nonneg _), norm_mat_sq]
    have he : ‖((t-1:ℝ):ℍ[ℝ])‖^2 = (t-1)^2 := by
      simpa only [show imVec 0 = 0 by ext <;> simp [imVec], add_zero, norm_zero, zero_pow (by decide : (2:ℕ) ≠ 0)] using norm_sq_chartPair (t-1) 0
    rw [he]
    have h5 := pow_le_pow_left₀ (sub_nonneg.mpr h1) (h3.trans (pow_le_pow_left₀ hn hx 2)) 2
    nlinarith [sq_nonneg (R^2)]

theorem Link.conjugate {G : Gauge} {u : G.El} {a : G.Color} {r : ℝ}
    (h : Link G u a r) (v : G.El) :
    Link G (v*u*v⁻¹) (G.adjoint v a) r := by
  have he : G.mat (v*u*v⁻¹) - 1 = G.conjugateL v (G.mat u - 1) := by
    rw [map_sub]
    simp only [Gauge.conjugateL_act, Gauge.conjugate, Gauge.mat_mul,
      Gauge.mat_inv, mul_one, Gauge.mat_mul_star]
  have hl : G.colorMat (G.adjoint v a) = G.conjugateL v (G.colorMat a) :=
    G.mat_adjoint v a
  refine ⟨?_, ?_, ?_⟩
  · rw [he, LinearIsometry.norm_map]; exact h.chord
  · rw [hl, LinearIsometry.norm_map]; exact h.linear
  · rw [he, hl, ← map_sub, LinearIsometry.norm_map]; exact h.error

section cover
variable {L : Fin 4 → ℕ} [∀ i, NeZero (L i)] {s : Bool}
    {V : Lien L → S.El} {g : Cover → S.El}

def near (V : Lien L → S.El) (x : ChartSpace (Lien L)) (e : Lien L) : S.El :=
  su (chartGauge x e) * V e

def shifted (g : Cover → S.El) (x : ChartSpace (Lien L)) : Form S :=
  fun e => S.adjoint (g e.1) (colour (chartTuple x (modulo L e.1, e.2)))

omit [∀ i, NeZero (L i)] in
theorem lift_near (h : Lattice.gauge g (relief s L V) = 1)
    (x : ChartSpace (Lien L)) (e : Edge Cover) :
    Lattice.gauge g (relief s L (near V x)) e =
    g e.1 * su (chartGauge x (modulo L e.1,e.2)) * (g e.1)⁻¹ := by
  have he := congrFun h e
  change g e.1 * (el _ * V _) * (g _)⁻¹ = 1 at he
  rw [Lattice.gauge, relief, near, ← mul_assoc (el _), el_comm, mul_assoc (su _)]
  rw [← mul_assoc, mul_assoc (g e.1 * _)]
  have he' : el (signeZ s L e.1 e.2) * V (modulo L e.1,e.2) * (g (e.1 + step e.2))⁻¹ =
      (g e.1)⁻¹ := by
    rw [mul_assoc] at he
    exact eq_inv_of_mul_eq_one_right he
  rw [he']

theorem near_expansion {J : Gauge} {P : PathData J} {p : Clip} {w C Λ R : ℝ}
    (hb : P.Bounds p w C Λ) (h : Lattice.gauge g (relief s L V) = 1)
    (x : ChartSpace (Lien L)) (hx : ‖x‖ ≤ R) (hR : R < 1) :
    |forme p.direct P.row s L (near V x) - quadratic p.direct P.row L (shifted g x)| ≤
      (Fintype.card (PlanLean2.Site L):ℝ) * cubic p.direct C w * (2*R)^3 := by
  have hr := (norm_nonneg _).trans hx
  apply expansion (g := g) hb (by positivity)
  intro e
  rw [lift_near h]
  refine (chart_link _ ?_ hR).conjugate _
  have hx' := pow_le_pow_left₀ (norm_nonneg _) hx 2
  rw [chartSpace_norm] at hx'
  exact (sq_le_sq₀ (norm_nonneg _) hr).mp
    ((Finset.single_le_sum (f := fun i => ‖chartTuple x i‖ ^ 2)
      (fun _ _ => sq_nonneg _) (Finset.mem_univ _)).trans hx')

end cover
def quatI : ChartGroup :=
  ⟨⟨0,1,0,0⟩, by apply Unitary.mem_iff.mpr; constructor <;> ext <;> norm_num⟩

def quatJ : ChartGroup :=
  ⟨⟨0,0,1,0⟩, by apply Unitary.mem_iff.mpr; constructor <;> ext <;> norm_num⟩

theorem pauli : su quatJ * su quatI = su quatI * (negOne * su quatJ) := by
  apply S.mat_injective
  rw [S.mat_mul, S.mat_mul, mat_neg_mul]
  change mat (quatJ : ℍ[ℝ]) * mat (quatI : ℍ[ℝ]) =
     mat (quatI : ℍ[ℝ]) * (-mat (quatJ : ℍ[ℝ]))
  rw [mul_neg, ← mat_mul, ← mat_mul]
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;> norm_num [quatI, quatJ, mat]

def background (L : Fin 4 → ℕ) := vacuum L (su quatI) (su quatJ)
def twist (L : Fin 4 → ℕ) := frame L (su quatI) (su quatJ)

theorem background_expansion {L : Fin 4 → ℕ} [∀ i, NeZero (L i)]
    {J : Gauge} {P : PathData J} {p : Clip} {w C Λ R : ℝ}
    (hb : P.Bounds p w C Λ) (x : ChartSpace (Lien L)) (hx : ‖x‖ ≤ R) (hR : R < 1) :
    |forme p.direct P.row false L (near (background L) x) -
      quadratic p.direct P.row L (shifted (twist L) x)| ≤
      (Fintype.card (PlanLean2.Site L):ℝ) * cubic p.direct C w * (2*R)^3 :=
  near_expansion hb (frame_vacuum pauli) x hx hR

theorem near_sain {L : Fin 4 → ℕ} [∀ i, NeZero (L i)] {ρ : ℝ}
    (x : ChartSpace (Lien L)) (hx : ∀ i, ‖chartTuple x i‖ ≤ ρ/8)
    (hρ : ρ/8 < 1) : near (background L) x ∈ Sain false L ρ := by
  let V := near (background L) x
  let t := twist L
  have ht : Lattice.gauge t (relief false L (background L)) = 1 := frame_vacuum pauli
  have H (e : Edge Cover) : Link S (Lattice.gauge t (relief false L V) e)
      (shifted t x e) (2 * (ρ/8)) := by
    unfold V
    rw [lift_near ht]
    exact (chart_link _ (hx _) hρ).conjugate _
  intro Y q
  have hh := (face_link H (rep4 Y) q).dist
  rw [face_gauge, S.chord_conj, relief_face] at hh
  exact hh.trans_eq (by ring)

theorem colour_add (x y : ChartVec) : colour (x+y) = colour x + colour y := by
  apply S.colorMat_injective
  erw [map_add, colour_mat, colour_mat, colour_mat, mat_imVec, mat_imVec, mat_imVec]
  simp only [PiLp.add_apply, add_smul]
  abel

theorem colour_smul (t : ℝ) (x : ChartVec) : colour (t • x) = t • colour x := by
  apply S.colorMat_injective
  erw [map_smul, colour_mat, colour_mat, mat_imVec, mat_imVec]
  simp only [PiLp.smul_apply, smul_eq_mul]
  erw [smul_add, smul_add, smul_smul, smul_smul, smul_smul]
  rfl

def shiftedLinear {L : Fin 4 → ℕ} [∀ i, NeZero (L i)]
    (g : Cover → S.El) : ChartSpace (Lien L) →ₗ[ℝ] Form S where
  toFun := shifted g
  map_add' x y := by
    funext e
    unfold shifted
    rw [show ∀ i, chartTuple (x+y) i = chartTuple x i + chartTuple y i from fun _ => rfl,
      colour_add, map_add]
    rfl
  map_smul' t x := by
    funext e
    unfold shifted
    rw [show ∀ i, chartTuple (t • x) i = t • chartTuple x i from fun _ => rfl,
      colour_smul, map_smul]
    rfl

#print axioms background_expansion
#print axioms near_sain
end YM.Copies.L7.Dev
