import NuitDisqueSeize

/-!
Finite chessboard estimate. A normalized maximizer is chosen with
the fewest cut edges. A reflection through any one cut edge turns
both doublings into maximizers, and strictly reduces the sum of their
edge counts. The argument works even when some expectations vanish.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Chess
open Finset
set_option maxHeartbeats 3000000

variable {α : Type*} [Fintype α]

abbrev Pattern (α : Type*) := α → Bool

def size (S : Pattern α) : ℕ := ∑ x, if S x then 1 else 0
def cost (edge : α → α → Bool) (S : Pattern α) (e : α × α) : ℕ :=
  if edge e.1 e.2 ∧ S e.1 ≠ S e.2 then 1 else 0
def cuts (edge : α → α → Bool) (S : Pattern α) : ℕ := ∑ e, cost edge S e

structure Mirror (edge : α → α → Bool) where
  swap : α ≃ α
  half : α → Bool
  invol : Function.Involutive swap
  opposite : ∀ x, half (swap x) ≠ half x
  isometry : ∀ x y, edge (swap x) (swap y) = edge x y
  crossing : ∀ x y, edge x y → half x ≠ half y → swap x = y

variable {edge : α → α → Bool}

namespace Mirror
variable (r : Mirror edge)

def double (S : Pattern α) (b : Bool) : Pattern α :=
  fun x => if r.half x = b then S x else S (r.swap x)

