# C3 · Une minoration sur chaque cellule de couplage

Codex, 28 décembre 2026. **Statut des nombres — contrôlé par programme.** La preuve ci-dessous porte sur le minorant C3 et les marges d'arrondi de son calcul. Le test du trou demande d'autres entrées. Le début de § 3 adapte la formule d'insertion de Claude dans B7. L'essai du § 1 rend finie la somme d'insertion en chaque état. Le § 4 donne une borne valable entre les points.

## 1. Choisir le produit après multiplication par le poids

Sur la section périodique $3\times4$, écrire $x(g)=\mathrm{tr}(g)/2$. Le caractère $\chi_n$ de dimension $n+1$ porte le spin $n/2$. Tous les poids sont ici **bruts**, avec la convention continue en $\beta=0$,

$$
 w_\beta(g)=e^{\beta x(g)}=\sum_{n\ge0}(n+1)c_n(\beta)\chi_n(g),
 \qquad
 c_n(\beta)=\frac{2I_{n+1}(\beta)}{\beta}
 =\sum_{j\ge0}\frac{(\beta/2)^{n+2j}}{j!(n+j+1)!}.
$$

La torsion $\nu\in\{0,1\}$ place un signe $\epsilon_0=(-1)^\nu$ à la face d'origine, tous les autres $\epsilon_p$ valant $+1$. Noter $W_\nu$ la multiplication par $\prod_p w_\beta(\epsilon_p U_p)$ et $D$ la convolution électrique sur les 24 liens. Dans une base orthonormée de réseaux de spins neutres,

$$
 D(s)=\prod_{\ell=1}^{24} c_{n_\ell(s)}(\beta).
$$

On cherche à minorer la plus grande valeur propre $\lambda_\nu$ de $W_\nu^{1/2} D W_\nu^{1/2}$ dans le secteur neutre. Ce transfert a les mêmes valeurs propres non nulles que $D^{1/2} W_\nu D^{1/2}$, car ils sont de la forme $A^*A,AA^*$.

Pour une cellule $[a,b]$ fixons un polynôme de caractères $F=\sum_{k=0}^K F_k\chi_k$, $F_0=1$, $0\le F_k\le16$. Posons $G_\nu=\prod_p F(\epsilon_p U_p)$. La fonction d'essai $W_\nu^{-1/2}G_\nu$ est neutre. Elle appartient à $L^2$ car $W_\nu$ est borné et minoré par une constante strictement positive sur cette boîte. Elle est non nulle, par exemple puisque les coefficients de $G_\nu$ retenus au numérateur donnent une somme strictement positive dans le calcul. Le quotient de Rayleigh donne, pour tout ensemble fini $\mathcal E$ d'états neutres distincts,

$$
 \lambda_\nu(\beta)\ge \frac{H_\nu(\beta)}{N_\nu(\beta)},\qquad
 H_\nu=\sum_{s\in\mathcal E}\left|\langle s,G_\nu\rangle\right|^2
                   \prod_\ell c_{n_\ell(s)}(\beta),\qquad
 N_\nu=\int\prod_p \big[F^2 e^{-\beta x}\big](\epsilon_p U_p).
 \tag{1}
$$

Les intégrales utilisent Haar de masse un. Dans (1), toute omission d'états fait baisser $H_\nu$. Chaque amplitude retenue doit en revanche inclure **toutes** les contributions du polynôme $G_\nu$. Le degré $K$ appartient à la définition de l'essai. Il n'y a aucune queue en $k>K$ à payer dans une amplitude.

La normalisation usuelle est $\mu_\nu=\lambda_\nu/c_0^{36}$ car il y a 24 liens et 12 plaquettes par pas. Avec les notations de B7 et le poids normalisé, le changement d'axe et la positivité du transfert donnent

$$
 W(3,4,4)=\tfrac12\sum_{\nu=0}^1\mathrm{Tr}_{0}\,T_\nu(3,4)^4
 \ \ge\ \tfrac12(\mu_0^4+\mu_1^4).
 \tag{2}
$$

Les indices 0 et 1 de $\mu_\nu$ désignent ici deux torsions. Dans les deux cas on ne retient que la plus grande valeur propre neutre.

## 2. Dénominateur et reste de série

Pour des poids centraux $f_p$ sur le tore bidimensionnel, on a

$$
 \int\prod_p f_p(\epsilon_p U_p)
 =\sum_{n\ge0}(-1)^{\nu n}\prod_p\frac{\langle f_p,\chi_n\rangle}{n+1}.
 \tag{3}
$$

En effet, le développement en caractères et l'orthogonalité matricielle imposent le même indice des deux côtés de chaque lien. Les $E$ liens fournissent $(n+1)^{-E}$ et les $V$ sommets $(n+1)^V$, avec $V-E=-12$. Les séries employées ici convergent absolument.

