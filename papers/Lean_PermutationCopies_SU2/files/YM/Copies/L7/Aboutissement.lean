import YM.Copies.L7.Rassemble
import YM.Copies.L7.ChampArrivee
import YM.Copies.Pont

/-! The three inequalities hold at once for one common symbol. -/
namespace YM.Copies.L7

theorem three_estimates : ThreeEstimates := three_of_laplace Dev.level_laplaceT

theorem arrival_proved : Arrival 4.59 := arrival_of_three contrat three_estimates

#print axioms three_estimates
#print axioms arrival_proved
end YM.Copies.L7
