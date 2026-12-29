# L7 · The three estimates for the twisted slab

The last module proves `YM.Copies.L7.arrival_proved : Arrival 4.59`. It combines the three estimates on the same symbol with `YM.Copies.contrat` from the parent project. The parent modules apply the transfer argument to this bound. They specify the magnetic flux, electric sector and geometry. No conclusion for the full periodic theory or a continuum limit follows from this component alone.

## Sources and acknowledgements

The proofs were developed with language models under the direction of Kévin Rémondière. The small-action results in `Vide/` enter through `CheckVide` and `CheckLandau`. They concern the SU(2) Wilson action in the unit quaternion convention. `Flux` translates the corner in that convention to the one used by the parent project. The Gaussian normalizations and mode counts use these same vacuum classes.

The build uses Lean 4.32, Mathlib and the parent project based on [OpenAI-YM-20261028](https://github.com/yang-mills-group/OpenAI-YM-20261028/tree/3456e5e75cf8d4cd558955a5c7638fba2d68f464). The full redistribution notice in `YM/Copies/L7/NOTICE` accompanies the sources, including the attribution to Xavier Roblot for the finite-product integral argument. `Carte` adapts material from Kévin Rémondière's `Vortex/Chart.lean` and [Reunis/Haar3.lean](https://doi.org/10.5281/zenodo.25628350), together with product, reindexing and matrix arguments in the parent distribution. `ChampIntegrale` follows its Gaussian density calculation. Preserve the source headers, the notice and the two accompanying licence files.

## Source index

Paths are relative to `YM/Copies/L7/` and follow the build order. The parent project supplies `YM.Copies.Contrat`, `YM.Copies.Pont` and `YM.Work.F07.Read`. The separate operator statement in `YM/Copies/TwistedSlab.lean` belongs to the parent project.

| File | Role |
|---|---|
| `PenteWilson.lean` | Bounds the Wilson dispersion relation from below and estimates the resulting exponential decay. |
| `ProduitWilson.lean` | Evaluates a product over roots of unity and gives hyperbolic function bounds for one momentum row. |
| `Interfaces.lean` | Defines the common symbol, principal terms, masses and comparison inequalities. |
| `Repliement.lean` | Expresses the change on tripling a period by a weighted sixth finite difference. |
| `Symbole.lean` | Counts grid points in dyadic regions and bounds a sum of inverse fifth powers. |
| `LogDet.lean` | Differentiates the relative log determinant and controls translations on periodic charts. |
| `Grille.lean` | Reindexes the transverse mode sums and bounds the relative change by grid differences. |
| `CoutGauss.lean` | Bounds the Gaussian cost using the number and size of the modes. |
| `Wilson.lean` | Evaluates each longitudinal Wilson determinant and bounds the resulting sum. |
| `Limite.lean` | Provides a numerical majorant for the shell contributions at aspect parameter m = 3. |
| `Coquilles.lean` | Encodes the three colour grids and bounds the weights and multiplicities in each shell. |
| `Vitesse.lean` | Controls the size of the phase and the slope at low frequencies. |
| `MajorationWilson.lean` | Combines the shell estimates to bound the Wilson term by 0.108 for sufficiently large sides. |
| `CompareCentre.lean` | Chooses centred representatives of shifted modes and bounds their distance from zero. |
| `CompareDerivees.lean` | Bounds the sixth derivatives on translated frequency windows uniformly in the grid. |
| `CompareCode.lean` | Sums the coded grid bounds with constants independent of the side. |
| `Compare.lean` | Converts the finite difference estimates into a uniform comparison with the Wilson term. |
| `Developpement.lean` | Expands the signed rows on the cover and records the effect of a central gauge change. |
| `DeveloppementRangs.lean` | Matches the oriented plaquette offsets to the signed linear rows. |
| `DeveloppementOndes.lean` | Evaluates rows on plane waves and bounds them in a common complex neighbourhood. |
| `DeveloppementSymbole.lean` | Constructs the averaged Gram symbol and proves uniform admissibility bounds. |
| `CompareNiveau.lean` | Specializes the relative determinant comparison to a renormalization level. |
| `RapportGauss.lean` | Cancels the extensive factors and checks the numerical margin at 4.59. |
| `Restes.lean` | Controls the common prefactor in the two exponentially small remainder estimates. |
| `FinContrat.lean` | Defines the estimates on a torus that suffice for the arrival bound. |
| `Plancher.lean` | Eliminates the absolute normalization and the large-field remainder from those estimates. |
| `Carte.lean` | Relates the unit quaternion chart to the matrix realization of SU(2) and its Haar probability. |
| `Vide/StatementVide.lean` | States the extra flux cost and the small-action gauge theorem on a twisted four-torus. |
| `Flux.lean` | Translates the corner of the flux sheet and identifies the additional flux in the component field. |
| `Vide/Quat.lean` | Develops quaternion norm and Gram bounds for the rigidity estimate. |
| `Vide/Loomis.lean` | Proves the four-dimensional discrete Loomis–Whitney inequality. |
| `Vide/Sobolev.lean` | Proves a discrete four-dimensional Sobolev inequality from variations of a cubed field. |
| `Vide/Calcul.lean` | Defines the covariant differences and proves algebraic identities for curvature. |
| `Vide/Courbure.lean` | Uses the Bianchi identity to obtain a curvature estimate. |
| `Vide/Poincare.lean` | Combines rectangular and covariant Sobolev estimates into a Poincaré bound. |
| `Vide/Plat.lean` | Identifies flat configurations and constrains their holonomies and flux. |
| `Vide/Critique.lean` | Derives the critical-point equation and obtains a minimizing field. |
| `Vide/CheckVide.lean` | Proves the additional flux cost and exhibits a zero-action field in the allowed sector. |
| `Trois.lean` | Removes the additional flux contribution, leaving three estimates. |
| `Rassemble.lean` | Establishes the determinant comparison and reduces the three estimates to two Laplace bounds. |
| `Vide/Fond.lean` | Controls the covariant gradient and the Poincaré estimate around a flat background. |
| `Vide/Petit.lean` | Derives the small-field a priori estimate from the plaquette expansion. |
| `Vide/Jauge.lean` | Excludes extra small gauge representatives using the sign and norm estimates. |
| `Vide/Euler.lean` | Derives the Landau equation at a minimum under gauge transformations. |
| `Vide/Continu.lean` | Continues the small gauge representative and proves its existence. |
| `Vide/Vides.lean` | Classifies the flat fields up to gauge transformations. |
| `Vide/Formes.lean` | Relates the signs of the distinguished holonomies to the four vacuum representatives. |
| `Vide/CheckLandau.lean` | Proves the small-action Landau gauge theorem and identifies the zero-action fields. |
| `Champ.lean` | Sets up site and link fields and the two differences in the magnetic background. |
| `ChampPoincare.lean` | Diagonalizes the differences and proves injectivity and the Poincaré inequalities. |
| `CarteHaar.lean` | Bounds the product Haar density in the local chart and proves its limiting normalization. |
| `JaugeDouce.lean` | Completes the square in the gauge average and bounds the Gaussian projection. |
| `Laplace.lean` | Controls the ratios, tails and limits entering the Laplace integral estimate. |
| `Norme.lean` | Bounds the transported chart norm and its cubic and exterior errors. |
| `ChampCarte.lean` | Matches the matrix integral to the chart and estimates the exterior contribution. |
| `ChampSain.lean` | Specializes the Laplace bounds to the admissible region on the rectangular tori. |
| `DeveloppementCarte.lean` | Develops the local link estimate and its shifted linear part. |
| `DeveloppementPauli.lean` | Identifies the action of the magnetic background on the three colour components. |
| `DeveloppementChamp.lean` | Proves invariance of the action and admissible set under the required seam operations. |
| `ChampSymbole.lean` | Expresses the real one-form determinant and the Gaussian normalization in Fourier variables. |
| `Determinant.lean` | Splits the gauge determinant and proves the rectangular Gram determinant identities. |
| `ChampGauss.lean` | Combines positivity and the determinant formulas for the four vacuum classes. |
| `ChampRangs.lean` | Transports signed row offsets and their quadratic energy to the momentum representation. |
| `ChampCanaux.lean` | Specializes the row calculations to the averaged channels of the chosen symbol. |
| `ChampQuadratique.lean` | Matches the quadratic form in the chart to its lifted expression on the cover. |
| `ChampEnergie.lean` | Proves coercivity and the estimates for the gauge and projection terms. |
| `ChampIntegrale.lean` | Evaluates the quadratic integral through an isometry and a Gaussian density. |
| `ChampReference.lean` | Checks the reference face model and its gauge quadratic form. |
| `ChampLaplace.lean` | Deduces the finite-volume and principal Laplace estimates for the actual rows. |
| `Fenetre.lean` | Verifies that the scales at both widths eventually lie in the Laplace window. |
| `ChampArrivee.lean` | Establishes both integral bounds at a common level for the chosen symbol. |
| `Aboutissement.lean` | Proves three_estimates and combines it with the parent theorem contrat to give arrival_proved. |
