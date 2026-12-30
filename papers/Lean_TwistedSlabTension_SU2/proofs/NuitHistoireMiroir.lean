import YM.Copies.L7.Interfaces

/-! Exchange the two untwisted directions and retain the orientation of each face. -/
set_option autoImplicit false
noncomputable section
namespace YM.Copies.L7.Slab
open Finset
set_option maxHeartbeats 1500000

def turn : Equiv.Perm Dir := Equiv.swap 2 3

def turnFace (p : Face) : Face :=
  if h : turn p.val.1 < turn p.val.2 then ⟨(turn p.val.1, turn p.val.2),h⟩ else p

lemma turnFace_invol : Function.Involutive turnFace := by
  rintro ⟨⟨a,b⟩,h⟩
  fin_cases a <;> fin_cases b <;> first | exact absurd h (by decide) | rfl

def flipFace : Equiv.Perm Face :=
  ⟨turnFace,turnFace,turnFace_invol,turnFace_invol⟩

def signFace (p : Face) : ℂ := if p.val.1 = 2 then -1 else 1

@[simp] lemma star_sign (p : Face) : star (signFace p) = signFace p := by
  unfold signFace; split <;> simp

@[simp] lemma norm_sign (p : Face) : ‖signFace p‖ = 1 := by
  unfold signFace; split <;> simp

def turnMatrix (F : Matrix Face Face ℂ) : Matrix Face Face ℂ :=
  fun i j => signFace i * signFace j * F (flipFace i) (flipFace j)

def mirror (Q : Symbol) : Symbol := fun k => turnMatrix (Q (k ∘ turn))

theorem mirror_adm {Q : Symbol} {σ C c : ℝ} (h : Admissible Q σ C c) :
    Admissible (mirror Q) σ C c := by
  refine ⟨h.strip_pos,h.bound_pos,h.lower_pos,?_,?_,?_,?_,?_⟩
  · change turnMatrix (Q 0) = _
    rw [h.metric_zero]
    ext i j
    by_cases hij : i = j
    · subst j; simp [turnMatrix,signFace]; split <;> simp
    · simp [turnMatrix,hij]
  · intro k l
    exact congrArg turnMatrix (h.periodic (k ∘ turn) (l ∘ turn))
  · intro k
    unfold Matrix.IsHermitian
    ext i j
    have e := congrArg (fun M => M (flipFace i) (flipFace j)) (h.hermitian (k ∘ turn)).eq
    simp only [Matrix.conjTranspose_apply] at e
    simp only [mirror,turnMatrix,Matrix.conjTranspose_apply,star_mul,star_sign,e]
    ring
  · intro k v
    have he := h.elliptic (k ∘ turn) (fun i => signFace (flipFace.symm i) * v (flipFace.symm i))
    rw [← Equiv.sum_comp flipFace,← Equiv.sum_comp flipFace
      (fun i => star (signFace (flipFace.symm i) * v (flipFace.symm i)) *
        ∑ j, Q (k ∘ turn) i j * (signFace (flipFace.symm j) * v (flipFace.symm j)))] at he
    simp only [Equiv.symm_apply_apply,norm_mul,norm_sign,one_mul,star_mul,star_sign] at he
    refine he.trans_eq (congrArg Complex.re ?_)
    refine sum_congr rfl fun i _ => ?_
    rw [← Equiv.sum_comp flipFace,mul_sum,mul_sum]
    refine sum_congr rfl fun j _ => ?_
    simp only [Equiv.symm_apply_apply,mirror,turnMatrix]
    ring
  · obtain ⟨E,hE,hd,hb⟩ := h.extension
    have hp : Set.MapsTo (fun z : CMom => z ∘ turn) (tube σ) (tube σ) :=
      fun z hz i => hz (turn i)
    refine ⟨fun z => turnMatrix (E (z ∘ turn)),?_,?_,?_⟩
    · intro k
      exact congrArg turnMatrix (hE (k ∘ turn))
    · intro i j
      have hh : Differentiable ℂ (fun z : CMom => z ∘ turn) :=
        differentiable_pi.mpr fun i => differentiable_apply (turn i)
      exact (differentiableOn_const (signFace i * signFace j)).mul ((hd (flipFace i) (flipFace j)).comp hh.differentiableOn hp)
    · intro z hz i j
      simpa only [turnMatrix,norm_mul,norm_sign,one_mul] using hb _ (hp hz) (flipFace i) (flipFace j)

lemma grad_turn (k : Mom) (i : Dir) : grad k i = grad (k ∘ turn) (turn i) := by
  simp [grad,turn]

lemma curl_turn (k : Mom) (p : Face) (i : Dir) :
    curl k p i = signFace p * curl (k ∘ turn) (flipFace p) (turn i) := by
  obtain ⟨⟨a,b⟩,h⟩ := p
  fin_cases a <;> fin_cases b <;> try exact absurd h (by decide)
  all_goals fin_cases i <;> simp [curl,signFace,flipFace,turnFace,turn,Equiv.swap_apply_def,grad]

lemma one_turn (Q : Symbol) (k : Mom) :
    oneForm (mirror Q) k = (oneForm Q (k ∘ turn)).submatrix turn turn := by
  ext i j
  simp only [oneForm,Matrix.submatrix_apply,Matrix.add_apply,Matrix.mul_apply,Matrix.conjTranspose_apply]
  congr 1
  · symm
    rw [← Equiv.sum_comp flipFace]
    refine sum_congr rfl fun a _ => ?_
    rw [← Equiv.sum_comp flipFace,sum_mul,sum_mul]
    refine sum_congr rfl fun b _ => ?_
    rw [curl_turn k b i,curl_turn k a j,star_mul,star_sign]
    unfold mirror turnMatrix signFace
    split_ifs <;> ring
  · unfold longPart
    rw [grad_turn k i,grad_turn k j]

theorem ell_mirror (Q : Symbol) (k : Mom) : ell (mirror Q) k = ell Q (k ∘ turn) := by
  have he : lam k = lam (k ∘ turn) := (Equiv.sum_comp turn (fun i => 2 - 2*Real.cos (k i))).symm
  unfold ell
  rw [he,one_turn,Matrix.det_submatrix_equiv_self]

#print axioms mirror_adm
#print axioms ell_mirror
end YM.Copies.L7.Slab
