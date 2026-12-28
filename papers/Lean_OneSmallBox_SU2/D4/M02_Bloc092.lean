/-
Copyright (c) 2026 Kévin Rémondière. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Written by large language models under the direction of the depositor; not reviewed by a mathematician.
Part of SmallBoxSU2D4.lean (doi of the deposit in NOTICE), put in the namespace `D4` and cut into modules; the proofs are unchanged.
-/
import D4.M01_Socle

namespace D4

-- ==== Part Bloc092 ====
section Module_Bloc092

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment92 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s71 : HistoriqueR U V W 8 F R 71 41 (ratio 1073741824 969890268)) :
    HistoriqueR U V W 8 F R 92 53 (ratio 1073741824 990528684) := by
  have s72 := prolongerR U V W h (n:=41) (L:=71) (j:=42)
    (d:=1073741824) (t:=969890268) (u:=970306123) (v:=970723079) (w:=971141151)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s71
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s73 := prolongerR U V W h (n:=42) (L:=72) (j:=42)
    (d:=1073741824) (t:=971141151) (u:=971545924) (v:=971951769) (w:=972358699)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s72
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s74 := prolongerR U V W h (n:=42) (L:=73) (j:=43)
    (d:=1073741824) (t:=972358699) (u:=972752781) (v:=973147862) (w:=973543954)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s73
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s75 := prolongerR U V W h (n:=43) (L:=74) (j:=43)
    (d:=1073741824) (t:=973543954) (u:=973927709) (v:=974312436) (w:=974698148)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s74
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s76 := prolongerR U V W h (n:=43) (L:=75) (j:=44)
    (d:=1073741824) (t:=974698148) (u:=975072121) (v:=975447003) (w:=975822804)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s75
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s77 := prolongerR U V W h (n:=44) (L:=76) (j:=45)
    (d:=1073741824) (t:=975822804) (u:=976187138) (v:=976552357) (w:=976918471)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s76
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s78 := prolongerR U V W h (n:=45) (L:=77) (j:=45)
    (d:=1073741824) (t:=976918471) (u:=977273695) (v:=977629781) (w:=977986740)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s77
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s79 := prolongerR U V W h (n:=45) (L:=78) (j:=46)
    (d:=1073741824) (t:=977986740) (u:=978333091) (v:=978680249) (w:=979028223)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s78
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s80 := prolongerR U V W h (n:=46) (L:=79) (j:=46)
    (d:=1073741824) (t:=979028223) (u:=979366046) (v:=979704656) (w:=980044061)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s79
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s81 := prolongerR U V W h (n:=46) (L:=80) (j:=47)
    (d:=1073741824) (t:=980044061) (u:=980373726) (v:=980704128) (w:=981035276)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s80
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s82 := prolongerR U V W h (n:=47) (L:=81) (j:=48)
    (d:=1073741824) (t:=981035276) (u:=981356948) (v:=981679339) (w:=982002457)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s81
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s83 := prolongerR U V W h (n:=48) (L:=82) (j:=48)
    (d:=1073741824) (t:=982002457) (u:=982316547) (v:=982631339) (w:=982946841)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s82
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s84 := prolongerR U V W h (n:=48) (L:=83) (j:=49)
    (d:=1073741824) (t:=982946841) (u:=983253493) (v:=983560804) (w:=983868781)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s83
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s85 := prolongerR U V W h (n:=49) (L:=84) (j:=49)
    (d:=1073741824) (t:=983868781) (u:=984168308) (v:=984468479) (w:=984769300)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s84
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s86 := prolongerR U V W h (n:=49) (L:=85) (j:=50)
    (d:=1073741824) (t:=984769300) (u:=985061958) (v:=985355221) (w:=985649095)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s85
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s87 := prolongerR U V W h (n:=50) (L:=86) (j:=50)
    (d:=1073741824) (t:=985649095) (u:=985935050) (v:=986221596) (w:=986508739)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s86
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s88 := prolongerR U V W h (n:=50) (L:=87) (j:=51)
    (d:=1073741824) (t:=986508739) (u:=986788337) (v:=987068492) (w:=987349209)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s87
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s89 := prolongerR U V W h (n:=51) (L:=88) (j:=52)
    (d:=1073741824) (t:=987349209) (u:=987622494) (v:=987896322) (w:=988170699)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s88
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s90 := prolongerR U V W h (n:=52) (L:=89) (j:=52)
    (d:=1073741824) (t:=988170699) (u:=988437969) (v:=988705771) (w:=988974110)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s89
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s91 := prolongerR U V W h (n:=52) (L:=90) (j:=53)
    (d:=1073741824) (t:=988974110) (u:=989235547) (v:=989497485) (w:=989759929)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s90
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s92 := prolongerR U V W h (n:=53) (L:=91) (j:=53)
    (d:=1073741824) (t:=989759929) (u:=990015689) (v:=990271939) (w:=990528684)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s91
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s92
end NuitRectangles
end
end Module_Bloc092