lemma split_size (S : Pattern α) :
    size (r.double S true) + size (r.double S false) = size S + size S := by
  let f := fun x => if S x then 1 else 0
  have he : size S = ∑ x, f (r.swap x) := (Equiv.sum_comp r.swap f).symm
  calc
    _ = ∑ x, (f x + f (r.swap x)) := by
      unfold size
      rw [← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun x _ => by
        cases hh : r.half x <;> simp [f, double, hh, add_comm]
    _ = _ := by rw [Finset.sum_add_distrib, ← he]; rfl

omit [Fintype α] in
lemma crossing_same (S : Pattern α) {x y : α} (e : edge x y)
    (h : r.half x ≠ r.half y) (b : Bool) : r.double S b x = r.double S b y := by
  have hx := r.crossing x y e h
  have hy : r.swap y = x := hx ▸ r.invol x
  unfold double
  rw [hx,hy]
  cases h₁ : r.half x <;> cases h₂ : r.half y <;> cases b <;> simp_all

lemma lowers (S : Pattern α) {x y : α} (e : edge x y)
    (h : r.half x ≠ r.half y) (hs : S x ≠ S y) :
    cuts edge (r.double S true) + cuts edge (r.double S false) <
      cuts edge S + cuts edge S := by
  let p := Equiv.prodCongr r.swap r.swap
  have hsum : (∑ e, cost edge S (p e)) = cuts edge S := Equiv.sum_comp p (cost edge S)
  calc
    _ < ∑ e, (cost edge S e + cost edge S (p e)) := by
      unfold cuts
      rw [← Finset.sum_add_distrib]
      refine Finset.sum_lt_sum (fun ⟨z,w⟩ _ => ?_) ⟨(x,y), Finset.mem_univ _, ?_⟩
      · by_cases he : edge z w = true
        · by_cases hh : r.half z = r.half w
          · cases hz : r.half z <;> simp [cost, p, r.isometry, double, ← hh, hz, add_comm]
          · simp [cost, r.crossing_same S he hh]
        · simp [cost, he]
      · simp [cost, r.crossing_same S e h, e, hs]
    _ = _ := by rw [Finset.sum_add_distrib, hsum]; rfl

end Mirror

/-- Each edge can be crossed by an available reflection. A connected
graph has an edge between the two colours of any mixed marking. -/
structure Board (α : Type*) where
  edge : α → α → Bool
  allowed : Mirror edge → Prop
  connected : ∀ S : Pattern α, S ≠ (fun _ => false) → S ≠ (fun _ => true) →
    ∃ x y, edge x y ∧ S x ≠ S y
  reflect : ∀ x y, edge x y → ∃ r : Mirror edge, allowed r ∧ r.half x ≠ r.half y

def Doubling (g : Board α) (F : Pattern α → ℝ) : Prop :=
  ∀ (r : Mirror g.edge), g.allowed r → ∀ S : Pattern α, F S ^ 2 ≤ F (r.double S true) * F (r.double S false)

private lemma both_eq {a b M : ℝ} (hM : 0 < M) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (ha' : a ≤ M) (hb' : b ≤ M) (he : M^2 ≤ a*b) : a = M ∧ b = M := by
  rw [sq] at he
  constructor
  · exact ha'.antisymm ((mul_le_mul_iff_left₀ hM).mp
      (he.trans (mul_le_mul_of_nonneg_left hb' ha)))
  · exact hb'.antisymm ((mul_le_mul_iff_right₀ hM).mp
      (he.trans (mul_le_mul_of_nonneg_right ha' hb)))

theorem maximum (g : Board α) (F : Pattern α → ℝ) (hp : ∀ S, 0 ≤ F S)
    (hz : F (fun _ => false) = 1) (hu : F (fun _ => true) ≤ 1) (hd : Doubling g F) :
    ∀ S, F S ≤ 1 := by
  classical
  obtain ⟨T,_,hT⟩ := Finset.exists_max_image (Finset.univ : Finset (Pattern α)) F
    (Finset.univ_nonempty)
  have ht (U : Pattern α) := hT U (Finset.mem_univ U)
  have hm : 0 < F T := lt_of_lt_of_le zero_lt_one (hz ▸ ht (fun _ => false))
  let good := Finset.univ.filter (fun S : Pattern α => F S = F T)
  have hne : good.Nonempty := ⟨T,Finset.mem_filter.mpr ⟨Finset.mem_univ _,rfl⟩⟩
  obtain ⟨S,hS,hmin⟩ := Finset.exists_min_image good (cuts g.edge) hne
  have hs := (Finset.mem_filter.mp hS).2
  suffices F S ≤ 1 from fun U => (ht U).trans (hs ▸ this)
  by_cases h0 : S = fun _ => false
  · exact (congrArg F h0).le.trans hz.le
  by_cases h1 : S = fun _ => true
  · exact (congrArg F h1).le.trans hu
  obtain ⟨x,y,e,hxy⟩ := g.connected S h0 h1
  obtain ⟨r,har,hr⟩ := g.reflect x y e
  have hh := hd r har S
  rw [hs] at hh
  obtain ⟨ha,hb⟩ := both_eq hm (hp _) (hp _) (ht _) (ht _) hh
  have hmin' (U : Pattern α) (hU : F U = F T) : cuts g.edge S ≤ cuts g.edge U :=
    hmin U (Finset.mem_filter.mpr ⟨Finset.mem_univ _,hU⟩)
  exact absurd (r.lowers S e hr hxy)
    (not_lt.mpr (add_le_add (hmin' _ ha) (hmin' _ hb)))

theorem estimate (g : Board α) (F : Pattern α → ℝ) (hp : ∀ S, 0 ≤ F S)
    (hz : F (fun _ => false) = 1) (hd : Doubling g F)
    {c : ℝ} (hc : 0 < c) (hu : F (fun _ => true) ≤ c ^ Fintype.card α) :
    ∀ S, F S ≤ c ^ size S := by
  let G := fun S => F S / c ^ size S
  have hG : Doubling g G := by
    intro r har S
    unfold G
    rw [div_pow, div_mul_div_comm, ← pow_add, r.split_size, pow_add, sq (c ^ size S)]
    exact div_le_div_of_nonneg_right (hd r har S) (by positivity)
  have hz' : G (fun _ => false) = 1 := by simp [G, size, hz]
  have hu' : G (fun _ => true) ≤ 1 := by
    apply (div_le_one (pow_pos hc _)).mpr
    simpa [size] using hu
  intro S
  exact (div_le_one (pow_pos hc _)).mp (maximum g G
    (fun U => div_nonneg (hp _) (by positivity)) hz' hu' hG S)

#print axioms estimate
end Disk.Chess
