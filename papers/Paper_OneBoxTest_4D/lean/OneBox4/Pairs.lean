/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
-/
import OneBox4.Chain

/-!
# The numbers of the chain, for six pairs of constants

This file is written by `numbers.py`. Each `def` gives the decimal numbers of the chain for one pair `A`, `φ`; each theorem checks the inequalities of `Valid` by `norm_num`, in rational arithmetic.
-/

noncomputable section

namespace OneBox4

/-- `A = 1.005`, `φ = 1/64`. The constants of Theorem 1 of the text. The cap of the section `8 4 4` comes from the formula (7) of the text. -/
def pair0 : Numbers where
  A := 1.005
  φ := 1 / 64
  W3444 := 1.00125; U34_44 := 0.015645; U44_44'' := 0.007826; α₀ := 0.24971; U44_34'' := 0.00741; U44_44' := 0.006371; α₀' := 0.2498; U44_34' := 0.006229; U44_44 := 0.0061; α₁ := 0.24982; U44_34 := 0.006005; η₀ := 0.0427; c₀ := 0.5447; κ₀ := 0.998864; x444 := 0.2368; P₀ := 1; Q₀ := 4; l4448 := 0.99923
  W3448 := 1.00339; W4448 := 1.00027; U48_34 := 0.0004622; U38_44 := 0.001355; U48_44 := 0.0002977; U44_48 := 0.01346; α₂ := 0.24997; l3448 := 0.99939; U44_38 := 0.0141; U34_48 := 0.03596; η₁ := 0; c₁ := 0; κ₁ := 0; x844 := 0.356; P₁ := 4; Q₁ := 11; l4488 := 0.99451
  W3488 := 1.00809; U88_34 := 0.00001895; U38_48 := 0.002751; U48_38 := 0.0007702; U88_44 := 0.000004628; U48_48 := 0.0003864; U44_88 := 0.03314; x884 := 0.2696; P₂ := 3; Q₂ := 11; l4888 := 0.98081
  W3888 := 1.01627; U88_38 := 0.000007009; U88_48 := 0.0000006044; U48_88 := 0.001138; x888 := 0.3497; e4 := 0.001143; e6 := 0.00003865; L4 := 0.96635; L6 := 0.94995; r := 0.1284

theorem pair0_valid : Valid pair0 := by
  constructor
  case b13 => left; norm_num [pair0, Seven]
  case a11 => constructor <;> norm_num [pair0]
  case b15 => constructor <;> norm_num [pair0]
  case c10 => constructor <;> norm_num [pair0]
  all_goals norm_num [pair0, Seven, Eight]

/-- `A = 1.0095`, `φ = 1/250`. It contains the pair `(0.0085, 1/250)` of the text. The cap of the section `8 4 4` comes from the formula (7) of the text. -/
def pair1 : Numbers where
  A := 1.0095
  φ := 1 / 250
  W3444 := 1.00237; U34_44 := 0.0040095; U44_44'' := 0.001274; α₀ := 0.24999; U44_34'' := 0.003336; U44_44' := 0.001209; α₀' := 0.24999; U44_34' := 0.003287; U44_44 := 0.001204; α₁ := 0.24999; U44_34 := 0.003283; η₀ := 0.0085; c₀ := 0.5086; κ₀ := 0.999958; x444 := 0.2908; P₀ := 5; Q₀ := 17; l4448 := 0.99821
  W3448 := 1.00484; W4448 := 1.00002; U48_34 := 0.00009339; U38_44 := 0.000117; U48_44 := 0.0000116; U44_48 := 0.004217; α₂ := 0.24999; l3448 := 0.99864; U44_38 := 0.009356; U34_48 := 0.01432; η₁ := 0; c₁ := 0; κ₁ := 0; x844 := 0.2924; P₁ := 3; Q₁ := 10; l4488 := 0.99167
  W3488 := 1.00991; U88_34 := 0.000001403; U38_48 := 0.0004189; U48_38 := 0.0002272; U88_44 := 0.00000004986; U48_48 := 0.00003586; U44_88 := 0.01683; x884 := 0.2787; P₂ := 2; Q₂ := 7; l4888 := 0.97193
  W3888 := 1.01992; U88_38 := 0.0000003385; U88_48 := 0.000000005151; U48_88 := 0.0002851; x888 := 0.3924; e4 := 0.0002852; e6 := 0.000004817; L4 := 0.94942; L6 := 0.92509; r := 0.1545

