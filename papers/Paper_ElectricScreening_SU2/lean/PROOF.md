# The proof that the Lean files follow

This note gives, on paper, the proofs that the folder `Ecran` formalises: the finite-volume bound, then the gap of the transfer operator in the odd sector. It is **not** the proof of the published text (doi 10.5281/zenodo.25694870): same statement, another argument (open walks and integration by parts instead of closed diagrams). The numbers of the lemmas and of the equations are those quoted in the comments of the Lean files. Where this note and the Lean files differ, the Lean files are the reference. Written by large language models; no mathematician has reviewed it.

## 0. Model and statements

$X=\prod_{i=1}^d\mathbb Z/N_i$ with $d\ge2$ and $N_i\ge4$. A field $U$ on the links $(x,\mu)$ and a field $V$ on the sites take values in SU(2), seen as the group of unit quaternions; Haar measure has mass one. With $\langle p,q\rangle=\mathrm{Re}(p\bar q)$,

$$S(U)=\sum_{x,\,\mu<\nu}\mathrm{Re}\big(U_{x,\mu}U_{x+\mu,\nu}U_{x+\nu,\mu}^{-1}U_{x,\nu}^{-1}\big),\quad E(U,V)=\sum_{x,\mu}\mathrm{Re}\big(V_xU_{x,\mu}V_{x+\mu}^{-1}U_{x,\mu}^{-1}\big),\quad Z=\int e^{\beta(S+E)}dU\,dV.$$

Write $V_x=v_{0,x}+\mathbf v_x$ (real part and imaginary part) and $D(x,y)$ for the graph distance of the torus. $\langle\cdot\rangle_{V|U}$ is the conditional mean given $U$, and $\mu_U$ is the law of $U$.

**(A) Two sources** (`deux_points`). For $\beta\ge1$ and all $x,y$: $\int\|\langle\mathbf v_x\otimes\mathbf v_y\rangle_{V|U}\|\,d\mu_U\le2e^{-\kappa_dD(x,y)/\beta}$, with $\kappa_d=\dfrac{2}{945(4d+7)(88d+9)^8}$.

**(B) Monomials** (`monomes`, `proposition_2_1`). Let $M$ be a product of $q$ coordinates of $V$ at sites of $A\cup B$, with $D(x,y)\ge D\ge1$ for $x\in A$, $y\in B$, and an odd number of vector coordinates in $A$ and in $B$. Then $\int|\langle M\rangle_{V|U}|d\mu_U\le\frac{q^2}2e^{-\kappa_dD/\beta}$. Since $\kappa_d\ge c_d$ and $\frac{q^2}2\le2(1+q)e^{q/2}$, this gives Proposition 2.1 of the text; the case $D=0$ is trivial.

**(C) Transfer** (`trou_impair`). On every periodic transverse section with sides at least 4, the transfer operator $T$ of kernel (4.1) of the text satisfies $\|T|_{J=-1}\|\le e^{-\kappa_d/\beta}\|T\|$, where $J$ is time reflection $V\mapsto V^{-1}$. This is the last assertion of Theorem 1.1 of the text, with a larger constant.

## 1. Notation

$\mathbb H=\mathbb R^4$ with basis $1,i,j,k$; "imaginary" means real part zero; $\mathcal B$ is the closed unit ball of $\mathbb H$. A **step** is a pair $\ell=(\mu,\pm)$; there are $2d$ of them. It leads from $x$ to $x+\ell=x\pm e_\mu$ with the transport

$$T_{(\mu,+)}(x)=U_{x,\mu},\qquad T_{(\mu,-)}(x)=U_{x-e_\mu,\mu}^{-1},\qquad\text{so that }T_{-\ell}(x+\ell)=T_\ell(x)^{-1}.\tag{1}$$

A **walk** is a finite list of steps $s=(\ell_1,\dots,\ell_n)$, $|s|=n$. From $x$ it goes through $x_0=x,\dots,x_n=:x\cdot s$; $h(x,s)=T_{\ell_1}(x_0)\cdots T_{\ell_n}(x_{n-1})$; $v(x,s)_z=\#\{0\le j\le n:x_j=z\}$, so $\sum_zv(x,s)_z=n+1$. For $a\in\mathbb H$ put $a^s=h(x,s)^{-1}a\,h(x,s)$. $\delta_x$ is the indicator of the site $x$, and $st$ is concatenation.

