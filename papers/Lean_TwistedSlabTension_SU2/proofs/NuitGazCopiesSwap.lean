import NuitWilsonMarques

/-!
Switch the two long directions once and for all on the reading window.
The relabelling of its links and of the four marks does not depend on
either of the varying lengths. The long plaquette is inverted, leaving
the Wilson weight unchanged.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.TwoSigns.Bare
open PlanLean2 MeasureTheory Disk Disk.Wilson
open scoped BigOperators
set_option maxHeartbeats 690000
set_option maxRecDepth 4096

abbrev flipAxis := Equiv.swap (0 : Fin 4) 1
abbrev flipTile := Equiv.swap (1 : Tile) 2
def flipMarks (E : Mark) : Mark := E.map flipTile.toEmbedding

lemma rev_flip : ∀ i d, rev (flipTile i) (flipAxis d) = rev i d := by decide

variable {N k : ℕ} {L J : Shape}

def changeSite (h : L ∘ flipAxis = J) : Site J ≃ Site L :=
  (Equiv.cast (congrArg Site h.symm)).trans (sitesPerm L flipAxis)

lemma changeSite_val (h : L ∘ flipAxis = J) (x : Site J) (i : Fin 4) :
    (changeSite h x (flipAxis i)).val = (x i).val := by
  subst J
  exact congrArg ZMod.val (coord_perm flipAxis x i)

lemma changeSite_step (h : L ∘ flipAxis = J) (x : Site J) (i : Fin 4) :
    changeSite h (x + Pi.single i 1) = changeSite h x + Pi.single (flipAxis i) 1 := by
  subst J
  exact pas_perm flipAxis x i

abbrev squareFlip (N : ℕ) : Site (Square N) ≃ Site (Square N) :=
  changeSite (sides_swap N N N)

lemma flip_inside (x : Site (Square N)) (hx : inside N x) : inside N (squareFlip N x) := by
  have a : (squareFlip N x 0).val = (x 1).val := changeSite_val (sides_swap N N N) x 1
  have b : (squareFlip N x 1).val = (x 0).val := changeSite_val (sides_swap N N N) x 0
  unfold inside
  rw [a,b]
  exact ⟨hx.2.2.1,hx.2.2.2,hx.1,hx.2.1⟩

def flipEdge (e : Box N) : Box N :=
  ⟨(squareFlip N e.val.1,flipAxis e.val.2), flip_inside _ e.property.1, by
    change inside N (changeSite (sides_swap N N N) e.val.1 + Pi.single (flipAxis e.val.2) 1)
    rw [← changeSite_step]
    exact flip_inside _ e.property.2⟩

def flipView (v : View N k) : View N k := fun a e => v a (flipEdge e)

lemma flipView_meas : Measurable (flipView (N := N) (k := k)) :=
  measurable_pi_lambda _ fun a => measurable_pi_lambda _ fun e =>
    (measurable_pi_apply (flipEdge e)).comp (measurable_pi_apply a)

def flipRead (f : View N k → ℝ) (v : View N k) : ℝ := f (flipView v)

lemma flipRead_meas {f : View N k → ℝ} (hf : Measurable f) :
    Measurable (flipRead f) := hf.comp flipView_meas

lemma reflected_flip (L : Shape) (i : Tile) (x : Site (Square N)) :
    sitesPerm L flipAxis (reflect i (expandSite (L ∘ flipAxis) x)) =
      reflect (flipTile i) (expandSite L (squareFlip N x)) := by
  funext d
  obtain ⟨d,rfl⟩ := flipAxis.surjective d
  rw [coord_perm]
  simp only [reflect,expandSite,rev_flip,squareFlip,changeSite_val]
  rfl