Définissons $g_i$ par $F^2=\sum_{i=0}^{2K}g_i\chi_i$. La règle de fusion $\chi_j\chi_k=\sum_{i=|j-k|,\,\mathrm{pas}\,2}^{j+k}\chi_i$ donne $g_i\ge0$. Avec $q_n=\langle F^2e^{-\beta x},\chi_n\rangle/(n+1)$, (3) devient

$$
 N_\nu=\sum_{n\ge0}(-1)^{\nu n}q_n^{12},\qquad
 q_n=\frac1{n+1}\sum_i g_i
 \sum_{\substack{|n-i|\le k\le n+i\\ k\equiv n+i\ (2)}}
 (-1)^k(k+1)c_k(\beta).
 \tag{4}
$$

Pour $K\le8$ et $0\le\beta\le4$, les indices $n\ge32$ imposent $k\ge s_*=32-2K\ge16$. La série du § 1 donne $c_k\le 2^k e^{4/(k+2)}/(k+1)!\le2\cdot 2^k/(k+1)!$ pour ces $k$. Un couple $i,k$ produit au plus $i+1$ indices $n$. La majoration géométrique de la queue et $1/(n+1)\le1$ donnent donc

$$
 \sum_{n\ge32}|q_n|\le \sum_i (i+1)g_i\sum_{k\ge s_*}(k+1)c_k
 \le F(\mathrm{Id})^2\,\frac{4\cdot 2^{s_*}}{s_*!}.
 \tag{5}
$$

Le douzième pouvoir du membre de droite majore le reste de (4) en valeur absolue. Pour $n<32$, le signe négatif devant $q_n^{12}$ exige de soustraire une **borne inférieure** de $|q_n|^{12}$, éventuellement zéro.

## 3. Amplitudes du numérateur et signe de la contraction

Déployer chaque sommet carré en deux sommets trivalents, le premier portant les arêtes Est et Nord, le second les arêtes Ouest et Sud. Une arête auxiliaire relie les deux. L'intégration de Haar sur cette arête s'élimine en la fixant à l'identité par jauge. L'arête auxiliaire a un indice de spin $x_v$ mais ne contribue pas à $D$. Les fonctions de réseau sur ce graphe biparti sont obtenues en plaçant un $3j$ unitaire à chaque sommet et une matrice de représentation multipliée par la racine carrée de sa dimension sur chaque arête. L'orthogonalité de Haar rend ces états orthonormés.

Dans ce paragraphe seulement, $a,b,c,d,e,f$ sont des **spins**, $d_j=2j+1$. Orienter toutes les arêtes du premier type de sommet au second. Avec des faces orientées de façon cohérente, l'intégration sur une arête de spin $a$, face gauche $f$ et droite $e$, produit aux deux extrémités un facteur

$$
 C(a\alpha,fm_f\mid em_e)/\sqrt{d_e}
$$

en dehors de $\sqrt{d_a}$ du réseau. Cela résulte de la décomposition du produit des matrices de spins $a,f$ et de l'orthogonalité avec la matrice conjuguée de spin $e$. Les coefficients de Clebsch–Gordan sont réels dans la convention de Condon–Shortley.

Au sommet, ordonner les bras $a,b,c$ de sorte que les couples gauche-droite soient $(f,e),(d,f),(e,d)$. Toute permutation préalable du $3j$ du réseau ne produit qu'un signe dépendant de l'état. Contracter les trois facteurs d'arêtes avec le $3j$ de ce sommet. Les identités

$$
 \begin{pmatrix}a&b&c\\\alpha&\eta&\gamma\end{pmatrix}
 =(-1)^{a-b-\gamma}\frac{C(a\alpha,b\eta\mid c,-\gamma)}{\sqrt{d_c}},
 \quad
 C(c\gamma,e m_e\mid d m_d)=
 (-1)^{d-e+\gamma}\sqrt{\frac{d_d}{d_e}}\,
 C(c,-\gamma\,;\,d m_d\mid e m_e)
$$

transforment la somme en un changement de couplage des trois spins $a,b,d$ vers $e$, avec indices intermédiaires $c$ et $f$. Pour chaque $m_e$ la somme des produits des quatre $C$ est
$(-1)^{a+b+d+e}\sqrt{d_c d_f}\left\{\begin{smallmatrix}a&b&c\\d&e&f\end{smallmatrix}\right\}$.
Après somme sur $m_e$ et simplification des dimensions, le facteur local est

$$
 (-1)^{2(a+d)}
 \begin{Bmatrix}a&b&c\\ d&e&f\end{Bmatrix}.
