import NuitCoupeRepere
set_option autoImplicit false
noncomputable section
namespace Disk.Cut
open MeasureTheory Filter YM YM.Lattice YM.Wilson YM.RG YM.RG.PathData
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 1400000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {c : Clip} {R : PathData G}


def Spread (U : Config G n) (x : Site n) (r : ℕ) (D e : ℝ) (a b : Step) :=
  ∃ v : G.Color, ‖v‖ ≤ D ∧ ∀ y ∈ box x r,
    ‖G.curvature (travel U y (oriented a b)) - v‖ ≤ e

def Gentle (U : Config G n) (x : Site n) (r : ℕ) (l : ℝ) :=
  ∀ y ∈ box x r, ∀ b : Step, ∃ u : G.El, G.chord u ≤ l ∧
    ∀ v : G.Color, G.adjoint (b.read U y) v = G.adjoint u v

lemma Gentle.action {U : Config G n} {x : Site n} {D d l : ℝ} {r : ℕ}
    (h : Gentle U x r l) (y : Site n) (hy : y ∈ box x r) (b : Step)
    (v : G.Color) (hv : ‖v‖ ≤ D) (hd : 2*G.colorScale*l*D ≤ d) :
    ‖G.adjoint (b.read U y) v - v‖ ≤ d := by
  obtain ⟨u,hu,ha⟩ := h y hy b
  rw [ha v]
  have hp := G.colorScale_pos
  exact (YM.Next.Fluctuations.adjoint_norm_sub _ _).trans ((mul_le_mul
    (mul_le_mul_of_nonneg_left hu (by positivity)) hv
    (norm_nonneg _) (mul_nonneg (by positivity) ((G.chord_nonneg _).trans hu))).trans hd)

namespace Spread
variable {U : Config G n} {x : Site n} {D e d l : ℝ} {a b : Step} {r : ℕ}

lemma smaller (h : Spread U x r D e a b) {r' : ℕ} {e' : ℝ}
    (hr : r' ≤ r) (he : e ≤ e') : Spread U x r' D e' a b := by
  obtain ⟨v,hv,ht⟩ := h
  exact ⟨v,hv,fun y hy => (ht y (le_trans hy hr)).trans he⟩

lemma swap (h : Spread U x r D e a b) : Spread U x r D e b a := by
  obtain ⟨v,hv,ht⟩ := h
  refine ⟨-v, by rwa [norm_neg], fun y hy => ?_⟩
  rw [oriented_swap, G.curvature_inv, neg_sub_neg, norm_sub_rev]
  exact ht y hy

lemma nearby (x : Site n) (r : ℕ) {y : Site n} (hy : y ∈ box x r) (a : Step) :
    y+a.vec ∈ box x (r+1) := by
  have hh : separation y (y+a.vec) ≤ 1 := by
    rw [separation_comm,separation,add_sub_cancel_left]; exact step_le _
  exact (separation_triangle ..).trans (Nat.add_le_add hy hh)

lemma turn (h : Spread U x (r+1) D e a.rev b)
    (hg : Gentle U x r l) (hd : 2*G.colorScale*l*D ≤ d) :
    Spread U x r D (e+d) a b := by
  obtain ⟨v,hv,ht⟩ := h
  refine ⟨-v, by rwa [norm_neg], fun y hy => ?_⟩
  have hh := ht _ (nearby x r hy a)
  rw [oriented_swap b a.rev,oriented_next,G.curvature_inv] at hh
  have eq : (a.read U y)⁻¹ * travel U y (oriented a b) * a.read U y =
      (a.read U y)⁻¹ * travel U y (oriented a b) * ((a.read U y)⁻¹)⁻¹ := by rw [inv_inv]
  rw [eq,G.curvature_conjugate] at hh
  have he := hh
  rw [← G.norm_adjoint (a.read U y),map_sub,map_neg,← G.adjoint_mul,mul_inv_cancel,
    G.adjoint_one] at he
  have hm := hg.action y hy a v hv hd
  rw [show G.curvature (travel U y (oriented a b)) - -v =
      -(-G.curvature (travel U y (oriented a b)) - v) by abel,norm_neg]
  refine (norm_sub_le_norm_sub_add_norm_sub _ (G.adjoint (a.read U y) v) _).trans ?_
  exact add_le_add he hm


