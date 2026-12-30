/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import Mathlib
noncomputable section
namespace YM.B2Matrix
open scoped Matrix
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def Z (T : Matrix ι ι ℂ) (M : ℕ) : ℝ := (T ^ M).trace.re

def Y (T X : Matrix ι ι ℂ) (s : ℕ) : Matrix ι ι ℂ := Xᴴ * T ^ s * X

def mean (T X : Matrix ι ι ℂ) (M w : ℕ) : ℂ :=
  (T ^ (M-w) * X).trace / (Z T M : ℂ)

def C (T X : Matrix ι ι ℂ) (M w s : ℕ) : ℝ :=
  (T ^ (M - 2*w - s) * Y T X s).trace.re / Z T M

def K (T X : Matrix ι ι ℂ) (M w s : ℕ) : ℝ :=
  (T ^ (M - 4*w - 2*s) * (Y T X s)^2).trace.re / Z T M

end YM.B2Matrix