$$

Le signe s'écrit aussi $(-1)^{2(d+e+f)}$ par l'admissibilité de $(a,e,f)$. Il s'annule globalement car chaque face de l'hexagone intervient six fois. Cette précaution est indispensable, le signe local seul dépend des spins des faces. Le contrôle symbolique `signe.py` retrouve la formule sur les 47 sextuplets admissibles d'indices doubles compris entre 0 et 2.

Revenir aux **indices doubles** du programme. Noter $J[p,q,x\,;\,i,j,k]$ le $6j$ des six indices divisés par deux. Si les quatre faces au sommet $v$ sont NE, NO, SE, SO, les deux facteurs sont

$$
 J[n_E,n_N,x_v\,;\,k_{\rm NO},k_{\rm SE},k_{\rm NE}]
 J[n_O,n_S,x_v\,;\,k_{\rm SE},k_{\rm NO},k_{\rm SO}].
$$

Appelons $B_v(k)$ ce produit. Au signe près, fixe pour tout l'état,

$$
 \langle s,G_\nu\rangle=
 \sqrt{\prod_{\ell\ {\rm physiques}}(n_\ell+1)\prod_v(x_v+1)}
 \sum_{0\le k_p\le K}(-1)^{\nu k_0}
 \prod_p F_{k_p}\prod_v B_v(k).
 \tag{6}
$$

Les conditions triangulaires sur chaque lien entre faces $p,q$ imposent $|k_p-n_\ell|\le k_q\le k_p+n_\ell$ et $k_q\equiv k_p+n_\ell\bmod 2$. `faces` balaie les faces dans un ordre fixe, intersecte ces contraintes avec $[0,K]$ pour chaque voisin déjà affecté et multiplie les facteurs des sommets dès que les quatre faces sont connues. Il n'écarte ensuite que les zéros exacts des $6j$. Les sommes de (6) sont regroupées par le nombre de faces de chaque indice et la parité de $k_0$. La carte des multiplicités tient sur quatre bits par indice, car il n'y a que douze faces. C'est cette étape qui permet d'évaluer toutes les colonnes d'essai en une passe.

L'énumération des réseaux impose $\sum n_\ell\le E_{\max}$, $n_\ell,x_v\le 2K$, les deux triangles à chaque sommet et la parité neutre sur chaque coupure du tore. Les boucles montent les indices de lien dans l'ordre, puis $x_v$ dans l'intersection des deux intervalles admissibles, au pas 2. Un état apparaît au plus une fois. Le groupe de 24 éléments formé par les translations et le demi-tour permute les états. Il laisse les dimensions et le produit électrique invariants. Pour la torsion, un déplacement de la face marquée ne modifie (6) que par un signe fixe, car $k_p-k_0\bmod2$ est imposé par les liens de l'état. On retient donc le représentant lexicographique minimal de chaque orbite et on multiplie le carré par $24/|\mathrm{Stab}|$.

## 4. Du milieu à toute la cellule

Fixer $F$ et donner l'indice $p$ aux profils des 24 liens, un profil indiquant les multiplicités de chaque $n_\ell$. Soit $h_p\ge0$ un minorant calculé de la somme des carrés de (6) dans le profil $p$, pour la torsion considérée. Pour $m=(a+b)/2>0$, poser

$$
 t_p=h_p\prod_{\ell} c^-_{n_\ell}(m),\quad H=\sum_p t_p>0,\quad
 E=\sum_p\frac{t_p}{H}\sum_\ell n_\ell,\quad
 R=\sum_p\frac{t_p}{H}\sum_\ell\frac{c_{n_\ell+1}(m)}{c_{n_\ell}(m)} ,
$$

avec $0\le c^-_n(m)\le c_n(m)$. Les profils de poids nul peuvent être omis. Pour $\beta>0$, la fonction $c_n(\beta)/\beta^n$ est, à une constante positive près, l'intégrale de $e^{\beta x}(1-x^2)^{n+1/2}$ sur $[-1,1]$. Son logarithme est convexe par Hölder et sa dérivée logarithmique vaut $c_{n+1}/c_n$ par la série. Ainsi, pour $a>0$, en appliquant d'abord la tangente à ce logarithme puis l'inégalité arithmético-géométrique pondérée,

$$
 H_\nu(\beta)\ge\sum_p t_p\prod_\ell
     \frac{c_{n_\ell}(\beta)}{c_{n_\ell}(m)}
 \ge H\exp\!\left(E\log(\beta/m)+R(\beta-m)\right).
 \tag{7}
$$

