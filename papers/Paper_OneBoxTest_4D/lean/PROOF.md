# The proof that the Lean files follow

This note gives on paper the proof that the folder `OneBox4` formalises. The text is the note *Two inequalities on periodic boxes of one size, and a spectral gap in four dimensions* (28 December 2026). The Lean files treat its Theorem 1 for the group $\{1,-1\}$ ($N=2$), with the other pairs of bounds which follow it, and its Theorem 2 ($N=1$, no twist). The hypotheses (S) and (T) are the ones of the text. The method is the one of the text. Section 8 lists what is different: one scale instead of two, two better bounds, smaller steps, and a stronger conclusion. Names in `code` are names of Lean declarations. Where this note and the Lean files differ, the Lean files are the reference.

Status: the author proposed ideas, leads and analogies, guided the research through prompts, and decided on the budget, the AI agents and the adversarial reviews; the statements and the proofs were found and written by large language models of two companies, and checked by other runs of those models; no mathematician has reviewed the text; not peer reviewed.

## 0. Statement

For each of the 64 twists $\kappa=(\kappa_{ij})$ of the six planes, $\kappa_{ij}=\pm1$, and all positive even sides, a number $Z_\kappa(L_0,L_1,L_2,L_3)$ is given. (S): $Z$ is symmetric under permutations of the axes, sides and twists together. (T): with the axis 0 as the time, for each section and each choice $m$ of the three twists of the section, $Z_\kappa=\mathrm{Tr}(C_1^{\kappa_{01}}C_2^{\kappa_{02}}C_3^{\kappa_{03}}T_m^{L_0})$ with $T_m\ge0$, $T_m^2$ trace class, and three commuting involutions which commute with $T_m$. For six signs $h$ let $w_h$ be the mean of the 64 numbers with the signs $h\cdot\kappa$. Let $W=w_0$, and let $u_p$ be the number $w_h$ with one unit of flux in the plane $p$.

**Theorem** (`with_twist`, `with_pair`, `without_twist`). Let $4\mid n$.
(a) If $W(2n,2n,2n,2n)>0$, $W(\frac32n,2n,2n,2n)^4\le A\,W(2n,2n,2n,2n)^3$ and $u_{01}(\frac32n,2n,2n,2n)\le\varphi\,W(\frac32n,2n,2n,2n)$ with $A=1+\frac1{200}$ and $\varphi=\frac1{64}$, then the transfer operator without twist has the gap $\log(\lambda_0/\lambda_1)\ge\frac1{3n}$ on every section $M_1\times M_2\times M_3$ with even sides $M_i\ge4n$.
(b) The same with the gap $\frac1{7n}$ if $(A,\varphi)$ is one of $(1.0095,\frac1{250})$, $(1.008,\frac1{100})$, $(1.0066,\frac1{64})$, $(1.004,\frac1{50})$, $(1.0021,\frac1{40})$.
(c) If $Z$ does not depend on the twist, $Z(2n,2n,2n,2n)>0$ and $Z(\frac32n,2n,2n,2n)^4\le1.014\,Z(2n,2n,2n,2n)^3$, then the gap is at least $\frac1{5n}$ on every section with even sides $M_i\ge2n$.

The text has in (a) the cubes $M\ge8n$ and the gap $\frac1{4n}$; in (b) the pairs $\alpha=\log A$: $(0.0085,\frac1{250})$, $(0.0065,\frac1{80})$, $(0.002,\frac1{40})$, the cubes $M\ge8n$ and the gap $\frac1{13n}$; Part (c) is Theorem 2 of the text. Statements 2 and 8 of `Statement4D.lean` keep an earlier form of it, with the constant $1.011$, the cubes $M\ge2n$ and the gap $\frac1{7n}$. All this is contained in the theorem.

## 1. Sums of powers (`PowerSums.lean`, copied from the three-dimensional files)

Let $f(k)=\sum_jz_j^k$ for integers $k\ge2$, with $z_j\ge0$ and $f(2)<\infty$.

**Lemma 1** (`tsum_powers_le`). $f(q)^p\le f(p)^q$ for $p\le q$.

**Lemma 2** (`family_top`). Let $p<q$, $0\le x<1$, $f(q)>0$, $f(p)^q\le Cf(q)^p$ and $C(1+x^q)^p\le(1+x^p)^q$. Then the largest base $L$ is simple, all others are at most $xL$, $f(p)\le(1+x^p)L^p$, and $f(k)-L^k\le(xL)^{k-p}(f(p)-L^p)$ for $k\ge p$. We say that $x$ is a *cap* for $f$.

