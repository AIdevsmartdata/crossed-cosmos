import NuitHistoireBoite
import NuitHistoireZone

/-!
Margins of the physical boxes. Reflected base tiles are disjoint,
including both endpoints of every internal oriented link.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Engine.Patch81
open MeasureTheory Function YM YM.Lattice YM.Wilson YM.RG YM.Copies
open YM.PhysicalNext.Repeat YM.PhysicalNext.Repeat.ClearanceR
open scoped Matrix.Norms.Frobenius Classical BigOperators
set_option maxHeartbeats 850000
set_option maxRecDepth 8192
variable {n : Side} {x y : Site n} {R : ℕ}

lemma val_near (h : separation x y ≤ R) (d : Axis)
    (hx : R < (x d).val) (hx' : (x d).val + R < n.val) :
    (x d).val ≤ (y d).val + R ∧ (y d).val ≤ (x d).val + R := by
  let z := Lattice.lift (y-x) d
  have hz : z.natAbs ≤ R := (component_le (y-x) d).trans (by
    rw [separation_comm] at h; exact h)
  let a := (x d).val
  have hn : (0 : ℤ) ≤ a + z := by dsimp [a]; omega
  have hp : ((a : ℤ) + z).toNat < n.val := by dsimp [a]; omega
  have he : (((a : ℤ) + z).toNat : Per n) = y d := by
    rw [← Int.cast_natCast,Int.toNat_of_nonneg hn,Int.cast_add,Int.cast_natCast,
      show (a : Per n) = x d from ZMod.natCast_zmod_val _]
    have hs : (z : Per n) = y d - x d := ZMod.coe_valMinAbs _
    rw [hs]; abel
  have hy : (y d).val = ((a : ℤ) + z).toNat :=
    (congrArg ZMod.val he.symm).trans (ZMod.val_natCast_of_lt hp)
  dsimp [a] at hy
  omega

lemma core_near (hx : x ∈ core n) (h : separation x y ≤ R) (hn : 4000*R < n.val) :
    y ∈ centers n := by
  rw [centers,Set.mem_toFinset]
  intro d hd
  have hx' := hx d hd
  have := val_near h (axesPerm d) (by omega) (by omega)
  norm_num
  omega

lemma center_near (hx : x ∈ centers n) (h : separation x y ≤ R)
    (hn : 4000*R < n.val) : y ∈ body n := by
  rw [centers,Set.mem_toFinset] at hx
  intro d hd
  have hx' := hx d hd
  norm_num at hx' ⊢
  have := val_near h (axesPerm d) (by omega) (by omega)
  omega

lemma core_body (hx : x ∈ core n) : x ∈ body n := by
  intro d hd
  have := hx d hd
  norm_num
  omega

lemma center_body (hx : x ∈ centers n) : x ∈ body n :=
  center_near hx (separation_self x).le (by simp)

lemma near_step (x : Site n) (d : Axis) : separation x (x + step d) ≤ 1 := by
  rw [separation_comm,separation,add_sub_cancel_left]
  exact pdist_step _

lemma free_interior (hn : 4000 < n.val) : free n ⊆ interior n := by
  rintro ⟨y,d⟩ (hy|hy)
  · exact ⟨core_body hy,center_body (core_near hy (near_step y d) hn)⟩
  · have hh : separation (y + step d) y ≤ 1 := by rw [separation_comm]; exact near_step _ _
    exact ⟨center_body (core_near hy hh hn),core_body hy⟩

lemma body_strict (hx : x ∈ body n) (d : Axis) (hd : d = 0 ∨ d = 1) :
    0 < (x (axesPerm d)).val ∧ 2 * (x (axesPerm d)).val < n.val := by
  have h := hx d hd
  have := n.property
  change 2*n.val ≤ 4000*(x (axesPerm d)).val ∧ 4000*(x (axesPerm d)).val ≤ 1998*n.val at h
  have key (a b : ℕ) (hb : 0 < b) (h : 2*b ≤ 4000*a ∧ 4000*a ≤ 1998*b) : 0 < a ∧ 2*a < b := by omega
  exact key _ _ n.property h

lemma body_zone : body n ⊆ Carre.zone n := by
  intro x hx
  unfold Carre.zone
  simp only [Set.mem_setOf,Disk.Wilson.inside,Carre.toSite_coordinate]
  have h := body_strict hx 0 (Or.inl rfl)
  have k := body_strict hx 1 (Or.inr rfl)
  exact ⟨h.1,h.2,k.1,k.2⟩

lemma body_base : body n ⊆ Chain.baseTile n := by
  intro x hx d hd
  have h := hx d hd
  norm_num at h
  have ht := body_strict hx d hd
  have he : Lattice.lift x (axesPerm d) = ((x (axesPerm d)).val : ℤ) := by
    apply (ZMod.valMinAbs_spec _ _).mpr
    refine ⟨?_,?_⟩
    · simp
    · change -(n.val : ℤ) < (x (axesPerm d)).val * 2 ∧
        ((x (axesPerm d)).val : ℤ) * 2 ≤ n.val
      omega
  rw [he]
  omega

lemma mirror_twice (i : Tile) (x : Site n) :
    (Carre.mirror i).act ((Carre.mirror i).act x) = x := by
  funext d
  simp only [Carre.mirror,Signed.act,Equiv.refl_symm,Equiv.refl_apply]
  split <;> simp

lemma reflected_disjoint {i j : Tile} (hx : x ∈ body n) (hy : y ∈ body n)
    (h : (Carre.mirror i).act x = (Carre.mirror j).act y) : i = j := by
  have hd (d : Axis) (hd : d = 0 ∨ d = 1) :
      Disk.Wilson.rev i d = Disk.Wilson.rev j d := by
    have hu := body_strict hx d hd
    have hv := body_strict hy d hd
    have he := congrFun h (axesPerm d)
    simp only [Carre.mirror,Signed.act,Equiv.refl_symm,Equiv.refl_apply,
      Equiv.symm_apply_apply] at he
    exact (Disk.Wilson.inner_half (a := x (axesPerm d)) hu.1 hu.2 _).2.symm.trans
      ((congrArg Disk.Wilson.half he).trans (Disk.Wilson.inner_half (a := y (axesPerm d)) hv.1 hv.2 _).2)
  have inj : ∀ i j : Tile, Disk.Wilson.rev i 0 = Disk.Wilson.rev j 0 →
      Disk.Wilson.rev i 1 = Disk.Wilson.rev j 1 → i = j := by decide
  exact inj i j (hd 0 (Or.inl rfl)) (hd 1 (Or.inr rfl))

abbrev reflectBond (i : Tile) (e : Bond n) := sendEdge (Carre.mirror i) 0 e

lemma source_body (i : Tile) (e : Bond n) (he : e ∈ interior n) :
    ∃ x ∈ body n, (reflectBond i e).1 = (Carre.mirror i).act x := by
  let d := (posDir e.2).rotate (Carre.mirror i)
  have h : (Carre.mirror i).act (e.1 + step e.2) = (Carre.mirror i).act e.1 + d.vec := by
    rw [Signed.act_add,Step.vec_rotate,Step.vec_pos]
  change ∃ x ∈ body n, (d.used (affine (Carre.mirror i) 0 e.1)).1 = _
  generalize d = D at *
  rcases D with ⟨a,b|b⟩
  · exact ⟨_,he.1,by simp [Step.used,affine]⟩
  · refine ⟨_,he.2,?_⟩
    rw [h]
    simp [Step.used,Step.vec,affine,sub_eq_add_neg]

lemma reflectBond_injective {i j : Tile} {e f : Bond n}
    (he : e ∈ interior n) (hf : f ∈ interior n)
    (h : reflectBond i e = reflectBond j f) : i = j ∧ e = f := by
  obtain ⟨x,hx,h₁⟩ := source_body i e he
  obtain ⟨y,hy,h₂⟩ := source_body j f hf
  have hij := reflected_disjoint hx hy (h₁.symm.trans ((congrArg Prod.fst h).trans h₂))
  subst j
  exact ⟨rfl,sendEdge_injective _ _ h⟩

#print axioms reflectBond_injective
end Disk.Engine.Patch81
