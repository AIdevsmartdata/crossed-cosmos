import NuitCoupeSigne
import NuitCoupeConvergence
import NuitCoupeAxes
set_option autoImplicit false
noncomputable section
namespace Disk.Mode
open YM YM.Lattice YM.RG YM.Wilson YM.RG.PathData Disk.Cut Disk.Collar
open scoped Matrix.Norms.Frobenius
set_option maxHeartbeats 850000
set_option maxRecDepth 4096
variable {G : Gauge} {n : Side} {σ C Λ : ℝ} {Q : Rep G n} {m : ℕ}
    {mask : Finset (Site n)} {X : Config G n} {f : ℝ → ℝ}

def SheetControl (m : ℕ) (X : Config G n) (x : Site n) (C η : ℝ) : Prop :=
  (∀ y ∈ Cut.box x (m+2), ∀ i : PlaqAxes,
    G.chord (faceValue X (y,i)) ≤ η/(8*(n.val:ℝ)^2)) ∨
    ∃ (g : Site n → G.El), Gentle (Lattice.gauge g X) x (m+1) (C/n.val) ∧
      ∀ i : PlaqAxes, Spread (Lattice.gauge g X) x (m+2) (C/(n.val:ℝ)^2)
        (η/(8*(n.val:ℝ)^2)) (posDir i.val.1) (posDir i.val.2)

lemma SheetControl.lift {C K η : ℝ} {x : Site n}
    (h : SheetControl m X x C η)
    (hK : 0 ≤ K) (_hη : 0 ≤ η) (hd : 2*G.colorScale*C^2 ≤ K)
    (hs : 16*K ≤ (n.val:ℝ)*η) (s : Signed) (i : PlaqAxes) :
    Cut.Near (pull s 0 X) ((s⁻¹).act x) m i (η / (4*(n.val:ℝ)^2)) (K / (n.val:ℝ)^3) := by
  have hn : (0:ℝ) < n.val := by exact_mod_cast n.property
  have he : η/(8*(n.val:ℝ)^2)+K/(n.val:ℝ)^3+K/(n.val:ℝ)^3 ≤ η/(4*(n.val:ℝ)^2) := by
    field_simp
    linarith
  rcases h with hf | ⟨g,hg,hv⟩
  · apply Near.flat (by positivity)
    intro y hy
    let z := s.act y
    have hz : z ∈ Cut.box x m := Spread.rotate_point s x m hy
    have ha : (s⁻¹).act z = y := by unfold z; rw [← Signed.act_mul,inv_mul_cancel,Signed.act_one]
    have hc : G.chord (faceValue (pull s 0 X) (y,i)) =
        G.chord (faceValue X (move s (z,i))) := by simpa only [ha] using chord_move X s z i
    rw [hc]
    have hj : (move s (z,i)).1 ∈ Cut.box x (m+2) :=
      (separation_triangle ..).trans (Nat.add_le_add hz (move_two s (z,i)))
    exact (hf _ hj _).trans (by
      have : 0 ≤ K/(n.val:ℝ)^3 := by positivity
      linarith)
  · have hh : 2*G.colorScale*(C/n.val)*(C/(n.val:ℝ)^2) ≤ K/(n.val:ℝ)^3 := by
      field_simp
      linarith
    obtain ⟨a,v,hh',hw⟩ := Spread.signed X x g hv hg hh (by positivity) s i
    exact ⟨a,v,fun y hy => (hh' y hy).trans he,hw⟩

structure Unrotated (m : ℕ) (mask A : Finset (Site n)) (X : Config G n)
    (f : ℝ → ℝ) (C η : ℝ) : Prop where
  enlarge : ∀ x ∈ mask, ∀ y, separation x y ≤ 2 → y ∈ A
  direct : squares A X ≤ 2 * Disk.Axis.polarEnergy f + 0.02
  scale : ∀ y ∈ A, ∀ i : PlaqAxes, G.chord (faceValue X (y,i)) ≤ C/(n.val:ℝ)^2
  chart : ∀ x ∈ mask, SheetControl m X x C η

lemma Unrotated.shift {A : Finset (Site n)} {C K η : ℝ}
    (h : Unrotated m mask A X f C η) (hK : 0 ≤ K)
    (hc : C ≤ K) (hη : 0 ≤ η) (hd : 2*G.colorScale*C^2 ≤ K)
    (hs : 16*K ≤ (n.val:ℝ)*η) : LocalControl m mask X f K η := by
  intro s
  refine ⟨(chord_enlarge X s A h.enlarge).trans h.direct,?_,
    fun x hx i => (h.chart x hx).lift hK hη hd hs s i⟩
  intro x hx i
  rw [chord_move]
  have hh : (move s (x,i)).1 ∈ A := h.enlarge x hx _ (move_two s (x,i))
  exact (h.scale _ hh _).trans (div_le_div_of_nonneg_right hc (sq_nonneg _))

#print axioms Unrotated.shift
end Disk.Mode
