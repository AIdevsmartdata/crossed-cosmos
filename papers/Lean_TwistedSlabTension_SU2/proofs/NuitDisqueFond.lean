import NuitDisquePente

/-!
A smooth background g and a scalar cutoff f determine all links
with origin x. The sampled quotients are flat before the cutoff.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter
open scoped Topology
set_option maxHeartbeats 650000

structure Model (E : Type*) where
  f : E → ℝ
  g : E → Q
  norm : ∀ x, ‖g x‖ = 1

namespace Model
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (M : Model E) (x u v : E) (d : ℝ)

def background (x y : E) := star (M.g x) * M.g y
def connection := star (M.g x) * slope M.g x u d
def sample : Sample := ⟨d,M.f x,slope M.f x u d,slope M.f x v d,
  M.connection x u d,M.connection (slide x u d) v d,
  M.connection x v d,M.connection (slide x v d) u d⟩

def raw := 1 + M.f x • (M.background x (slide x u d) - 1)
def link := unit (M.raw x u d)
def circuit :=
  (M.link x u d * M.link (slide x u d) v d) *
    (M.link x v d * M.link (slide x v d) u d)⁻¹

omit [NormedAddCommGroup E] [NormedSpace ℝ E] in
lemma compose (a b c : E) :
    M.background a b * M.background b c = M.background a c := by
  have he := (Unitary.mem_iff.mp (unit_mem (M.norm b))).2
  unfold background
  rw [← mul_assoc,mul_assoc _ (M.g b),he,mul_one]

lemma connect_eq {d : ℝ} (hd : d ≠ 0) :
    d • M.connection x u d = M.background x (slide x u d) - 1 := by
  have he := (Unitary.mem_iff.mp (unit_mem (M.norm x))).1
  unfold connection slope background
  rw [← mul_smul_comm,smul_inv_smul₀ hd,mul_sub,he]

lemma flat {d : ℝ} (hd : d ≠ 0) : (M.sample x u v d).flat := by
  have ha (x u : E) : edge 1 d (M.connection x u d) = M.background x (slide x u d) := by
    rw [edge,one_mul,M.connect_eq _ _ hd,add_sub_cancel]
  have he : slide (slide x u d) v d = slide (slide x v d) u d := add_right_comm _ _ _
  unfold Sample.flat
  simp only [sample,ha,M.compose,he]

lemma raw_eq {d : ℝ} (hd : d ≠ 0) :
    M.raw x u d = edge (M.f x) d (M.connection x u d) := by
  rw [raw,edge,mul_smul,M.connect_eq _ _ hd]

lemma path_eq {d : ℝ} (hd : d ≠ 0) :
    M.raw x u d * M.raw (slide x u d) v d = (M.sample x u v d).p := by
  have he : M.f x + d * slope M.f x u d = M.f (slide x u d) := by
    rw [slope,smul_eq_mul,← mul_assoc,mul_inv_cancel₀ hd,one_mul,add_sub_cancel]
  simp only [M.raw_eq _ _ hd,sample,Sample.p,path,he]

lemma circuit_eq {d : ℝ} (hd : d ≠ 0) (ha : 0 < (M.sample x u v d).area) :
    M.circuit x u v d = (M.sample x u v d).face := by
  have hp : (M.sample x u v d).p ≠ 0 := by
    intro he; simp [Sample.area,he] at ha
  have hq : (M.sample x v u d).p ≠ 0 := by
    change (M.sample x u v d).q ≠ 0
    intro he; simp [Sample.area,he] at ha
  have he (u v : E) (h : (M.sample x u v d).p ≠ 0) :
      M.link x u d * M.link (slide x u d) v d = unit (M.sample x u v d).p := by
    rw [← M.path_eq _ _ _ hd] at h ⊢
    exact (unit_mul (left_ne_zero_of_mul h) (right_ne_zero_of_mul h)).symm
  rw [circuit,he _ _ hp,he _ _ hq]
  rfl

#print axioms circuit_eq
end Model
end Disk.Quat
