# The flux stiffness of SU(2) lattice gauge theory stays below its classical value: strong coupling in every box, and thin boxes at every coupling

Kévin Rémondière, independent researcher, ORCID 0009-0008-2443-7166. Version 1.1, 1 January 2027. DOI 10.5281/zenodo.25870211. Text and data: CC BY 4.0. Programs: Apache-2.0.

Zenodo: [10.5281/zenodo.25870211](https://doi.org/10.5281/zenodo.25870211)

A flat wall with a prescribed holonomy surrounds an a×b rectangle in four-dimensional SU(2) lattice gauge theory with the Wilson action; the other two directions are periodic. The curvature of the free energy in the holonomy is normalized so that its classical value is β. For a, b ≥ 2 and β ≤ 9/16 it is at most 0.98 β, for all periods. For β < 1/√3 it decays exponentially in a+b, whatever the law of the interior links. With one site in the periodic directions it is strictly below β at every coupling for all rectangles whose shorter side is three or four. At width three and small β a strict comparison under a cut holds for two small tori. The curvature equals the infimum, over smooth changes of variables that preserve Haar measure, of the mean cost of sharing the flux among the links. In the strong-coupling range a plaquette away from the wall remembers the holonomy only up to an error exponentially small in a+b, times the number of transverse sites.

## What is not proved

These are bounds on a response to a frozen wall, on finite lattices. They imply neither an area law nor a mass gap, and this is not a solution of the Clay problem. Whether the curvature stays below β in every box at every coupling is open; the continuum limit concerns large β with all sides growing.

## Earlier work

The stiffness of four-dimensional cells with fixed walls was discussed by A. Canli (note of 22 December 2026). The contraction argument at strong coupling is in the tradition of R. L. Dobrushin (1968) and of Dobrushin and S. B. Shlosman (1987); inequalities uniform in the field on spheres are due to Z. Zhang, B. Qian and Y. Ma (2011), B. Li, Y. Ma and Z. Zhang (2021) and L. Eriksson (2026); see also R. Bauerschmidt and T. Bodineau (2019). The reduction of a gauge layer to spins is due to B. Durhuus and J. Fröhlich (1980), the decay of charged correlations at every coupling in two dimensions to D. Z. Liu (Zenodo 23849842), transfer positivity to K. Osterwalder and E. Seiler (1978). The cases of rectangles with a side equal to two, and of the square of side three, for all periods, are in an earlier article of the author (10.5281/zenodo.25866534). The curvature is the analogue of the superfluid stiffness, and bounding it by the mean cost of a well-chosen sharing of the twist is an old principle there: A. J. Leggett (1970), T. Hazra, N. Verma and M. Randeria (2019); see also K.-E. Huhtinen, J. Herzog-Arbeitman, A. Chew, B. A. Bernevig and P. Törmä (2022). No claim of priority is made.

## Changes

Version 1.1 adds these three references and one paragraph in the last section. No statement, proof or program has changed.

## Files

* [Article](flux-stiffness-below-classical.pdf). Proofs are on paper; nothing here is formalized in Lean.
* [Source and programs](source-and-programs/). `constants.py` checks the rational comparisons of Theorems A and B, `cut_certificate.py` is the exact certificate of Theorem C; both use the Python standard library only, and their outputs are included. No Monte Carlo data enter a proof.

## Authorship and review

The author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews. The images of sheets joined by pillars, and of a self-supporting structure in which each element takes a share of the load, are the author's. The statements, the proofs and the programs were found and written by large language models of several companies, and checked by other runs of those models. No mathematician has reviewed the text and it is not peer reviewed.
