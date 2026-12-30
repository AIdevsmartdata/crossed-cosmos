import NuitGazDemi

/-!
Product Haar gluing at a pair of boundary planes. Independent fields
supply the common boundary, the positive interior and a reflected
negative interior. Unused coordinates integrate to one.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Planes
open YM YM.Lattice YM.Wilson YM.RG MeasureTheory
open Disk.Engine.Tiles
set_option maxHeartbeats 2400000

section Select
variable {ι X : Type*} [Fintype ι] [MeasurableSpace X] (μ : Measure X)
    [IsProbabilityMeasure μ]

open scoped Classical in
def select (p : ι → Prop) (q : (ι → X) × (ι → X)) : ι → X :=
  fun i => if p i then q.1 i else q.2 i

lemma select_pres (p : ι → Prop) :
    MeasurePreserving (select p) ((Measure.pi fun _ => μ).prod (Measure.pi fun _ => μ))
      (Measure.pi fun _ => μ) := by
  classical
  let f : ι → X × X → X := fun i z => if p i then z.1 else z.2
  have h : ∀ i, MeasurePreserving (f i) (μ.prod μ) μ := by
    intro i
    by_cases h : p i
    · simpa only [f,h,if_true] using
        (measurePreserving_fst : MeasurePreserving Prod.fst (μ.prod μ) μ)
    · simpa only [f,h,if_false] using
        (measurePreserving_snd : MeasurePreserving Prod.snd (μ.prod μ) μ)
  exact (measurePreserving_pi _ _ h).comp
    (measurePreserving_arrowProdEquivProdArrow X X ι (fun _ => μ) (fun _ => μ)).symm

end Select

variable {G : Gauge} {n : Side} (i : Axis) (t : Per n)

def rho (u : Config G n) : Config G n := pull (Tiles.flip i) (translation i t) u

lemma rho_link (u : Config G n) (e : Bond n) :
    rho i t u e = if e.2 = i then (u (other i t e))⁻¹ else u (other i t e) := by
  rcases e with ⟨x,d⟩
  by_cases hd : d = i <;>
    simp [rho,pull,posDir,Step.rotate,Step.read,Step.used,other,Tiles.flip,hd,reflect]

lemma rho_twice (u : Config G n) : rho i t (rho i t u) = u := by
  funext e
  rw [rho_link,rho_link,other_twice]
  have he : (other i t e).2 = e.2 := rfl
  rw [he]
  split <;> simp

def joint (z x y : Config G n) : Config G n :=
  select (wall i t) (z,select (pos i t) (x,rho i t y))

local instance init (G : Gauge) (n : Side) : IsProbabilityMeasure (prior G n) := by
  unfold prior
  infer_instance

abbrev cubes (G : Gauge) (n : Side) :=
  (prior G n).prod ((prior G n).prod (prior G n))

lemma joint_pres :
    MeasurePreserving (fun p : Config G n × Config G n × Config G n =>
      joint i t p.1 p.2.1 p.2.2) (cubes G n) (prior G n) := by
  have h := (select_pres G.probHaar (pos i t)).comp
    ((MeasurePreserving.id (prior G n)).prod
      (prior_pull (G := G) (Tiles.flip i) (translation i t)))
  exact (select_pres G.probHaar (wall i t)).comp ((MeasurePreserving.id (prior G n)).prod h)

variable (z x y : Config G n) {e : Bond n}

lemma joint_wall (h : wall i t e) : joint i t z x y e = z e := by
  simp [joint,select,h]

lemma joint_pos (h : pos i t e) : joint i t z x y e = x e := by
  have hw : ¬wall i t e := fun hw => hw.1 h
  simp [joint,select,h,hw]

lemma joint_neg (h : neg i t e) : joint i t z x y e = rho i t y e := by
  have hw : ¬wall i t e := fun hw => hw.2 h
  have hp : ¬pos i t e := fun hp => not_both i t e hp h
  simp [joint,select,hw,hp]

lemma joint_reflect (hn : 2 ∣ n.val) : rho i t (joint i t z x y) = joint i t z y x := by
  funext e
  by_cases hp : pos i t e
  · have hh := (opposite' i t hn e).mpr hp
    rw [joint_pos i t z y x hp, ← congrFun (rho_twice i t y) e, rho_link, rho_link i t (rho i t y),
      joint_neg i t z x y hh]
  by_cases hm : neg i t e
  · have hh := (opposite i t hn e).mpr hm
    rw [joint_neg i t z y x hm, rho_link, rho_link i t x,joint_pos i t z x y hh]
  have hw : wall i t e := ⟨hp,hm⟩
  obtain ⟨hd,he⟩ := still i t e hw
  rw [rho_link,if_neg hd,he,joint_wall i t z x y hw,joint_wall i t z y x hw]

#print axioms joint_pres
#print axioms joint_reflect
end Disk.Engine.Planes