L'exposant est concave en $\beta$ car $E\ge0$. Le logarithme de $N_\nu$ est convexe en $\beta$ car l'intégrande dans (1) est une exponentielle affine multipliée par un poids fixe positif ou nul. La différence du logarithme du dernier membre de (7) et de $\log N_\nu$ est donc concave. En minorant cette différence aux extrémités, on obtient une corde minorante de $\log\lambda_\nu$ sur toute la cellule. À gauche on emploie la borne **supérieure** de $R$, à droite la borne inférieure. Lorsque $a=0$, prendre $F=1$ et la constante $H_\nu(0)$ comme minorant, les $c_n$ étant croissants sur l'axe positif.

En sortie, `mu34_raw_a` et `mu34_raw_b` sont les exponentielles minorées aux deux bords. Si $z=(\beta-a)/(b-a)$, pour chaque $\nu$ on peut employer leur produit aux puissances respectives $1-z$ et $z$. Les lignes `mu34` donnent séparément les valeurs normalisées ponctuelles, au pas moitié, avec un essai choisi au point lui-même.

## 5. Arrondis de la partie C++

On suppose les opérations élémentaires et la racine carrée en IEEE 754 binary64, arrondi au plus proche, sous-flux graduel et aucune réassociation. L'unité d'arrondi vaut $u=2^{-53}$. La compilation désactive les contractions. Le code refuse `__FAST_MATH__`. On suppose le décodage exact des littéraux hexadécimaux binary64 et la conversion décimale usuelle à 17 chiffres significatifs. Les assertions doivent rester actives. Les choix d'essai par SciPy interviennent seulement dans la production des fichiers `.essais`. Le calcul certifié fixe les dyadiques qui y sont inscrits.

**Calcul du $6j$.** La formule de Racah est évaluée comme somme entière signée multipliée par la racine d'un quotient de factorielles. En indices doubles $x,y,z,p,q,r$, posons $j=(x+y+z)/2$, $A=(z+p+q)/2$, $B=(y+p+r)/2$, $C=(x+q+r)/2$. La somme entière est

$$
 \sum_i(-1)^i
 {i+1\choose i-j}{j-z\choose i-A}{j-y\choose i-B}{j-x\choose i-C}.
$$

Le produit extérieur est $\sqrt{\delta(x,q,r)\delta(p,y,r)\delta(p,q,z)/\delta(x,y,z)}$, où $\delta(x,y,z)=(j-z)!(j-y)!(j-x)!/(j+1)!$. Le programme vérifie $j\le24$ et $i\le32$ dès qu'un symbole est admissible. Chaque produit de binomiales est inférieur ou égal à $2^{33+j}\le2^{57}$. Les additions et les produits en entier signé de 128 bits sont donc exacts. La table de Pascal en entier non signé de 64 bits va jusqu'à 39. Les zéros sont décidés avant la racine.

Pour les produits de nombres normaux on emploie $\gamma_n=nu/(1-nu)$. Les factorielles intervenant dans les $\delta$ ont des arguments au plus 25. Une valeur de $\delta$ utilise au plus $4\cdot25+3$ facteurs d'arrondi, en comptant les factorielles réutilisées à chaque occurrence. Même en doublant le compte pour les inverses, puis en incluant la racine, la conversion de la somme entière et le produit, l'erreur relative d'un $6j$ non nul est inférieure à $10^{-12}$. Tous ces intermédiaires restent normaux. Le programme contrôle en outre que chaque valeur non nulle calculée a un module entre $10^{-11}$ et 2. Un produit de 24 symboles reste ainsi entre $10^{-264}$ et $2^{24}$ en module, hors erreur d'arrondi élémentaire.

**Somme signée de (6).** Avant le facteur de dimension, noter $A$ la somme exacte et $B$ la somme des modules des contributions. Les parties positive et négative de chaque profil de faces sont additionnées séparément. Le code vérifie moins de $2^{20}$ contributions dans un profil et moins de 200 000 profils par état. Sur chaque chemin de calcul linéaire, le produit des 24 symboles coûte au plus $24\cdot10^{-12}$ au premier ordre. Les produits et additions, y compris les douze $F_k$ et les deux combinaisons de signes, coûtent au plus $\gamma_{2^{20}+200000+100}$. En développant les additions signées terme à terme, la somme des deux erreurs et leur produit restent inférieurs à $10^{-9}$ fois $B$. La même estimation s'applique à la somme calculée des modules.

