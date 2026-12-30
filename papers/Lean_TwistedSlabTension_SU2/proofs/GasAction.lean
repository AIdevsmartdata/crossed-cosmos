import YM.Vac.Shelter
import YM.Work.H03

/-!
Modified from OpenAI-YM-20261028, YM/Vac/Shelter.lean, Apache 2.0.
The test region is described by face chords alone, also about any
flat connection with arbitrary holonomy.
-/
set_option autoImplicit false
noncomputable section
namespace YM.RG
open Lattice Wilson MeasureTheory Filter Set Function
open scoped Topology Matrix.Norms.Frobenius ENNReal BigOperators
variable {n : Side} {G : Gauge}
variable {β σ A Λ δ w : ℝ}


namespace PathData
lemma ellFaces {R : PathData G} {C : Clip} (h : R.Bounds C σ A Λ) (s : ℝ) (hs : 0<s) (p : Face (Per n)) {U : Config G n}
    (hi : ∀ f, G.chord (faceValue U f) ≤ s) : ‖R.ell U p‖ ≤ A*s := by
  obtain ⟨-,hg,hg'⟩ := h.rows p.2
  let f i := |(R.row p.2 i).1| * Real.exp (σ*(R.row p.2 i).2.length)
  have he (i) : ‖R.ellTerms p i U‖ ≤ f i * s := by
    let k := (R.row p.2 i).2
    let c : Face (Per n) := (wrap n k.offset+p.1,k.plaq)
    have hc : faceValue (expandAt p.1 U) (k.offset,k.plaq)=faceValue U c := travel_at ..
    have hl : ‖k.atSite U p.1‖ ≤ s := by
      rw [Slot.atSite, Slot.eval,G.norm_adjoint,hc]; exact (G.curvature_norm _).trans (hi c)
    rw [ellTerms,norm_smul,Real.norm_eq_abs]
    refine mul_le_mul ?_ hl (norm_nonneg _) (by unfold f; positivity)
    exact le_mul_of_one_le_right (abs_nonneg _) (Real.one_le_exp (mul_nonneg h.width.le (by positivity)))
  have hv := (PathData.ell_dominated R h p).absolute U
  unfold ell; refine le_trans (norm_tsum_le_tsum_norm hv) (le_trans (hv.tsum_le_tsum he (hg.mul_right _)) ?_)
  rw [tsum_mul_right]
  exact mul_le_mul_of_nonneg_right hg' hs.le

lemma underFaces {R : PathData G} {C : Clip} {p : BudgetPoint} (h : R.Bounds C σ A Λ) (v : ℝ) (hv : 0<v)
    (ht : v≤p.threshold) (hb : 0≤β) {U : Config G n} (hi : ∀ f, G.chord (faceValue U f) ≤ v) : R.inChannels C p β U ≤
    (Fintype.card (Site n):ℝ)*(PathData.loopsPrice p β A Λ+β*baseBudget C A v) := by
  change Branch.avg _ ≤ _
  apply le_trans (c := (Fintype.card (Site n):ℝ)*_) (b := Branch.avg (fun _ : Signed => _)) ?_ (Branch.avg_const (n:=Signed) _).le
  apply Branch.avg_mono; intro t
  let V := pull t 0 U
  have he (q : Face (Per n)) : G.chord (faceValue V q) ≤ v := by
    unfold V
    rw [Face.send_price U q t 0 G.chord G.chord_inv (fun k g => G.chord_conj g k)]
    exact hi _
  have hs (f : Face (Per n)) : R.baseTerm C p V f ≤ C.direct*v^2/2+(A*v)^2/2 := by
    have hh := he f
    have ht' := R.ellFaces h v hv f he
    unfold baseTerm clipped
    rw [if_pos (hh.trans ht)]; apply add_le_add
    · gcongr
      · exact C.quadratic_pos.le
      exact G.chord_nonneg _
    split
    · exact div_le_div_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) ht' 2) (by positivity)
    positivity
  have hh : ∑ f,R.baseTerm C p V f ≤ (Fintype.card (Site n):ℝ)*baseBudget C A v := by
    apply le_trans (Finset.sum_le_sum fun f (_:f ∈ Finset.univ) ↦ hs f)
    simp [Face,mul_add,Site,mul_assoc, baseBudget]
  have he' := (abs_le.mp (R.volume_price C p β hb V h)).2
  change R.principal C p β V ≤ _
  dsimp only
  linarith [mul_le_mul_of_nonneg_left hh hb]
