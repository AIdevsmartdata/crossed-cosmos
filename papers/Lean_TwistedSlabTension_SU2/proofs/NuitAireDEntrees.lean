import NuitAireDModele
import NuitAireAEchange
import NuitAireABorne
import Contrats

/-! No spectral convention is needed at zero width or zero time. -/
set_option autoImplicit false
noncomputable section
namespace Area
open TwistedSlab YM.Copies
set_option maxHeartbeats 630000

theorem Model.congr_pos {Y Y' E E' : ℕ → ℝ} {a a' : ℕ → ℕ → ℝ}
    (h : Model Y a E)
    (hy : ∀ i, 0 < i → Y' i = Y i)
    (ha : ∀ u i, 0 < u → u < i → a' u i = a u i)
    (he : ∀ i, 0 < i → E' i = E i) : Model Y' a' E' := by
  obtain ⟨X,t,m,b,c,d,e,μ,f,n,K,L,B,hK,hL,hB,sK,sL,hb,hY,hA,hE⟩ := h
  exact ⟨X,t,m,b,c,d,e,μ,f,n,K,L,B,hK,hL,hB,sK,sL,hb,
    fun i hi => (hy i hi).trans (hY i hi),
    fun u i hu hi => (ha u i hu hi).trans (hA u i hu hi),
    fun i hi => (he i hi).trans (hE i hi)⟩

namespace Wilson
variable {N M t : ℕ} {S : Tension.Sectors} {β : ℝ}

def Models (β : ℝ) (a : Short N) : Prop :=
  (∀ v t, 0 < v → v < t →
    Model (fun M => Yf β N M t)
      (fun u M => w β a u v M t * Yf β N M t)
      (fun M => 4 * z β a v M t * Yf β N M t)) ∧
  ∀ M, 0 < M →
    Model (Yf β N M) (fun v t => z β a v M t * Yf β N M t)
      (fun t => (boxZ β N false M t - boxZ β N true M t)/2)

lemma odd_eq (hs : WilsonTraces N β S) (hm : 0 < M) (ht : 0 < t) :
    S.odd.Y M t = (boxZ β N false M t - boxZ β N true M t)/2 := by
  rw [(hs M t hm ht).1,(hs M t hm ht).2]
  ring

theorem Models.kernels {a : Short N} (h : Models β a) (hn : 0 < N)
    (hs : WilsonTraces N β S) : RectangleKernels S (w β a) (z β a) := by
  refine ⟨?_,?_,fun u v M t => abs_w β a hn,fun u v M t => exchange β a hn⟩
  · intro v t hv ht
    have h1 := hv.trans ht
    apply (h.1 v t hv ht).congr_pos
    · exact fun M hm => hs.even_eq hm h1
    · intro u M hu hm
      rw [hs.even_eq (hu.trans hm) h1]
    intro M hm
    rw [hs.even_eq hm h1]
  intro M hm
  apply (h.2 M hm).congr_pos
  · exact fun t ht => hs.even_eq hm ht
  · intro v t hv ht
    rw [hs.even_eq hm (hv.trans ht)]
  exact fun t ht => odd_eq hs hm ht

#print axioms Models.kernels
end Wilson
end Area