-- ==== Part Bloc113 ====
section Module_Bloc113

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment113 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s92 : HistoriqueR U V W 8 F R 92 53 (ratio 1073741824 990528684)) :
    HistoriqueR U V W 8 F R 113 66 (ratio 1073741824 1003525033) := by
  have s93 := prolongerR U V W h (n:=53) (L:=92) (j:=54)
    (d:=1073741824) (t:=990528684) (u:=990779025) (v:=991029829) (w:=991281100)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s92
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s94 := prolongerR U V W h (n:=54) (L:=93) (j:=55)
    (d:=1073741824) (t:=991281100) (u:=991526076) (v:=991771505) (w:=992017391)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s93
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s95 := prolongerR U V W h (n:=55) (L:=94) (j:=55)
    (d:=1073741824) (t:=992017391) (u:=992257244) (v:=992497540) (w:=992738283)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s94
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s96 := prolongerR U V W h (n:=55) (L:=95) (j:=56)
    (d:=1073741824) (t:=992738283) (u:=992973143) (v:=993208422) (w:=993444123)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s95
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s97 := prolongerR U V W h (n:=56) (L:=96) (j:=56)
    (d:=1073741824) (t:=993444123) (u:=993674132) (v:=993904551) (w:=994135384)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s96
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s98 := prolongerR U V W h (n:=56) (L:=97) (j:=57)
    (d:=1073741824) (t:=994135384) (u:=994360740) (v:=994586484) (w:=994812619)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s97
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s99 := prolongerR U V W h (n:=57) (L:=98) (j:=58)
    (d:=1073741824) (t:=994812619) (u:=995033378) (v:=995254517) (w:=995476039)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s98
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s100 := prolongerR U V W h (n:=58) (L:=99) (j:=58)
    (d:=1073741824) (t:=995476039) (u:=995692396) (v:=995909126) (w:=996126232)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s99
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s101 := prolongerR U V W h (n:=58) (L:=100) (j:=59)
    (d:=1073741824) (t:=996126232) (u:=996338287) (v:=996550694) (w:=996763457)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s100
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s102 := prolongerR U V W h (n:=59) (L:=101) (j:=59)
    (d:=1073741824) (t:=996763457) (u:=996971333) (v:=997179555) (w:=997388126)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s101
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s103 := prolongerR U V W h (n:=59) (L:=102) (j:=60)
    (d:=1073741824) (t:=997388126) (u:=997591980) (v:=997796162) (w:=998000674)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s102
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s104 := prolongerR U V W h (n:=60) (L:=103) (j:=61)
    (d:=1073741824) (t:=998000674) (u:=998200558) (v:=998400764) (w:=998601293)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s103
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s105 := prolongerR U V W h (n:=61) (L:=104) (j:=61)
    (d:=1073741824) (t:=998601293) (u:=998797368) (v:=998993758) (w:=999190466)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s104
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s106 := prolongerR U V W h (n:=61) (L:=105) (j:=62)
    (d:=1073741824) (t:=999190466) (u:=999382810) (v:=999575453) (w:=999768397)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s105
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s107 := prolongerR U V W h (n:=62) (L:=106) (j:=62)
    (d:=1073741824) (t:=999768397) (u:=999957116) (v:=1000146128) (w:=1000335436)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s106
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s108 := prolongerR U V W h (n:=62) (L:=107) (j:=63)
    (d:=1073741824) (t:=1000335436) (u:=1000520657) (v:=1000706156) (w:=1000891936)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s107
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s109 := prolongerR U V W h (n:=63) (L:=108) (j:=64)
    (d:=1073741824) (t:=1000891936) (u:=1001073704) (v:=1001255746) (w:=1001438063)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s108
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s110 := prolongerR U V W h (n:=64) (L:=109) (j:=64)
    (d:=1073741824) (t:=1001438063) (u:=1001616512) (v:=1001795230) (w:=1001974218)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s109
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s111 := prolongerR U V W h (n:=64) (L:=110) (j:=65)
    (d:=1073741824) (t:=1001974218) (u:=1002149412) (v:=1002324861) (w:=1002500567)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s110
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s112 := prolongerR U V W h (n:=65) (L:=111) (j:=65)
    (d:=1073741824) (t:=1002500567) (u:=1002672596) (v:=1002844875) (w:=1003017407)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s111
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s113 := prolongerR U V W h (n:=65) (L:=112) (j:=66)
    (d:=1073741824) (t:=1003017407) (u:=1003186377) (v:=1003355585) (w:=1003525033)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s112
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s113
end NuitRectangles
end
end Module_Bloc113

-- ==== Part Bloc134 ====
section Module_Bloc134

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment134 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s113 : HistoriqueR U V W 8 F R 113 66 (ratio 1073741824 1003525033)) :
    HistoriqueR U V W 8 F R 134 79 (ratio 1073741824 1012407787) := by
  have s114 := prolongerR U V W h (n:=66) (L:=113) (j:=67)
    (d:=1073741824) (t:=1003525033) (u:=1003690982) (v:=1003857165) (w:=1004023583)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s113
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s115 := prolongerR U V W h (n:=67) (L:=114) (j:=67)
    (d:=1073741824) (t:=1004023583) (u:=1004186622) (v:=1004349891) (w:=1004513391)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s114
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s116 := prolongerR U V W h (n:=67) (L:=115) (j:=68)
    (d:=1073741824) (t:=1004513391) (u:=1004673576) (v:=1004833979) (w:=1004994603)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s115
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s117 := prolongerR U V W h (n:=68) (L:=116) (j:=68)
    (d:=1073741824) (t:=1004994603) (u:=1005152007) (v:=1005309626) (w:=1005467461)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s116
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s118 := prolongerR U V W h (n:=68) (L:=117) (j:=69)
    (d:=1073741824) (t:=1005467461) (u:=1005622176) (v:=1005777096) (w:=1005932222)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s117
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s119 := prolongerR U V W h (n:=69) (L:=118) (j:=70)
    (d:=1073741824) (t:=1005932222) (u:=1006084278) (v:=1006236535) (w:=1006388995)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s118
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s120 := prolongerR U V W h (n:=70) (L:=119) (j:=70)
    (d:=1073741824) (t:=1006388995) (u:=1006538485) (v:=1006688173) (w:=1006838061)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s119
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s121 := prolongerR U V W h (n:=70) (L:=120) (j:=71)
    (d:=1073741824) (t:=1006838061) (u:=1006985036) (v:=1007132200) (w:=1007279554)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s120
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s122 := prolongerR U V W h (n:=71) (L:=121) (j:=71)
    (d:=1073741824) (t:=1007279554) (u:=1007424073) (v:=1007568778) (w:=1007713670)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s121
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s123 := prolongerR U V W h (n:=71) (L:=122) (j:=72)
    (d:=1073741824) (t:=1007713670) (u:=1007855815) (v:=1007998137) (w:=1008140637)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s122
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s124 := prolongerR U V W h (n:=72) (L:=123) (j:=73)
    (d:=1073741824) (t:=1008140637) (u:=1008280429) (v:=1008420395) (w:=1008560536)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s123
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s125 := prolongerR U V W h (n:=73) (L:=124) (j:=73)
    (d:=1073741824) (t:=1008560536) (u:=1008698054) (v:=1008835743) (w:=1008973605)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s124
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s126 := prolongerR U V W h (n:=73) (L:=125) (j:=74)
    (d:=1073741824) (t:=1008973605) (u:=1009108897) (v:=1009244353) (w:=1009379973)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s125
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s127 := prolongerR U V W h (n:=74) (L:=126) (j:=74)
    (d:=1073741824) (t:=1009379973) (u:=1009513085) (v:=1009646357) (w:=1009779792)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s126
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s128 := prolongerR U V W h (n:=74) (L:=127) (j:=75)
    (d:=1073741824) (t:=1009779792) (u:=1009910798) (v:=1010041958) (w:=1010173272)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s127
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s129 := prolongerR U V W h (n:=75) (L:=128) (j:=76)
    (d:=1073741824) (t:=1010173272) (u:=1010302185) (v:=1010431250) (w:=1010560467)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s128
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s130 := prolongerR U V W h (n:=76) (L:=129) (j:=76)
    (d:=1073741824) (t:=1010560467) (u:=1010687356) (v:=1010814394) (w:=1010941582)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s129
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s131 := prolongerR U V W h (n:=76) (L:=130) (j:=77)
    (d:=1073741824) (t:=1010941582) (u:=1011066492) (v:=1011191545) (w:=1011316741)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s130
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s132 := prolongerR U V W h (n:=77) (L:=131) (j:=78)
    (d:=1073741824) (t:=1011316741) (u:=1011439707) (v:=1011562813) (w:=1011686060)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s131
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s133 := prolongerR U V W h (n:=78) (L:=132) (j:=78)
    (d:=1073741824) (t:=1011686060) (u:=1011807143) (v:=1011928364) (w:=1012049724)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s132
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s134 := prolongerR U V W h (n:=78) (L:=133) (j:=79)
    (d:=1073741824) (t:=1012049724) (u:=1012168946) (v:=1012288300) (w:=1012407787)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s133
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s134
end NuitRectangles
end
end Module_Bloc134

