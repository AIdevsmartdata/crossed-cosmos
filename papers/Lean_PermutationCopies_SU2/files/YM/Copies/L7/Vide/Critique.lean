import YM.Copies.L7.Vide.Plat

/-!
# Critical points of the action

* `divFree_of_critical`: at a critical point the covariant divergence of the curvature is zero.
* `exists_min`: the action has a minimum, by compactness, and it is a critical point.
-/

open Quaternion Finset

noncomputable section
namespace Vide

/-- Along `exp (t α) a` the derivative at `0` is `α a`. -/
lemma hasDerivAt_exp_mul (α a : ℍ[ℝ]) :
    HasDerivAt (fun t : ℝ => NormedSpace.exp (t • α) * a) (α * a) 0 := by
  have h := (hasDerivAt_exp_smul_const (𝕂 := ℝ) α (0 : ℝ)).mul_const a
  simpa using h

lemma re_mul_eq_neg_inner {p w : ℍ[ℝ]} (hw : w.re = 0) : (w * p).re = -inner ℝ p w := by
  rw [Quaternion.inner_def, Quaternion.star_eq_neg.2 hw, mul_neg, Quaternion.re_neg, neg_neg,
    re_mul_comm]

lemma inner_im {p w : ℍ[ℝ]} (hw : w.re = 0) : inner ℝ p w = inner ℝ p.im w := by
  rw [Quaternion.inner_def, Quaternion.inner_def, Quaternion.re_mul, Quaternion.re_mul]
  simp [hw]

/-- The derivative of the real part of a plaquette. -/
lemma hasDerivAt_plaq {a b c d : ℍ[ℝ]} (ha : ‖a‖ = 1) (hd : ‖d‖ = 1) {α β γ η : ℍ[ℝ]}
    (hα : α.re = 0) (hβ : β.re = 0) (hγ : γ.re = 0) (hη : η.re = 0) :
    HasDerivAt (fun t : ℝ => ((NormedSpace.exp (t • α) * a) * (NormedSpace.exp (t • β) * b) *
        star (NormedSpace.exp (t • γ) * c) * star (NormedSpace.exp (t • η) * d)).re)
      (-inner ℝ (a * b * star c * star d).im
        ((a * β * star a - η) - (d * γ * star d - α))) 0 := by
  have : StarModule ℝ ℍ[ℝ] := ⟨fun r q => by rw [Quaternion.star_smul, star_trivial r]⟩
  have h := (((hasDerivAt_exp_mul α a).mul (hasDerivAt_exp_mul β b)).mul
    (hasDerivAt_exp_mul γ c).star).mul (hasDerivAt_exp_mul η d).star
  have h2 := ((innerSL ℝ (1 : ℍ[ℝ])).hasFDerivAt.comp_hasDerivAt (0 : ℝ) h)
  have re_eq : ∀ q : ℍ[ℝ], (innerSL ℝ (1 : ℍ[ℝ])) q = q.re := by
    intro q
    rw [innerSL_apply_apply, Quaternion.inner_def, one_mul, Quaternion.re_star]
  have h3 : HasDerivAt (fun t : ℝ => ((NormedSpace.exp (t • α) * a) *
        (NormedSpace.exp (t • β) * b) * star (NormedSpace.exp (t • γ) * c) *
        star (NormedSpace.exp (t • η) * d)).re) _ 0 :=
    h2.congr_of_eventuallyEq (Filter.Eventually.of_forall fun t => (re_eq _).symm)
  refine h3.congr_deriv ?_
  rw [re_eq]
  simp only [Pi.mul_apply, zero_smul, NormedSpace.exp_zero, one_mul, star_mul, star_one, mul_one]
  obtain ⟨p, hp⟩ : ∃ p, p = a * b * star c * star d := ⟨_, rfl⟩
  have e1 : α * a * b * star c * star d = α * p := by rw [hp]; simp only [mul_assoc]
  have e2 : a * (β * b) * star c * star d = (a * β * star a) * p := by
    rw [hp]; simp only [mul_assoc, star_mul_cancel_left ha]
  have e3 : a * b * (star c * star γ) * star d = p * star (d * γ * star d) := by
    rw [hp]; simp only [star_mul, star_star, mul_assoc, star_mul_cancel_left hd]
  have e4 : a * b * star c * (star d * star η) = p * star η := by
    rw [hp]; simp only [mul_assoc]
  have w0 : ((a * β * star a - η) - (d * γ * star d - α)).re = 0 := by
    simp only [Quaternion.re_sub, re_conj ha, re_conj hd, hα, hβ, hγ, hη]; norm_num
  rw [← hp, ← inner_im w0, add_mul, add_mul, add_mul, Quaternion.re_add, Quaternion.re_add,
    Quaternion.re_add, e1, e2, e3, e4, re_mul_eq_neg_inner hα,
    re_mul_eq_neg_inner (by rw [re_conj ha, hβ]), ← Quaternion.inner_def, ← Quaternion.inner_def,
    inner_sub_right, inner_sub_right, inner_sub_right]
  ring

