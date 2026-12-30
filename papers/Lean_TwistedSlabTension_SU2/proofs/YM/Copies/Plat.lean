import YM.Copies.Secteur
import YM.Lattice.Foliation

/-!
# NEW FILE. Sectors of flat finite parts

`Sec π n T` is the set of the fields on the torus of side `n` whose image under `π` is flat (every plaquette
is in the kernel) and whose holonomies along the four axes belong to `T`. `kept` : for every tag, a coarse
field whose image agrees with the image of the prediction is in the coarse `Sec` with the same `T`.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG Function Set
open scoped Matrix.Norms.Frobenius BigOperators

section flat
variable {K : Type*} [Group K]

lemma face_eq {R : Type*} [AddCommGroup R] [One R] (W : Links R K) (y : Four R) (i j : Axis) :
    travel W y (square i j) = W (y,i) * W (y+step i,j) * (W (y+step j,i))⁻¹ * (W (y,j))⁻¹ := by
  simp only [square, travel, Step.pos_read, Step.neg_read, Step.vec_pos, Step.vec_neg]
  rw [show y + step i + step j - step i = y + step j by abel, show y + step i + step j + -step i - step j = y by abel]
  group

/-- All plaquettes of `W` are trivial. -/
lemma commutes {W : Links ℤ K} (h : ∀ p : Face ℤ, faceValue W p = 1) (y : Cover) (i j : Axis) :
    W (y,i) * W (y+step i,j) = W (y,j) * W (y+step j,i) := by
  have key (a b : Axis) (hab : a < b) : W (y,a) * W (y+step a,b) = W (y,b) * W (y+step b,a) := by
    have := h (y,⟨(a,b),hab⟩)
    unfold faceValue at this
    rw [face_eq] at this
    exact mul_inv_eq_iff_eq_mul.mp (mul_inv_eq_one.mp this)
  rcases lt_trichotomy i j with hij | rfl | hij
  · exact key i j hij
  · rfl
  · exact (key j i hij).symm

/-- A row can be moved along a transverse line. -/
lemma ladder {W : Links ℤ K} (h : ∀ p : Face ℤ, faceValue W p = 1) (y : Cover) (i j : Axis) (d : ℤ) :
    travel W y (straight j d) * W (y + d • step j,i) = W (y,i) * travel W (y+step i) (straight j d) := by
  have hs (e : ℤ) : y + (e+1) • step j = y + e • step j + step j := by rw [add_smul, one_smul, add_assoc]
  have ht (e : ℤ) : y + step i + e • step j = y + e • step j + step i := by abel
  induction d using Int.induction_on with
  | zero => simp [straight, travel]
  | succ d ih =>
    rw [carry_succ, carry_succ, hs, mul_assoc, commutes h, ← mul_assoc, ih, ht, mul_assoc]
  | pred d ih =>
    set e : ℤ := -(d:ℤ) - 1 with he
    have h1 : -(d:ℤ) = e + 1 := by omega
    rw [h1, carry_succ, carry_succ, hs, mul_assoc, commutes h, ← mul_assoc, ht, ← mul_assoc] at ih
    exact mul_right_cancel ih

lemma routes {W : Links ℤ K} (h : ∀ p : Face ℤ, faceValue W p = 1) (l : List Axis) (hl : l.Nodup) :
    ∀ (x : Cover) (i : Axis), i ∈ l → travel W 0 (axisRoute 0 x l) * W (stop 0 (axisRoute 0 x l),i) =
      travel W 0 (axisRoute 0 (x+step i) l) := by
  induction l using List.reverseRecOn with
  | nil => intro x i hi; simp at hi
  | append_singleton l j ih =>
    rw [List.nodup_append] at hl
    have hj : j ∉ l := fun h => hl.2.2 j h j (by simp) rfl
    have h0 (y : Cover) : axisRoute 0 y [j] = straight j (y j) := by simp [axisRoute]
    intro x i hi
    rw [axisRoute_append, axisRoute_append, travel_append, travel_append, stop_append, h0, h0, straight_stop]
    by_cases hij : i = j
    · subst hij
      have he : axisRoute 0 (x+step i) l = axisRoute 0 x l := axis_route_support _ _ _ l fun a ha => by
        have : a ≠ i := by rintro rfl; exact hj ha
        simp [this]
      rw [he, show (x + step i : Cover) i = x i + 1 by simp, carry_succ, mul_assoc]
    · have hil : i ∈ l := by simpa [hij] using hi
      have hp : stop (0:Cover) (axisRoute 0 (x+step i) l) = stop (0:Cover) (axisRoute 0 x l) + step i := by
        rw [axisRoute_end _ _ _ _ hl.1, axisRoute_end _ _ _ _ hl.1]
        funext a
        by_cases ha : a = i
        · subst ha; simp [hil]
        · by_cases hb : a ∈ l <;> simp [ha, hb]
      have hx : (x + step i : Cover) j = x j := by simp [Ne.symm hij]
      rw [hp, hx, ← ih hl.1 x i hil, mul_assoc, mul_assoc, ladder h]

