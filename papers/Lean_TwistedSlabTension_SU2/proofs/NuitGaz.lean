import NuitGazUniforme

/-!
(G#) on the first stage of the 81-copy engine. The period is the actual
period, including any fixed multiplier. A single threshold for the bar
works for every admissible period, waiting level, history, cutoff, and
pair of long translations.
-/
set_option autoImplicit false
noncomputable section
namespace YM.PhysicalNext.Repeat.ClearanceR
open Filter Lattice Wilson RG RG.Shoot RG.Supply Org Roost MeasureTheory YM.Copies
open scoped Topology Matrix.Norms.Frobenius BigOperators Classical
open Legato
set_option maxRecDepth 8192
set_option maxHeartbeats 4800000

variable {X : Metals G81} {D : Rolls X.p}

/-- The sharp representative has the same exponent as the physical one.
The numerator is restricted to the flagged part of the specified sector. -/
def GasSharp81 (A : Alloy X D) (B : Org.Bolt A) (h : ℕ) (ε : ℝ) : Prop :=
  let H := A.B.bake.make B.history
  ∀ N : ℕ, h ≤ N → ∀ u v : Om, 0 < gasP81 H N u v ∧
    (∫ U in tag81 A u v h \ goodSites A 0 h, (sharpRep (B.history N 0 h)).eval U
      ∂prior G81 (H.S.side h 0)) / gasZ81 H N ≤ ε * gasP81 H N u v

def ContractA81 : Prop :=
  ∀ (s : Sheet G81) (D : Rolls s) (θ : Protection D) (C M : ℝ) (k : ℕ),
    0 < C → 0 < M → ∀ ε : ℝ, 0 < ε → ∀ᶠ x : ℝ in atTop,
    ∀ b h : ℕ, (b:ℝ) ≤ C*(Real.log x)^k →
      ((b:ℝ)*((D.L s.first).val:ℝ)^h)^4 ≤ C*x/Real.exp ((Real.log (Real.log x))^2) →
      ∀ (H : History G81) (E : GasEngine H.levels H),
        GasWaitResult θ x b (h+1) H → WilsonReturn81 E.A E.N M → GasSharp81 E.A E.N h ε

theorem postingGasSharp81 : ContractA81 := by
  intro s D θ C M k _ hM ε hε
  let δ := Real.log (1+ε/2)/3
  have hd : 0 < δ := div_pos (Real.log_pos (by linarith)) (by norm_num)
  filter_upwards [NuitGaz.uniform (s.profile s.first) C M δ k hd] with x hx
  intro b h hb hv H E wait wr
  have box := NuitGaz.boxOfWait E wait hb hv
  have hl := (NuitGaz.logVolume E.A.B.a.S h).trans (NuitGaz.volBound hx box le_rfl).1
  have hs : E.A.B.a.S.scale h ≤ 4*E.A.B.a.clock.bar := by
    rw [box.bar]; linarith only [hl,hx.pos]
  intro N hN u v
  obtain ⟨Q,hq,safe,_,_,_,all⟩ := wr N h hN hs
  obtain ⟨_,low,up⟩ := all u v
  have h0 := NuitGaz.leak hx box hM E.N N 0
  have hh := NuitGaz.leak hx box hM E.N N h
  have hB := NuitGaz.bound hx box Q safe
  have hB' : gasBound81 E.A h Q (noiseConstant G81) ≤ Real.log (1+ε/2) := by
    unfold δ at hB
    linarith only [hB]
  rw [NuitGaz.flagged E.N N h u v Q hq (safe h le_rfl)] at up
  exact NuitGaz.normalize hε (Real.exp_pos _) low h0.2 hh.2 hh.1 up hB'

#print GasSharp81
#print ContractA81
#print axioms postingGasSharp81
end YM.PhysicalNext.Repeat.ClearanceR