variable {G : Type*} [AddCommGroup G] [Fintype G]

/-- The action of an arbitrary field of quaternions. -/
noncomputable def act (e : Fin 4 → G) (ζ : Fin 4 → Fin 4 → G → ℝ) (U : G → Fin 4 → ℍ[ℝ]) : ℝ :=
  ∑ x, ((1 - (ζ 0 1 x • (U x 0 * U (x + e 0) 1 * star (U (x + e 1) 0) * star (U x 1))).re) +
    (1 - (ζ 0 2 x • (U x 0 * U (x + e 0) 2 * star (U (x + e 2) 0) * star (U x 2))).re) +
    (1 - (ζ 0 3 x • (U x 0 * U (x + e 0) 3 * star (U (x + e 3) 0) * star (U x 3))).re) +
    (1 - (ζ 1 2 x • (U x 1 * U (x + e 1) 2 * star (U (x + e 2) 1) * star (U x 2))).re) +
    (1 - (ζ 1 3 x • (U x 1 * U (x + e 1) 3 * star (U (x + e 3) 1) * star (U x 3))).re) +
    (1 - (ζ 2 3 x • (U x 2 * U (x + e 2) 3 * star (U (x + e 3) 2) * star (U x 3))).re))

namespace Data

variable (D : Data G)

lemma S_eq_act : D.S = act D.e D.ζ D.U := rfl

/-- A field is critical if the action has the derivative zero along `exp (t ξ) U`, for all imaginary
`ξ`. -/
def Critical : Prop := ∀ ξ : G → Fin 4 → ℍ[ℝ], (∀ x i, (ξ x i).re = 0) →
  deriv (fun t : ℝ => act D.e D.ζ (fun x i => NormedSpace.exp (t • ξ x i) * D.U x i)) 0 = 0

variable {D}

