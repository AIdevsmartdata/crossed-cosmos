import NuitDisqueDefaut

/-!
The normalized plaquette has the correct continuum curvature as its
leading imaginary part. Its squared chord admits a continuous upper
bound even when the limiting curvature vanishes.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
open Filter
open scoped Quaternion Topology
set_option maxHeartbeats 850000

structure Sample where
  d : ℝ
  f : ℝ
  u : ℝ
  v : ℝ
  a : Q
  b : Q
  c : Q
  e : Q

namespace Sample
variable (s : Sample)

def flat : Prop := edge 1 s.d s.a * edge 1 s.d s.b = edge 1 s.d s.c * edge 1 s.d s.e
def p := path s.f s.u s.d s.a s.b
def q := path s.f s.v s.d s.c s.e
def F := curvature s.f s.u s.v s.d s.a s.b s.c s.e
def area := ‖s.p‖ * ‖s.q‖
def cost := ‖s.F‖^2 / s.area
def lead := s.area⁻¹ • (s.F * star s.q).im
def face := loop s.p s.q

lemma bound (h : s.flat) (hp : 0 < s.area) :
    ‖(s.face : Q) - 1‖^2 ≤ s.d^4 * s.cost := by
  rw [face,loop_dist,cost,← mul_div_assoc,le_div_iff₀ hp,mul_comm _ s.area]
  apply (projected s.p s.q).trans_eq
  have he : s.p - s.q = s.d^2 • s.F := cancellation _ _ _ _ _ _ _ _ h
  rw [he,norm_smul,Real.norm_of_nonneg (sq_nonneg _)]
  ring

lemma exact_lead (h : s.flat) (hp : 0 < s.area) :
    (s.face : Q).im = s.d^2 • s.lead := by
  have hp' : s.p ≠ 0 := by
    intro he
    simp [area,he] at hp
  have hq' : s.q ≠ 0 := by
    intro he
    simp [area,he] at hp
  unfold lead
  rw [smul_smul,← div_eq_mul_inv]
  exact loop_scaled _ _ _ _ _ _ _ _ h hp' hq'

variable {ι : Type*} {l : Filter ι} {S : ι → Sample}
    {f u v : ℝ} {a b : Q}

structure Limit (l : Filter ι) (S : ι → Sample) (f u v : ℝ) (a b : Q) : Prop where
  d₀ : Tendsto (fun i => (S i).d) l (𝓝 0)
  f₀ : Tendsto (fun i => (S i).f) l (𝓝 f)
  u₀ : Tendsto (fun i => (S i).u) l (𝓝 u)
  v₀ : Tendsto (fun i => (S i).v) l (𝓝 v)
  a₀ : Tendsto (fun i => (S i).a) l (𝓝 a)
  b₀ : Tendsto (fun i => (S i).b) l (𝓝 b)
  c₀ : Tendsto (fun i => (S i).c) l (𝓝 b)
  e₀ : Tendsto (fun i => (S i).e) l (𝓝 a)

def tensor (f u v : ℝ) (a b : Q) := u • b - v • a + (f^2-f) • (a*b-b*a)

namespace Limit
variable (h : Limit l S f u v a b)
include h

lemma p₀ : Tendsto (fun i => (S i).p) l (𝓝 1) := by
  have h₁ := tendsto_const_nhds (x := (1:Q)) |>.add ((h.f₀.mul h.d₀).smul h.a₀)
  have h₂ := tendsto_const_nhds (x := (1:Q)) |>.add
    (((h.f₀.add (h.d₀.mul h.u₀)).mul h.d₀).smul h.b₀)
  simpa only [p,path,edge,mul_zero,zero_smul,add_zero,one_mul] using h₁.mul h₂

lemma q₀ : Tendsto (fun i => (S i).q) l (𝓝 1) := by
  have h₁ := tendsto_const_nhds (x := (1:Q)) |>.add ((h.f₀.mul h.d₀).smul h.c₀)
  have h₂ := tendsto_const_nhds (x := (1:Q)) |>.add
    (((h.f₀.add (h.d₀.mul h.v₀)).mul h.d₀).smul h.e₀)
  simpa only [q,path,edge,mul_zero,zero_smul,add_zero,one_mul] using h₁.mul h₂

lemma area₀ : Tendsto (fun i => (S i).area) l (𝓝 1) := by
  simpa only [area,norm_one,one_mul] using h.p₀.norm.mul h.q₀.norm

lemma F₀ : Tendsto (fun i => (S i).F) l (𝓝 (tensor f u v a b)) := by
  show Tendsto _ _ (𝓝 (u • b - v • a + (f^2-f) • (a*b-b*a)))
  rw [← limit_curvature]
  exact ((((h.u₀.smul h.b₀).sub (h.v₀.smul h.e₀)).add
    ((h.f₀.mul ((h.f₀.add (h.d₀.mul h.u₀)).sub tendsto_const_nhds)).smul
      (h.a₀.mul h.b₀))).sub
    ((h.f₀.mul ((h.f₀.add (h.d₀.mul h.v₀)).sub tendsto_const_nhds)).smul
      (h.c₀.mul h.e₀)))

lemma cost₀ : Tendsto (fun i => (S i).cost) l (𝓝 (‖tensor f u v a b‖^2)) := by
  simpa only [cost,div_one] using! (h.F₀.norm.pow 2).div h.area₀ one_ne_zero

lemma lead₀ : Tendsto (fun i => (S i).lead) l (𝓝 (tensor f u v a b).im) := by
  let proj : Q →ₗ[ℝ] Q := {
    toFun := fun x => x.im
    map_add' := by intro x y; ext <;> simp
    map_smul' := by intro c x; ext <;> simp }
  have hc : Continuous (fun x : Q => x.im) := proj.continuous_of_finiteDimensional
  have he := (h.area₀.inv₀ one_ne_zero).smul
    (hc.continuousAt.tendsto.comp (h.F₀.mul h.q₀.star))
  simpa only [lead,Function.comp_def,star_one,mul_one,inv_one,one_smul] using he

#print axioms cost₀
#print axioms lead₀
end Limit
end Sample
end Disk.Quat