Pour inclure les sous-flux, chaque opération sous-normale peut en plus coûter $2^{-1074}$ en erreur absolue. Une erreur sur le monôme en $F$ s'amplifie d'au plus $16^{12}$ et se multiplie par des poids de module au plus $2^{24}$ par terme. Moins de $2^{20}\cdot200000$ termes sont concernés. Même en comptant 100 opérations par terme et en majorant tous ces facteurs à la fois, l'erreur absolue supplémentaire est inférieure à $10^{-240}$. Les majorations symétriques excluent tout débordement, y compris après mise au carré et multiplication par les dimensions, qui coûtent au plus $24\cdot17^{36}$. On peut donc retrancher avec marge à $|\widehat A|$ la quantité $10^{-8}\widehat B+10^{-200}$ et ramener à zéro tout résultat négatif. Les arrondis de cette soustraction et du calcul de sa marge sont absorbés par le facteur de sécurité.

**Carrés et agrégation.** Le facteur de dimension est utilisé directement au carré, sans racine. Il est multiplié par la taille de l'orbite et le carré du module minoré. La somme non négative dans chaque profil de liens porte sur moins de $2^{26}$ orbites, condition vérifiée. Le coût relatif des produits et additions est au plus $\gamma_{2^{26}+50}<8\cdot10^{-9}$ pour les valeurs normales. Les éventuels sous-flux dans ces opérations coûtent moins de $10^{-300}$ au total, les produits étant évalués dans l'ordre facteur de dimension, premier module, second module. Les sommes de taille au plus $10^{-250}$ sont remplacées par zéro. Pour les autres, la multiplication par $1-2\cdot10^{-8}$ avant sortie couvre ces erreurs et la conversion décimale. Les coefficients issus de `.carres` sont alors des minorants non négatifs.

## 6. Calcul en entiers et reproduction

Dans `c3.py` l'unité de calcul est $1/Q$ avec $Q=10^{54}$. Les coefficients lus dans `.carres` sont arrondis par défaut. Les $c_n$ sont encadrés par récurrence sur leurs termes positifs, par division entière vers le bas ou vers le haut. Après le terme $j=48$ le rapport des termes successifs est inférieur à $1/2$ pour $\beta\le4$, donc on peut ajouter le dernier terme à la somme supérieure. Les coefficients $F_k$ restent des rationnels dyadiques exacts dans (4). La somme $H$ de (7) est en unités de $Q^{-25}$ et les majorants de (4) en unités de $Q^{-12}$. Les résultats décimaux sont tronqués par défaut à 32 chiffres après la virgule.

La première production utilise les intervalles de `mpmath` pour le logarithme et l'exponentielle de (7). Un deuxième calcul, `entiers.py`, remplace ces deux opérations par des séries sur les entiers. Pour $x=a/m$ ou $b/m$ et $a>0$, la grille assure $|t|=|(x-1)/(x+1)|\le1/5$. Les 65 premiers termes de $2\sum_{j\ge0}t^{2j+1}/(2j+1)$ donnent $\log x$ à un reste absolu inférieur à $10^{-90}$. On retranche cette réserve en plus des arrondis par défaut. Pour l'exponentielle, le polynôme de Taylor d'ordre impair 145 est partout une borne inférieure par le signe du reste intégral, et les termes sont encadrés séparément. Les 4 000 extrémités, en comptant les deux torsions, ont été confirmées à partir des mêmes `.carres`. Cette vérification ne refait pas indépendamment la partie C++.

Les trois productions emploient $K=7$. Les colonnes de la table sont des minorants normalisés au point $\beta=2,4$, arrondis par défaut.

| Énergie maximale | Domaine | Cellules | États | Orbites | $\mu_0$ | $\mu_1$ |
|---|---|---:|---:|---:|---:|---:|
| 20 | $[0,3]$ | 600 | 5 689 684 | 239 244 | 2,12410089 | 2,12028379 |
| 22 | $[2,3{,}2]$ | 240 | 24 188 296 | 1 012 583 | 2,12416173 | 2,12034283 |
| 24 | $[2{,}4,3{,}2]$ | 160 | 97 667 462 | 4 079 596 | 2,12417525 | 2,12035597 |

Dans une copie de ce dossier, avec Bash, g++ et Python muni de mpmath, les commandes suivantes régénèrent les carrés à partir des essais figés et contrôlent les fichiers JSON par le calcul entier.

```sh
bash rejouer.sh 20 7 0 3 0.005
bash rejouer.sh 22 7 2 3.2 0.005
bash rejouer.sh 24 7 2.4 3.2 0.005
```

Les journaux `c3_E*_K7.sortie.txt` donnent les empreintes des programmes et sorties de production. Les journaux `entiers_*.sortie.txt` identifient les contrôles par séries. Les sondes de réglage `sonde.py` et le bilan de sensibilité `bilan.py` sont exclus du certificat.

## 7. Extension C4 · Quinze modes excités sur la section $4\times4$

