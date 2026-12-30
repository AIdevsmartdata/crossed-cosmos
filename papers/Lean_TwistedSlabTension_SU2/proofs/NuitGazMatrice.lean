import NuitDisqueRepere

/-!
Surjectivity of the continuous coordinates before the finite gauge
is restored. Every link update is a bijection of the unit quaternions.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open YM YM.Lattice YM.Copies YM.Copies.Carre
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192

variable {n : Side} {A E I K L G : Type}

def LinkMap.undo (g : LinkMap) (z : S.El) : S.El :=
  let v := g.left⁻¹ * z * g.right⁻¹
  if g.reverse then v⁻¹ else v

lemma LinkMap.act_undo (g : LinkMap) (z : S.El) : g.act (g.undo z) = z := by
  cases h : g.reverse <;> simp [LinkMap.act,LinkMap.undo,h,mul_assoc]

lemma assemble_onto (e : A ⊕ (E × I) ≃ K × L) (U : K → L → G) :
    ∃ (r : A → G) (v : E → I → G), assemble e (r,v) = U := by
  let f := fun t => U (e t).1 (e t).2
  refine ⟨fun a => f (Sum.inl a),fun x y => f (Sum.inr (x,y)),?_⟩
  funext k l
  have he : Sum.elim (fun a => f (Sum.inl a)) (fun z => f (Sum.inr (z.1,z.2))) = f := by
    funext p
    cases p <;> rfl
  change Sum.elim _ _ (e.symm (k,l)) = _
  rw [he]
  simp [f]

lemma links_onto (a : Assignment n A E I) (U : Input n) :
    ∃ r v, joinWires a.place (fun k l => (a.update k l).act) (r,v) = U := by
  obtain ⟨r,v,he⟩ := assemble_onto a.place (fun k l => (a.update k l).undo (U k l))
  exact ⟨r,v,funext fun k => funext fun l => by rw [joinWires,he,LinkMap.act_undo]⟩
end Disk.Engine

namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1900000
set_option maxRecDepth 8192

lemma restore_onto (n : Side) {L : Fin 4 → ℕ} (h : cube n.val ∘ axesPerm = L) :
    Surjective (restore n h) := by
  subst L
  intro V
  exact ⟨V ∘ liensPerm (cube n.val) axesPerm,funext fun l =>
    congrArg V ((liensPerm (cube n.val) axesPerm).apply_symm_apply l)⟩

lemma wires_onto (n : Side) : Surjective (wires n) := by
  intro V
  choose U hU using fun k => restore_onto n (cube_sides n.val) (fun l => V (sheetIndex.symm k,l))
  refine ⟨U,?_⟩
  funext p
  simp [wires,hU]

lemma spread_onto (n : Side) (b : Bool) : Surjective (spread (n:=n) b) := by
  intro V
  let U := fun p : Edge (Site n) × Om =>
    (el (eta b p.1.1 p.1.2 p.2))⁻¹ * V p.1 p.2
  refine ⟨U ∘ linkE.symm,?_⟩
  funext e k
  simp only [spread,Function.comp_apply,Equiv.symm_apply_apply,U,mul_inv_cancel_left]

#print axioms wires_onto
#print axioms spread_onto
end YM.Copies.Carre