omit [Fintype G] in
/-- The derivative of the part of one plaquette. -/
lemma hasDerivAt_pair {ξ : G → Fin 4 → ℍ[ℝ]} (hξ : ∀ x i, (ξ x i).re = 0) (i j : Fin 4) (x : G) :
    HasDerivAt (fun t : ℝ => 1 - (D.ζ i j x • ((NormedSpace.exp (t • ξ x i) * D.U x i) *
        (NormedSpace.exp (t • ξ (x + D.e i) j) * D.U (x + D.e i) j) *
        star (NormedSpace.exp (t • ξ (x + D.e j) i) * D.U (x + D.e j) i) *
        star (NormedSpace.exp (t • ξ x j) * D.U x j))).re)
      (inner ℝ (D.K i j x) ((D.D₁ i (fun y => ξ y j)) x - (D.D₁ j (fun y => ξ y i)) x)) 0 := by
  have h := hasDerivAt_plaq (b := D.U (x + D.e i) j) (c := D.U (x + D.e j) i) (D.unit x i)
    (D.unit x j) (hξ x i) (hξ (x + D.e i) j) (hξ (x + D.e j) i) (hξ x j)
  have h2 := (h.const_mul (D.ζ i j x)).const_sub 1
  simp only [Quaternion.re_smul, smul_eq_mul]
  refine h2.congr_deriv ?_
  rw [K, P, im_smul', real_inner_smul_left, mul_neg, neg_neg]
  rfl

/-- Summation by parts. -/
lemma ip_D₁ (i : Fin 4) (k f : G → ℍ[ℝ]) : ip k (D.D₁ i f) = ip (D.D₂ i k) f := by
  rw [D₁, D₂, nab, nabInv, ip_sub_right, ip_sub_left, ip_comm k, ip_tau_left, ip_comm f]

omit [Fintype G] in
lemma re_D₂ (i : Fin 4) {k : G → ℍ[ℝ]} (hk : ∀ x, (k x).re = 0) (x : G) :
    (D.D₂ i k x).re = 0 := by
  have h : D.D₂ i k x = star (D.W i (x - D.e i)) * k (x - D.e i) * star (star (D.W i (x - D.e i))) -
      k x := by rw [star_star]; rfl
  rw [h, Quaternion.re_sub, re_conj (by rw [Quaternion.norm_star, D.unitW]), hk, hk, sub_zero]

/-- **At a critical point the covariant divergence of the curvature is zero.** -/
theorem divFree_of_critical (h : D.Critical) : D.DivFree := by
  have im : ∀ i j x, (D.K i j x).re = 0 := fun i j x => by simp [K]
  obtain ⟨J0, hJ0⟩ : ∃ J, J = D.D₂ 1 (D.K 0 1) + D.D₂ 2 (D.K 0 2) + D.D₂ 3 (D.K 0 3) := ⟨_, rfl⟩
  obtain ⟨J1, hJ1⟩ : ∃ J, J = D.D₂ 0 (D.K 0 1) - D.D₂ 2 (D.K 1 2) - D.D₂ 3 (D.K 1 3) := ⟨_, rfl⟩
  obtain ⟨J2, hJ2⟩ : ∃ J, J = D.D₂ 0 (D.K 0 2) + D.D₂ 1 (D.K 1 2) - D.D₂ 3 (D.K 2 3) := ⟨_, rfl⟩
  obtain ⟨J3, hJ3⟩ : ∃ J, J = D.D₂ 0 (D.K 0 3) + D.D₂ 1 (D.K 1 3) + D.D₂ 2 (D.K 2 3) := ⟨_, rfl⟩
  have r0 : ∀ x, (J0 x).re = 0 := fun x => by
    rw [hJ0]; simp only [Pi.add_apply, Quaternion.re_add, D.re_D₂ _ (im _ _)]; norm_num
  have r1 : ∀ x, (J1 x).re = 0 := fun x => by
    rw [hJ1]; simp only [Pi.sub_apply, Quaternion.re_sub, D.re_D₂ _ (im _ _)]; norm_num
  have r2 : ∀ x, (J2 x).re = 0 := fun x => by
    rw [hJ2]
    simp only [Pi.add_apply, Pi.sub_apply, Quaternion.re_add, Quaternion.re_sub,
      D.re_D₂ _ (im _ _)]
    norm_num
  have r3 : ∀ x, (J3 x).re = 0 := fun x => by
    rw [hJ3]; simp only [Pi.add_apply, Quaternion.re_add, D.re_D₂ _ (im _ _)]; norm_num
  -- the direction of the gradient
  let ξ : G → Fin 4 → ℍ[ℝ] := fun x => ![-J0 x, J1 x, J2 x, J3 x]
  have hξ : ∀ x i, (ξ x i).re = 0 := by
    intro x i
    fin_cases i
    · change (-J0 x).re = 0
      rw [Quaternion.re_neg, r0, neg_zero]
    · exact r1 x
    · exact r2 x
    · exact r3 x
  have hd := HasDerivAt.fun_sum (u := univ) (x := (0 : ℝ)) (fun x (_ : x ∈ (univ : Finset G)) =>
    ((((((hasDerivAt_pair (D := D) hξ 0 1 x).add (hasDerivAt_pair (D := D) hξ 0 2 x)).add
      (hasDerivAt_pair (D := D) hξ 0 3 x)).add (hasDerivAt_pair (D := D) hξ 1 2 x)).add
      (hasDerivAt_pair (D := D) hξ 1 3 x)).add (hasDerivAt_pair (D := D) hξ 2 3 x)))
  have hz := hd.deriv.symm.trans (h ξ hξ)
  have e : ∀ i j, ∑ x, inner ℝ (D.K i j x) ((D.D₁ i (fun y => ξ y j)) x -
      (D.D₁ j (fun y => ξ y i)) x) =
      ip (D.D₂ i (D.K i j)) (fun y => ξ y j) - ip (D.D₂ j (D.K i j)) (fun y => ξ y i) := by
    intro i j
    rw [← D.ip_D₁, ← D.ip_D₁, ← ip_sub_right]
    rfl
  simp only [sum_add_distrib, e] at hz
  have x0 : (fun y => ξ y 0) = -J0 := rfl
  have x1 : (fun y => ξ y 1) = J1 := rfl
  have x2 : (fun y => ξ y 2) = J2 := rfl
  have x3 : (fun y => ξ y 3) = J3 := rfl
  have neg_right : ∀ f g : G → ℍ[ℝ], ip f (-g) = -ip f g := by
    intro f g
    simp only [ip, Pi.neg_apply, inner_neg_right, sum_neg_distrib]
  rw [x0, x1, x2, x3] at hz
  simp only [neg_right] at hz
  have total : nsq J0 + nsq J1 + nsq J2 + nsq J3 = 0 := by
    have a0 : nsq J0 = ip (D.D₂ 1 (D.K 0 1)) J0 + ip (D.D₂ 2 (D.K 0 2)) J0 +
        ip (D.D₂ 3 (D.K 0 3)) J0 := by
      rw [← ip_self]; nth_rw 1 [hJ0]; rw [ip_add_left, ip_add_left]
    have a1 : nsq J1 = ip (D.D₂ 0 (D.K 0 1)) J1 - ip (D.D₂ 2 (D.K 1 2)) J1 -
        ip (D.D₂ 3 (D.K 1 3)) J1 := by
      rw [← ip_self]; nth_rw 1 [hJ1]; rw [ip_sub_left, ip_sub_left]
    have a2 : nsq J2 = ip (D.D₂ 0 (D.K 0 2)) J2 + ip (D.D₂ 1 (D.K 1 2)) J2 -
        ip (D.D₂ 3 (D.K 2 3)) J2 := by
      rw [← ip_self]; nth_rw 1 [hJ2]; rw [ip_sub_left, ip_add_left]
    have a3 : nsq J3 = ip (D.D₂ 0 (D.K 0 3)) J3 + ip (D.D₂ 1 (D.K 1 3)) J3 +
        ip (D.D₂ 2 (D.K 2 3)) J3 := by
      rw [← ip_self]; nth_rw 1 [hJ3]; rw [ip_add_left, ip_add_left]
    linarith
  have n0 := nsq_nonneg J0
  have n1 := nsq_nonneg J1
  have n2 := nsq_nonneg J2
  have n3 := nsq_nonneg J3
  have zero : ∀ J : G → ℍ[ℝ], nsq J = 0 → J = 0 := by
    intro J hJ
    funext x
    have := (sum_eq_zero_iff_of_nonneg (fun x _ => sq_nonneg ‖J x‖)).1 hJ x (mem_univ x)
    exact norm_eq_zero.1 (pow_eq_zero_iff (n := 2) (by norm_num) |>.1 this)
  exact ⟨hJ0 ▸ zero J0 (by linarith), hJ1 ▸ zero J1 (by linarith), hJ2 ▸ zero J2 (by linarith),
    hJ3 ▸ zero J3 (by linarith)⟩

end Data

/-! ### The minimum of the action -/

lemma continuous_act (e : Fin 4 → G) (ζ : Fin 4 → Fin 4 → G → ℝ) : Continuous (act e ζ) := by
  have t : ∀ (i j : Fin 4) (x : G), Continuous fun U : G → Fin 4 → ℍ[ℝ] =>
      1 - (ζ i j x • (U x i * U (x + e i) j * star (U (x + e j) i) * star (U x j))).re := by
    intro i j x
    exact continuous_const.sub (Quaternion.continuous_re.comp (by fun_prop))
  exact continuous_finsetSum _ fun x _ => (((((t 0 1 x).add (t 0 2 x)).add (t 0 3 x)).add
    (t 1 2 x)).add (t 1 3 x)).add (t 2 3 x)

lemma norm_exp_im {ξ : ℍ[ℝ]} (hξ : ξ.re = 0) (t : ℝ) : ‖NormedSpace.exp (t • ξ)‖ = 1 := by
  rw [Quaternion.norm_exp, Quaternion.re_smul, hξ, smul_zero, NormedSpace.exp_zero, norm_one]

/-- **The action has a minimum on the fields of unit quaternions, and the minimum is a critical
point.** -/
theorem exists_min (e : Fin 4 → G) (ζ : Fin 4 → Fin 4 → G → ℝ) :
    ∃ U : G → Fin 4 → ℍ[ℝ], (∀ x i, ‖U x i‖ = 1) ∧
      (∀ V : G → Fin 4 → ℍ[ℝ], (∀ x i, ‖V x i‖ = 1) → act e ζ U ≤ act e ζ V) ∧
      ∀ ξ : G → Fin 4 → ℍ[ℝ], (∀ x i, (ξ x i).re = 0) →
        deriv (fun t : ℝ => act e ζ (fun x i => NormedSpace.exp (t • ξ x i) * U x i)) 0 = 0 := by
  obtain ⟨X, hX⟩ : ∃ X : Set (G → Fin 4 → ℍ[ℝ]), X = Set.pi Set.univ fun _ =>
      Set.pi Set.univ fun _ => Metric.sphere (0 : ℍ[ℝ]) 1 := ⟨_, rfl⟩
  have mem : ∀ U, U ∈ X ↔ ∀ x i, ‖U x i‖ = 1 := by
    intro U; rw [hX]; simp [Set.mem_pi]
  have hc : IsCompact X := by
    rw [hX]; exact isCompact_univ_pi fun _ => isCompact_univ_pi fun _ => isCompact_sphere _ _
  have hne : X.Nonempty := ⟨fun _ _ => 1, (mem _).2 fun _ _ => norm_one⟩
  obtain ⟨U, hU, hmin⟩ := hc.exists_isMinOn hne (continuous_act e ζ).continuousOn
  have hU' := (mem U).1 hU
  have hV : ∀ V : G → Fin 4 → ℍ[ℝ], (∀ x i, ‖V x i‖ = 1) → act e ζ U ≤ act e ζ V :=
    fun V h => hmin ((mem V).2 h)
  refine ⟨U, hU', hV, fun ξ hξ => ?_⟩
  have hl : IsLocalMin (fun t : ℝ => act e ζ (fun x i => NormedSpace.exp (t • ξ x i) * U x i)) 0 := by
    refine Filter.Eventually.of_forall fun t => ?_
    simp only [zero_smul, NormedSpace.exp_zero, one_mul]
    exact hV _ fun x i => by rw [norm_mul, norm_exp_im (hξ x i), hU', one_mul]
  exact hl.deriv_eq_zero

end Vide