Cette extension emploie la même interpolation et les mêmes notations pour $W_\nu,D$. Il y a maintenant 16 faces et 32 liens physiques. Les essais sont choisis par cellule. En plus de $F$, fixer le polynôme $B=\sum_{j=0}^K T_j F_j\chi_j$ avec $0\le T_j\le64$. Ces nombres sont les dyadiques du fichier d'essais. $B$ peut approcher $\chi_1 F$ sans qu'aucune précision d'approximation soit requise.

Écrire $G=\prod_q F(\epsilon_q U_q)$, $G_p=B(\epsilon_p U_p)\prod_{q\ne p}F(\epsilon_q U_q)$. Pour $m\in(\mathbb Z/4)^2$ définir

$$
 Y_0=G,\qquad
 Y_m=\frac14\sum_p i^{m\cdot p}G_p\quad(m\ne0).
 \tag{8}
$$

Le mode zéro de (8) est **le produit initial**. On prend comme essais les 16 vecteurs $W_\nu^{-1/2}Y_m$. On peut complexifier l'espace, ce qui conserve les multiplicités des valeurs propres. Chaque vecteur est neutre.

### 7.1. Diagonalité et min-max

Avec $D_\mathcal E$ la restriction diagonale de $D$ à l'ensemble des états d'énergie retenue, prolongée par zéro, on a $0\le D_\mathcal E\le D$. Les matrices

$$
 H_{mm'}=\langle Y_m,D_\mathcal E Y_{m'}\rangle,\qquad
 N_{mm'}=\langle Y_m,W_\nu^{-1}Y_{m'}\rangle
$$

sont diagonales. Pour $N$ cela suit de (3), car les intégrales avec une ou deux insertions ne dépendent que de la coïncidence éventuelle des faces. Pour $H$, la preuve porte sur la somme complète avant minoration numérique. L'ensemble des états retenus est une réunion d'orbites de translations. Dans (6), un déplacement de la torsion d'une face à l'autre produit un signe fixé par les parités des liens de l'état. Il est identique pour $G$ et **toutes** les insertions $G_p$, qui se distinguent seulement par le facteur $T_{k_p}$ dans chaque terme. Les signes éventuels venant de la base de réseaux sont eux aussi communs. Par translation $t$, l'amplitude du mode $m$ acquiert ainsi, outre le signe commun, la phase $i^{\pm m\cdot t}$. Les produits croisés entre modes distincts s'annulent dans la somme translatée par orthogonalité des caractères du groupe fini. Le demi-tour prend le mode $m$ en $-m$ à une phase près, ce qui conserve chaque carré de module, les $F_j,T_j$ étant réels. Le facteur d'orbite est $32/|\mathrm{Stab}|$.

On peut aussi compenser chaque translation par des changements de signe des liens qui ramènent la face tordue à l'origine. Il suffit de changer les signes des liens coupés par un chemin dual entre les deux faces concernées. L'opérateur unitaire obtenu préserve le poids spatial et permute les plaquettes signées. Il commute à la restriction électrique, car les signes des liens sont diagonaux dans la base des réseaux et la translation conserve les coupures employées. Chaque vecteur de (8) est donc propre pour ces opérateurs, et deux modes distincts ont des phases distinctes pour au moins une translation.

Si les 16 numérateurs sont strictement positifs, les essais sont non nuls et indépendants. Par min-max les 16 valeurs $H_{mm}/N_{mm}$, **une fois triées en ordre décroissant**, minorent rang par rang les 16 premières valeurs propres du transfert neutre. Cela reste vrai en abaissant séparément chaque numérateur et en majorant chaque dénominateur. Pour minorer les 15 premières valeurs excitées, on enlève le plus grand des 16 minorants après tri. Il n'est pas nécessaire d'identifier le mode fondamental.

### 7.2. Dénominateurs

Pour chaque $n$, poser $A_n,B_n,C_n$ égaux aux coefficients de caractères divisés par $n+1$ de $F^2e^{-\beta x}$, $FBe^{-\beta x}$ et $B^2e^{-\beta x}$ respectivement. Par (3),

$$
 N_{00}=\sum_n(-1)^{\nu n}A_n^{16},\qquad
 N_{mm}=\sum_n(-1)^{\nu n}
 \big[A_n^{15} C_n-A_n^{14} B_n^2\big]\quad(m\ne0).
 \tag{9}
$$

La somme des phases d'un mode non nul est zéro. Dans sa norme, les paires de faces égales ont un poids total 1, les distinctes un poids total $-1$. Cela explique la différence dans (9). Pour chacun des trois produits on calcule les coefficients comme en (4) et la borne de somme absolue de queue comme en (5), en remplaçant $F(\mathrm{Id})^2$ par la valeur à l'identité du produit considéré. Si ces trois bornes sont $a_*,b_*,c_*$, les restes de (9) sont majorés respectivement par $a_*^{16}$ et $a_*^{15}c_*+a_*^{14}b_*^2$. Toutes les opérations sur les intervalles des $A_n,B_n,C_n$ sont effectuées en entiers, y compris les quatre produits d'extrémités pour multiplier deux intervalles signés.

