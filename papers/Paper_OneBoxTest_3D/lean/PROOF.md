# The proof that the Lean files follow

This note gives on paper the proof that the folder `OneBox` formalises. The statement is Theorem 1 of the text *Two inequalities on periodic boxes of one size, and a spectral gap in three dimensions*, with the same two hypotheses (S) and (T) and the same constants 1.026 and 1/10. The argument is the one of the text, with a shorter chain of sections, one comparison lemma in a simpler form, and one uniform step in place of the lower panel of its table. Names in `code` are names of Lean declarations. Where this note and the Lean files differ, the Lean files are the reference.

Status: The questions, ideas and intuitions of the author, given as prompts, guided the work. The proof was found and written by large language models. No mathematician has reviewed the text and it is not peer reviewed.

## 0. Statement

Eight functions $Z_\kappa(a,b,c)$, $\kappa=(x,y,z)\in\{0,1\}^3$, of three lengths are given. The lengths are multiples of a fixed $d\ge1$, and at least 2. (S): $Z$ is symmetric under permutations of the axes, the lengths and the twists together. (T): for each section $b\times c$ and each $x$ there are a bounded operator $T_x\ge0$ with $T_x^2$ of trace class, and two self-adjoint involutions $C_1,C_2$, all commuting, with $Z_{(x,y,z)}(a,b,c)=\mathrm{Tr}(C_2^yC_1^zT_x^a)$. Put $w_h=\frac18\sum_\kappa(-1)^{h\cdot\kappa}Z_\kappa$ and $W=w_{000}$.

**Theorem** (`one_box_test`, `one_box_test_operators`). Let $n$ be a positive multiple of $2d$ with $W(2n,2n,2n)>0$, $W(\frac32n,2n,2n)^4\le1.026\,W(2n,2n,2n)^3$ and $w_{010}(\frac32n,2n,2n)\le\frac1{10}W(\frac32n,2n,2n)$. Then for every multiple $M\ge8n$ of $d$ the two largest eigenvalues of $T_0$ on the section $M\times M$ satisfy $\log(\lambda_0/\lambda_1)\ge\frac1{12n}$. The proof gives more: all sections $M_1\times M_2$ with $M_1,M_2\ge6n$, and $\frac1{10n}$ (`one_box_test_rectangles`).

The text has $d=2$ (even lengths, $4\mid n$), and $d=1$ in the remark after the theorem.

## 1. Sums of powers (`PowerSums.lean`)

Let $f(k)=\sum_jz_j^k$ for integers $k\ge2$, with $z_j\ge0$ and $f(2)<\infty$.

**Lemma 1** (`tsum_powers_le`). $f(q)^p\le f(p)^q$ for $p\le q$.

**Lemma 2** (`family_top`; Lemma 2(a) of the text). Let $p<q$, $0\le x<1$, $f(q)>0$, $f(p)^q\le Cf(q)^p$ and $C(1+x^q)^p\le(1+x^p)^q$. Then the largest base $L$ is simple, all the others are at most $xL$, $f(p)\le(1+x^p)L^p$, and $f(k)-L^k\le(xL)^{k-p}(f(p)-L^p)$ for $k\ge p$.

*Proof.* Let $L=1$, $a=f(p)-1$, $b=f(q)-1$. By Lemma 1 for the other bases $b^p\le a^q$, and $b\le a$ because these bases are at most 1. The function $g(y)=(1+y^p)^q/(1+y^q)^p$ increases strictly on $[0,1]$, since $(\log g)'=pq\,(y^{p-1}-y^{q-1})/((1+y^p)(1+y^q))$. If $a=y^p$ with $x<y\le1$, then $C\ge(1+a)^q/(1+b)^p\ge g(y)>g(x)\ge C$. If $a>1$, then $C\ge(1+a)^{q-p}>2^{q-p}=g(1)>g(x)\ge C$. So $a\le x^p$, and the rest follows. ∎

**Lemma 3** (`Top.extrapolate`; Lemma 2(b) of the text, with the last time at infinity). In Lemma 2 let $b>p$, and let $1\le P\le Q$ be integers with $(1+x^b)^Q\le(1+x^p)^P$. Then $f(b)^Q\le f(p)^PL^{bQ-pP}$.

*Proof.* Let $L=1$ and $R=f(p)-1\in[0,x^p]$. Then $f(b)\le1+x^{b-p}R$. The function $t\mapsto(1+t)^{P/Q}$ is concave, so on $[0,x^p]$ it is above its chord, and the slope of the chord is at least $x^{b-p}$ by assumption. ∎

**Lemma 4** (`Top.mean_extrapolate`; Lemma 3 of the text). Let $f,g$ satisfy the conclusion of Lemma 2 with the same $x$ and $p$, and let $F=\frac12(f+g)$. If $Pw+bQ-pP\le Qw$, then $F(b)^{Qw}\le F(p)^{Pw}F(w)^{bQ-pP}$.

