import NuitDisqueCartes
import NuitDisqueEntree
import NuitDisqueVoisinage

/-!
Physical Haar frames. The data used to construct the sector charts
consist of a permutation of all copy-links and, on individual links,
left and right multipliers and an orientation choice. No sector
integral is a field of the frame.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory YM YM.Lattice YM.Copies
open YM.Copies.Carre
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 950000
set_option maxRecDepth 2200

structure LinkMap where
  left : S.El
  right : S.El
  reverse : Bool

def LinkMap.act (g : LinkMap) (x : S.El) :=
  g.left * (if g.reverse then x⁻¹ else x) * g.right

lemma LinkMap.pres (g : LinkMap) :
    MeasurePreserving g.act S.probHaar S.probHaar := by
  have he : MeasurePreserving (fun x : S.El => if g.reverse then x⁻¹ else x)
      S.probHaar S.probHaar := by
    cases hr : g.reverse
    · exact MeasurePreserving.id _
    ·
      exact Measure.measurePreserving_inv _
  exact (measurePreserving_mul_right _ g.right).comp
    ((measurePreserving_mul_left _ g.left).comp he)

variable {n : Side} {A E I Y Flag : Type} [Fintype A] [Fintype E] [Fintype I]

structure Assignment (n : Side) (A E I : Type) where
  place : A ⊕ (E × I) ≃ Fin 81 × Lien (Disk.Wilson.Square n.val)
  update : Fin 81 → Lien (Disk.Wilson.Square n.val) → LinkMap

abbrev Outside (n : Side) (A : Type) := Fin (orbits Om n) × (A → S.El)

def Assignment.cut (a : Assignment n A E I) (hn : 2 ≤ n.val) (b : Bool)
    (D : Core Y (I → S.El)) (hd : D.dv = coreHaar I) :
    Cut n b (exterior n A) (Measure.pi (fun _ : E => D.dv)) :=
  let c := permuteCut n hn b a.place (fun k l => (a.update k l).act)
    (fun k l => (a.update k l).pres)
  { label := c.label
    slot := c.slot
    links := c.links
    meas := c.meas
    preserves := by rw [hd]; exact c.preserves }

def Assignment.join (a : Assignment n A E I) (hn : 2 ≤ n.val) (b : Bool)
    (r : Outside n A) (v : E → I → S.El) : Fine n :=
  rebuild n hn b ((Fintype.equivFinOfCardEq (card_tags n hn b)).symm r.1)
    (joinWires a.place (fun k l => (a.update k l).act) (r.2,v))

variable {D : Core Y (I → S.El)} {coord : Tile → Fine n → Option (Y × (I → S.El))}
    {cut : Fine n → ℝ} {bad : Fine n → Flag} {M : Mark} {hn : 2 ≤ n.val}

structure Layout (n : Side) (hn : 2 ≤ n.val) (D : Core Y (I → S.El))
    (coord : Tile → Fine n → Option (Y × (I → S.El))) (cut : Fine n → ℝ)
    (bad : Fine n → Flag) (M : Mark) (A : Type) where
  wires : Bool → Assignment n A (↥M) I
  outer : Outside n A → ℝ
  flags : Outside n A → Flag
  y : Outside n A → ↥M → Y
  coordinates : ∀ a r v (i : ↥M), D.localValue a (coord i ((wires a).join hn (if a then parity M else false) r v)) =
    D.value a (D.collar a (y r i)) (v i)
  action : ∀ a r v, cut ((wires a).join hn (if a then parity M else false) r v) =
    outer r + ∑ i : ↥M, D.L (D.collar a (y r i)) (v i)
  common : ∀ a r v, (∀ i : ↥M, D.T (D.collar a (y r i)) (v i)) →
    bad ((wires a).join hn (if a then parity M else false) r v) = flags r

def Layout.frame (L : Layout n hn D coord cut bad M A) (hd : D.dv = coreHaar I) :
    Frame n hn D coord cut bad M (Outside n A) where
  dr := exterior n A
  finite := by unfold exterior; infer_instance
  split a := (L.wires a).cut hn (if a then parity M else false) D hd
  outer := L.outer
  flags := L.flags
  y := L.y
  coordinates := L.coordinates
  action := L.action
  common := L.common

#print axioms Layout.frame
end Disk.Engine
