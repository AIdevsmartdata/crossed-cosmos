import NuitHistoireBords
import NuitDisqueRepere

/-!
The four oriented cores use disjoint sets of link indices. All other
indices are exterior variables. On the marked cores we undo the native
orientation of the reflected edges. Only exterior links receive the
central signs, independently of the continuous core variables.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 1300000
set_option maxRecDepth 8192
variable {n : Side} {E : Mark}

lemma toSite_inj {L : Fin 4 → ℕ} (h : Carre.cube n.val ∘ axesPerm = L) :
    Injective (Carre.toSite (n := n) h) := by
  subst L
  intro x y he
  funext d
  obtain ⟨k,rfl⟩ := axesPerm.surjective d
  exact congrFun he k

lemma index_inj (n : Side) : Injective (index (n := n)) := by
  rintro ⟨x,d⟩ ⟨y,e⟩ h
  exact Prod.ext (add_right_cancel (toSite_inj (Carre.cube_sides n.val) (congrArg Prod.fst h)))
    (axesPerm.symm.injective (congrArg Prod.snd h))

lemma fixed_link (b : Bool) (U : Carre.Input n) (e : Bond n) :
    Carre.fixed n b U e = elt (fun a => U (Carre.sheetIndex a) (index e))
      (YM.Copies.seam n (Carre.holo b) e) := by
  change elt (Carre.spread b (Carre.wires n U) e) _ = _
  congr 1
  funext a
  rcases e with ⟨y,d⟩
  simp only [Carre.spread,Carre.eta,el,show (1 : ℤ) ≠ -1 by norm_num,if_false,one_mul,
    Carre.linkE_apply,Carre.wires]
  exact Carre.restore_link (Carre.cube_sides n.val) _ (y + (fun _ => 1)) d

abbrev Wires (n : Side) := Fin 81 × Lien (Disk.Wilson.Square n.val)

def marked (n : Side) (E : Mark) : ↥E × I n → Wires n :=
  fun p => (Carre.sheetIndex p.2.2,index (reflectBond p.1.val p.2.1.val))

lemma marked_inj (hn : 4000 < n.val) (E : Mark) : Injective (marked n E) := by
  rintro ⟨i,e,a⟩ ⟨j,f,b⟩ h
  have hw : a = b := Carre.sheetIndex.injective (congrArg Prod.fst h)
  have he := index_inj n (congrArg Prod.snd h)
  obtain ⟨hij,hef⟩ := reflectBond_injective (i := i.val) (j := j.val)
    (free_interior hn e.property) (free_interior hn f.property) he
  exact Prod.ext (Subtype.ext hij) (Prod.ext (Subtype.ext hef) hw)

abbrev Exterior (n : Side) (E : Mark) := ↥((Set.range (marked n E))ᶜ)

def place (hn : 4000 < n.val) (E : Mark) : Exterior n E ⊕ (↥E × I n) ≃ Wires n :=
  Equiv.ofBijective (Sum.elim Subtype.val (marked n E)) (by
    constructor
    · rintro (a|a) (b|b) he
      · exact congrArg Sum.inl (Subtype.ext he)
      · exact absurd (show a.val ∈ Set.range (marked n E) from ⟨b,he.symm⟩) a.property
      · exact absurd (show b.val ∈ Set.range (marked n E) from ⟨a,he⟩) b.property
      · exact congrArg Sum.inr (marked_inj hn E he)
    · intro p
      by_cases hp : p ∈ Set.range (marked n E)
      · obtain ⟨q,rfl⟩ := hp
        exact ⟨Sum.inr q,rfl⟩
      · exact ⟨Sum.inl ⟨p,hp⟩,rfl⟩)

def reverse (i : Tile) (e : Bond n) : Bool := (Carre.mirror i).flip e.2

def assign (hn : 4000 < n.val) (E : Mark) (a : Bool) : Assignment n (Exterior n E) (↥E) (I n) where
  place := place hn E
  update k l := match (place hn E).symm (k,l) with
    | .inl _ => ⟨if a then Disk.Wilson.center (Disk.Wilson.rays (midpoint n) E l) else 1,1,false⟩
    | .inr p => ⟨1,1,reverse p.1.val p.2.1.val⟩

abbrev Remainder (n : Side) (E : Mark) := Outside n (Exterior n E)
abbrev Cores (n : Side) (E : Mark) := ↥E → V n

def slots (hn : 4000 < n.val) (E : Mark) (a : Bool)
    (r : Remainder n E) (v : Cores n E) : Carre.Input n :=
  joinWires (assign hn E a).place (fun k l => ((assign hn E a).update k l).act) (r.2,v)

lemma slots_mark (hn : 4000 < n.val) (a : Bool) (r : Remainder n E) (v : Cores n E)
    (i : ↥E) (e : Slot n) (k : Om) :
    slots hn E a r v (Carre.sheetIndex k) (index (reflectBond i.val e.val)) =
      if reverse i.val e.val then (v i (e,k))⁻¹ else v i (e,k) := by
  have he : (place hn E).symm (Carre.sheetIndex k,index (reflectBond i.val e.val)) =
      Sum.inr (i,e,k) := (place hn E).symm_apply_apply (Sum.inr (i,e,k))
  simp [slots,assign,joinWires,assemble,he,LinkMap.act]

def exteriorBond (E : Mark) (e : Bond n) : Prop :=
  ∀ i : ↥E, ∀ f : Slot n, reflectBond i.val f.val ≠ e

lemma outward (hn : 4000 < n.val) (i : ↥E) (e : Bond n)
    (he : e ∈ interior n) (hf : e ∉ free n) : exteriorBond E (reflectBond i.val e) := by
  intro j f hh
  have h := reflectBond_injective (free_interior hn f.property) he hh
  exact hf (h.2 ▸ f.property)

lemma slots_out (hn : 4000 < n.val) (a : Bool) (r : Remainder n E)
    (v w : Cores n E) {e : Bond n} (he : exteriorBond E e) (k : Om) :
    slots hn E a r v (Carre.sheetIndex k) (index e) =
      (if a then Disk.Wilson.center (Disk.Wilson.rays (midpoint n) E (index e)) else 1) *
        slots hn E false r w (Carre.sheetIndex k) (index e) := by
  have hh : (Carre.sheetIndex k,index e) ∉ Set.range (marked n E) := by
    rintro ⟨⟨i,f,j⟩,h⟩
    exact he i f (index_inj n (congrArg Prod.snd h))
  let p : Exterior n E := ⟨_,hh⟩
  have hq : (place hn E).symm (Carre.sheetIndex k,index e) = Sum.inl p :=
    (place hn E).symm_apply_apply (Sum.inl p)
  simp [slots,assign,joinWires,assemble,hq,LinkMap.act]

#print axioms slots_mark
#print axioms slots_out
end Disk.Engine.Patch81