theorem pair1_valid : Valid pair1 := by
  constructor
  case b13 => left; norm_num [pair1, Seven]
  case a11 => constructor <;> norm_num [pair1]
  case b15 => constructor <;> norm_num [pair1]
  case c10 => constructor <;> norm_num [pair1]
  all_goals norm_num [pair1, Seven, Eight]

/-- `A = 1.008`, `φ = 1/100`. A new pair. The cap of the section `8 4 4` comes from the formula (7) of the text. -/
def pair2 : Numbers where
  A := 1.008
  φ := 1 / 100
  W3444 := 1.002; U34_44 := 0.01002; U44_44'' := 0.004321; α₀ := 0.24991; U44_34'' := 0.005331; U44_44' := 0.003625; α₀' := 0.24993; U44_34' := 0.004789; U44_44 := 0.003526; α₁ := 0.24994; U44_34 := 0.004705; η₀ := 0.0247; c₀ := 0.5254; κ₀ := 0.999634; x444 := 0.2745; P₀ := 5; Q₀ := 18; l4448 := 0.99859
  W3448 := 1.0044; W4448 := 1.00009; U48_34 := 0.0002522; U38_44 := 0.0005902; U48_44 := 0.00009947; U44_48 := 0.008624; α₂ := 0.24998; l3448 := 0.99892; U44_38 := 0.01195; U34_48 := 0.02585; η₁ := 0; c₁ := 0; κ₁ := 0; x844 := 0.3265; P₁ := 1; Q₁ := 3; l4488 := 0.99236
  W3488 := 1.00949; U88_34 := 0.000007136; U38_48 := 0.001394; U48_38 := 0.0004779; U88_44 := 0.0000009271; U48_48 := 0.0001539; U44_88 := 0.02515; x884 := 0.2793; P₂ := 2; Q₂ := 7; l4888 := 0.97395
  W3888 := 1.01908; U88_38 := 0.000002241; U88_48 := 0.00000009532; U48_88 := 0.0006443; x888 := 0.3831; e4 := 0.000645; e6 := 0.00001639; L4 := 0.95341; L6 := 0.93093; r := 0.1487

theorem pair2_valid : Valid pair2 := by
  constructor
  case b13 => left; norm_num [pair2, Seven]
  case a11 => constructor <;> norm_num [pair2]
  case b15 => constructor <;> norm_num [pair2]
  case c10 => constructor <;> norm_num [pair2]
  all_goals norm_num [pair2, Seven, Eight]

/-- `A = 1.0066`, `φ = 1/64`. It contains the pair `(0.0065, 1/80)` of the text, and the main pair. The cap of the section `8 4 4` comes from the formula (7) of the text. -/
def pair3 : Numbers where
  A := 1.0066
  φ := 1 / 64
  W3444 := 1.00165; U34_44 := 0.015651; U44_44'' := 0.00783; α₀ := 0.24971; U44_34'' := 0.007813; U44_44' := 0.006461; α₀' := 0.2498; U44_34' := 0.006696; U44_44 := 0.006212; α₁ := 0.24981; U44_34 := 0.006499; η₀ := 0.0435; c₀ := 0.5455; κ₀ := 0.998821; x444 := 0.2603; P₀ := 5; Q₀ := 19; l4448 := 0.99891
  W3448 := 1.00421; W4448 := 1.00028; U48_34 := 0.0005164; U38_44 := 0.001387; U48_44 := 0.0003088; U44_48 := 0.01402; α₂ := 0.24997; l3448 := 0.99915; U44_38 := 0.01558; U34_48 := 0.03707; η₁ := 0; c₁ := 0; κ₁ := 0; x844 := 0.37; P₁ := 5; Q₁ := 13; l4488 := 0.99242
  W3488 := 1.00982; U88_34 := 0.00002191; U38_48 := 0.002928; U48_38 := 0.0008957; U88_44 := 0.000004997; U48_48 := 0.0004191; U44_88 := 0.03639; x884 := 0.2922; P₂ := 3; Q₂ := 10; l4888 := 0.97316
  W3888 := 1.01977; U88_38 := 0.000008749; U88_48 := 0.000000711; U48_88 := 0.001371; x888 := 0.3884; e4 := 0.001376; e6 := 0.00005105; L4 := 0.9515; L6 := 0.92813; r := 0.1563

theorem pair3_valid : Valid pair3 := by
  constructor
  case b13 => left; norm_num [pair3, Seven]
  case a11 => constructor <;> norm_num [pair3]
  case b15 => constructor <;> norm_num [pair3]
  case c10 => constructor <;> norm_num [pair3]
  all_goals norm_num [pair3, Seven, Eight]

