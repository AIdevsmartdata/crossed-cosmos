/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor.
No mathematician has reviewed this work.
-/
import B2Quad
import YM.Slice.Calendar
import YM.Slice.Resident

noncomputable section
namespace YM.OSGap.Tour
open Filter MeasureTheory TimeKernel Matrix Slice Slice.Time Wilson Lattice
open scoped Topology ComplexConjugate
variable {G : Gauge} {a : Axis} {n : Side}
variable (B : Brick a G n) (β : ℝ)

def gap (r : ℕ) : Braid a G n := List.replicate r (Brick.step a G n)
def mirror (s : ℕ) : Braid a G n := (B.reflect :: gap s) ++ [B]
def measure (s : ℕ) (u : Per n) (F : Config G n) :=
  B.reflect.value u F * B.value (u+B.width+s) F

lemma gap_cores (r : ℕ) :
    cores (gap (a:=a) (G:=G) (n:=n) r) β =
      List.replicate r (heat (G:=G) (n:=n) a β) := by
  simp [cores,gap]

lemma mirror_cores (s : ℕ) :
    cores (mirror B s) β = Quad.block (heat a β) (B.pulse β) s := by
  simp [cores,mirror,gap,Quad.block]

lemma mirror_duration (s : ℕ) : duration (mirror B s) = 2*B.width+s := by
  simp [mirror,gap,duration_append,Time.starts,duration_temp]
  ring

lemma mirror_word (s : ℕ) (u : Per n) :
    word (mirror B s) u = measure B s u := by
  funext F
  simp only [mirror,distributed,Time.read,crossing,Brick.reflect_width,Time.starts,word_nil,
    gap,duration_temp,Nat.cast_add,mul_one,measure,add_assoc]

lemma centered (hs : B.width ≤ n.val) (hz : moment β (B.value 0) = 0) :
    Quad.mean (trans n G a) (heat a β) (B.pulse β) n.val B.width = 0 := by
  have ht := closed_eval (B :: gap (n.val-B.width)) β 0 (by
    simp only [Time.starts,gap,duration_temp]; omega)
  have he : word (B :: gap (n.val-B.width)) 0 = B.value 0 := by
    funext F
    simp [Time.read,gap,crossing]
  rw [he,hz,mul_zero] at ht
  simpa only [Quad.mean,cores,gap,List.map_cons,List.map_replicate,Brick.step_pulse] using ht.symm

lemma ratio (u : Per n) {R : Braid a G n} (hr : duration R = n.val) :
    (closed (trans n G a) (cores R β)).re /
      Quad.round (trans n G a) (heat a β) n.val = (moment β (word R u)).re := by
  rw [← closed_eval R β u hr,Quad.round,partition_seen,Complex.ofReal_re,Complex.mul_re,
    Complex.ofReal_re,Complex.ofReal_im,zero_mul,sub_zero]
  exact mul_div_cancel_left₀ _ (partition_pos _).ne'

lemma pair_eq (s : ℕ) (u : Per n) (hs : 2*B.width+s ≤ n.val) :
    Quad.pair (trans n G a) (heat a β) (B.pulse β) n.val B.width s /
      Quad.round (trans n G a) (heat a β) n.val = (moment β (measure B s u)).re := by
  let R := mirror B s ++ gap (n.val-2*B.width-s)
  have hr : duration R = n.val := by
    simp only [R,duration_append,mirror_duration,gap,duration_temp]; omega
  have hw : word R u = measure B s u := by
    funext F
    rw [show R = _ from rfl,distributed,mirror_word]
    simp [gap,crossing]
  have hc : cores R β = Quad.block (heat a β) (B.pulse β) s ++
      List.replicate (n.val-2*B.width-s) (heat a β) := by
    rw [← mirror_cores, ← gap_cores]
    exact List.map_append
  rw [← hw,← ratio β u hr,hc]
  rfl

lemma four_eq (s : ℕ) (u : Per n) (hs : 4*B.width+2*s ≤ n.val) :
    Quad.four (trans n G a) (heat a β) (B.pulse β) n.val B.width s /
      Quad.round (trans n G a) (heat a β) n.val =
      (moment β (fun F => measure B s u F * measure B s (u+↑(2*B.width+s)) F)).re := by
  let R := mirror B s ++ mirror B s ++ gap (n.val-4*B.width-2*s)
  have hr : duration R = n.val := by
    simp only [R,duration_append,mirror_duration,gap,duration_temp]; omega
  have hw : word R u = fun F => measure B s u F * measure B s (u+↑(2*B.width+s)) F := by
    funext F
    simp only [R,distributed,mirror_word,mirror_duration,gap,crossing,mul_one]
  have hc : cores R β = Quad.block (heat a β) (B.pulse β) s ++
      Quad.block (heat a β) (B.pulse β) s ++
      List.replicate (n.val-4*B.width-2*s) (heat a β) := by
    rw [← mirror_cores, ← gap_cores]
    simp only [R,cores,List.map_append]
  rw [← hw,← ratio β u hr,hc]
  rfl

#print axioms centered
#print axioms pair_eq
#print axioms four_eq
end YM.OSGap.Tour
