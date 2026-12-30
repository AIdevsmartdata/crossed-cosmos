import NuitHistoireBords
import NuitDisqueGrille
import NuitGazReference

/-!
Quadrature of the field cost in the actual native box. Each long
coordinate is shifted by one index and the two short coordinates are
left unchanged. The resulting injection suffices by nonnegativity.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Filter YM YM.Lattice YM.Copies Disk.Engine Disk.Grid
open scoped Classical BigOperators
set_option maxHeartbeats 650000
set_option maxRecDepth 8192
variable {n : Side}

abbrev Grid4 := ℕ × ℕ × ℕ × ℕ

def all4 (N : ℕ) : Finset Grid4 :=
  Finset.range N ×ˢ (Finset.range N ×ˢ (Finset.range N ×ˢ Finset.range N))

def native4 (x : Site n) : Grid4 :=
  ((x (axesPerm 0)).val - 1,(x (axesPerm 1)).val - 1,(x 0).val,(x 1).val)

lemma in_all4 (x : Site n) : native4 x ∈ all4 n.val := by
  simp only [all4,native4,Finset.mem_product,Finset.mem_range]
  exact ⟨lt_of_le_of_lt (Nat.sub_le _ _) (ZMod.val_lt _),
    lt_of_le_of_lt (Nat.sub_le _ _) (ZMod.val_lt _),ZMod.val_lt _,ZMod.val_lt _⟩

lemma native4_inj (n : Side) : Set.InjOn (native4 (n := n)) ↑(Patch81.body n).toFinset := by
  intro x hx y hy he
  rw [Finset.mem_coe,Set.mem_toFinset] at hx hy
  simp only [native4,Prod.mk.injEq] at he
  obtain ⟨h0,h1,h2,h3⟩ := he
  have hh (i : Axis) (hi : i = 0 ∨ i = 1)
      (h : (x (axesPerm i)).val-1 = (y (axesPerm i)).val-1) : x (axesPerm i) = y (axesPerm i) := by
    have hu := (Patch81.body_strict hx i hi).1
    have hv := (Patch81.body_strict hy i hi).1
    apply ZMod.val_injective n.val
    omega
  funext i
  fin_cases i
  · exact ZMod.val_injective _ h2
  · exact ZMod.val_injective _ h3
  · exact hh 1 (Or.inr rfl) h1
  · exact hh 0 (Or.inl rfl) h0

lemma grid_long {x : Site n} (hx : x ∈ Patch81.body n) (hn : 4 ∣ n.val)
    (d : Axis) (hd : d = 0 ∨ d = 1) :
    Grid.point n.val Quat.lower (1/2) ((x (axesPerm d)).val-1) = long x d := by
  have hp := (Patch81.body_strict hx d hd).1
  have he : ((n.val / 4 : ℕ) : ℝ) * 4 = n.val := by
    exact_mod_cast Nat.div_mul_cancel hn
  have ht : 0 < (n.val:ℝ) := by exact_mod_cast n.property
  unfold Grid.point Quat.lower long
  rw [Nat.cast_sub hp,Nat.cast_one]
  field_simp
  linarith

lemma field_nonneg (f : ℝ → ℝ) (p q : ℝ × ℝ) : 0 ≤ fieldCost f p q := by
  have hg : 0 ≤ Axis.speed q.1 q.2 :=
    add_nonneg (Axis.sq_nonnegative _) (Axis.sq_nonnegative _)
  have hh : 0 ≤ Axis.area q.1 q.2 := Axis.sq_nonnegative _
  unfold fieldCost transverse
  refine le_trans ?_ (mass_mono _ _ hg hh)
  unfold mass Cartesian A
  simp only [mul_zero,add_zero]
  positivity

def term (N : ℕ) (f : ℝ → ℝ) (i : Grid4) :=
  (N:ℝ)⁻¹ ^4 * (fieldCost f
    (Grid.point N Quat.lower (1/2) i.1,Grid.point N Quat.lower (1/2) i.2.1)
    (Grid.point N 0 0 i.2.2.1,Grid.point N 0 0 i.2.2.2) + 0.001)

lemma grid_mean (N : ℕ) (f : ℝ → ℝ) :
    ∑ i ∈ all4 N, term N f i =
      mean2 N Quat.lower (1/2) (fun p => mean2 N 0 0 (fun q => fieldCost f p q + 0.001)) := by
  simp only [all4,term,Finset.sum_product,mean2,mean,← Finset.mul_sum]
  ring

lemma grid_dom (hn : 4 ∣ n.val) (f : ℝ → ℝ) :
    ∑ x ∈ (Patch81.body n).toFinset, (n.val:ℝ)⁻¹ ^4 *
        (fieldCost f (long x 0,long x 1) (((x 0).val:ℝ)/n.val,((x 1).val:ℝ)/n.val) + 0.001) ≤
      ∑ i ∈ all4 n.val, term n.val f i := by
  have hsub : (Patch81.body n).toFinset.image native4 ⊆ all4 n.val := by
    intro i hi
    obtain ⟨x,_,rfl⟩ := Finset.mem_image.mp hi
    exact in_all4 x
  refine le_trans ?_ (Finset.sum_le_sum_of_subset_of_nonneg hsub
    (f := term n.val f) fun i _ _ => ?_)
  · rw [Finset.sum_image (native4_inj n)]
    apply le_of_eq
    refine Finset.sum_congr rfl fun x hx => ?_
    rw [Set.mem_toFinset] at hx
    simp only [term,native4,grid_long hx hn 0 (Or.inl rfl),grid_long hx hn 1 (Or.inr rfl)]
    simp [Grid.point]
  · unfold term
    exact mul_nonneg (by positivity) (add_nonneg (field_nonneg _ _ _) (by norm_num))

lemma cost_grid {f : ℝ → ℝ} (hf : Disk.Collar.SmoothDisk f) :
    ∀ᶠ N : ℕ in atTop, ∀ n : Side, n.val=N → 4 ∣ n.val →
      ∑ x ∈ (Patch81.body n).toFinset, (n.val:ℝ)⁻¹ ^4 *
        (fieldCost f (long x 0,long x 1) (((x 0).val:ℝ)/n.val,((x 1).val:ℝ)/n.val) + 0.001) ≤
          2*Disk.Axis.polarEnergy f+0.01 := by
  filter_upwards [grid_upper hf (show (0:ℝ) < 0.009 by norm_num)] with N hN
  intro n hn h4
  subst N
  refine (grid_dom h4 f).trans ?_
  rw [grid_mean]
  have hinner (p : ℝ × ℝ) :
      mean2 n.val 0 0 (fun q => fieldCost f p q + 0.001) =
        mean2 n.val 0 0 (fieldCost f p) + 0.001 := by
    rw [mean2_add,mean2_const (n := n.val) (u := 0) (t := 0) n.property 0.001]
  simp_rw [hinner]
  rw [mean2_add,mean2_const (n := n.val) (u := Quat.lower) (t := 1/2) n.property 0.001]
  linarith only [hN]

#print axioms cost_grid
end Disk.Quat.Frame
