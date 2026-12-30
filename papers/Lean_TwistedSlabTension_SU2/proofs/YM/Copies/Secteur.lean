import YM.Branch.Covariant

/-!
# NEW FILE. The finite part of a gauge field follows the block transports, for every tag

`π : G.El →* Q` is a homomorphism (for the copies group: the quotient by the identity component), and `F` a
set of group elements that commute with the kernel of `π` and detect it: the kernel is the centralizer of `F`.
If the image under `π` of a fine field is a pure gauge on the cover (a flat connection, holonomies allowed),
then for EVERY tag the prediction of the blocking step has the image given by the straight block transport.
No smallness is used. The only input is `Patch.Branches`, the uniqueness of the minimizers, which every
history carries.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies
open YM.Lattice YM.Wilson YM.RG
open scoped Matrix.Norms.Frobenius BigOperators

variable {G : Gauge} {Q : Type*} [Group Q]

/-- The kernel of `π` is the centralizer of `F`. -/
structure Detects (π : G.El →* Q) (F : Set G.El) : Prop where
  commutes : ∀ u, π u = 1 → ∀ a ∈ F, a * u = u * a
  detects : ∀ u, (∀ a ∈ F, a * u = u * a) → π u = 1

variable {π : G.El →* Q} {F : Set G.El}

lemma travel_in {W : CoverConfig G} (hW : ∀ e, π (W e) = 1) (w : Walk) (x : Cover) :
    π (travel W x w) = 1 := by
  induction w generalizing x with
  | nil => simp [travel]
  | cons d w ih =>
    rw [travel, map_mul, ih, mul_one]
    rcases d with ⟨i,h|h⟩
    · exact hW (x,i)
    · change π ((negDir i).read W x) = 1
      rw [Step.neg_read, map_inv, hW, inv_one]

section patch
variable (P : Patch) {C : KernelChoices}

/-- A minimizing frame of a field with values in the kernel has values in the kernel. -/
lemma selected_in (hF : Detects π F) (hb : P.Branches C G) {W : CoverConfig G}
    (hW : ∀ e, π (W e) = 1) (hu : P.usesMin C W) (x : P.Points) : π (P.selected W x) = 1 := by
  let h : P.Frame G := P.selected W
  have hh : P.minimizing W h := (P.min_exists W).choose_spec
  refine hF.detects _ fun a ha => ?_
  let h' : P.Frame G := fun y => a * h y * a⁻¹
  have hv (y z : P.Points) (l : Lattice.Order) : P.via h' W y z l = a * P.via h W y z l * a⁻¹ := by
    have hc := hF.commutes _ (travel_in hW (route y.val z.val l) y.val) a ha
    change a * h y * a⁻¹ * travel W y.val (route y.val z.val l) * (a * h z * a⁻¹)⁻¹ =
      a * (h y * travel W y.val (route y.val z.val l) * (h z)⁻¹) * a⁻¹
    calc
      _ = a * h y * a⁻¹ * (travel W y.val (route y.val z.val l) * a) * (h z)⁻¹ * a⁻¹ := by group
      _ = a * h y * a⁻¹ * (a * travel W y.val (route y.val z.val l)) * (h z)⁻¹ * a⁻¹ := by rw [hc]
      _ = _ := by group
  have hs : P.score W h' = P.score W h := by simp only [Patch.score, hv, G.price_conj]
  have hm : P.minimizing W h' := by
    refine ⟨?_, fun k hk => ?_⟩
    · change a * h P.center * a⁻¹ = 1; rw [hh.1]; group
    · rw [hs]; exact hh.2 k hk
  have he : h' = h := (hb.frame_unique W hu).unique hm hh
  have hx : a * h x * a⁻¹ = h x := congr_fun he x
  exact mul_inv_eq_iff_eq_mul.mp hx