### 7.3. Amplitudes, erreurs et interpolation

Dans `transfert44.cpp`, chaque affectation de faces contribue une quantité réelle $y$ à l'amplitude du produit, de signe éventuellement inversé pour la torsion. Elle contribue $y T_{k_p}$ à celle de $G_p$. Les parties réelles et imaginaires des sommes de (8) utilisent seulement des additions et des soustractions. Le carré de module du mode non nul est divisé par 16.

Les $6j$ sont ceux du § 5 avec le contrôle renforcé $10^{-8}\le |6j|<2$ pour les symboles non nuls calculés. Le produit des 32 facteurs reste donc normal avant multiplication par les $F_j$. Pour chaque état, le programme vérifie qu'il additionne moins de $2^{22}$ affectations. Le compteur ne peut pas déborder avant cette vérification, car les contraintes sur un arbre couvrant des faces laissent au plus $(K+1)\prod_\ell(n_\ell+1)\le9\cdot2^{20}$ affectations à énergie au plus 20. Si $S=\sum|y|$ avant torsion, l'erreur relative cumulée sur les termes et l'erreur absolue d'accumulation rapportée à $S$ sont ensemble bornées par $10^{-9}$, en utilisant $32\cdot10^{-12}$ et $\gamma_{2^{22}+100}$ comme au § 5. Les sous-flux éventuels dans les monômes de 16 coefficients s'amplifient d'au plus $16^{16}$, avec moins de $2^{22}$ contributions. On peut retrancher $e=10^{-8}\widehat S+10^{-190}$ au module du produit et $1024e$ au module de chacune des deux composantes non normalisées d'un mode, puisque $16\max T_j\le1024$. Ramener les différences négatives à zéro avant élévation au carré.

Les sommes positives regroupées par profils de liens ont la même réserve de $2\cdot10^{-8}$ qu'en C3. Même quand les carrés sont formés avant le facteur de dimension, un sous-flux à ce stade est négligeable. En effet, $\sum_v x_v\le\sum_\ell n_\ell\le20$ et $n+1\le 2^n$, donc le facteur de dimension et d'orbite vaut au plus $2^{45}$. L'erreur absolue supplémentaire sur moins de $2^{26}$ orbites est inférieure à $10^{-300}$. Le programme met encore à zéro les sommes de taille au plus $10^{-250}$.

Appliquer (7) à chaque mode séparément. La log-convexité de (9) s'obtient directement par $\int |Y_m|^2/W_\nu$ malgré les signes dans le développement. Le numérateur entier est maintenant en unités de $Q^{-33}$, le dénominateur en unités de $Q^{-16}$. La normalisation ponctuelle divise la valeur brute par $c_0^{48}$. Le calcul aux extrémités utilise directement les séries de `entiers.py`.

Les tableaux `mu44_raw_a` et `mu44_raw_b` contiennent les deux torsions dans l'ordre 0,1. Chaque sous-tableau contient les 16 modes **dans le même ordre aux deux bords**, $4m_1+m_2=0,\ldots,15$. Interpoler les logarithmes à mode fixé, retrancher le décalage affine de normalisation éventuel et prendre le minimum de la droite sur la sous-cellule. Trier seulement ensuite et supprimer le premier rang. Les lignes ponctuelles `mu44` donnent les 16 valeurs normalisées associées au point considéré.

### 7.4. Variante à 17 vecteurs, bloc de moment nul

La variante `c4b` ajoute $Y_*=\frac14\sum_p G_p$ au produit $Y_0$. Le raisonnement de translation isole maintenant un bloc réel symétrique de taille deux et 15 blocs scalaires. Les matrices $H,N$ de cette sous-section sont uniquement celles du bloc de moment nul, dans l'ordre $0,*$. Les deux nouvelles entrées du dénominateur sont

$$
 N_{0*}=4\sum_n(-1)^{\nu n} A_n^{15}B_n,\qquad
 N_{**}=\sum_n(-1)^{\nu n}(A_n^{15}C_n+15 A_n^{14}B_n^2).
$$