/-- `A = 1.004`, `φ = 1/50`. A new pair. The cap of the section `8 4 4` comes from the formula (8) of the text. -/
def pair4 : Numbers where
  A := 1.004
  φ := 1 / 50
  W3444 := 1.001; U34_44 := 0.02002; U44_44'' := 0.010873; α₀ := 0.24943; U44_34'' := 0.009725; U44_44' := 0.008909; α₀' := 0.24962; U44_34' := 0.008062; U44_44 := 0.008497; α₁ := 0.24965; U44_34 := 0.007723; η₀ := 0.0595; c₀ := 0.5633; κ₀ := 0.997722; x444 := 0.2275; P₀ := 3; Q₀ := 13; l4448 := 0.99944
  W3448 := 1.00345; W4448 := 1.00051; U48_34 := 0.0007621; U38_44 := 0.002222; U48_44 := 0.0005776; U44_48 := 0.0185; α₂ := 0.24995; l3448 := 0.99953; U44_38 := 0.0178; U34_48 := 0.04504; η₁ := 0.022; c₁ := 0.5225; κ₁ := 0.998559; x844 := 0.3553; P₁ := 4; Q₁ := 11; l4488 := 0.99502
  W3488 := 1.00896; U88_34 := 0.00004062; U38_48 := 0.004395; U48_38 := 0.001252; U88_44 := 0.00001303; U48_48 := 0.0007487; U44_88 := 0.04337; x884 := 0.2869; P₂ := 5; Q₂ := 17; l4888 := 0.98064
  W3888 := 1.01806; U88_38 := 0.00001828; U88_48 := 0.000002282; U48_88 := 0.001981; x888 := 0.3583; e4 := 0.001997; e6 := 0.00008925; L4 := 0.96472; L6 := 0.94754; r := 0.1406

theorem pair4_valid : Valid pair4 := by
  constructor
  case b13 => right; norm_num [pair4, Eight]
  case a11 => constructor <;> norm_num [pair4]
  case b15 => constructor <;> norm_num [pair4]
  case c10 => constructor <;> norm_num [pair4]
  all_goals norm_num [pair4, Seven, Eight]

/-- `A = 1.0021`, `φ = 1/40`. It contains the pair `(0.002, 1/40)` of the text. The cap of the section `8 4 4` comes from the formula (8) of the text. -/
def pair5 : Numbers where
  A := 1.0021
  φ := 1 / 40
  W3444 := 1.00053; U34_44 := 0.025014; U44_44'' := 0.014632; α₀ := 0.24897; U44_34'' := 0.01254; U44_44' := 0.012086; α₀' := 0.2493; U44_34' := 0.0103; U44_44 := 0.011498; α₁ := 0.24937; U44_34 := 0.009784; η₀ := 0.0805; c₀ := 0.5876; κ₀ := 0.995649; x444 := 0.2072; P₀ := 4; Q₀ := 19; l4448 := 0.99973
  W3448 := 1.00333; W4448 := 1.00093; U48_34 := 0.001213; U38_44 := 0.003482; U48_44 := 0.001058; U44_48 := 0.02499; α₂ := 0.2499; l3448 := 0.99969; U44_38 := 0.02238; U34_48 := 0.05532; η₁ := 0.0314; c₁ := 0.5325; κ₁ := 0.997309; x844 := 0.3475; P₁ := 6; Q₁ := 17; l4488 := 0.99608
  W3488 := 1.00977; U88_34 := 0.00008291; U38_48 := 0.006775; U48_38 := 0.002004; U88_44 := 0.00003428; U48_48 := 0.001408; U44_88 := 0.05645; x884 := 0.3088; P₂ := 5; Q₂ := 16; l4888 := 0.98196
  W3888 := 1.01978; U88_38 := 0.00004542; U88_48 := 0.000008123; U48_88 := 0.003433; x888 := 0.3621; e4 := 0.00349; e6 := 0.0002062; L4 := 0.9653; L6 := 0.9484; r := 0.1558

theorem pair5_valid : Valid pair5 := by
  constructor
  case b13 => right; norm_num [pair5, Eight]
  case a11 => constructor <;> norm_num [pair5]
  case b15 => constructor <;> norm_num [pair5]
  case c10 => constructor <;> norm_num [pair5]
  all_goals norm_num [pair5, Seven, Eight]

end OneBox4