lemma frame_in (hF : Detects π F) (hb : P.Branches C G) {W : CoverConfig G}
    (hW : ∀ e, π (W e) = 1) (t : P.FrameTag) (x : P.Points) : π (P.frame C W t x) = 1 := by
  classical
  unfold Patch.frame
  split
  · exact selected_in P hF hb hW (by assumption) x
  · rw [map_mul, map_inv]; unfold Patch.axial; rw [travel_in hW, travel_in hW]; simp

/-- The image of a frame is the transport of the image of the field from the centre. -/
lemma frame_image (hF : Detects π F) (hb : P.Branches C G) {U : CoverConfig G} (κ : Cover → G.El)
    (hκ : ∀ e, π (Lattice.gauge κ U e) = 1) (t : P.FrameTag) (x : P.Points) :
    π (P.frame C U t x) = (π (κ 0))⁻¹ * π (κ x.val) := by
  have h := frame_in P hF hb hκ t x
  rw [(P.frame_gauged hb κ U t).2] at h
  change π (κ 0 * P.frame C U t x * (κ x.val)⁻¹) = 1 at h
  rw [map_mul, map_mul, map_inv, mul_inv_eq_one] at h
  rw [← h]; group

/-- If all entries of a connector have the same image, so has the prediction. -/
lemma predict_image (hF : Detects π F) (hb : P.Branches C G) {Y : P.Connector G} {q : Q}
    (hY : ∀ x, π (Y x) = q) (r : P.Points) : π (P.predict C Y r) = q := by
  classical
  unfold Patch.predict
  split
  · rename_i hu
    let g := Y r
    have hg : π g = q := hY r
    let u := P.best Y
    have hmin : ∀ v, P.bondCost Y u ≤ P.bondCost Y v := (P.bond_min Y).choose_spec
    suffices hs : π (u * g⁻¹) = 1 by
      rw [map_mul, map_inv, hg] at hs; exact mul_inv_eq_one.mp hs
    refine hF.detects _ fun a ha => ?_
    let u₂ := a * (u * g⁻¹) * a⁻¹ * g
    have hcost : P.bondCost Y u₂ = P.bondCost Y u := by
      unfold Patch.bondCost
      refine Finset.sum_congr rfl fun x _ => ?_
      have hx : π (Y x * g⁻¹) = 1 := by rw [map_mul, map_inv, hY, hg, mul_inv_cancel]
      have hc := hF.commutes _ hx a ha
      have e : Y x * u₂⁻¹ = a * (Y x * u⁻¹) * a⁻¹ := by
        calc
          _ = (Y x * g⁻¹ * a) * (u * g⁻¹)⁻¹ * a⁻¹ := by simp only [u₂]; group
          _ = (a * (Y x * g⁻¹)) * (u * g⁻¹)⁻¹ * a⁻¹ := by rw [hc]
          _ = _ := by group
      rw [e, G.price_conj]
    have he : u₂ = u := (hb.predictor_unique Y hu).unique (fun v => hcost ▸ hmin v) hmin
    have hw : a * (u * g⁻¹) * a⁻¹ = u * g⁻¹ :=
      eq_mul_inv_of_mul_eq (show a * (u * g⁻¹) * a⁻¹ * g = u from he)
    exact mul_inv_eq_iff_eq_mul.mp hw
  · exact hY r
end patch

section step
variable {c f : Side} (S : StepData c f)

