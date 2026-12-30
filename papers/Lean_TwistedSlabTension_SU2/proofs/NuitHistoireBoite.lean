import NuitHistoireOrientation

/-!
Physical regions of the observation mesh in native coordinates. The
long directions are 3 and 2, in that order. Core bonds include bonds
crossing from the strict interior of the core to its boundary.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open PlanLean2 hiding Site
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side}

abbrev Bond (n : Side) := Edge (Site n)

def box (n : Side) (r : ℕ) : Set (Site n) :=
  {y | ∀ d : Axis, d = 0 ∨ d = 1 →
    (1000-r) * n.val ≤ 4000 * (y (axesPerm d)).val ∧
    4000 * (y (axesPerm d)).val ≤ (1000+r)*n.val}

def core (n : Side) : Set (Site n) :=
  {y | ∀ d : Axis, d = 0 ∨ d = 1 →
    4*n.val < 4000*(y (axesPerm d)).val ∧ 4000*(y (axesPerm d)).val < 1996*n.val}

def centers (n : Side) : Finset (Site n) := (box n 997).toFinset

abbrev body (n : Side) := box n 998

def free (n : Side) : Set (Bond n) :=
  {e | e.1 ∈ core n ∨ e.1 + step e.2 ∈ core n}

abbrev Slot (n : Side) := ↥(free n)
abbrev I (n : Side) := Slot n × Om
abbrev V (n : Side) := I n → S.El

def interior (n : Side) : Set (Bond n) :=
  {e | e.1 ∈ body n ∧ e.1 + step e.2 ∈ body n}

def tested (n : Side) : Finset (Face (Per n)) :=
  Finset.univ.filter fun p =>
    p.1 ∈ body n ∧
    p.1 + step p.2.val.1 ∈ body n ∧ p.1 + step p.2.val.2 ∈ body n ∧
    p.1 + step p.2.val.1 + step p.2.val.2 ∈ body n

def midpoint (n : Side) (i : Tile) : Disk.Wilson.Point (Disk.Wilson.Square n.val) :=
  let c := n.val / 4
  (if Disk.Wilson.rev i 0 then -(c : ZMod _) else ↑(c+1),
   if Disk.Wilson.rev i 1 then -(c : ZMod _) else ↑(c+1))

def index (e : Bond n) : Lien (Disk.Wilson.Square n.val) :=
  (Carre.toSite (Carre.cube_sides n.val) (e.1 + (fun _ => 1)),axesPerm.symm e.2)

def cross (i : Tile) (e : Bond n) : Disk.Wilson.Bit :=
  Disk.Wilson.outgoing (midpoint n i) (index e)

def sign (b : Disk.Wilson.Bit) := emb Om (fun _ => Disk.Wilson.center b)

def flip (U : Carre.Fine n) : Carre.Fine n :=
  fun e => sign (cross 0 e) * U e

def standard (e : Bond n) : Fin3 Om := YM.Copies.seam n (Carre.holo false) e

def compatible (U : Carre.Fine n) : Prop :=
  ∃ g : Site n → YM.Copies.Part Om, ∀ e ∈ interior n,
    proj Om (U e) = g e.1 * cls Om (standard e) * (g (e.1 + step e.2))⁻¹

def pass (u : ℝ) (U : Carre.Fine n) : Prop :=
  compatible U ∧ ∀ f ∈ tested n, G81.chord (faceValue U f) ≤ u

structure Action (n : Side) where
  L : Carre.Fine n → ℝ
  measurable : Measurable L
  lower : ∃ K : ℝ, ∀ U, K ≤ L U
  gauge : GaugeInvariant L
  localize : LocalOn (body n) L

lemma sign_zero : sign 0 = 1 := by
  rw [sign,Disk.Wilson.center_zero]
  exact map_one (emb Om)

lemma sign_add (a b : Disk.Wilson.Bit) : sign (a+b) = sign a * sign b := by
  rw [sign,sign,sign, ← map_mul]
  congr 1
  funext k
  exact Disk.Wilson.center_add a b

lemma sign_sq (b : Disk.Wilson.Bit) : sign b * sign b = 1 := by
  rw [← sign_add,Disk.Wilson.bit_twice,sign_zero]

lemma sign_proj (b : Disk.Wilson.Bit) : proj Om (sign b) = 1 :=
  (proj_one Om _).mpr (emb_mem Om _)

lemma flip_flip : Involutive (flip (n := n)) := by
  intro U
  funext e
  simp only [flip, ← mul_assoc, sign_sq, one_mul]

lemma flip_meas (n : Side) : Measurable (flip (n := n)) :=
  measurable_pi_lambda _ fun e => measurable_const.mul (measurable_pi_apply e)

end Disk.Engine.Patch81