Les queues de ces sommes sont en module au plus $4a_*^{15}b_*$ et $a_*^{15}c_*+15a_*^{14}b_*^2$. Au numérateur, `bloc44.cpp` encadre les sommes de carrés pour $Y_0$, $Y_*$ et $Y_0+Y_*$. Les erreurs d'amplitude à retrancher ou ajouter sont respectivement $e,256e,257e$ avec le même $e$ qu'au § 7.3. Les bornes supérieures des sommes positives sont augmentées par le facteur $1+2\cdot 10^{-8}$, ou remplacées par $10^{-248}$ si le calcul donne au plus $10^{-250}$. Les conversions des bornes hautes en unités $1/Q$ se font par excès. La polarisation donne un intervalle sur $2H_{0*}$ en soustrayant les deux premières sommes de la troisième.

Pour deux matrices définies positives $H,N$ d'ordre deux, écrire $S=H_{00}N_{**}+H_{**}N_{00}-2H_{0*}N_{0*}$. La plus petite valeur propre du couple vaut

$$
 \lambda_-(H,N)=\frac{2\det H}{S+\sqrt{S^2-4\det H\det N}}.
$$

Le programme contrôle la positivité des diagonales et des deux déterminants par défaut. Il emploie une borne supérieure de $S$ et des bornes inférieures de $4\det H$ et $\det N$. La racine carrée de l'entier obtenu dans le discriminant majoré est majorée par sa racine entière plus un. Le facteur d'échelle du quotient reste $Q^{-17}$. Indépendamment, la plus grande valeur propre du couple est au moins $H_{00}/N_{00}$, déjà traité au § 7.3.

Pour une cellule $[a,b]$ avec $a>0$, seul le petit mode de ce bloc nécessite un nouvel argument d'interpolation. La matrice $H$ est une somme de matrices positives fixes multipliées par les produits électriques. La fonction $c_n/c_0$ est croissante, car elle est le produit des $c_{j+1}/c_j$ pour $0\le j<n$, chacun croissant par la convexité logarithmique du § 4. La tangente à $\log c_0$ donne donc, dans l'ordre des matrices,

$$
 H(\beta)\ \succeq\
 \exp\big[32(c_1(a)/c_0(a))(\beta-a)\big]\,H(a).
$$

Pour tout vecteur non nul $v$ du bloc, $\log(v^*N(\beta)v)$ est convexe par Hölder. Par conséquent le logarithme du quotient de Rayleigh est minoré par la corde dont les valeurs aux deux bords $x=a,b$ sont

$$
 32(c_1(a)/c_0(a))(x-a)+\log \lambda_-(H(a),N(x)).
$$

En effet, on peut d'abord remplacer $\lambda_-$ par le quotient associé à $v$ pour la paire $H(a),N(x)$, appliquer la convexité au dénominateur puis abaisser les deux extrémités. Cette corde indépendante de $v$ minore aussi le logarithme du petit mode du bloc. Le calcul de son exponentielle utilise la série entière du § 6.

La dernière composante de `mu44_raw_a` et `mu44_raw_b` dans la variante `c4b` est ce minorant supplémentaire. On conserve les 16 composantes précédentes. Après interpolation et normalisation on trie **les 17 bornes ensemble** et on retire la plus grande. Cette variante et celle du § 7.3 portent sur les mêmes valeurs propres, on peut les combiner par maximum au rang considéré, jamais par concaténation.

### 7.5. Reproduction de C4

Dans une copie du dossier, les commandes suivantes prennent les dyadiques déjà choisis, recompilent et produisent les nouvelles bornes et leurs empreintes dans un sous-dossier. Le dernier argument est le fichier d'essais figé. L'omettre demande une nouvelle sélection par SciPy. Les fichiers intermédiaires `.carres` se régénèrent et ne sont pas requis en entrée.

```sh
bash production44.sh 16 6 2 3.2 0.01 controle c4_E16_K6.essais
bash production44.sh 18 6 2.4 3.2 0.01 controle c4_E18_K6.essais
bash production17.sh 18 6 2.4 3.2 0.01 controle c4b_E18_K6.essais
```

| Variante | Énergie maximale | Cellules | États | Orbites | Nombre de rangs excités |
|---|---:|---:|---:|---:|---:|
| `c4_E16_K6` | 16 | 120 | 423 555 | 13 834 | 15 |
| `c4_E18_K6` | 18 | 80 | 2 303 171 | 72 888 | 15 |
| `c4b_E18_K6` | 18 | 80 | 2 303 171 | 72 888 | 16 |

Les deux dernières productions ont les mêmes coefficients d'essai. Pour $\beta=2{,}6$, la variante à 17 vecteurs donne au petit mode uniforme un minorant ponctuel normalisé de 0,16903653 pour $\nu=0$ et de 0,16766568 pour $\nu=1$. Les comparaisons de réglage et de symétrie de `sonde44.sortie.txt` et `bilan44.py` ne sont pas requises pour le certificat.
