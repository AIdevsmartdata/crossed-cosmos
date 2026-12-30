import NuitDisqueFibres
import NuitHistoireMesure
import NuitDisqueRecollement

/-!
The Haar identity for a sector follows from the actual finite quotient
and a continuous split of the links. Each external label has one
unit of product Haar before multiplication by the common factor.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine
open MeasureTheory Filter YM YM.Lattice YM.Copies
open YM.Copies.Carre
open scoped ENNReal Matrix.Norms.Frobenius
set_option maxHeartbeats 390000
set_option maxRecDepth 2400

variable {n : Side} {R V Y Flag : Type*} [MeasurableSpace R] [MeasurableSpace V]
    {dr : Measure R} {dv : Measure V} {b : Bool}

def sheetHaar (n : Side) : Measure (Input n) :=
  letI : ∀ i, NeZero (Disk.Wilson.Square n.val i) := sides_pos n.property n.property n.property
  Disk.Wilson.du (Disk.Wilson.Square n.val) 81

structure Cut (n : Side) (b : Bool) (dr : Measure R) (dv : Measure V) where
  label : R → Tag n b
  slot : ∀ i, MeasurableSet {r | label r = i}
  links : R × V → Input n
  meas : Measurable links
  preserves : ∀ i, MeasurePreserving links
    ((dr.prod dv).restrict {p | label p.1 = i}) (sheetHaar n)

namespace Cut
variable (c : Cut n b dr dv) (hn : 2 ≤ n.val)

def join (p : R × V) : Fine n := rebuild n hn b (c.label p.1) (c.links p)
def data :
    Disk.Fibres.Data (YM.Wilson.prior (groupe Om) n)
      (sheetHaar n) (Sector n (holo b)) dr dv
      (massLinks n : ℝ≥0∞) (Tag n b) where
  fiber i := Fib Om i.val
  mf i := fib_meas _ _
  union := parts n b
  disjoint := disjoint_parts n b
  build := rebuild n hn b
  mb := rebuild_meas n hn b
  factor i := by
    unfold sheetHaar
    rw [rebuild_measure n hn b i]
    ext E he
    rw [Measure.smul_apply,Measure.smul_apply,ENNReal.smul_def,smul_eq_mul]
  label := c.label
  slot := c.slot
  links := c.links
  meas := c.meas
  preserves := c.preserves

lemma haar [IsFiniteMeasure dr] [IsFiniteMeasure dv] (f : Fine n → ℝ)
    (hi : Integrable f (YM.Wilson.prior (groupe Om) n)) :
    (∫ U in Sector n (holo b), f U ∂YM.Wilson.prior (groupe Om) n) =
      (massLinks n : ℝ) * ∫ r, ∫ v, f (c.join hn (r,v)) ∂dv ∂dr := by
  -- Directly from positivity on the open subgroup, as in YM.Copies.Masse4D.
  have hm : 0 < massK Om := by
    unfold massK
    refine ENNReal.toNNReal_pos ?_ (measure_ne_top _ _)
    exact ((open_K Om).measure_pos (groupe Om).probHaar ⟨1, (K Om).one_mem⟩).ne'
  have hp : (0:ℝ≥0∞) < massLinks n :=
    by exact_mod_cast (show 0 < massLinks n from pow_pos hm _)
  exact (c.data hn).haar f hp.ne' ENNReal.coe_ne_top hi

#print axioms haar
end Cut
end Disk.Engine