-- ==== Part Bloc155 ====
section Module_Bloc155

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment155 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s134 : HistoriqueR U V W 8 F R 134 79 (ratio 1073741824 1012407787)) :
    HistoriqueR U V W 8 F R 155 92 (ratio 1073741824 1018831089) := by
  have s135 := prolongerR U V W h (n:=79) (L:=134) (j:=79)
    (d:=1073741824) (t:=1012407787) (u:=1012525198) (v:=1012642739) (w:=1012760411)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s134
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s136 := prolongerR U V W h (n:=79) (L:=135) (j:=80)
    (d:=1073741824) (t:=1012760411) (u:=1012876057) (v:=1012991828) (w:=1013107724)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s135
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s137 := prolongerR U V W h (n:=80) (L:=136) (j:=81)
    (d:=1073741824) (t:=1013107724) (u:=1013221628) (v:=1013335655) (w:=1013449805)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s136
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s138 := prolongerR U V W h (n:=81) (L:=137) (j:=81)
    (d:=1073741824) (t:=1013449805) (u:=1013562021) (v:=1013674358) (w:=1013786816)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s137
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s139 := prolongerR U V W h (n:=81) (L:=138) (j:=82)
    (d:=1073741824) (t:=1013786816) (u:=1013897368) (v:=1014008036) (w:=1014118820)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s138
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s140 := prolongerR U V W h (n:=82) (L:=139) (j:=82)
    (d:=1073741824) (t:=1014118820) (u:=1014227746) (v:=1014336786) (w:=1014445941)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s139
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s141 := prolongerR U V W h (n:=82) (L:=140) (j:=83)
    (d:=1073741824) (t:=1014445941) (u:=1014553287) (v:=1014660742) (w:=1014768307)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s140
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s142 := prolongerR U V W h (n:=83) (L:=141) (j:=84)
    (d:=1073741824) (t:=1014768307) (u:=1014874087) (v:=1014979974) (w:=1015085969)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s141
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s143 := prolongerR U V W h (n:=84) (L:=142) (j:=84)
    (d:=1073741824) (t:=1015085969) (u:=1015190228) (v:=1015294593) (w:=1015399065)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s142
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s144 := prolongerR U V W h (n:=84) (L:=143) (j:=85)
    (d:=1073741824) (t:=1015399065) (u:=1015501832) (v:=1015604701) (w:=1015707672)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s143
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s145 := prolongerR U V W h (n:=85) (L:=144) (j:=86)
    (d:=1073741824) (t:=1015707672) (u:=1015808974) (v:=1015910376) (w:=1016011879)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s144
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s146 := prolongerR U V W h (n:=86) (L:=145) (j:=86)
    (d:=1073741824) (t:=1016011879) (u:=1016111757) (v:=1016211734) (w:=1016311810)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s145
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s147 := prolongerR U V W h (n:=86) (L:=146) (j:=87)
    (d:=1073741824) (t:=1016311810) (u:=1016410278) (v:=1016508841) (w:=1016607499)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s146
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s148 := prolongerR U V W h (n:=87) (L:=147) (j:=87)
    (d:=1073741824) (t:=1016607499) (u:=1016704594) (v:=1016801782) (w:=1016899064)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s147
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s149 := prolongerR U V W h (n:=87) (L:=148) (j:=88)
    (d:=1073741824) (t:=1016899064) (u:=1016994816) (v:=1017090658) (w:=1017186590)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s148
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s150 := prolongerR U V W h (n:=88) (L:=149) (j:=89)
    (d:=1073741824) (t:=1017186590) (u:=1017281016) (v:=1017375531) (w:=1017470135)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s149
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s151 := prolongerR U V W h (n:=89) (L:=150) (j:=89)
    (d:=1073741824) (t:=1017470135) (u:=1017563272) (v:=1017656496) (w:=1017749808)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s150
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s152 := prolongerR U V W h (n:=89) (L:=151) (j:=90)
    (d:=1073741824) (t:=1017749808) (u:=1017841674) (v:=1017933624) (w:=1018025658)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s151
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s153 := prolongerR U V W h (n:=90) (L:=152) (j:=90)
    (d:=1073741824) (t:=1018025658) (u:=1018116279) (v:=1018206983) (w:=1018297770)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s152
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s154 := prolongerR U V W h (n:=90) (L:=153) (j:=91)
    (d:=1073741824) (t:=1018297770) (u:=1018387179) (v:=1018476668) (w:=1018566236)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s153
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s155 := prolongerR U V W h (n:=91) (L:=154) (j:=92)
    (d:=1073741824) (t:=1018566236) (u:=1018654442) (v:=1018742726) (w:=1018831089)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s154
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s155
end NuitRectangles
end
end Module_Bloc155

