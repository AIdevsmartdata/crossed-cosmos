import NuitGazSectionsDeux

/-!
Quantitative witness frame on the full body.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat.Frame
open Quaternion YM YM.Lattice YM.Copies Disk.Engine.Patch81 Disk.FrameGrid
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {i j : Fin 4} {v : Pt} {δ : ℝ} {X : Field n} {x : Site n}

lemma coord_chart (hx : x ∈ body n) : chart n (coord x) :=
  ⟨coord_le hx,(coord_short x 0 (by decide)).le,(coord_short x 1 (by decide)).le⟩

lemma coord_chart_step (hn : 12000 < n.val) (hx : x ∈ body n) (hy : x + step i ∈ body n) :
    chart n (up (coord x) i) := by
  rcases coord_step hn hx i with he|⟨hi,hz,he⟩
  · rw [he]; exact coord_chart hy
  rw [he]
  have hv := coord_chart hy
  refine ⟨stays hv.1 hi (by omega),?_,?_⟩
  · by_cases h : i = 0
    · subst i; simp [go,hz]
    · simpa [go,Ne.symm h] using hv.2.1
  · by_cases h : i = 1
    · subst i; simp [go,hz]
    · simpa [go,Ne.symm h] using hv.2.2

def Fits (X : Field n) (g : Site n → U) (δ : ℝ) :=
  ∀ e ∈ interior n, dist (g e.1 * X e) (vac e * g (e.1 + step e.2)) ≤ 1000*(n.val:ℝ)*δ

lemma Section.fits (hn : 12000 < n.val) (S : Section X δ) (hδ : 0 ≤ δ) (h : 1000*(n.val:ℝ)^2*δ ≤ 1) :
    Fits X S.gauge δ := by
  rintro ⟨x,i⟩ ⟨hx,hy⟩
  change x ∈ body n at hx
  change x+step i ∈ body n at hy
  have ha := S.second_norm (coord_chart hx) h
  have hv := coord_chart_step hn hx hy
  have hb := S.second_norm hv h
  have hc := S.second_diff hv
  rw [transport,site_coord hx,dist_eq_norm] at hc
  change dist (S.gauge x * X (x,i)) (vac (x,i) * S.gauge (x+step i)) ≤ _
  rw [← move_gap,S.at_step hn hx]
  have hh : S.second (coord x) ≠ 0 := norm_ne_zero_iff.mp (by linarith only [ha])
  have he := (unit_lipschitz (by norm_num : (0:ℝ) ≤ 1/2)
    (show 1/2 ≤ ‖lin (vac (x,i)) (X (x,i)) (S.second (coord x))‖ by rwa [lin_norm]) hb).trans hc
  rw [lin_unit _ _ hh,← distance] at he
  unfold Section.gauge
  linarith only [he,show 0 ≤ (n.val:ℝ)*δ by positivity]

theorem frame (hn : 12000 < n.val) (hδ : 0 ≤ δ) (h : 1000*(n.val:ℝ)^2*δ ≤ 1)
    (hx : Small X δ) : ∃ g, Fits X g δ := by
  obtain ⟨S⟩ := exists_section hn hδ hx
  exact ⟨S.gauge,S.fits hn hδ h⟩

#print axioms frame
end Disk.Quat.Frame