## 2. Integration by parts

**Lemma 1.** For $n\in\{i,j,k\}$ and $G:\mathbb H\to\mathbb R$ of class $C^1$, $\int_{SU(2)}DG(u)[nu]\,du=0$.
*Proof.* $\int G(e^{\theta n}u)du$ does not depend on $\theta$. Differentiate at $\theta=0$. ∎

For $q,e\in\mathbb H$ one has the polynomial identity

$$\textstyle\sum_{n=i,j,k}\langle e,nq\rangle\,nq=|q|^2e-\langle e,q\rangle q.\tag{2}$$

**Lemma 2 (measures of the visits).** Let $m_0$ be Haar measure, and for $r\ge1$ let $\int F\,dm_r=\int_0^1\frac{2\rho^3(1-\rho^2)^{r-1}}{2^r(r-1)!}\int F(\rho u)\,du\,d\rho$. These are finite nonzero measures on $\mathcal B$, invariant under $\varphi\mapsto-\varphi$, and for $r\ge0$

$$\int(1-|\varphi|^2)F\,dm_r=2r\int F\,dm_{r+1}\quad(F\text{ continuous}),\tag{3}$$
$$\int\langle e,\varphi\rangle F\,dm_r=\int DF(\varphi)[e]\,dm_{r+1}\quad(F\in C^1(\mathbb H),\ e\in\mathbb H).\tag{4}$$

*Proof.* (3) is read on the densities; for $r=0$ both sides vanish. For (4) let $A(\rho)=\int\langle e,u\rangle F(\rho u)du$ and $B(\rho)=\int DF(\rho u)[e]du$. Lemma 1 for $q\mapsto\langle e,nq\rangle F(\rho q)$, with $n^2=-1$, gives $0=-\int\langle e,u\rangle F(\rho u)du+\rho\int\langle e,nu\rangle DF(\rho u)[nu]du$. Sum over $n$ and use (2): $3A=\rho B-\rho A'$, that is $(\rho^3A)'=\rho^3B$. Let $\Phi(\rho)=(1-\rho^2)^r\rho^3A(\rho)$. Then $\Phi'=(1-\rho^2)^r\rho^3B-2r\rho^4(1-\rho^2)^{r-1}A$, and $\Phi(1)-\Phi(0)$ is $A(1)$ if $r=0$ and 0 otherwise. Integrate from 0 to 1 and divide by $2^rr!$. ∎

## 3. The weight $W_r(U)$ and the identity of a visit

For $r:X\to\mathbb N$ let $\mathfrak m_r=\bigotimes_xm_{r_x}$ on $\mathcal B^X$. Fix $U$ and put

$$H(\varphi)=\beta\sum_{x,\mu}\langle\varphi_x,U_{x,\mu}\varphi_{x+\mu}U_{x,\mu}^{-1}\rangle,\qquad W_r(U)=\int e^Hd\mathfrak m_r>0,\qquad b_x=\beta\sum_\ell T_\ell(x)\varphi_{x+\ell}T_\ell(x)^{-1}.$$

Then $W_0(U)=\int e^{\beta E(U,V)}dV$. By (1) the derivative of $H$ in $\varphi_x$ in the direction $e$ is $\langle e,b_x\rangle$; $b_x$ does not depend on $\varphi_x$, and $|b_x|\le2d\beta$ on $\mathcal B^X$. Freezing the other sites, (4) gives for $F$ of class $C^1$ on $\mathbb H^X$

$$\int\langle e,\varphi_x\rangle Fe^Hd\mathfrak m_r=\int\big(D_xF[e]+F\langle e,b_x\rangle\big)e^Hd\mathfrak m_{r+\delta_x}.\tag{5}$$

**Lemma 3.** For all $U,r,x$:
$$W_r=\int\big(2r_x+4+\langle\varphi_x,b_x\rangle\big)e^Hd\mathfrak m_{r+\delta_x},\qquad(2r_x+4)W_{r+\delta_x}\le W_r\le(2r_x+4+2d\beta)W_{r+\delta_x}.\tag{6}$$
*Proof.* Sum (5) with $F=\langle e,\varphi_x\rangle$ over $e=1,i,j,k$ and add (3). The upper bound uses $\langle\varphi_x,b_x\rangle\le2d\beta$. For the lower bound, $\varphi_x\mapsto-\varphi_x$ preserves $\mathfrak m$ and changes $H$ into $H-2\tau$, $\tau=\langle\varphi_x,b_x\rangle$, so $\int\tau e^H=\frac12\int\tau(1-e^{-2\tau})e^H\ge0$. ∎