-- ==== Part Bloc176 ====
section Module_Bloc176

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment176 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s155 : HistoriqueR U V W 8 F R 155 92 (ratio 1073741824 1018831089)) :
    HistoriqueR U V W 8 F R 176 105 (ratio 1073741824 1023671763) := by
  have s156 := prolongerR U V W h (n:=92) (L:=155) (j:=92)
    (d:=1073741824) (t:=1018831089) (u:=1018918124) (v:=1019005236) (w:=1019092426)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s155
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s157 := prolongerR U V W h (n:=92) (L:=156) (j:=93)
    (d:=1073741824) (t:=1019092426) (u:=1019178312) (v:=1019264273) (w:=1019350308)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s156
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s158 := prolongerR U V W h (n:=93) (L:=157) (j:=94)
    (d:=1073741824) (t:=1019350308) (u:=1019435062) (v:=1019519889) (w:=1019604790)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s157
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s159 := prolongerR U V W h (n:=94) (L:=158) (j:=94)
    (d:=1073741824) (t:=1019604790) (u:=1019688441) (v:=1019772165) (w:=1019855961)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s158
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s160 := prolongerR U V W h (n:=94) (L:=159) (j:=95)
    (d:=1073741824) (t:=1019855961) (u:=1019938523) (v:=1020021154) (w:=1020103855)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s159
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s161 := prolongerR U V W h (n:=95) (L:=160) (j:=95)
    (d:=1073741824) (t:=1020103855) (u:=1020185350) (v:=1020266913) (w:=1020348545)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s160
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s162 := prolongerR U V W h (n:=95) (L:=161) (j:=96)
    (d:=1073741824) (t:=1020348545) (u:=1020428998) (v:=1020509517) (w:=1020590103)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s161
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s163 := prolongerR U V W h (n:=96) (L:=162) (j:=97)
    (d:=1073741824) (t:=1020590103) (u:=1020669524) (v:=1020749010) (w:=1020828561)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s162
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s164 := prolongerR U V W h (n:=97) (L:=163) (j:=97)
    (d:=1073741824) (t:=1020828561) (u:=1020906975) (v:=1020985453) (w:=1021063996)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s163
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s165 := prolongerR U V W h (n:=97) (L:=164) (j:=98)
    (d:=1073741824) (t:=1021063996) (u:=1021141421) (v:=1021218908) (w:=1021296457)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s164
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s166 := prolongerR U V W h (n:=98) (L:=165) (j:=99)
    (d:=1073741824) (t:=1021296457) (u:=1021372907) (v:=1021449418) (w:=1021525991)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s165
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s167 := prolongerR U V W h (n:=99) (L:=166) (j:=99)
    (d:=1073741824) (t:=1021525991) (u:=1021601490) (v:=1021677050) (w:=1021752670)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s166
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s168 := prolongerR U V W h (n:=99) (L:=167) (j:=100)
    (d:=1073741824) (t:=1021752670) (u:=1021827229) (v:=1021901846) (w:=1021976522)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s167
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s169 := prolongerR U V W h (n:=100) (L:=168) (j:=100)
    (d:=1073741824) (t:=1021976522) (u:=1022050160) (v:=1022123855) (w:=1022197608)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s168
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s170 := prolongerR U V W h (n:=100) (L:=169) (j:=101)
    (d:=1073741824) (t:=1022197608) (u:=1022270346) (v:=1022343139) (w:=1022415988)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s169
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s171 := prolongerR U V W h (n:=101) (L:=170) (j:=102)
    (d:=1073741824) (t:=1022415988) (u:=1022487833) (v:=1022559732) (w:=1022631686)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s170
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s172 := prolongerR U V W h (n:=102) (L:=171) (j:=102)
    (d:=1073741824) (t:=1022631686) (u:=1022702659) (v:=1022773686) (w:=1022844767)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s171
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s173 := prolongerR U V W h (n:=102) (L:=172) (j:=103)
    (d:=1073741824) (t:=1022844767) (u:=1022914883) (v:=1022985051) (w:=1023055272)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s172
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s174 := prolongerR U V W h (n:=103) (L:=173) (j:=104)
    (d:=1073741824) (t:=1023055272) (u:=1023124543) (v:=1023193865) (w:=1023263239)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s173
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s175 := prolongerR U V W h (n:=104) (L:=174) (j:=104)
    (d:=1073741824) (t:=1023263239) (u:=1023331684) (v:=1023400180) (w:=1023468727)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s174
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s176 := prolongerR U V W h (n:=104) (L:=175) (j:=105)
    (d:=1073741824) (t:=1023468727) (u:=1023536357) (v:=1023604035) (w:=1023671763)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s175
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s176
end NuitRectangles
end
end Module_Bloc176

-- ==== Part Bloc197 ====
section Module_Bloc197

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment197 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s176 : HistoriqueR U V W 8 F R 176 105 (ratio 1073741824 1023671763)) :
    HistoriqueR U V W 8 F R 197 118 (ratio 1073741824 1027437063) := by
  have s177 := prolongerR U V W h (n:=105) (L:=176) (j:=105)
    (d:=1073741824) (t:=1023671763) (u:=1023738591) (v:=1023805468) (w:=1023872393)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s176
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s178 := prolongerR U V W h (n:=105) (L:=177) (j:=106)
    (d:=1073741824) (t:=1023872393) (u:=1023938439) (v:=1024004532) (w:=1024070672)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s177
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s179 := prolongerR U V W h (n:=106) (L:=178) (j:=107)
    (d:=1073741824) (t:=1024070672) (u:=1024135940) (v:=1024201254) (w:=1024266615)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s178
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s180 := prolongerR U V W h (n:=107) (L:=179) (j:=107)
    (d:=1073741824) (t:=1024266615) (u:=1024331123) (v:=1024395677) (w:=1024460277)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s179
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s181 := prolongerR U V W h (n:=107) (L:=180) (j:=108)
    (d:=1073741824) (t:=1024460277) (u:=1024524040) (v:=1024587847) (w:=1024651698)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s180
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s182 := prolongerR U V W h (n:=108) (L:=181) (j:=109)
    (d:=1073741824) (t:=1024651698) (u:=1024714723) (v:=1024777791) (w:=1024840902)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s181
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s183 := prolongerR U V W h (n:=109) (L:=182) (j:=109)
    (d:=1073741824) (t:=1024840902) (u:=1024903205) (v:=1024965551) (w:=1025027940)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s182
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s184 := prolongerR U V W h (n:=109) (L:=183) (j:=110)
    (d:=1073741824) (t:=1025027940) (u:=1025089532) (v:=1025151165) (w:=1025212840)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s183
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s185 := prolongerR U V W h (n:=110) (L:=184) (j:=111)
    (d:=1073741824) (t:=1025212840) (u:=1025273731) (v:=1025334662) (w:=1025395634)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s184
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s186 := prolongerR U V W h (n:=111) (L:=185) (j:=111)
    (d:=1073741824) (t:=1025395634) (u:=1025455839) (v:=1025516084) (w:=1025576370)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s185
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s187 := prolongerR U V W h (n:=111) (L:=186) (j:=112)
    (d:=1073741824) (t:=1025576370) (u:=1025635896) (v:=1025695461) (w:=1025755065)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s186
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s188 := prolongerR U V W h (n:=112) (L:=187) (j:=112)
    (d:=1073741824) (t:=1025755065) (u:=1025813924) (v:=1025872822) (w:=1025931759)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s187
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s189 := prolongerR U V W h (n:=112) (L:=188) (j:=113)
    (d:=1073741824) (t:=1025931759) (u:=1025989966) (v:=1026048210) (w:=1026106492)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s188
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s190 := prolongerR U V W h (n:=113) (L:=189) (j:=114)
    (d:=1073741824) (t:=1026106492) (u:=1026164051) (v:=1026221646) (w:=1026279278)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s189
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s191 := prolongerR U V W h (n:=114) (L:=190) (j:=114)
    (d:=1073741824) (t:=1026279278) (u:=1026336202) (v:=1026393163) (w:=1026450160)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s190
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s192 := prolongerR U V W h (n:=114) (L:=191) (j:=115)
    (d:=1073741824) (t:=1026450160) (u:=1026506461) (v:=1026562797) (w:=1026619168)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s191
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s193 := prolongerR U V W h (n:=115) (L:=192) (j:=116)
    (d:=1073741824) (t:=1026619168) (u:=1026674852) (v:=1026730571) (w:=1026786324)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s192
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s194 := prolongerR U V W h (n:=116) (L:=193) (j:=116)
    (d:=1073741824) (t:=1026786324) (u:=1026841404) (v:=1026896518) (w:=1026951667)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s193
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s195 := prolongerR U V W h (n:=116) (L:=194) (j:=117)
    (d:=1073741824) (t:=1026951667) (u:=1027006151) (v:=1027060668) (w:=1027115218)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s194
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s196 := prolongerR U V W h (n:=117) (L:=195) (j:=118)
    (d:=1073741824) (t:=1027115218) (u:=1027169114) (v:=1027223043) (w:=1027277005)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s195
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s197 := prolongerR U V W h (n:=118) (L:=196) (j:=118)
    (d:=1073741824) (t:=1027277005) (u:=1027330325) (v:=1027383678) (w:=1027437063)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s196
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s197
end NuitRectangles
end
end Module_Bloc197

