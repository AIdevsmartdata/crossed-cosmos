import NuitGazUnSeul
import NuitGazSomme

/-!
Physical filling and the estimates for the unrotated leading rows.
All filling witnesses here are pointwise. No measurable choice of
the initial witness, its frames, or the extension is needed.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {X Y : Layers n} {u K : ℝ} {P : Field n} {g : Site n → G81.El}
  {W : Carre.Fine n} {t : Om → Site n → U} {m : ℕ}

lemma certified (hr : 100000*(m+6) < n.val) (hu : 0 ≤ u)
    (hs : 10^12*(n.val:ℝ)^2*u ≤ 1) (hk : 1 ≤ K) (hp : Small P (K/(n.val:ℝ)^2))
    (hw : Agrees (body n) (Lattice.gauge g W) (pack Y))
    (he : ∀ a, Extension P (X a) (Y a) (t a) (9*u)) :
    Physical W P m u K := by
  have hn : 12000 < n.val := by omega
  have hv := bound_tested hn hu hs hk hp hw he
  refine ⟨fun _ hx _ hy => enlarged_in hx hy,hv,fun _ hy i => hv _ (enlarged_tested hr hy i),
    energy_sum hr hu hs hw he,?_⟩
  intro b hb
  rcases le_or_gt (rho b) 0.2483 with hi|ho
  · exact Or.inr (inner_patch hr hb hw he hi)
  left
  intro y hy i
  have hz : separation b y ≤ m+2 := hy
  have hh : 0.24825 < rho y := by
    linarith only [ho,(abs_le.mp (rho_near hr hb (hz.trans (by omega)))).1]
  exact exterior_small hn hu hw he (nearby_face hr hb hz (by omega) i) hh

theorem physicalExtension : PhysicalExtension := by
  intro n m u K P y hr hu hs hk hp hv hw
  obtain ⟨v,hv'⟩ := hw
  obtain ⟨g,X,hx⟩ := pack_compatible _ hv'.1
  have hn : 12000 < n.val := by omega
  have hb : ∀ p ∈ tested n, G81.chord (faceValue (pack X) p) ≤ u :=
    fun p h => by rw [← related_chord hx h]; exact hv'.2 p h
  have hl : 1000*(n.val:ℝ)^2*(9*u) ≤ 1 := by linarith only [hs]
  choose Y t he using fun a => extend hn (by positivity) hl (small_one hn hu X hb a) hp
  obtain ⟨w,hg⟩ := return_pack hn hx he
  exact ⟨w,certified hr hu hs hk hv hg he⟩

#print axioms physicalExtension
end Disk.Quat.Frame