lemma source_flip (L : Shape) (i : Tile) (e : Box N) :
    liensPerm L flipAxis (source (L ∘ flipAxis) i e) =
      source L (flipTile i) (flipEdge e) := by
  let d := e.val.2
  let x := reflect i (expandSite (L ∘ flipAxis) e.val.1)
  have he : sitesPerm L flipAxis (x - Pi.single d 1) =
      sitesPerm L flipAxis x - Pi.single (flipAxis d) 1 := by
    apply eq_sub_of_add_eq
    rw [← pas_perm, sub_add_cancel]
  refine Prod.ext ?_ rfl
  change sitesPerm L flipAxis (if rev i d then x - Pi.single d 1 else x) =
    if rev (flipTile i) (flipAxis d) then
      reflect (flipTile i) (expandSite L (squareFlip N e.val.1)) - Pi.single (flipAxis d) 1
    else reflect (flipTile i) (expandSite L (squareFlip N e.val.1))
  rw [rev_flip, ← reflected_flip]
  split
  · exact he
  · rfl

def switch (L : Shape) (k : ℕ) : Field L k ≃ᵐ Field (L ∘ flipAxis) k where
  toFun q a := q a ∘ liensPerm L flipAxis
  invFun q a := q a ∘ (liensPerm L flipAxis).symm
  left_inv q := by funext a e; simp
  right_inv q := by funext a e; simp
  measurable_toFun := measurable_pi_lambda _ fun a => measurable_pi_lambda _ fun e =>
    (measurable_pi_apply (liensPerm L flipAxis e)).comp (measurable_pi_apply a)
  measurable_invFun := measurable_pi_lambda _ fun a => measurable_pi_lambda _ fun e =>
    (measurable_pi_apply ((liensPerm L flipAxis).symm e)).comp (measurable_pi_apply a)

lemma project_switch (N : ℕ) (i : Tile) (q : Field L k) :
    project N i (switch L k q) = flipView (project N (flipTile i) q) := by
  funext a e
  have hr : rev (flipTile i) (flipEdge e).val.2 = rev i e.val.2 := rev_flip i _
  simp only [project,flipView,hr]
  change (if rev i e.val.2 then (q a (liensPerm L flipAxis (source _ i e)))⁻¹
    else q a (liensPerm L flipAxis (source _ i e))) = _
  rw [source_flip]

lemma flip_weight (β : ℝ) (b : Bit) (u : S.El) :
    wt β (center b * u⁻¹) = wt β (center b * u) := by
  rw [← (wt_poids β).inv (center b * u), mul_inv_rev, center_inv, center_comm]

lemma flip_column (N : ℕ) (i : Tile) (x : Site (L ∘ flipAxis)) :
    column (tileCenter N (L ∘ flipAxis) i) x 0 1 =
      column (tileCenter N L (flipTile i)) (sitesPerm L flipAxis x) 0 1 := by
  have a : sitesPerm L flipAxis x 0 = x 1 := coord_perm flipAxis x 1
  have b : sitesPerm L flipAxis x 1 = x 0 := coord_perm flipAxis x 0
  have a' : rev (flipTile i) 0 = rev i 1 := rev_flip i 1
  have b' : rev (flipTile i) 1 = rev i 0 := rev_flip i 0
  simp only [column, true_and, if_true, tileCenter,a,b,a',b']
  exact mul_comm _ _

lemma ratio_switch (β : ℝ) (N : ℕ) (i : Tile) (q : Field L k)
    (a : Fin k) (x : Site (L ∘ flipAxis)) (d e : Fin 4) :
    let c := (a,x,d,e)
    let c' := (a,sitesPerm L flipAxis x,d,e)
    face β (switch L k q) c (insertBit (tileCenter N (L ∘ flipAxis) i) c) /
      face β (switch L k q) c 0 =
    face β q c' (insertBit (tileCenter N L (flipTile i)) c') / face β q c' 0 := by
  dsimp only [insertBit]
  by_cases h : d = 0 ∧ e = 1
  · rcases h with ⟨rfl,rfl⟩
    have hc : plaq (switch L k q a) x 0 1 =
        (plaq (q a) (sitesPerm L flipAxis x) 0 1)⁻¹ := by
      exact (plaq_perm flipAxis (q a) x 0 1).trans (plaq_retour _ _ 0 1)
    have hz (R : Shape) (y : Site R) : seam false y 0 1 = 0 := by simp [seam, flux]
    simp only [face,if_pos (show (0:Fin 4) < 1 by decide),hz,zero_add,hc,flip_column,flip_weight]
  · have he (R : Shape) (p : Point R) (y : Site R) : column p y d e = 0 := if_neg h
    rw [he,he,div_self (face_pos _ _ _ _).ne',div_self (face_pos _ _ _ _).ne']

