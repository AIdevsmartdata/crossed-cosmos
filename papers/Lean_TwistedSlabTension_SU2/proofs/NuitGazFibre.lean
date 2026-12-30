import NuitHistoireChamps

/-!
Continuous coordinates of a link with fixed finite representative.
Left and right multiplication carry normalized conditional Haar
exactly to the conditional Haar at the new representative.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius ENNReal
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192

abbrev Link := (groupe Om).El
abbrev Fibre := Om → S.El

lemma exists_link (b : Fin3 Om) (u : Link) (h : proj Om u = cls Om b) :
    ∃ g : Fibre, elt g b = u := by
  have hh : u / elt (1:Fibre) b ∈ K Om := QuotientGroup.eq_iff_div_mem.mp h
  have hR : u / elt (1:Fibre) b ∈ range (emb Om) := by
    rw [emb_range]
    exact hh
  obtain ⟨g,hg⟩ := hR
  exact ⟨g,by rw [elt_eq,hg,div_mul_cancel]⟩

lemma elt_injective (b : Fin3 Om) : Injective (fun g : Fibre => elt g b) := by
  intro g h he
  dsimp only at he
  rw [elt_eq Om g,elt_eq Om h] at he
  exact emb_inj Om (mul_right_cancel he)

lemma elt_cont (b : Fin3 Om) : Continuous (fun g : Fibre => elt g b) := by
  have he : (fun g : Fibre => elt g b) = fun g => emb Om g * elt 1 b := funext fun g => elt_eq Om g b
  rw [he]
  exact (emb_cont Om).mul continuous_const

open scoped Classical in
def readLink (b : Fin3 Om) (u : Link) : Fibre :=
  if h : proj Om u = cls Om b then (exists_link b u h).choose else 1

lemma elt_readLink (b : Fin3 Om) (u : Link) (h : proj Om u = cls Om b) :
    elt (readLink b u) b = u := by
  rw [readLink,dif_pos h]
  exact (exists_link b u h).choose_spec

lemma readLink_elt (b : Fin3 Om) (g : Fibre) : readLink b (elt g b) = g :=
  elt_injective b (elt_readLink b _ (proj_elt Om g b))

open scoped Classical in
lemma readLink_meas (b : Fin3 Om) : Measurable (readLink b) := by
  have hm := ((elt_cont b).isClosedEmbedding (elt_injective b)).measurableEmbedding
  apply hm.measurable_comp_iff.mp
  have he : (fun g => elt g b) ∘ readLink b =
      ({u | proj Om u = cls Om b} : Set Link).piecewise id (fun _ => elt 1 b) := by
    funext u
    by_cases h : proj Om u = cls Om b
    · simp only [Set.piecewise,Function.comp_apply,Set.mem_setOf,h,if_true,id_eq,elt_readLink b u h]
    · simp only [Set.piecewise,Function.comp_apply,Set.mem_setOf,h,if_false]
      rw [readLink,dif_neg h]
  rw [he]
  exact Measurable.piecewise (fibers Om _) measurable_id measurable_const

def linkChange (b c : Fin3 Om) (L R : Link) (g : Fibre) : Fibre :=
  readLink c (L * elt g b * R)

lemma elt_linkChange (b c : Fin3 Om) (L R : Link)
    (h : proj Om L * cls Om b * proj Om R = cls Om c) (g : Fibre) :
    elt (linkChange b c L R g) c = L * elt g b * R := by
  apply elt_readLink
  rwa [map_mul,map_mul,proj_elt]

end YM.Copies.Carre