*Proof.* Since $L^w\le f(w)$, Lemma 3 gives $f(b)\le f(p)^\alpha f(w)^\gamma$ with $\alpha=P/Q$, $\gamma=(bQ-pP)/(Qw)$, $\alpha+\gamma\le1$, and the same for $g$. Use Hölder's inequality for the mean of two numbers, with the exponents $\alpha,\gamma,1-\alpha-\gamma$ and the third function 1. ∎

**Lemma 5** (`three_halves`). If $0\le e\le V/10$, then $\frac12[(V+e)^{3/2}+(V-e)^{3/2}]\le V^{3/2}(1+0.382\,(e/V)^2)$.

## 2. Fluxes (`Sectors.lean`)

With the axis 0 as the time, $w_{0h}\pm w_{1h}$ is the trace of $T_x^a$ over a sector of $C_1,C_2$, so it is a sum of powers. Hence $|w_{1h}|\le w_{0h}$, $W(2a)\le W(a)^2+w_{100}(a)^2$ and $2w_{0h}(q)\le(2w_{0h}(p))^{q/p}$ for $q\ge p$. By (S) the same holds for the other axes. We write $H=w_{100}$, and $W(a;b,c)$, $H(a;b,c)$ for the time $a$ on the section $b\times c$. Then $W\pm H$ are sums of powers in $a$, and $H\ge0$.

## 3. From the two inequalities to the square of side $6n$ (`Chain.lean`)

The unit of length is $n/2$. Normalise $W(4;4,4)=1$; both sides of the inequalities have the same volume. All numbers are rounded in the safe direction.

**Section $4\times4$.** $W(3)\le1.00644$, $w_{010}(3;4,4)\le0.100644$, so $H(4)=w_{010}(4;4,4)\le0.05899$. From $W(3)-H(3)\ge(1-H(4))^{3/4}$ we get $H(3)\le0.05102$. For the two signs, $X_\pm=W\pm H$ satisfy $X_\pm(3)^4\ge X_\pm(4)^3$, $X_+X_-(3)\le W(3)^2$ and $X_+X_-(4)\ge1-0.05899^2$. So each quotient $X_\pm(3)^4/X_\pm(4)^3$ is at most $1.00644^8/(1-0.05899^2)^3$, and Lemma 2 applies with $x=0.2696$. Lemma 4 with $P/Q=3/11$ gives $W(6)\ge0.9967$ and $W(12)\ge0.99341$. With $X_+(a)\le X_+(4)^{a/4}$: $H(6)\le0.09308$, $H(12)\le0.19421$.

**Section $6\times4$.** $W(3;6,4)\le1.01354$ by Lemma 5 in the direction which is lengthened, $W(4;6,4)=W(6;4,4)\ge0.9967$, $H(3)\le0.0163$, $H(4)\le0.02027$. Lemma 2: $x=0.35472$. Lemma 4, $P/Q=4/11$: $W(6;6,4)\ge0.98323$.

**Section $6\times6$.** In the same way $W(3)\le1.02116$, $W(4)\ge0.98323$, $H(3)\le0.00295$, $H(4)\le0.00409$, $x=0.37519$. Lemma 4 with $P/Q=5/13$, $w=12$, gives $W(4;6,6)^3\le1.01835^3\,W(12;6,6)$.

**Section $12\times6$.** Let $u^3=W(12;6,6)=W(6;12,6)$. Then $W(4;6,6)\le1.01835\,u$ and $u\ge0.96551$. Doubling the first side costs the flux $H(6;4,6)\le0.04017$, so $W(4;12,6)\le1.03877\,u^2$. With $H(4)\le0.00004$, $H(6)\le0.00026$, Lemma 2 for the times $4,6$ gives $x=0.46246$. Lemma 4 with $P/Q=2/9$, $w=12$, gives $u^2\le1.00664\,w$ for $w^3=W(12;12,6)=W(6;12,12)$. So $W(4;12,6)\le1.04567\,w$ and $w\ge0.92606$.

**Section $12\times12$.** $W(4)\le(1.04567\,w)^2+0.00323^2$, $H(4)\le0.00001$, $W(6)=w^3$. For the sign $+$, Lemma 2 gives $x=0.5955$. The largest base $L$ satisfies $L^6\ge0.7602$ and $L^9\ge0.6628$.

**The periodic trace** (`chain`, `last_flux`). $Z_{000}=X_++$ three traces over the sectors with electric flux. By (S) these are at most $2w_{001}(6;12,12)$ at the time 6, and $w_{001}(6;12,12)=H(12;12,6)$. Lengthening the first side by the factor 3 gives $H(12;12,4)\le\alpha^3+3\alpha\beta^2\le0.00733$ with $\alpha=H(12;4,4)$ and $\beta=|w_{110}(12;4,4)|\le0.00083$. So $w_{001}(6;12,12)\le0.00089$, and each of the three traces is at most $0.00008$ at the time 9. Hence
$$L^k\le Z_{000}(k;12,12)\quad(k\ge2),\qquad Z_{000}(9;12,12)\le(1+0.214^3)\,L^9 .$$

## 4. All larger sections (`Squares.lean`, `Rectangles.lean`)