Iterating, and with $\frac{t^v}{v!}\le e^t$, for $v:X\to\mathbb N$, $|v|=\sum v_z$ and every $t>0$:
$$W_{r+v}\le W_r\prod_z\frac{2^{-v_z}}{(v_z+1)!}\le W_r(2t)^{-|v|}e^{t\,\#\{z:v_z>0\}}.\tag{7}$$

## 4. Expansion in open walks

A source is a pair $(x,a)$, $|a|\le1$. For a finite family $Q$ of sources let $I_r(Q)=\int\prod_{\alpha\in Q}\langle a_\alpha,\varphi_{p_\alpha}\rangle e^Hd\mathfrak m_r$; so $|I_r(Q)|\le W_r$ and $I_r(\varnothing)=W_r$.

**Lemma 4.** Let $(x,a)$ be one more source. Then, with absolute convergence,
$$I_r(\{(x,a)\}\cup Q)=\sum_{\alpha\in Q}\ \sum_{s:\,x\cdot s=p_\alpha}\beta^{|s|}\langle a^s,a_\alpha\rangle\,I_{r+v(x,s)}(Q\smallsetminus\alpha).\tag{8}$$
*Proof.* By (5) with $e=a$ and $\langle a,T\varphi T^{-1}\rangle=\langle T^{-1}aT,\varphi\rangle$, the left side is $\sum_{\alpha:p_\alpha=x}\langle a,a_\alpha\rangle I_{r+\delta_x}(Q\smallsetminus\alpha)+\beta\sum_\ell I_{r+\delta_x}(\{(x+\ell,T_\ell(x)^{-1}aT_\ell(x))\}\cup Q)$. After $n$ iterations one has the sum (8) limited to $|s|<n$ and a remainder which, by (7) with $t=2d\beta$, is at most $(2d\beta)^nW_r(4d\beta)^{-n}e^{2d\beta|X|}\to0$. The same bound gives absolute convergence. ∎

For $a=1$ and a single other source $(y,1)$, $a^s=1$, and one gets the **mass bound**
$$\sum_{s:\,x\cdot s=y}\beta^{|s|}W_{r+v(x,s)}(U)\le W_r(U)\qquad\text{for all }x,y,r,U.\tag{9}$$
This is the only place where the coordinate $v_0$, fixed by all transports, is used.

## 5. Boxes and detours

The axes 0 and 1 play a special role. Cut $\{0,\dots,N-1\}$ into blocks of $c$ sites, the last one taking the rest, with $c=4$ on the axis 0 (blocks of 4 to 7) and $c=2$ on the axis 1 (blocks of 2 or 3). The **box** of $x$ is $(\mathrm{block}(x_0),\mathrm{block}(x_1),x_2,\dots)$: at most 21 sites. In each block choose the sign so that two steps on the axis 0 and one step on the axis 1 stay in the block. For $p\in X$ let $A,B$ be the steps of axis 0 and 1 with the signs of $p$, and $\bar A,\bar B$ the opposite steps. The three detours are
$$w_0=A\,A\,\bar A\,B\,A\,\bar A\,\bar A\,\bar B,\quad w_1=A\,A\,B\,\bar A\,\bar A\,A\,\bar B\,\bar A,\quad w_2=A\,B\,\bar B\,A\,B\,\bar A\,\bar A\,\bar B.$$

**Lemma 5.** For every $p$: (a) the $w_i(p)$ are distinct, closed, of length 8, and stay in the box of $p$; (b) they have the same visits: $v(p,w_it)=\delta^p+v(p,t)$, where $\delta^p$ is 1 at $p,\ p+B,\ p+A+A,\ p+A+A+B$, 2 at $p+A,\ p+A+B$, and 0 elsewhere; (c) with $h_i=h(p,w_i)$, $h_2=h_1h_0$; (d) let $\ell_1(p)$ be the link between $p$ and $p+B$, and $\ell_2(p)$ the link between $p+A+A$ and $p+A+A+B$: then $h_0=KU_{\ell_1}^{\pm1}$ and $h_1=K'U_{\ell_2}^{\pm1}K''$, where $K,K',K''$ depend neither on $U_{\ell_1}$ nor on $U_{\ell_2}$.
*Proof.* Direct computation; the six sites are distinct since the sides are at least 3. ∎

A walk $s$ from $x$ **touches** the box $B$ if one of its sites lies in $B$. Then $s=\alpha\gamma$ with $\alpha$ as short as possible such that $p=x\cdot\alpha\in B$; $p=p_B(s)$ is the **entrance**. The walk **starts a detour in $B$**, $1_B(s)=1$, if $\gamma$ starts with one of the $w_i(p)$. The **insertion** is $\mathrm{ins}_{B,i}(\alpha\gamma)=\alpha\,w_i(p)\,\gamma$.

**Lemma 5 bis.** Let $s$ touch $B$. (a) $\mathrm{ins}_{B,i}(s)$ has the same end and the same entrance in $B$, $|s|+8$ steps, the visits $v(x,s)+\delta^p$, and starts a detour in $B$. (b) $(i,s)\mapsto\mathrm{ins}_{B,i}(s)$ is injective. (c) For $B'\ne B$, the numbers $1_{B'}$ and $\sum_{z\in B'}v_z$, and whether $B'$ is touched, are the same for $s$ and $\mathrm{ins}_{B,i}(s)$.
*Proof.* (a), (b): $w_i$ is closed and stays in $B$; the cut is the first entrance, the same before and after. (c): the inserted detour only visits $B$. If $B'$ is touched before $B$, a detour read from the entrance of $B'$ stays in $B'$ for 8 steps, so it is read entirely before the entrance of $B$. ∎

## 6. Mean over the detours

Let $c:X\to[0,1]$ be such that, for every $p$ and every imaginary $a$,
$$\Big|\sum_{i=0}^2h_i(p)^{-1}a\,h_i(p)\Big|\le3\,c(p)\,|a|.\tag{10}$$

**Lemma 6.** Let $w$ be a real function of the walks that depends only on $|s|$, on the end $x\cdot s$ and on the visits $v(x,s)$. For every $n$ and every imaginary $a$:
$$\Big|\sum_{|s|=n}w(s)\,a^s\Big|\le|a|\sum_{|s|=n}|w(s)|\prod_Bc(p_B(s))^{1_B(s)}.\tag{11}$$
*Proof.* One proves more, by strong induction on $n$, for every finite set $\mathcal V$ of boxes "already seen" and every $w$ with the following property only. (I): $w(\alpha w_i(p)\gamma)=w(\alpha w_j(p)\gamma)$ whenever $p=x\cdot\alpha$ and the box of $p$ is neither in $\mathcal V$ nor the box of an earlier site of $\alpha$. The conclusion is (11) with the product restricted to $B\notin\mathcal V$. Lemma 5 says that length, end and visits have the property (I). Let $B_0$ be the box of $x$.
*Case 1: $B_0\in\mathcal V$.* Write $s=\ell t$; $t\mapsto w(\ell t)$ has the property (I) from $x+\ell$, and $a^{\ell t}=(T_\ell(x)^{-1}aT_\ell(x))^t$. Apply the induction hypothesis and sum over $\ell$.
*Case 2: $B_0\notin\mathcal V$.* The walks which do not start with a detour $w_i(x)$ are treated as in case 1 with $\mathcal V\cup\{B_0\}$: a detour of $x$ read in $\alpha w_i(p)\gamma$ stays in $B_0$, hence is read in $\alpha$, so the condition does not depend on $i$. For the others, $s=w_i(x)t$, $w(w_i(x)t)=w''(t)$ does not depend on $i$, and their sum is $\sum_tw''(t)(a')^t$ with $a'=\sum_ih_i^{-1}ah_i$ imaginary and $|a'|\le3c(x)|a|$. The induction hypothesis with $\mathcal V\cup\{B_0\}$ gives exactly their part of the right side. ∎

## 7. One link, two axes

Put $s_\beta=(960(4d+7)\beta)^{-1/2}$.

**Lemma 7 (one link).** Let $\beta\ge1$, $A,\xi,\psi\in\mathbb H$, $|A|\le4d$, $|\xi|,|\psi|\le1$, $F(u)=\langle A,u\rangle+\langle\xi,u\psi u^{-1}\rangle$, and let $P$ be the probability on SU(2) with density proportional to $e^{\beta F}$. For every $w\in\mathbb H$ of norm 1, $P(|\langle w,u\rangle|<s_\beta)\le\frac14$.
*Proof.* Put $X_nG(q)=DG(q)[nq]$. Lemma 1 gives $E[X_nG+\beta G\,X_nF]=0$. One finds $\sum_nX_nX_nF=-3\langle A,u\rangle-8\langle\mathrm{Im}\,\xi,\mathrm{Im}(u\psi u^{-1})\rangle\ge-C$ with $C=12d+8$; so $\beta E[\sum_n(X_nF)^2]\le C$. Let $\lambda=\langle w,u\rangle$ and $G=\arctan(\lambda/s)X_n\lambda$. By (2), $\sum_n(X_n\lambda)^2=1-\lambda^2$, and $\sum_nX_nX_n\lambda=-3\lambda$. Hence $E[\frac{s(1-\lambda^2)}{s^2+\lambda^2}]\le\frac\pi2(3+\sqrt{\beta C})$. The left side is $(1+s^2)E[\frac s{s^2+\lambda^2}]-s$, and $1_{|\lambda|<s}\le\frac{2s^2}{s^2+\lambda^2}$, so $P(|\lambda|<s)\le2s(s+\frac\pi2(3+\sqrt{\beta C}))$. With $s=s_\beta$ and $M=1+\frac\pi2(3+\sqrt C)$, $M^2\le15(4d+7)$, this is at most $\frac14$. ∎

**Lemma 8 (two axes).** Let $g,h\in\mathbb H$, $s>0$, with $|\mathrm{Im}\,g-t\,\mathrm{Im}\,h|\ge s$ and $|\mathrm{Im}\,h-t\,\mathrm{Im}\,g|\ge s$ for every $t\in\mathbb R$; call $(g,h)$ **good**. Then $|ga-ag|^2+|ha-ah|^2\ge2s^2|a|^2$ for every imaginary $a$.
*Proof.* Take $|a|=1$, $\mathrm{Im}\,g=\lambda a+g'$, $\mathrm{Im}\,h=\mu a+h'$ with $g',h'$ orthogonal to $a$. Then $|ga-ag|=2|g'|$. By symmetry $|\lambda|\le|\mu|$. If $\mu\ne0$, $t=\lambda/\mu$ gives $s\le|g'|+|h'|$; if $\mu=0$, $|g'|\ge s$. In both cases $4(|g'|^2+|h'|^2)\ge2s^2$. ∎

**Lemma 8 bis (three detours).** Let $h_0=g$, $h_1=h$, $h_2=hg$ be of norm 1, $(g,h)$ good and $0<s\le1$. Then (10) holds with $c=1-s^2/9$.
*Proof.* Let $a_i=h_i^{-1}ah_i$, $|a|=1$. $|\sum a_i|^2=9-\sum_{i<j}|a_i-a_j|^2$. With $b=h^{-1}ah$: $|a_1-a_2|=|gb-bg|$ and $|a_0-a_2|=|hb-bh|$. Lemma 8 for $b$ gives $|\sum a_i|^2\le9-2s^2\le9(1-\frac{s^2}9)^2$. ∎

## 8. Mean loss

For a field $U$ and a site $p$ let $c(p,U)=1-s_\beta^2/9$ if $(h_0(p),h_1(p))$ is good with $s=s_\beta$, and $c(p,U)=1$ otherwise. Then (10) holds for every $U$. Put $q_\beta=1-s_\beta^2/18$.

**Lemma 9.** For every $\varphi\in\mathcal B^X$ and all $p_1,\dots,p_J$ in pairwise distinct boxes, $\int\prod_jc(p_j,U)e^{\beta S(U)+H_U(\varphi)}dU\le q_\beta^J\int e^{\beta S(U)+H_U(\varphi)}dU$.
*Proof.* *One box.* Fix all links except $u=U_{\ell_1(p)}$ and $u'=U_{\ell_2(p)}$. As a function of $u$ alone, the exponent has the form of Lemma 7: a plaquette contains a link at most once, and at most $2(d-1)$ plaquettes contain it. By Lemma 5 (d), $h_0=Ku^{\pm1}$ and $h_1$ does not depend on $u$. If $|\mathrm{Im}\,h_0-t\,\mathrm{Im}\,h_1|<s_\beta$ for some $t$, then $|\langle w,h_0\rangle|<s_\beta$ for a unit imaginary $w$ orthogonal to $\mathrm{Im}\,h_1$; this has probability at most $\frac14$. The same holds with the roles exchanged. So the pair is good with probability at least $\frac12$. *All boxes.* The factor of another box reads only links whose origin lies in that box; integrate one box after the other. ∎

Put $f(r)=\int e^{\beta S(U)}W_r(U)\,dU$, so $f(0)=Z$, and $J(s)=\sum_B1_B(s)$. Then
$$(2r_x+4)f(r+\delta_x)\le f(r)\le(2r_x+4+2d\beta)f(r+\delta_x),\qquad\sum_{s:x\cdot s=y}\beta^{|s|}f(v(x,s))\le Z,\tag{12}$$
$$\int e^{\beta S}\mathcal K_{xy}\,dU\le\sum_{s:\,x\cdot s=y}\beta^{|s|}f(v(x,s))\,q_\beta^{J(s)},\qquad\mathcal K_{xy}(U):=\sum_{s:\,x\cdot s=y}\beta^{|s|}W_{v(x,s)}(U)\prod_Bc(p_B(s),U)^{1_B(s)}.\tag{13}$$

## 9. Insertion: detours are frequent

Let $w(s)=1_{x\cdot s=y}\beta^{|s|}f(v(x,s))$, $v_B(s)=\sum_{z\in B}v(x,s)_z$, $y_B=\dfrac{v_B(s)-84d\beta}{(88d+9)\beta}$, $\rho_*=3\big(\tfrac2{88d+9}\big)^8$ and $\eta=(1-q_\beta)\rho_*$.

**Lemma 10.** $\displaystyle\sum_sw(s)\,q_\beta^{J(s)}\le\sum_sw(s)\exp\Big(-\eta\sum_{B\text{ touched}}(1-8y_B)_+\Big)$.
*Proof.* *Ratio.* Let $s$ touch $B$, $p=p_B(s)$, $v=v(x,s)$. Eight times (12), in the order of the visits of $\delta^p$: $f(v)\le\Pi f(v+\delta^p)$, where $\Pi$ is a product of eight factors with sum at most $4v_B+36+16d\beta$. By the inequality of the means, $\Pi\le\big(\frac{v_B+9+4d\beta}2\big)^8$. Since $\beta\ge1$, $(88d+9)\beta(1+y_B)=v_B+4d\beta+9\beta\ge v_B+9+4d\beta$. So, with Bernoulli's inequality,
$$\sum_{i=0}^2w(\mathrm{ins}_{B,i}(s))\ge3\Big(\frac{2\beta}{v_B+9+4d\beta}\Big)^8w(s)\ge\rho_*(1+y_B)^{-8}w(s)\ge\rho_*(1-8y_B)_+w(s).$$
*One box.* Let $0\le G\le1$ with $G(\mathrm{ins}_{B,i}(s))=G(s)$ when $s$ touches $B$. By Lemma 5 bis (a), (b), the sum of $wG$ over the walks which start a detour in $B$ is at least $\sum_{s\text{ touches }B}\rho_*(1-8y_B)_+w(s)G(s)$, so $\sum_swG\,q_\beta^{1_B}\le\sum_swG\big(1-\eta(1-8y_B)_+1_{\text{touches }B}\big)$. The bracket lies in $[0,1]$ because $1-8y_B\le1+8\cdot\frac{84}{88}<9$ and $9\rho_*<1$; bound it by the exponential. *All boxes.* Treat them one after the other; Lemma 5 bis (c) gives the invariance of $G$. ∎

## 10. End of the proof of (A)

Fix $x,y$ and $D=D(x,y)$. For a walk $s$ from $x$ to $y$ let $n$ be the number of visited sites, $m$ the number of touched boxes, and $\ell=|s|+1$. The distance to $x$ changes by at most 1 at each step, so $n\ge D+1$; a box has at most 21 sites, so $m\ge n/21$; and $\sum_{B\text{ touched}}v_B(s)=\ell$.

* *Short walks*, $\ell\le4d\beta n\le84d\beta m$. Then $\sum_{B\text{ touched}}(1-8y_B)_+\ge m-\frac{8(\ell-84d\beta m)}{(88d+9)\beta}\ge m\ge\frac{D+1}{21}$. By (12) their contribution is at most $e^{-\eta(D+1)/21}Z$, and $\frac\eta{21}=\frac{s_\beta^2}{18}\cdot\frac{\rho_*}{21}=\frac{\kappa_d}\beta$.
* *Long walks*, $\ell>4d\beta n\ge8(D+1)$. By (7) with $t=4d\beta$, $w(s)\le Z\beta^{-1}(8d)^{-\ell}e^\ell$. There are $(2d)^{\ell-1}$ walks with $\ell-1$ steps. Their contribution is at most $\frac Z{2d\beta}\sum_{\ell>8(D+1)}(\frac e4)^\ell\le Ze^{-2(D+1)}$.

Since $\kappa_d/\beta\le2$,
$$\int e^{\beta S(U)}\mathcal K_{xy}(U)\,dU\le2e^{-\kappa_dD(x,y)/\beta}Z.\tag{14}$$
For (A), let $a,b$ be imaginary of norm 1. By Lemma 4 with $Q=\{(y,b)\}$, $r=0$, and Lemma 6 for each length, $|\int(a\cdot\mathbf v_x)(b\cdot\mathbf v_y)e^{\beta E}dV|\le\mathcal K_{xy}(U)$ for every $U$. Take the maximum over $a,b$, multiply by $e^{\beta S}/Z$ and integrate. ∎

## 11. Several sources: proof of (B)

A source is *vector* if $a_\alpha$ is imaginary and *scalar* if $a_\alpha=1$; norm 1 in both cases. Let $\hat I_r(Q)$ be $I_r(Q)$ with all $a_\alpha$ replaced by 1. By (8) and induction, $\hat I_r(Q)\ge0$ and $|I_r(Q)|\le\hat I_r(Q)\le W_r$.

**Lemma 11.** Let $Q=Q_A\sqcup Q_B$ with an odd number of vector sources in $Q_A$ and in $Q_B$. There are functions $\hat w_{\alpha\alpha'}(r)$, for $\alpha\in Q_A$, $\alpha'\in Q_B$ vector, with $|\hat w_{\alpha\alpha'}(r)|\le\hat I_r(Q\smallsetminus\{\alpha,\alpha'\})\le W_r$ and, for every $r$,
$$I_r(Q)=\sum_{\alpha,\alpha'}\ \sum_{s:\,p_\alpha\cdot s=p_{\alpha'}}\beta^{|s|}\langle a_\alpha^s,a_{\alpha'}\rangle\,\hat w_{\alpha\alpha'}(r+v(p_\alpha,s)).\tag{15}$$
*Proof.* Induction on $|Q|$. Expand a vector source $o\in Q_A$ by (8). The terms where $\alpha$ is scalar vanish: $\langle a_o^s,1\rangle=0$. For $\alpha\in Q_B$ vector, put $\hat w_{o\alpha}(r)=I_r(Q\smallsetminus\{o,\alpha\})$. For $\alpha\in Q_A$ vector, $Q\smallsetminus\{o,\alpha\}$ still satisfies the parity hypothesis; apply (15) to it at $r+v(p_o,s)$ and exchange the two sums. The new contributions are bounded, in absolute value and summed over $\alpha$, by (8) for scalar sources, all of whose terms are nonnegative. ∎

*Proof of (B).* For fixed $U$, bound each term of (15) with $r=0$ by Lemma 6; the weight $1_{\cdot}\beta^{|s|}\hat w_{\alpha\alpha'}(v(p_\alpha,s))$ depends only on $|s|$, the end and the visits. Hence $|I_0(Q)(U)|\le\sum_{\alpha,\alpha'}\mathcal K_{p_\alpha p_{\alpha'}}(U)$, with at most $q^2/4$ terms. Integrate against $e^{\beta S}/Z$ with (14). ∎

## 12. From finite volume to the transfer operator: proof of (C)

A slice is $\mathsf X=(u,V)$: the links $u$ and the sites of the transverse torus $Y$, of dimension $d-1\ge1$, with sides at least 4. $J(u,V)=(u,V^{-1})$ preserves Haar measure. $T$ is the operator on the real $L^2$ of the slice with the kernel (4.1) of the text, written in `Statement.lean`. The kernel is continuous, strictly positive, symmetric (replace $h$ by $h^{-1}$) and commutes with $J$. $T_n$ is the kernel of $T^n$.

**Step 1 (ground state).** The kernel lies between two positive constants. So the iteration $h\mapsto Th/\int Th$, started from a constant, contracts the oscillation of $Th/h$ by a fixed factor smaller than 1. Its limit $\psi$ is continuous, strictly positive, and $T\psi=\lambda\psi$ with $\lambda>0$. Replace $\psi$ by $\psi+\psi\circ J$, then normalise: $\psi\circ J=\psi$ and $\|\psi\|=1$. Schur's test with $\psi$ gives $\|T\|\le\lambda$, with equality at $\psi$.

**Step 2 (the torus read slice by slice; `lecture_tore`, `lecture_Z`).** On the torus $(\mathbb Z/N)\times Y$, for continuous functions $F,G$ of a slice and $1\le t<N$,
$$\int F(\mathsf X_0)G(\mathsf X_t)e^{\beta(S+E)}dU\,dV=\iint F(\mathsf x)T_t(\mathsf x,\mathsf y)G(\mathsf y)T_{N-t}(\mathsf y,\mathsf x)\,d\mathsf x\,d\mathsf y,\qquad Z_N=\int T_N(\mathsf x,\mathsf x)\,d\mathsf x.$$

**Step 3 (`trace_minoree`).** Let $N=2M$, $1\le k<M$, $j=M-k$ and $R(\mathsf y,\mathsf z)=T_j(\mathsf y,\mathsf z)-\lambda^j\psi(\mathsf y)\psi(\mathsf z)$. Since $\int R(\mathsf y,\mathsf z)\psi(\mathsf z)d\mathsf z=0$ and $R$ is symmetric, $T_{2j}(\mathsf y,\mathsf x)=\lambda^{2j}\psi(\mathsf y)\psi(\mathsf x)+\int R(\mathsf y,\mathsf z)R(\mathsf x,\mathsf z)d\mathsf z$. Hence
$$\iint F(\mathsf x)T_{2k}(\mathsf x,\mathsf y)F(\mathsf y)T_{2j}(\mathsf y,\mathsf x)\,d\mathsf x\,d\mathsf y=\lambda^{2j}\|T^k(F\psi)\|^2+\int\|T^k(F\,R(\cdot,\mathsf z))\|^2d\mathsf z\ \ge\ \lambda^{2j}\|T^k(F\psi)\|^2.\tag{16}$$
Also $Z_{2M}=\iint T_M(\mathsf x,\mathsf y)^2\,d\mathsf x\,d\mathsf y\le\lambda^{2M-2}\iint T(\mathsf x,\mathsf y)^2\,d\mathsf x\,d\mathsf y$. No limit $N\to\infty$ is needed.

**Step 4 (decay; `decroissance_polynomes`).** Let $F$ be a polynomial in the coordinates of $u$ and $V$, odd under $J$. It is a finite combination of products of coordinates of $V$ with an odd number of vector coordinates, with coefficients that are continuous in $u$ (replace $F$ by $\frac12(F-F\circ J)$ to remove the other products). By (B), with $M\ge2k$, the mean of $F(\mathsf X_0)F(\mathsf X_{2k})$ on the torus $2M$ is at most $C_Fe^{-2k\kappa_d/\beta}$, where $C_F$ depends neither on $k$ nor on $M$. With (16), $\|T^kg\|\le C'(\lambda e^{-\kappa_d/\beta})^k$ for $g=F\psi$ and every $k\ge1$.

**Step 5 (root).** $T$ is symmetric, so $\|T^ng\|^2\le\|g\|\,\|T^{2n}g\|$ and $\|Tg\|^{2^i}\le\|g\|^{2^i-1}\|T^{2^i}g\|$. Take the power $2^{-i}$ and let $i\to\infty$: $\|Tg\|\le\lambda e^{-\kappa_d/\beta}\|g\|$.

**Step 6 (density; `densite_impaire`).** Let $f\in L^2$ be odd. Then $f/\psi$ is in $L^2$ and odd. By the Stone–Weierstrass theorem the polynomials are dense in the continuous functions, hence in $L^2$, and the odd part of an approximation is still an approximation. Multiplication by the bounded function $\psi$ gives $f=\lim F_n\psi$, and step 5 passes to the limit. ∎