-- ==== Part Bloc218 ====
section Module_Bloc218

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment218 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s197 : HistoriqueR U V W 8 F R 197 118 (ratio 1073741824 1027437063)) :
    HistoriqueR U V W 8 F R 218 130 (ratio 1073741824 1030440325) := by
  have s198 := prolongerR U V W h (n:=118) (L:=197) (j:=119)
    (d:=1073741824) (t:=1027437063) (u:=1027489813) (v:=1027542595) (w:=1027595408)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s197
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s199 := prolongerR U V W h (n:=119) (L:=198) (j:=119)
    (d:=1073741824) (t:=1027595408) (u:=1027647597) (v:=1027699817) (w:=1027752069)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s198
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s200 := prolongerR U V W h (n:=119) (L:=199) (j:=120)
    (d:=1073741824) (t:=1027752069) (u:=1027803710) (v:=1027855381) (w:=1027907082)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s199
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s201 := prolongerR U V W h (n:=120) (L:=200) (j:=121)
    (d:=1073741824) (t:=1027907082) (u:=1027958177) (v:=1028009301) (w:=1028060455)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s200
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s202 := prolongerR U V W h (n:=121) (L:=201) (j:=121)
    (d:=1073741824) (t:=1028060455) (u:=1028111015) (v:=1028161604) (w:=1028212223)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s201
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s203 := prolongerR U V W h (n:=121) (L:=202) (j:=122)
    (d:=1073741824) (t:=1028212223) (u:=1028262258) (v:=1028312321) (w:=1028362413)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s202
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s204 := prolongerR U V W h (n:=122) (L:=203) (j:=123)
    (d:=1073741824) (t:=1028362413) (u:=1028411926) (v:=1028461467) (w:=1028511037)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s203
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s205 := prolongerR U V W h (n:=123) (L:=204) (j:=123)
    (d:=1073741824) (t:=1028511037) (u:=1028560039) (v:=1028609069) (w:=1028658127)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s204
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s206 := prolongerR U V W h (n:=123) (L:=205) (j:=124)
    (d:=1073741824) (t:=1028658127) (u:=1028706626) (v:=1028755152) (w:=1028803705)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s205
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s207 := prolongerR U V W h (n:=124) (L:=206) (j:=125)
    (d:=1073741824) (t:=1028803705) (u:=1028851706) (v:=1028899734) (w:=1028947789)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s206
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s208 := prolongerR U V W h (n:=125) (L:=207) (j:=125)
    (d:=1073741824) (t:=1028947789) (u:=1028995302) (v:=1029042841) (w:=1029090407)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s207
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s209 := prolongerR U V W h (n:=125) (L:=208) (j:=126)
    (d:=1073741824) (t:=1029090407) (u:=1029137438) (v:=1029184494) (w:=1029231576)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s208
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s210 := prolongerR U V W h (n:=126) (L:=209) (j:=127)
    (d:=1073741824) (t:=1029231576) (u:=1029278131) (v:=1029324711) (w:=1029371316)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s209
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s211 := prolongerR U V W h (n:=127) (L:=210) (j:=127)
    (d:=1073741824) (t:=1029371316) (u:=1029417404) (v:=1029463517) (w:=1029509655)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s210
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s212 := prolongerR U V W h (n:=127) (L:=211) (j:=128)
    (d:=1073741824) (t:=1029509655) (u:=1029555281) (v:=1029600931) (w:=1029646605)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s211
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s213 := prolongerR U V W h (n:=128) (L:=212) (j:=129)
    (d:=1073741824) (t:=1029646605) (u:=1029691775) (v:=1029736969) (w:=1029782187)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s212
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s214 := prolongerR U V W h (n:=129) (L:=213) (j:=129)
    (d:=1073741824) (t:=1029782187) (u:=1029826910) (v:=1029871657) (w:=1029916428)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s213
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s215 := prolongerR U V W h (n:=129) (L:=214) (j:=130)
    (d:=1073741824) (t:=1029916428) (u:=1029960708) (v:=1030005011) (w:=1030049337)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s214
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s216 := prolongerR U V W h (n:=130) (L:=215) (j:=130)
    (d:=1073741824) (t:=1030049337) (u:=1030093181) (v:=1030137048) (w:=1030180938)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s215
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s217 := prolongerR U V W h (n:=130) (L:=216) (j:=130)
    (d:=1073741824) (t:=1030180938) (u:=1030224355) (v:=1030267794) (w:=1030311255)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s216
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s218 := prolongerR U V W h (n:=130) (L:=217) (j:=130)
    (d:=1073741824) (t:=1030311255) (u:=1030354257) (v:=1030397280) (w:=1030440325)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s217
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s218
end NuitRectangles
end
end Module_Bloc218