lemma orient (h : Spread U x (r+1) D e (posDir a.dir) b)
    (hg : Gentle U x r l) (hd : 2*G.colorScale*l*D ≤ d) (hp : 0 ≤ d) :
    Spread U x r D (e+d) a b := by
  rcases a with ⟨i,_|_⟩
  · exact h.smaller (Nat.le_succ _) (le_add_of_nonneg_right hp)
  · exact h.turn hg hd

lemma any (h : ∀ i : PlaqAxes,
      Spread U x (r+2) D e (posDir i.val.1) (posDir i.val.2))
    (hg : Gentle U x (r+1) l) (hd : 2*G.colorScale*l*D ≤ d) (hp : 0 ≤ d)
    (a b : Step) (hne : a.dir ≠ b.dir) : Spread U x r D (e+d+d) a b := by
  have hh : Spread U x (r+2) D e (posDir a.dir) (posDir b.dir) := by
    rcases lt_or_gt_of_ne hne with u|u
    · exact h ⟨(_, _),u⟩
    · exact (h ⟨(_, _),u⟩).swap
  have hh' : Spread U x (r+1) D (e+d) b (posDir a.dir) := orient hh.swap hg hd hp
  exact orient hh'.swap (fun y hy => hg y (le_trans hy (Nat.le_succ _))) hd hp


lemma rotate_point (s : Signed) (x : Site n) {y : Site n} (r : ℕ)
    (hy : y ∈ box ((s⁻¹).act x) r) : s.act y ∈ box x r := by
  change pdist (x - s.act y) ≤ r
  change pdist ((s⁻¹).act x - y) ≤ r at hy
  rw [← pdist_invariant s, Signed.act_sub, Signed.act_inv] at hy
  exact hy

lemma signed (U : Config G n) (x : Site n) {r : ℕ} {D e d l : ℝ}
    (g : Site n → G.El)
    (h : ∀ i : PlaqAxes, Spread (Lattice.gauge g U) x (r+2) D e
      (posDir i.val.1) (posDir i.val.2))
    (hg : Gentle (Lattice.gauge g U) x (r+1) l)
    (hd : 2*G.colorScale*l*D ≤ d) (hp : 0 ≤ d)
    (s : Signed) (i : PlaqAxes) :
    Near (pull s 0 U) ((s⁻¹).act x) r i (e+d+d) d := by
  let a := (posDir i.val.1).rotate s
  let b := (posDir i.val.2).rotate s
  have hn : a.dir ≠ b.dir := s.perm.injective.ne i.property.ne
  obtain ⟨v,hv,ht⟩ := any h hg hd hp a b hn
  refine ⟨(fun y => g (affine s 0 y)),v,?_,?_⟩
  · intro y hy
    rw [← pull_g,faceValue,travel_pull]
    rw [show List.map _ (square i.val.1 i.val.2) = oriented a b by
      rw [show square _ _ = oriented (posDir i.val.1) (posDir i.val.2) from rfl, oriented, oriented]
      simp [← Step.rev_rotate,a,b]]
    simp only [affine,add_zero]
    exact ht _ (rotate_point s x r hy)
  · intro y hy j _
    rw [← pull_g]
    have ht' := hg.action (s.act y) ((rotate_point s x r hy).trans (Nat.le_succ _)) (j.rotate s) v hv hd
    have hh : j.read (pull s 0 (Lattice.gauge g U)) y =
        (j.rotate s).read (Lattice.gauge g U) (s.act y) := by
      have hh := travel_pull [j] (Lattice.gauge g U) s y 0
      simpa only [travel, List.map_cons,List.map_nil,affine, add_zero,mul_one] using hh
    rwa [hh]

end Spread
end Disk.Cut