/-- **A flat connection on `ℤ⁴` is a pure gauge** : the transport from the origin trivializes it. -/
theorem poincare {W : Links ℤ K} (h : ∀ p : Face ℤ, faceValue W p = 1) (x : Cover) (i : Axis) :
    travel W 0 (route 0 x 1) * W (x,i) = travel W 0 (route 0 (x+step i) 1) := by
  have hr := routes h (allAxes 1) ((List.nodup_finRange _).map (Equiv.injective _)) x i
    (List.mem_map.mpr ⟨i, List.mem_finRange _, rfl⟩)
  have he : stop (0:Cover) (axisRoute 0 x (allAxes 1)) = x := route_end 0 x 1
  rw [he] at hr; exact hr
end flat

variable {G : Gauge} {Q : Type*} [Group Q] (π : G.El →* Q)

lemma travel_map {R : Type*} [AddCommGroup R] [One R] (U : Links R G.El) (x : Four R) (w : Walk) :
    travel (fun e => π (U e)) x w = π (travel U x w) := by
  induction w generalizing x with
  | nil => simp [travel]
  | cons d w ih =>
    rw [travel, travel, ih, map_mul]; congr 1
    rcases d with ⟨i,b|b⟩ <;> simp [Step.read, Step.used]

/-- The holonomies of the image along the four axes. -/
def hol {n : Side} (U : Config G n) : Axis → Q := fun i => π (travel U 0 (List.replicate n.val (posDir i)))

/-- Flat image, holonomies in `T`. -/
def Sec (n : Side) (T : Set (Axis → Q)) : Set (Config G n) :=
  {U | (∀ p : Face (Per n), π (faceValue U p) = 1) ∧ hol π U ∈ T}

/-- The trivialization by transport from the origin. -/
def lifted {n : Side} (U : Config G n) : Cover → G.El := fun x => travel (expandAt 0 U) 0 (route 0 x 1)

variable {π} {n : Side}

lemma trivial_of_flat {U : Config G n} (h : ∀ p : Face (Per n), π (faceValue U p) = 1) :
    Trivializes π (lifted U) U := by
  let W : Links ℤ Q := fun e => π (expandAt 0 U e)
  have hW : ∀ p : Face ℤ, faceValue W p = 1 := by
    intro p
    have : faceValue W p = π (faceValue U (wrap n p.1 + 0,p.2)) := by
      unfold faceValue; rw [travel_map π (expandAt 0 U), travel_at]
    rw [this]; exact h _
  rintro ⟨x,i⟩
  have hp := poincare hW x i
  rw [travel_map π (expandAt 0 U), travel_map π (expandAt 0 U)] at hp
  change π (lifted U x * expandAt 0 U (x,i) * (lifted U (x+step i))⁻¹) = 1
  rw [map_mul, map_mul, map_inv, mul_inv_eq_one]; exact hp

lemma travel_of_trivial {κ : Cover → G.El} {U : Config G n} (h : Trivializes π κ U) (x : Cover) (w : Walk) :
    π (travel (expandAt 0 U) x w) = (π (κ x))⁻¹ * π (κ (stop x w)) := by
  have h1 := travel_in (π := π) h w x
  rw [travel_gauge, map_mul, map_mul, map_inv, mul_inv_eq_one] at h1
  rw [← h1]; group

lemma stop_axis (m : ℕ) (i : Axis) (x : Cover) : stop x (List.replicate m (posDir i)) = x + m • step i := by
  have h := straight_stop x i (m:ℤ)
  rw [show straight i (m:ℤ) = List.replicate m (posDir i) by simp [straight, posDir]] at h
  rw [h]; simp

lemma flat_of_trivial {κ : Cover → G.El} {U : Config G n} (h : Trivializes π κ U) (p : Face (Per n)) :
    π (faceValue U p) = 1 := by
  have h1 := travel_of_trivial h (lift p.1) (square p.2.val.1 p.2.val.2)
  rw [travel_at, wrap_lift, add_zero, square_stop] at h1
  unfold faceValue; rw [h1]; group

lemma hol_of_trivial {κ : Cover → G.El} {U : Config G n} (h : Trivializes π κ U) (i : Axis) :
    hol π U i = (π (κ 0))⁻¹ * π (κ (n.val • step i)) := by
  have h1 := travel_of_trivial h 0 (List.replicate n.val (posDir i))
  rw [travel_at, map_zero, add_zero, stop_axis, zero_add] at h1
  exact h1

variable {F : Set G.El} {c f : Side} (S : StepData c f)

/-- **The sector is kept by one step, for every tag.** -/
theorem kept (hF : Detects π F) (hb : S.patch.Branches S.kernel G) {T : Set (Axis → Q)} {U : Config G f}
    (hU : U ∈ Sec π f T) (t : S.Choices) {V : Config G c} (hV : ∀ e, π (V e) = π (S.prediction U t e)) :
    V ∈ Sec π c T := by
  have hκ := trivial_of_flat hU.1
  have hs := sector_kept S hF hb hκ t
  have hv : Trivializes (f := c) π (fun y => lifted U (S.patch.L.val • y)) V := by
    intro l
    have := hs l
    simp only [Lattice.gauge, expandAt, map_mul] at this ⊢
    rw [hV]; exact this
  refine ⟨flat_of_trivial hv, ?_⟩
  have : hol π V = hol π U := by
    funext i
    rw [hol_of_trivial hv, hol_of_trivial hκ, smul_zero, smul_smul]
    rw [show f.val = S.patch.L.val * c.val by rw [S.sizes, mul_comm]]
  rw [this]; exact hU.2
end YM.Copies