-- ==== Part Bloc239 ====
section Module_Bloc239

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment239 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s218 : HistoriqueR U V W 8 F R 218 130 (ratio 1073741824 1030440325)) :
    HistoriqueR U V W 8 F R 239 130 (ratio 1073741824 1032916181) := by
  have s219 := prolongerR U V W h (n:=130) (L:=218) (j:=130)
    (d:=1073741824) (t:=1030440325) (u:=1030482925) (v:=1030525545) (w:=1030568186)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s218
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s220 := prolongerR U V W h (n:=130) (L:=219) (j:=130)
    (d:=1073741824) (t:=1030568186) (u:=1030610395) (v:=1030652624) (w:=1030694873)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s219
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s221 := prolongerR U V W h (n:=130) (L:=220) (j:=130)
    (d:=1073741824) (t:=1030694873) (u:=1030736702) (v:=1030778551) (w:=1030820419)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s220
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s222 := prolongerR U V W h (n:=130) (L:=221) (j:=130)
    (d:=1073741824) (t:=1030820419) (u:=1030861879) (v:=1030903358) (w:=1030944856)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s221
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s223 := prolongerR U V W h (n:=130) (L:=222) (j:=130)
    (d:=1073741824) (t:=1030944856) (u:=1030985958) (v:=1031027078) (w:=1031068216)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s222
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s224 := prolongerR U V W h (n:=130) (L:=223) (j:=130)
    (d:=1073741824) (t:=1031068216) (u:=1031108969) (v:=1031149739) (w:=1031190527)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s223
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s225 := prolongerR U V W h (n:=130) (L:=224) (j:=130)
    (d:=1073741824) (t:=1031190527) (u:=1031230940) (v:=1031271371) (w:=1031311819)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s224
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s226 := prolongerR U V W h (n:=130) (L:=225) (j:=130)
    (d:=1073741824) (t:=1031311819) (u:=1031351902) (v:=1031392002) (w:=1031432118)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s225
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s227 := prolongerR U V W h (n:=130) (L:=226) (j:=130)
    (d:=1073741824) (t:=1031432118) (u:=1031471879) (v:=1031511656) (w:=1031551449)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s226
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s228 := prolongerR U V W h (n:=130) (L:=227) (j:=130)
    (d:=1073741824) (t:=1031551449) (u:=1031590897) (v:=1031630360) (w:=1031669839)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s227
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s229 := prolongerR U V W h (n:=130) (L:=228) (j:=130)
    (d:=1073741824) (t:=1031669839) (u:=1031708981) (v:=1031748138) (w:=1031787311)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s228
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s230 := prolongerR U V W h (n:=130) (L:=229) (j:=130)
    (d:=1073741824) (t:=1031787311) (u:=1031826155) (v:=1031865014) (w:=1031903888)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s229
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s231 := prolongerR U V W h (n:=130) (L:=230) (j:=130)
    (d:=1073741824) (t:=1031903888) (u:=1031942442) (v:=1031981010) (w:=1032019592)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s230
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s232 := prolongerR U V W h (n:=130) (L:=231) (j:=130)
    (d:=1073741824) (t:=1032019592) (u:=1032057862) (v:=1032096146) (w:=1032134444)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s231
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s233 := prolongerR U V W h (n:=130) (L:=232) (j:=130)
    (d:=1073741824) (t:=1032134444) (u:=1032172438) (v:=1032210445) (w:=1032248466)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s232
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s234 := prolongerR U V W h (n:=130) (L:=233) (j:=130)
    (d:=1073741824) (t:=1032248466) (u:=1032286189) (v:=1032323926) (w:=1032361676)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s233
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s235 := prolongerR U V W h (n:=130) (L:=234) (j:=130)
    (d:=1073741824) (t:=1032361676) (u:=1032399135) (v:=1032436607) (w:=1032474092)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s234
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s236 := prolongerR U V W h (n:=130) (L:=235) (j:=130)
    (d:=1073741824) (t:=1032474092) (u:=1032511294) (v:=1032548508) (w:=1032585734)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s235
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s237 := prolongerR U V W h (n:=130) (L:=236) (j:=130)
    (d:=1073741824) (t:=1032585734) (u:=1032622683) (v:=1032659644) (w:=1032696618)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s236
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s238 := prolongerR U V W h (n:=130) (L:=237) (j:=130)
    (d:=1073741824) (t:=1032696618) (u:=1032733321) (v:=1032770036) (w:=1032806762)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s237
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s239 := prolongerR U V W h (n:=130) (L:=238) (j:=130)
    (d:=1073741824) (t:=1032806762) (u:=1032843224) (v:=1032879697) (w:=1032916181)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s238
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s239
end NuitRectangles
end
end Module_Bloc239

-- ==== Part Bloc260 ====
section Module_Bloc260