Only $Z=Z_{000}$ is used. Suppose that on the square of side $4m$ we have $L^k\le Z(k)$ for all $k\ge2$ and $Z(3m)\le(1+r^3)L^{3m}$ (`SquareState`). Section 3 gives this for $4m=6n$, with $r=0.214$.

**One side** (`half_step`). Let $4m\le M\le8m$ and lengthen one side from $4m$ to $M$; let $Z'$ be the trace on the new section. By (S) and Lemma 1, $Z'(3m)^{4m}\le Z(3m)^M$ and $Z'(4m)\ge L^M$. Hence $Z'(3m)^4\le(1+r^3)^8Z'(4m)^3$. If $(1+r^3)^8(1+x^4)^3\le(1+x^3)^4$, Lemma 2 for the bases to the power $m$ gives the state for $Z'$ with $x$ in place of $r$.

**Both sides** (`square_step`). Repeat for the other side: if $(1+x^3)^8(1+y^4)^3\le(1+y^3)^4$, then on the square of side $M$ all bases but the largest are at most $y^{1/m}$ times the largest one. For $M=8m$ we have the state again, with $2m$ in place of $m$ and $r'=y^2$.

**Numbers.** For $r=0.214$ take $x=0.294$, $y=0.4261$. For $0\le r\le\frac15$ take $x=1.37\,r$, $y=2r$ (`uniform_numbers`). To see that this is allowed use $1+A\le e^A$ and $\log(1+Y)\ge2Y/(Y+2)$. So after the first doubling $4r'=(4r)^2$. Since $4\cdot0.4261^2\le e^{-3/10}$, the state after $i\ge1$ doublings has $4r_i\le e^{-\frac{3}{10}2^{i-1}}=e^{-\frac3{20}2^i}$ (`iterate`).

**Squares.** On the squares between two consecutive doublings the ratio of the second base to the largest one, to the power $2^im$, is at most $2r_i\le e^{-\frac{3}{20}2^i}$ for $i\ge1$, and at most $0.4261\le e^{-\frac3{20}}$ for $i=0$. So the ratio is at most $e^{-3/(20m)}=e^{-1/(10n)}$, with $m=\frac32n$, on every square of side $M\ge6n$.

**All sections** (`all_rectangles`). Let $a\ge b\ge4m$, and let $4\cdot2^sm\le b\le8\cdot2^sm$. On the square of side $4\cdot2^sm$ lengthen one side to $b$. From now on this side is fixed. Double the other side until it is close to $a$, and lengthen it to $a$. Each of these steps is `half_step`. For $r\le\frac15$ the number $x=2r$ is allowed (`uniform_side`), so a doubling of one side also gives $4r'=(4r)^2$, and the bound of the last paragraph holds again. The case $a=b$ is that of the squares. ∎

## 5. SU(2) (`KernelTrace.lean`, `KernelGap.lean`, `TransferPositivity.lean`, `Wilson.lean`)

`Haar3.lean` (doi 10.5281/zenodo.25628350) proves the symmetry (S) for the Haar integrals with twists, and that the trace over a sector of charges is $\int K(U_1,U_2)\cdots K(U_a,U_1)$ for a continuous symmetric kernel $K$ on the fields of a slice (`secteur8_cyc`).

* A continuous symmetric kernel on a compact space with a probability measure gives a compact self-adjoint operator (Arzelà–Ascoli). Mathlib has the spectral theorem for such operators. With Parseval's identity for each row of the kernel, $\mathrm{Tr}\,K^a=\sum_jl_j^a$ for every integer $a\ge2$ (`exists_spectrum`).
* For $\beta\ge0$ the kernels are positive. The kernel $\exp(\beta\,\mathrm{Re}\,u\bar v)$ is a power series with nonnegative coefficients in a Gram kernel, and the integral over the links between two slices is a mean over gauge transformations (`Positivity.lean`, copied from doi 10.5281/zenodo.25628341). The twists of the section commute with the kernel, so the kernels of the sectors are positive too (`posForm_sector`). Hence (S) and (T) hold for all sides at least 2, and $d=1$ is allowed (`wilson_cells`).
* For real $\beta$ and even sides one uses the squares $l_j^2$, and positivity is not needed (`wilson_cells_even`).
* The kernel without twist is strictly positive, so its largest eigenvalue belongs to a positive continuous function $\psi$. If all the other eigenvalues are at most $q$ times the largest one, then $\|Tf\|\le q\,\|T\|\,\|f\|$ for $f$ orthogonal to $\psi$ (`gap_of_ratio`).

`CheckStatement.lean` carries this to $2\times2$ matrices, and proves that the partition function of the box $M\times M\times m$ is the trace of the power $m$ of the kernel written in `Statement.lean`.

## 6. Infinite volume (`Limit.lean`)

After one or two doublings the bounds of section 4 give $2\log Z(l,2l,2l)-\log Z(2l,2l,2l)\le0.066$ for $l=12n$ ($n$ even, $\beta\ge0$), or $l=6n$ ($4\mid n$, every real $\beta$). `Haar3.lean` derives from this bound the limit along the tori with even sides, the decay of correlations and an area law.