/-- **The sector does not move in one step (before the noise).** `κ` trivializes the image of the lift of
`U` centred at the block site `e.1`. -/
theorem prediction_image (hF : Detects π F) (hb : S.patch.Branches S.kernel G) (U : Config G f)
    (e : Edge (Site c)) (κ : Cover → G.El)
    (hκ : ∀ l, π (Lattice.gauge κ (expandAt (S.ratio.embed e.1) U) l) = 1) (t : S.Choices) :
    π (S.prediction U t e) = (π (κ 0))⁻¹ * π (κ (S.patch.L.val • step e.2)) := by
  let s : Cover := S.patch.L.val • step e.2
  let κ₂ : Cover → G.El := fun y => κ (y + s)
  have hκ₂ : ∀ l, π (Lattice.gauge κ₂ (expandAt (S.ratio.embed (e.1 + step e.2)) U) l) = 1 := by
    rintro ⟨y,i⟩
    have h := hκ (y + s, i)
    have hw : wrap f y + S.ratio.embed (e.1 + step e.2) = wrap f (y + s) + S.ratio.embed e.1 := by
      rw [S.leap, map_add, map_nsmul, wrap_step]; abel
    have hx : y + step i + s = y + s + step i := by abel
    simp only [Lattice.gauge, expandAt] at h ⊢
    rw [hw]; change π (κ (y + s) * U (wrap f (y + s) + S.ratio.embed e.1, i) * (κ (y + step i + s))⁻¹) = 1
    rw [hx]; exact h
  refine predict_image S.patch hF hb (fun x => ?_) _
  have h1 := frame_image S.patch hF hb κ hκ (t.1 e.1) x
  have h2 := frame_image S.patch hF hb κ₂ hκ₂ (t.1 (e.1 + step e.2)) x
  have h3 := travel_in hκ (List.replicate S.patch.L.val (posDir e.2)) x.val
  rw [travel_gauge, show stop x.val (List.replicate S.patch.L.val (posDir e.2)) = x.val + s from S.stop_repath .., map_mul, map_mul, map_inv, mul_inv_eq_one] at h3
  have h4 : π (travel (expandAt (S.ratio.embed e.1) U) x.val (List.replicate S.patch.L.val (posDir e.2))) =
      (π (κ x.val))⁻¹ * π (κ (x.val + s)) := by rw [← h3]; group
  unfold StepData.connector StepData.frames
  rw [map_mul, map_mul, map_inv, h1, h2, h4]
  change _ = (π (κ 0))⁻¹ * π (κ s)
  simp only [κ₂, zero_add]; group

/-- A map `κ` on the cover trivializes the image under `π` of the periodic field `U`. Then `π (κ (x + n • v))`
versus `π (κ x)` are the holonomies of the image. -/
def Trivializes (π : G.El →* Q) (κ : Cover → G.El) (U : Config G f) : Prop :=
  ∀ l, π (Lattice.gauge κ (expandAt 0 U) l) = 1

/-- **Same trivialization, read at the block sites.** Hence the image of the prediction is flat, with the
same holonomies as the image of `U`, for every tag. -/
theorem sector_kept (hF : Detects π F) (hb : S.patch.Branches S.kernel G) {U : Config G f}
    {κ : Cover → G.El} (hκ : Trivializes π κ U) (t : S.Choices) :
    Trivializes (f := c) π (fun y => κ (S.patch.L.val • y)) (S.prediction U t) := by
  rintro ⟨y,i⟩
  let z : Cover := S.patch.L.val • y
  let κ' : Cover → G.El := fun x => κ (x + z)
  have hz : S.ratio.embed (wrap c y) = wrap f z := S.ratio.embed_wrap y
  have h' : ∀ l, π (Lattice.gauge κ' (expandAt (S.ratio.embed (wrap c y)) U) l) = 1 := by
    rintro ⟨x,j⟩
    have h := hκ (x + z, j)
    have hx : x + step j + z = x + z + step j := by abel
    simp only [Lattice.gauge, expandAt, add_zero] at h ⊢
    rw [hz, ← map_add]; change π (κ (x + z) * U (wrap f (x + z), j) * (κ (x + step j + z))⁻¹) = 1
    rw [hx]; exact h
  have hp := prediction_image S hF hb U (wrap c y, i) κ' h' t
  change π (κ z * S.prediction U t (wrap c y + 0, i) * (κ (S.patch.L.val • (y + step i)))⁻¹) = 1
  rw [add_zero, map_mul, map_mul, map_inv, hp, smul_add]
  simp only [κ', zero_add]
  rw [show S.patch.L.val • step i + z = S.patch.L.val • y + S.patch.L.val • step i from add_comm _ _]
  group
end step
end YM.Copies
