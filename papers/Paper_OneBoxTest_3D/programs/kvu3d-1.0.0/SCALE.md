# How the couplings were chosen

A box is labelled by its size s = L√σ, where L = 2n is the long side in lattice steps and σ is the string tension in lattice units. This file explains how β was computed from n and s. `python3 plans/scale.py` prints the computed numbers of this file (its messages are in French: *taille* = size, *calculé* = computed, *écart* = difference, *grand* = large volumes, ET = standard error).

## Source

A. Athenodorou and M. Teper, *SU(N) gauge theories in 2+1 dimensions: glueball spectra and k-string tensions*, JHEP 02 (2017) 015, equation (2.2), section 3.1 and Table 8. The same table is Table A7 of arXiv:1609.03873.

For SU(2) their β = 4/(ag²) multiplies ½ tr U_p in the exponent, up to an additive constant. This is the β used here. The table gives q = a√σ_f at eleven values of β, on two sets of lattices. We use the last column, the lattices of medium size. The authors prefer this set for SU(2) in their extrapolation in N, because on large lattices the energies of the flux tubes are large and may cause a systematic error.

| β | 4.5 | 5 | 6 | 7 | 9 | 12 | 16 | 20 | 23.5 | 26.5 | 30 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| a√σ_f | 0.3524(13) | 0.3113(8) | 0.25260(25) | 0.21214(25) | 0.16082(16) | 0.11832(17) | 0.08743(11) | 0.06926(7) | 0.05869(7) | 0.05186(7) | 0.04573(6) |

## Interpolation

The leading behaviour is q ∝ 1/β. So β is taken as a piecewise linear function of x = 1/q. For x = 2n/s between the table values x₀ and x₁ put t = (x − x₀)/(x₁ − x₀), m = (β₁ − β₀)/(x₁ − x₀) and β = β₀ + m(x − x₀). There is no extrapolation outside the table.

| Size s | β for n = 4 | standard error | β for n = 6 | standard error |
|---:|---:|---:|---:|---:|
| 2.0000 | 6.0545293 | 0.00492 | 8.7099816 | 0.00711 |
| 1.9349 | 6.2327723 | 0.00433 | 8.9783799 | 0.00814 |
| 1.9000 | 6.3333573 | 0.00424 | 9.1311704 | 0.00798 |
| 1.8000 | 6.6431663 | 0.00508 | 9.6024576 | 0.00740 |
| 1.6000 | 7.3804277 | 0.00618 | 10.7217648 | 0.01001 |
| 1.4000 | 8.3301091 | 0.00600 | 12.1604413 | 0.01563 |

The last digits have no physical meaning. They are given so that the computation can be repeated.

## The points of the campaign

| Name | n | s | β | Plans |
|---|---:|---:|---:|---|
| s26 | 4 | 2.6 | 4.819282051282051 | `plans/nuit/s26` |
| n6s26 | 6 | 2.6 | 6.869565078520095 | `plans/nuit/n6s26` |
| b606 | 4 | 1.99794 ± 0.00185 | 6.06 | `plans/n4b606_temporel` |
| s19 | 4 | 1.9 | 6.3333573379816315 | `plans/demi_temporel/s19/plans` |
| s18 | 4 | 1.8 | 6.643166254737189 | `plans/demi_temporel/s18/plans` |
| s16 | 4 | 1.6 | 7.380427669524551 | `plans/demi_temporel/s16/plans` |
| s14 | 4 | 1.4 | 8.330109074713283 | `plans/demi_temporel/s14/plans` |
| phi6 | 6 | 2.0 | 8.709981636788775 | `plans/nuit/phi6` |
| phi8 | 8 | 2.0 | 11.39334912 | `plans/nuit/phi8` |

At b606 the coupling was given and not the size: β = 6.06 had been used in an earlier measurement, and it was kept in order to compare. The points phi6 and phi8 have almost the same physical size as b606 and smaller lattice spacings; they give φ only. The exact partner of b606 at n = 6 would be β = 8.71822. The points s26, n6s26, phi6 and phi8 were added during the campaign, before any run at these couplings. Their β is the value of the function `beta(n, size)` of `plans/scale.py`; the script does not print it.

## Uncertainties

The standard errors above are those of the conversion only. To first order, with independent errors of the two values of q, δx² = [(1−t) δq₀/q₀²]² + [t δq₁/q₁²]², δβ = m δx at fixed size, and δs = s² δx/(2n) at fixed β. Sizes which use the same rows of the table are correlated. At a given β the Monte Carlo errors of α and φ are a separate matter.

Tests of the interpolation. They show the sensitivity and are no bound on a systematic error.

- Replace the straight line by the parabola through the nearest outer neighbour as well: β changes by at most 0.00445 at the twelve points of the table above.
- Remove the data at β = 6, 7, 9 and 12, one at a time, and predict the value removed: the largest difference is 0.01224.
- Use the column of the large lattices: at s = 1.9349 β changes by −0.02669 for n = 4 and by −0.00354 for n = 6. At the β of the table the sizes then change by −0.00906 and −0.00083.

Earlier measurements at n = 4 had labelled β = 4.8344, 5.1729, 5.3644, 5.5733, 5.8023, 6.06 by the sizes 2.6, 2.4, 2.3, 2.2, 2.1, 2.0. Their interpolation is not documented. The rule above gives values of β which are smaller by 0.01512, 0.01081, 0.00817, 0.00527, 0.00231, 0.00547.

The last line printed by `scale.py` uses two earlier values, α = 0.0144(14) at s = 2 and 0.0227(17) at s = 1.9. The straight line between them crosses log(1.02) at s = 1.9349 ± 0.0146. This only served to choose the points.
