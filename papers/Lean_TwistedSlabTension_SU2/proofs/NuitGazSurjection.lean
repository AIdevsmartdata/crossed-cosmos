import NuitGazMatrice
import NuitGazFibre

/-!
The Haar parametrization of the two coarse sectors is pointwise
surjective, including fibers over arbitrary finite gauges.
-/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.Carre
open YM.Lattice YM.Wilson Function Set MeasureTheory Filter
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1500000
set_option maxRecDepth 8192
variable {n : Side}

lemma fixed_onto (b : Bool) (U : Fine n) (hU : U ∈ Over Om (seam n (holo b))) :
    ∃ V, fixed n b V = U := by
  let Z := fun e => readLink (seam n (holo b) e) (U e)
  obtain ⟨W,hw⟩ := spread_onto n b Z
  obtain ⟨V,hv⟩ := wires_onto n W
  refine ⟨V,?_⟩
  funext e
  rw [fixed,hv,hw]
  exact elt_readLink _ _ (hU e)

lemma gauge_cancel (t : Site n → Link) (U : Fine n) :
    gauge t (gauge t⁻¹ U) = U := by
  funext e
  simp [Lattice.gauge,mul_assoc]

lemma rebuild_onto (hn : 2 ≤ n.val) (b : Bool) (i : Tag n b)
    (U : Fine n) (hU : U ∈ Fib Om i.val) : ∃ V, rebuild n hn b i V = U := by
  let t := fiberGauge n hn b i
  have he : gauge t ⁻¹' (Fib Om i.val) = Over Om (seam n (holo b)) :=
    (section_exists n hn b i).choose_spec
  have hz : gauge t⁻¹ U ∈ Over Om (seam n (holo b)) := by
    rwa [← he,Set.mem_preimage,gauge_cancel]
  obtain ⟨V,hv⟩ := fixed_onto b _ hz
  exact ⟨V,by rw [rebuild,hv]; exact gauge_cancel t U⟩

lemma rebuild_in (hn : 2 ≤ n.val) (b : Bool) (i : Tag n b) (V : Input n) :
    rebuild n hn b i V ∈ Sector n (holo b) := by
  rw [parts]
  refine Set.mem_iUnion.mpr ⟨i,?_⟩
  change fixed n b V ∈ gauge (fiberGauge n hn b i) ⁻¹' Fib Om i.val
  rw [show gauge (fiberGauge n hn b i) ⁻¹' Fib Om i.val = Over Om (seam n (holo b))
    from (section_exists n hn b i).choose_spec]
  exact fun e => proj_elt _ _ _

end YM.Copies.Carre

namespace Disk.Engine.Assignment
open YM YM.Lattice YM.Copies YM.Copies.Carre
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 8192
variable {n : Side} {A E I : Type}

theorem onto (a : Assignment n A E I) (hn : 2 ≤ n.val) (b : Bool)
    (U : Carre.Fine n) (hU : U ∈ Sector n (Carre.holo b)) :
    ∃ r v, a.join hn b r v = U := by
  rw [parts] at hU
  obtain ⟨i,hi⟩ := Set.mem_iUnion.mp hU
  obtain ⟨V,hv⟩ := rebuild_onto hn b i U hi
  obtain ⟨r,v,hr⟩ := links_onto a V
  exact ⟨(Fintype.equivFinOfCardEq (card_tags n hn b) i,r),v,by
    simp only [Assignment.join, Equiv.symm_apply_apply,hr,hv]⟩

theorem range_eq (a : Assignment n A E I) (hn : 2 ≤ n.val) (b : Bool) :
    Set.range (Function.uncurry (a.join hn b)) = Sector n (Carre.holo b) := by
  ext U
  constructor
  · rintro ⟨⟨r,v⟩,rfl⟩
    exact rebuild_in hn b _ _
  · intro hu
    obtain ⟨r,v,h⟩ := a.onto hn b U hu
    exact ⟨(r,v),h⟩

#print axioms onto
#print axioms range_eq
end Disk.Engine.Assignment