variable [∀ i, NeZero (L i)] [∀ i, NeZero ((L ∘ flipAxis) i)]

lemma stack_switch (β : ℝ) (N : ℕ) (i : Tile) (q : Field L k) :
    stack β (tileCenter N (L ∘ flipAxis) i) (switch L k q) =
      stack β (tileCenter N L (flipTile i)) q := by
  let e : Cell (L ∘ flipAxis) k ≃ Cell L k :=
    (Equiv.refl _).prodCongr ((sitesPerm L flipAxis).prodCongr (Equiv.refl _))
  exact Fintype.prod_equiv e _ _ fun ⟨a,x,d,e⟩ => ratio_switch β N i q a x d e

lemma density_switch (β : ℝ) (q : Field L k) :
    density β false (switch L k q) = density β false q := by
  refine Finset.prod_congr rfl fun a _ => ?_
  have h := dens_perm (wt_poids β).inv negOne_comm negOne_sq (flux_symm false)
    flipAxis (q a)
  have he : (fun i j => flux false (flipAxis i) (flipAxis j)) = flux false :=
    funext fun i => funext fun j => flux_swap false i j
  rw [he] at h
  exact h

lemma switch_preserving (k : ℕ) :
    MeasurePreserving (switch L k) (du L k) (du (L ∘ flipAxis) k) := by
  have h := (measurePreserving_piCongrLeft (α := fun _ => S.El)
    (fun _ => haarP S.El) (liensPerm L flipAxis)).symm
  unfold du
  exact measurePreserving_pi _ _ fun (_ : Fin k) => h

lemma marks_switch (β : ℝ) (f : View N k → ℝ) (E : Mark) (q : Field L k) :
    prodOn (insertion β f) E (switch L k q) =
      prodOn (insertion β (flipRead f)) (flipMarks E) q := by
  unfold prodOn flipMarks
  rw [Finset.prod_map]
  refine Finset.prod_congr rfl fun i _ => ?_
  unfold insertion
  rw [stack_switch,project_switch]
  rfl

omit [∀ i, NeZero ((L ∘ flipAxis) i)] in
lemma raw_switch [∀ i, NeZero (J i)] (h : L ∘ flipAxis = J)
    (β : ℝ) (f : View N k → ℝ) (E : Mark) :
    (∫ U, density β false U * prodOn (insertion β f) E U ∂du J k) =
    ∫ U, density β false U * prodOn (insertion β (flipRead f)) (flipMarks E) U ∂du L k := by
  subst J
  rw [← (switch_preserving k (L := L)).integral_comp']
  exact integral_congr_ae (Filter.Eventually.of_forall fun q => by
    dsimp only
    rw [density_switch,marks_switch])

lemma marked_swap {M v : ℕ} (hN : 0 < N) (hM : 0 < M) (hv : 0 < v) (β : ℝ)
    (f : View N k → ℝ) (E : Mark) :
    marked β f E M v = marked β (flipRead f) (flipMarks E) v M := by
  haveI := sides_pos hN hM hv
  haveI := sides_pos hN hv hM
  rw [raw hN hM hv, raw hN hv hM]
  exact raw_switch (sides_swap N v M) β f E

#print axioms marked_swap
end YM.Copies.TwoSigns.Bare