**Lemma 3** (`Top.extrapolate`). In Lemma 2 let $b>p$, $1\le P\le Q$ and $(1+x^b)^Q\le(1+x^p)^P$. Then $f(b)^Q\le f(p)^PL^{bQ-pP}$.

**Lemma 4** (`mean_extrapolate` in `Caps.lean`). Let $f_1,\dots,f_G$ have the same cap $x$ and let $F$ be their mean. If $Pw+bQ-pP\le Qw$, then $F(b)^{Qw}\le F(p)^{Pw}F(w)^{bQ-pP}$. *Proof.* Lemma 3 and $L_g^w\le f_g(w)$, then Hölder's inequality for the mean over $g$ (`holder_sum`). ∎

This is Lemma 2 (a) of the text with the last time at infinity in the two-level comparison. The loss is small because the caps are small.

## 2. Fluxes (`Sectors.lean`)

With the axis 0 as the time, $X_e^m(a)=\sum_\mu\mu(m)w_{(e,\mu)}(a)$ is the trace over the states with the electric flux $e$ in the magnetic sector $m$ (`tower`), so it is a sum of powers. Hence $|w_{(e,\mu)}|\le w_{(e,1)}$, and with two different times $|w_h|\le u_p$ for every plane $p$ in which $h$ is nontrivial (Lemma 3 of the text; `abs_le_01`, …, `abs_le_23`). By (S) the numbers $W$ and $u_p$ depend on the sides only: we write $U_{ab|cd}$ for the flux of the plane with the sides $a,b$ on the box with the other sides $c,d$.

## 3. Rules (`Rules.lean`)

One side $a$ changes; $b,c,d$ are the others, $u_1,u_2,u_3$ are the fluxes of the planes $(b,c),(b,d),(c,d)$, in any order, and $V=4u_1+2u_2+u_3$, $S=4u_1^2+2u_2^2+u_3^2$.