noncomputable section
namespace NuitRectangles
open NuitAxeEntier
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem segment260 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s239 : HistoriqueR U V W 8 F R 239 130 (ratio 1073741824 1032916181)) :
    HistoriqueR U V W 8 F R 260 130 (ratio 1073741824 1035069926) := by
  have s240 := prolongerR U V W h (n:=130) (L:=239) (j:=130)
    (d:=1073741824) (t:=1032916181) (u:=1032952407) (v:=1032988644) (w:=1033024892)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s239
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s241 := prolongerR U V W h (n:=130) (L:=240) (j:=130)
    (d:=1073741824) (t:=1033024892) (u:=1033060887) (v:=1033096892) (w:=1033132908)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s240
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s242 := prolongerR U V W h (n:=130) (L:=241) (j:=130)
    (d:=1073741824) (t:=1033132908) (u:=1033168676) (v:=1033204455) (w:=1033240244)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s241
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s243 := prolongerR U V W h (n:=130) (L:=242) (j:=130)
    (d:=1073741824) (t:=1033240244) (u:=1033275791) (v:=1033311348) (w:=1033346915)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s242
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s244 := prolongerR U V W h (n:=130) (L:=243) (j:=130)
    (d:=1073741824) (t:=1033346915) (u:=1033382245) (v:=1033417585) (w:=1033452935)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s243
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s245 := prolongerR U V W h (n:=130) (L:=244) (j:=130)
    (d:=1073741824) (t:=1033452935) (u:=1033488052) (v:=1033523179) (w:=1033558315)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s244
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s246 := prolongerR U V W h (n:=130) (L:=245) (j:=130)
    (d:=1073741824) (t:=1033558315) (u:=1033593223) (v:=1033628141) (w:=1033663068)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s245
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s247 := prolongerR U V W h (n:=130) (L:=246) (j:=130)
    (d:=1073741824) (t:=1033663068) (u:=1033697772) (v:=1033732485) (w:=1033767207)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s246
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s248 := prolongerR U V W h (n:=130) (L:=247) (j:=130)
    (d:=1073741824) (t:=1033767207) (u:=1033801710) (v:=1033836222) (w:=1033870743)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s247
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s249 := prolongerR U V W h (n:=130) (L:=248) (j:=130)
    (d:=1073741824) (t:=1033870743) (u:=1033905049) (v:=1033939364) (w:=1033973688)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s248
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s250 := prolongerR U V W h (n:=130) (L:=249) (j:=130)
    (d:=1073741824) (t:=1033973688) (u:=1034007801) (v:=1034041922) (w:=1034076052)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s249
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s251 := prolongerR U V W h (n:=130) (L:=250) (j:=130)
    (d:=1073741824) (t:=1034076052) (u:=1034109975) (v:=1034143906) (w:=1034177846)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s250
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s252 := prolongerR U V W h (n:=130) (L:=251) (j:=130)
    (d:=1073741824) (t:=1034177846) (u:=1034211583) (v:=1034245328) (w:=1034279081)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s251
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s253 := prolongerR U V W h (n:=130) (L:=252) (j:=130)
    (d:=1073741824) (t:=1034279081) (u:=1034312634) (v:=1034346195) (w:=1034379765)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s252
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s254 := prolongerR U V W h (n:=130) (L:=253) (j:=130)
    (d:=1073741824) (t:=1034379765) (u:=1034413139) (v:=1034446520) (w:=1034479909)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s253
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s255 := prolongerR U V W h (n:=130) (L:=254) (j:=130)
    (d:=1073741824) (t:=1034479909) (u:=1034513106) (v:=1034546310) (w:=1034579522)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s254
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s256 := prolongerR U V W h (n:=130) (L:=255) (j:=130)
    (d:=1073741824) (t:=1034579522) (u:=1034612545) (v:=1034645575) (w:=1034678613)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s255
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s257 := prolongerR U V W h (n:=130) (L:=256) (j:=130)
    (d:=1073741824) (t:=1034678613) (u:=1034711465) (v:=1034744324) (w:=1034777191)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s256
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s258 := prolongerR U V W h (n:=130) (L:=257) (j:=130)
    (d:=1073741824) (t:=1034777191) (u:=1034809875) (v:=1034842566) (w:=1034875264)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s257
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s259 := prolongerR U V W h (n:=130) (L:=258) (j:=130)
    (d:=1073741824) (t:=1034875264) (u:=1034907782) (v:=1034940307) (w:=1034972839)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s258
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  have s260 := prolongerR U V W h (n:=130) (L:=259) (j:=130)
    (d:=1073741824) (t:=1034972839) (u:=1035005195) (v:=1035037557) (w:=1035069926)
    (by decide) (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide) (by decide) s259
    (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel) (by unfold Ligne; decide +kernel)
  exact s260
end NuitRectangles
end
end Module_Bloc260

-- ==== Part Groupe ====
section Module_Groupe
noncomputable section
namespace NuitRectangles
open NuitAxeEntier

/- Chain of comparisons from side 8 to side 260. -/
set_option maxHeartbeats 16000000 in
set_option maxRecDepth 16384 in
theorem huit_vers_260 {F R : Table} (h : Boite F R) (U V W : ℕ)
    (s8 : HistoriqueR U V W 8 F R 8 5 (ratio 1073741824 456072562)) :
    HistoriqueR U V W 8 F R 260 130 (ratio 1073741824 1035069926) := by
  have s29 := segment29 h U V W s8
  have s50 := segment50 h U V W s29
  have s71 := segment71 h U V W s50
  have s92 := segment92 h U V W s71
  have s113 := segment113 h U V W s92
  have s134 := segment134 h U V W s113
  have s155 := segment155 h U V W s134
  have s176 := segment176 h U V W s155
  have s197 := segment197 h U V W s176
  have s218 := segment218 h U V W s197
  have s239 := segment239 h U V W s218
  have s260 := segment260 h U V W s239
  exact s260