end PathData

namespace Rep



theorem exponent_faces (R : Rep G n) (h : R.Lawful σ A Λ δ w) (hs : 0≤R.beta) (s : ℝ) (hp : 0<s) (he : s≤R.p.threshold)
    {U : Config G n} (hh : ∀ f, G.chord (faceValue U f) ≤ s) : R.scalar - (Fintype.card (Site n):ℝ)*(R.exCost A Λ δ+R.beta*baseBudget R.clip A s) ≤
      R.exponent U := by
  have H := PathData.underFaces h.paths s hp he hs hh
  have he := (abs_le.mp (volumeE _ h.labels U)).2
  unfold scalar exponent exCost; linarith


end Rep

lemma Rep.exponent_flagged (R : Rep G n) (h : R.Lawful σ A Λ δ w) (hs : 0 ≤ R.beta)
    {U : Config G n} (hu : flags R.p.threshold U ≠ ∅) :
    R.exponent U ≤ R.scalar + (Fintype.card (Site n):ℝ)*R.exCost A Λ δ -
      R.beta * (R.clip.linear * R.p.threshold^2) := by
  have lower : R.beta * (R.clip.linear * R.p.threshold^2) -
      (Fintype.card (Site n):ℝ)*PathData.loopsPrice R.p R.beta A Λ ≤
        R.path.inChannels R.clip R.p R.beta U := by
    change _ ≤ Branch.avg _
    apply (Branch.avg_const (n:=Signed) _).symm.le.trans (Branch.avg_mono fun j => ?_)
    let V := pull j 0 U
    have hf : flags R.p.threshold V ≠ ∅ := by
      intro he
      apply hu
      rw [← Work.H03.flags_send j (0 : Site n) R.p.threshold U]
      change (flags R.p.threshold V).image _ = ∅
      rw [he,Finset.image_empty]
    obtain ⟨z,hz⟩ := Finset.nonempty_iff_ne_empty.mpr hf
    obtain ⟨f,_,ht⟩ := (flags_spec ..).mp hz
    have hc : R.clip.linear * R.p.threshold^2 ≤
        R.path.baseTerm R.clip R.p V f := by
      unfold PathData.baseTerm PathData.clipped
      rw [if_neg ht.not_ge, sq, ← mul_assoc R.clip.linear]
      apply le_add_of_le_of_nonneg
      · exact mul_le_mul_of_nonneg_left ht.le
          (mul_nonneg R.clip.tail_pos.le R.p.threshold_pos.le)
      · split <;> positivity
    have hsum : R.clip.linear * R.p.threshold^2 ≤
        ∑ f,R.path.baseTerm R.clip R.p V f :=
      hc.trans (Finset.single_le_sum (f:=fun f => R.path.baseTerm R.clip R.p V f)
        (fun i _ => R.path.base_nonneg _ _ _ i) (Finset.mem_univ _))
    have ha := (abs_le.mp (R.path.volume_price R.clip R.p R.beta hs V h.paths)).1
    change _ ≤ R.path.principal R.clip R.p R.beta V
    linarith only [ha,mul_le_mul_of_nonneg_left hsum hs]
  have hi := (abs_le.mp (volumeE _ h.labels U)).1
  unfold Rep.exponent Rep.scalar Rep.exCost
  linarith only [lower,hi]

#print axioms Rep.exponent_faces
#print axioms Rep.exponent_flagged
end YM.RG