* `tower_dev`: $|X_e^m-w_{(e,1)}|\le V$ for every electric flux $e$ and every $m$; also $X_e^m\le8\,w_{(e,1)}$.
* `W_double`: $W(2a)\le W(a)^2+S$.
* `U_double`: $u(2a)\le u(a)\,(u(a)+V)$ for a plane which contains the side $a$.
* `U_lengthen`: $u(4)^3\le u(3)^3B$ for such a plane, if $B$ bounds all $X_e^m(3)$; so $B=8u(3)$ or $B=u(3)+V(3)$.
* `U_transverse`: $u_3(2a)\le(W(a)+u_3)^2+8u_1^2+4u_2^2-W(2a)$ for the plane $(c,d)$.
* `tower_chord`: if all eight $X^m(4)$ are in $[l,l']$, and the straight line $\alpha+\beta y$ is below $y^{3/4}$ at $l$ and at $l'$, then it is below on $[l,l']$ by concavity, so $X^m(3)\ge X^m(4)^{3/4}\ge\alpha+\beta X^m(4)$ in every sector. The mean over the eight sectors gives $W(3)\ge\alpha+\beta W(4)$ (`W_chord`). For $N=2$ the mean of $X^m$ over the four sectors with a twist in the plane $(c,d)$ is $W-u_3$. Hence (`U_chord`)
$$u_3(3)\le W(3)-\alpha-\beta\,(W(4)-u_3(4)).\qquad(*)$$

## 4. Caps (`Caps.lean`)

**Formula (7) of the text** (`cap`). $X^m(3)\le W(3)+V(3)$ and $X^m(4)\ge W(4)-V(4)$; then Lemma 2 with $p,q=3,4$.

**Formula (8) of the text** (`sum_cap`). Put $X^m(4)=W(4)(1+\delta_m)$. Then $\sum\delta_m=0$, $\sum\delta_m^2\le8S/W(4)^2$, $|\delta_m|\le\eta=V/W(4)$. With $\log(1+\delta)\ge\delta-c\,\delta^2$ for $|\delta|\le\eta$, $c=\frac12+\frac{\eta}{1-\eta}$, we get $\prod_mX^m(4)\ge W(4)^8\,(1-8c\,S/W(4)^2)$ (`prod_one_add_ge`). By the inequality between the means $\prod_mX^m(3)\le W(3)^8$. All quotients $X^m(3)^4/X^m(4)^3$ are at least 1, so each of them is at most their product (`quotient_le_prod`).

**Longer times** (`W_longer`). Lemma 4 with $p=3$, $b=4$, $w=8$ gives a lower bound of $W(8)$ from the cap, an upper bound of $W(3)$ and a lower bound of $W(4)$.

## 5. The chain (`Chain.lean`, `Pairs.lean`)

The unit of length is $n/2$. We normalise $W(4,4,4,4)=1$; both sides of the first inequality have the same volume. The proof is written once, for any list of numbers (`Numbers`) which satisfy a list of inequalities (`Valid`). The program `numbers.py` chooses the decimals, rounded in the safe direction, and `norm_num` checks the inequalities. For $A=1.005$, $\varphi=\frac1{64}$:

| section | time 3 | time 4 | cap | $P/Q$ |
|---|---|---|---|---|
| $4\,4\,4$ | $W\le1.00125$, $U_{34\vert44}\le0.015645$, $U_{44\vert34}\le0.006005$ | $W=1$, $U_{44\vert44}\le0.0061$ | $0.2368$ | $1/4$ |
| $8\,4\,4$ | $W\le1.00339$, $U_{48\vert34}\le0.00047$, $U_{38\vert44}\le0.00136$, $U_{34\vert48}\le0.03596$, $U_{44\vert38}\le0.0141$ | $0.99923\le W\le1.00027$, $U_{48\vert44}\le0.0003$, $U_{44\vert48}\le0.01346$ | $0.356$ | $4/11$ |
| $8\,8\,4$ | $W\le1.00809$, $U_{88\vert34}\le1.9\cdot10^{-5}$, $U_{38\vert48}\le0.00276$, $U_{48\vert38}\le0.00078$ | $W\ge0.99451$, $U_{88\vert44}\le4.7\cdot10^{-6}$, $U_{48\vert48}\le0.00039$, $U_{44\vert88}\le0.03314$ | $0.2696$ | $3/11$ |
| $8\,8\,8$ | $W\le1.01627$, $U_{88\vert38}\le7.1\cdot10^{-6}$ | $W\ge0.98081$, $U_{88\vert48}\le6.1\cdot10^{-7}$, $U_{48\vert88}\le0.00114$ | $0.3497$ | |

On the first section $U_{34|44}\le\varphi W(3)$ is the hypothesis. `U_lengthen` with $B=8u$ gives a first bound of $U_{44|44}$, then (∗) gives $U_{44|34}$. Two more passages, with $B=u+V$, give the numbers of the table. The first cap comes from formula (8), the others from formula (7); for the pair $(1.0021,\frac1{40})$ the second cap comes from (8) too. On each section the lower bound of $W(4)$ is the value $W(8)$ on the section before (`W_longer`, by (S)). All upper bounds come from the section before by doubling one side 4, except $U_{44|38}$, which comes from (∗).

**The trace without twist** (`chain`). $Z=\sum_eX_e^1$ over the eight electric fluxes. On the section $8\,8\,8$ let $L$ be the largest base for $e=1$. $X^1(4)\ge W(4)-V(4)$ and the cap give a lower bound of $L^4$, here $0.96635$. For $e\ne1$, $X_e^1(4)\le U_{48|88}+V(4)$, here $0.001143$, so $X_e^1(6)\le X_e^1(4)^{3/2}\le0.0000387$. Hence
$$L^k\le Z(k;8,8,8)\ (k\ge2),\qquad Z(6;8,8,8)\le(1+r^3)\,L^6,\qquad r=0.1284 .$$
For the other pairs $r=0.1545$, $0.1487$, $0.1563$, $0.1406$, $0.1558$.

## 6. All larger sections (`Larger.lean`, `Rounds.lean`)

Only $Z$ is used. `State P m k₀ b c d r` says: on the section $b\times c\times d$ the largest base dominates, the others are at most $r$ times the largest one at the time $m$, and $Z(km)\le(1+r^k)\lambda_0^{km}$ for $k\ge k_0$. Section 5 gives this on the cube of side $4m=4n$ with $k_0=3$ (`cube_of_bounds`, `cube_state`). Without twist, Lemma 2 gives it on the cube of side $4m=2n$ with $r=0.1582$ (`start_without_twist`).

**One side** (`State.side`). Let $k_0\le p<a\le B$, and lengthen one side from $am$ to $M\le Bm$. By (S) and Lemma 1, $Z'(pm)^{am}\le Z(pm)^M$ and $Z'(am)\ge\lambda_0^M$. Hence $Z'(pm)^a\le(1+r^p)^BZ'(am)^p$. If $(1+r^p)^B(1+x^a)^p\le(1+x^p)^a$, Lemma 2 for the bases to the power $m$ gives the state with $x$ in place of $r$, for $k_0=p$.

**One round.** All three sides go from $4m$ to $8m$. Either at once, with $p=3$ (`Cut.next`), $r\to x\to y\to z$. Or through $6m$ (`Cut.next'`): first $4m\to6m$ with $p=3$, then $6m\to8m$ with $p=4$; that is six steps. Then the scale $m$ becomes $2m$ and the last number $z$ becomes $z^2$ (`State.twice`). The second way passes for larger $r$: in floating point numbers the rounds contract for $r<0.1497$ in the first way and for $r<0.1632$ in the second way.

**Any section.** Let the sides be $a,b,c\ge4m$. At the scale $m'=2^im$ replace each side $a$ by $\min(a,4m')$ (`Cut`). In the steps such a side is lengthened, or it does not change (`State.cut_side`). After finitely many rounds the section is $a\times b\times c$.

**Numbers.** For $r\le\rho$ one may take $x,y,z=c_1r,c_2r,c_3r$ in a round of the first kind (`Factors`), so $c_3^2r$ is squared at each round, and the gap is at least $-\log(c_3^2r)/m$ if $c_3^2r<1$ (`gap_of_cut`).
(a) $r=0.1284$, one round of the second kind, then $c_3=2.28$: $c_3^2\cdot0.2897^2\le0.4363\le e^{-2/3}$ at the scale $m=2n$, that is the gap $\frac1{3n}$.
(b) $r\le0.1563$, three rounds of the second kind, then $c_3=2.2$: $c_3^2\cdot0.2471^2\le0.2956\le e^{-8/7}$ at the scale $m=8n$, that is the gap $\frac1{7n}$.
(c) $r=0.1582$, three rounds of the second kind, then $c_3=2.25$: $c_3^2\cdot0.2792^2\le0.3947\le e^{-4/5}$ at the scale $m=4n$, that is the gap $\frac1{5n}$.

## 7. From the hypotheses to the weights

`Family.lean`: the unit of length is two lattice steps, so all even sides become all positive integers, and the eigenvalues are squared. The 64 twists are written as six signs. `cells_of_family` proves the symmetry of the weights and that each tower is a sum of powers: the characters select the eigenvalues with the electric flux $e$. `Operators.lean`: an operator $T\ge0$ with $T^2$ trace class is compact and has a Hilbert basis of common eigenvectors with the three involutions. `Diagonal.lean`: conversely, eigenvalues and signs are realised by diagonal operators on $\ell^2$; so the two forms of (T) agree (`family_iff_operators`). `Examples.lean`: a family which satisfies all hypotheses, with a positive flux and a finite gap; the families (i) and (iv) of Proposition 1 of the text for $N=2$, which show that neither inequality can be dropped.

## 8. What is different from the text

1. **One scale is enough for $N=2$.** The text bounds the seven traces with electric flux in Step 2 by $X_e^1\le N^3w_{(e,1)}$. The bound $X_e^1\le w_{(e,1)}+V$, which the text itself uses in Lemma 4 (c), is about eight times better here because the fluxes in $V$ are very small on the section $(2,2,2)$. With it $\rho$ is about $0.0021$ after one scale instead of $0.0048$, and Step 3 can start. So the conclusion holds for $M\ge4n$, not only for $M\ge8n$.
2. **The flux $t_0$ of Step 0.** The bound (∗) replaces the argument with $e^{a\Delta}$. For the constants of Theorem 1 it gives $0.0074$ instead of $0.0089$. For general $N$ it reads $u_p(a)\le(N-1)\bigl(e^{\bar\alpha/4}-1\bigr)+aQ_0+(\text{second order})$, because $W-u_p/(N-1)$ is the mean of $X^m$ over the sectors with $m_p\ne1$.
3. **Smaller steps in Step 3.** Going from $4m$ to $8m$ through $6m$, with the second bound read at the later time $4m$, allows the constant $1.014$ without twists instead of $1.011$, and larger pairs in Theorem 1. The text uses the same steps in its proof of Theorem 2.
4. **Sections.** Step 3 works for every section $M_1\times M_2\times M_3$, not only for cubes: cut the sides at the scale.
5. **Fewer boxes.** In Step 1 the boxes with a side $\frac32$ are not needed for these constants.
6. Lemma 1 (b) of the text (the entropy argument) is not used. Lemma 3 above is enough.

What is not in Lean: the group orders $N\ge3$, Section 5 of the text (that (S) and (T) hold for the Wilson action, and the statements on entropy, information and cuts), and the examples (ii) and (iii) of Proposition 1.