theorem bon_multiple_260 {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (L : ℕ) (hL : 260 ≤ L) :
    Bon (multTable s F 260 260 260) 260 130 (ratio 1073741824 1035069926) := by
  have a := huit_vers_260 (h.multiples hs) L L L (entree_huit h hs hx L (by omega))
  simpa only [lire, min_eq_right hL] using a.1

end NuitRectangles
end
end Module_Groupe

-- ==== Part Franchir ====
section Module_Franchir

set_option autoImplicit false
noncomputable section
namespace NuitRectangles
open NuitAxeEntier NuitAxePair Real

def cout : ℝ := 5526/1000000
def cran : ℝ := ratio 1073741824 1035069926

theorem prix_cran : log cran < -cout - (81/10)/260 := by
  let x : ℝ := (1073741824-1035069926)/(1073741824+1035069926)
  have ht := Real.sum_range_le_log_div (x:=x) (by unfold x; norm_num) (by unfold x; norm_num) 2
  rw [show (1+x)/(1-x) = cran⁻¹ by unfold x cran ratio; norm_num,Real.log_inv] at ht
  norm_num [Finset.sum_range_succ,x] at ht
  unfold cout
  linarith

theorem poids_cran : cran ^ 260 ≤ 1 / 8192 := by
  have ht := Real.log_div_le_sum_range_add (x:=1/3) (by norm_num) (by norm_num) 3
  rw [show ((1:ℝ)+1/3)/(1-1/3)=2 by norm_num] at ht
  norm_num [Finset.sum_range_succ] at ht
  have hp : 0 < cran := by unfold cran ratio; positivity
  apply (Real.log_le_log_iff (by positivity) (by positivity)).mp
  rw [Real.log_pow,show (1:ℝ)/8192=(2^13)⁻¹ by norm_num,Real.log_inv,Real.log_pow]
  have hx := prix_cran
  unfold cout at hx
  push_cast
  linarith

theorem pas_log {L : ℕ} (hL : 10 ≤ L) {t : ℝ} (ht : 0 < t) :
    log (t * facteur L ^ 3) + (81/10)/(L+1:ℝ) ≤ log t + (81/10)/(L:ℝ) := by
  have hp : 0 < (L:ℝ) := by exact_mod_cast (show 0 < L by omega)
  have hf : 0 < facteur L := by unfold facteur; positivity
  rw [Real.log_mul ht.ne' (by positivity),Real.log_pow]
  push_cast
  have hx := Real.log_le_sub_one_of_pos hf
  have eq : 3 * (facteur L - 1) + (81/10)/((L:ℝ)+1) = (81/10)/(L:ℝ) := by
    unfold facteur
    field_simp
    ring
  linarith

/-- On revient au réseau fin à la référence 260s. Plus de congruence imposée ensuite. -/
theorem poser_cran {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) :
    ∃ t : ℝ, 0 < t ∧ t^(s*260) ≤ 1/8192 ∧
        log t + (81/10)/((s*260:ℕ):ℝ) < -cout/(s:ℝ) ∧
        Bon (F (s*260) (s*260) (s*260)) (s*260) (long (s*260)) t := by
  have sp : 0 < (s:ℝ) := by exact_mod_cast (show 0<s by omega)
  have cp : 0 < cran := by unfold cran ratio; positivity
  let t := exp (log cran / s)
  have he : t^s = cran := by
    rw [show t = exp (log cran / s) from rfl, ← Real.exp_nat_mul,
        mul_div_cancel₀ _ sp.ne',Real.exp_log cp]
  refine ⟨t,Real.exp_pos _, ?_, ?_, ?_⟩
  · rw [pow_mul,he]
    exact poids_cran
  · unfold t
    rw [Real.log_exp,Nat.cast_mul]
    push_cast
    apply (mul_lt_mul_iff_right₀ sp).mp
    have e : (s:ℝ) * (log cran / s + 81/10/(s*260)) = log cran + 81/10/260 := by
      field_simp
    rw [e,mul_div_cancel₀ _ sp.ne']
    linarith [prix_cran]
  · rw [show long (s*260) = s*130 by unfold long; omega]
    exact bon_transfert hs (bon_multiple_260 h hs hx 260 le_rfl) he

end NuitRectangles
end
end Module_Franchir

-- ==== Part Bilan ====
section Module_Bilan

set_option autoImplicit false
noncomputable section
namespace NuitRectangles
open NuitAxeEntier NuitAxePair Real

theorem pivot_partout {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (U V W : ℕ)
    (ha : s*260 ≤ U) (hb : s*260 ≤ V) (hc : s*260 ≤ W)
    (L : ℕ) (hL : s*260 ≤ L) :
    ∃ t : ℝ, 0 < t ∧ t^L ≤ 1/8192 ∧
        log t + (81/10)/(L:ℝ) < -cout/(s:ℝ) ∧
        Bon (lire F U V W L) L (long L) t := by
  induction L, hL using Nat.le_induction with
  | base =>
    simpa only [lire,min_eq_right ha,min_eq_right hb,min_eq_right hc] using
      poser_cran h hs hx
  | succ L hL ih =>
    obtain ⟨t,ht,htp,htl,hb0⟩ := ih
    have hl : 10 ≤ L := by omega
    let v := t * facteur L ^ 3
    have hf : 0 < facteur L := by unfold facteur; positivity
    obtain ⟨hbon,_,hpow⟩ := infiniR U V W h avance_entiere hl ht.le htp hb0
    refine ⟨v, by unfold v; positivity, ?_, ?_, hbon⟩
    · have hlt : 4096 * t^L ≤ (1:ℝ) := by linarith
      have hmon : (4096 * v^(L+1))^L ≤ (4096 * t^L)^L :=
        hpow.trans (pow_le_pow_of_le_one (by positivity) hlt (by omega))
      have hu := enlever (by positivity) (show 1 ≤ L by omega) hmon
      linarith
    · rw [Nat.cast_add,Nat.cast_one]
      exact lt_of_le_of_lt (pas_log hl ht) htl

/-- La trace entière à toute durée n ≥ ⌈L/2⌉, y compris si aucun des
    quatre arguments spatiaux et temporels n'est multiple de s. -/
theorem borne_trace {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (U V W L n : ℕ)
    (ha : s*260 ≤ U) (hb : s*260 ≤ V) (hc : s*260 ≤ W)
    (hL : s*260 ≤ L) (hn : long L ≤ n) :
    lire R U V W L n < exp ((n:ℝ) * (-cout/(s:ℝ) - (81/10)/(L:ℝ))) := by
  obtain ⟨t,ht,htp,htl,hb0⟩ := pivot_partout h hs hx U V W ha hb hc L hL
  have ht1 : t < 1 := by
    by_contra! hbad
    linarith [one_le_pow₀ (n:=L) hbad]
  have p := h.courbe (min U L) (min V L) (min W L)
  have hlo : 2 ≤ long L := by unfold long; omega
  have hhi : long L < L := by unfold long; omega
  have hx0 := inverse p hlo hhi ht.le ht1 hb0
  have hn0 : 0 < (n:ℝ) := by exact_mod_cast (show 0<n by omega)
  apply lt_of_le_of_lt (croissance _ p.nn p.carre p.milieu hlo hn ht.le hx0)
  rw [← Real.log_lt_log_iff (pow_pos ht _) (Real.exp_pos _),Real.log_pow,Real.log_exp]
  exact mul_lt_mul_of_pos_left (by linarith) hn0

theorem cube_non_multiple {F R : Table} (h : Boite F R) {s : ℕ} (hs : 1 ≤ s)
    (hx : CibleMultiple F s) (L : ℕ) (hL : s*260 ≤ L) :
    R L L L L < exp (-(5526/1000000) * (L:ℝ) / s - 81/10) := by
  have hu := borne_trace h hs hx L L L L L hL hL hL hL (by unfold long; omega)
  have hl : (0:ℝ) < L := by exact_mod_cast (show 0<L by omega)
  have sp : (0:ℝ) < s := by exact_mod_cast (show 0<s by omega)
  have he : (L:ℝ) * (-cout/s - 81/10/L) = -(5526/1000000) * (L:ℝ) / s - 81/10 := by
    unfold cout
    field_simp
  simpa only [lire,min_self,he] using hu

theorem porte_physique {F R : Table} (h : Boite F R) {s d τ P : ℕ}
    (hs : 1 ≤ s) (ht : 1 ≤ τ)
    (hx : CibleMultiple F s) (htau : 4*s ≤ d*τ) (hP : 65*τ ≤ P) :
    R (d*P) (d*P) (d*P) (d*P) < exp (-((22104:ℝ)/1000000) / τ)^P := by
  have hL : s*260 ≤ d*P := by nlinarith [Nat.mul_le_mul_left d hP]
  have h1 := cube_non_multiple h hs hx (d*P) hL
  apply lt_trans h1
  rw [← Real.exp_nat_mul,Real.exp_lt_exp,Nat.cast_mul]
  have ht' : 0 < (τ:ℝ) := by exact_mod_cast (show 0<τ by omega)
  have hs' : 0 < (s:ℝ) := by exact_mod_cast (show 0<s by omega)
  have he : (4:ℝ)*s ≤ (d:ℝ)*τ := by exact_mod_cast htau
  field_simp
  nlinarith [mul_le_mul_of_nonneg_right he (Nat.cast_nonneg (α:=ℝ) P),mul_pos ht' hs']

end NuitRectangles
end
end Module_Bilan

end D4
