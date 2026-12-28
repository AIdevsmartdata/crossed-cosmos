# YM55 · Propagation des bornes pour le test à une boîte en dimension 3

Le calcul de `couverture.sortie.txt` est *contrôlé par programme*. Sur tout l'intervalle de 0 à 2,4, ses majorants sont
\[
  \alpha\le 0{,}03671491,\qquad \varphi\le 0{,}02161463.
\]
Leurs hypothèses portent sur les bornes entrantes de C1 à C3 et sur l'arithmétique décrite au § 7. Le théorème 7 de 1bis v4 donne alors un trou d'au moins \(1/24\), sur toute section périodique \(M\times M\) de côté pair \(M\ge16\). Aucun passage à la limite du couplage n'est en jeu.

## 1. Données et commande exacte

À la racine du projet, en bash, la commande suivante reproduit le calcul du relais `102132-45d1`. Les fichiers de ce dossier sont des copies exactes des sorties `final_*.json` des trois travaux identifiés par leurs six premiers chiffres. Le seul fichier écrit à la main est `zero.json`, puisque le noyau est à cette valeur la projection sur les constantes, toutes les traces neutres valent 1 et les flux s'annulent.

~~~sh
I=verifications/YM55/intervalle
B=verifications/YM55/bas
python3 -B -I "$I/propagation.py" "$I/zero.json" "$I/essai_101508.json" \
  "$I"/essai_101621/final_*.json "$I"/essai_101745/final_*.json \
  "$B/c3_E20_K7_cellules.json" "$B/c3_E22_K7_cellules.json" --plaquettes
~~~

| Pièce | Rôle |
|---|---|
| `101745-4b73` | 0,1 à 1,6 au pas 0,1 puis 1,65 à 2 au pas 0,05 |
| `101621-6e4e` | 2 à 2,4 au pas 0,05 |
| `101508-5d0b` | borne plus précise en 2,4 |
| `c3_E20_K7_cellules.json` | minorants variationnels par cellule de longueur 0,005 à partir de 0 |
| `c3_E22_K7_cellules.json` | autres minorants par cellule de même longueur à partir de 2 |

Les encadrements de traces au même point sont intersectés. Pour les minorants de C3 on prend le meilleur des minorants prouvés pour la cellule. La grille comprend 33 nœuds distincts de C2, 32 intervalles entre ces nœuds et 480 sous-intervalles fermés contigus de C3. Les maxima affichés sur un intervalle majorent toutes ses sous-cellules. Le SHA-256 du programme est `4247f70143148964247acc3aca6fd24e0327a6c4370231f36518e15934ed646e`, celui du journal est `55afdb0231215d67afe6aabf0d25b7336758fbdab8d10e39eadb999ecea69ba6`. Le journal inclut les empreintes de chaque entrée. Les autres journaux d'essai ne sont pas utilisés pour ce résultat.

## 2. Les fonctions positives et les changements d'échelle

Les notations de 1bis v4 sont utilisées avec des longueurs entières en pas de réseau. Le poids brut d'une plaquette de signe \(s\) est \(\exp(\beta s\operatorname{tr}U/2)\), le poids normalisé est le poids brut divisé par \(c_0(\beta)\), où
\[
 c_j(\beta)=\sum_{k\ge0}\frac{(\beta/2)^{2k+j}}{k!(k+j+1)!},
 \qquad u_j=c_j/c_0 .
\]
Dans les identités de flux, toutes les partitions ont le même choix de poids par plaquette. On pose
\[
 W_t=W(t,4,4),\qquad H_t=w_{100}(t,4,4),\qquad X_{\pm,t}=W_t\pm H_t.
\]
Avec l'axe de longueur \(t\) comme temps, \(X_{+,t}\) et \(X_{-,t}\) sont les traces de la puissance \(t\) des transferts neutres dans les secteurs \(\nu=0,1\), respectivement. Elles sont aussi les moyennes des quatre \(Z_\kappa\) à \(\kappa_0\) fixé. De même, sur la section \(2\times4\), on écrit \(T_{\nu,k}=\operatorname{Tr}P_{00}T_\nu^k\) pour \(k=2,3,4\). L'entrée `T24` contient leurs six encadrements normalisés, en commençant par \(\nu=0\). La symétrie des axes donne \(W_2=(T_{0,4}+T_{1,4})/2\).

Pour toute somme à coefficients positifs de telles partitions brutes, toute multiplication par l'exponentielle d'une fonction affine de \(\beta\) laisse une transformée de Laplace positive
\[
 F(\beta)=\int e^{\beta t}\,d\mu(t).
\]
Ici la mesure est finie à support compact. Par conséquent \(\log F\) est convexe et \(F^{(2j)}\ge0\). Si les boîtes ont \(V\) plaquettes, alors \((\log F)''\le V^2\), car c'est une variance d'une variable contenue dans un intervalle de longueur \(2V\). Ces arguments s'appliquent aux \(X_{\pm,t}\), aux \(T_{\nu,k}\) et à \(W_t\). On n'attribue pas la convexité au logarithme d'un flux individuel.

Sur chaque intervalle \([a,b]\) entre nœuds de C2, soit \(m(x)\) la moyenne des deux majorants normalisés de \(T_{\nu,4}\) au nœud \(x\). Soit \(\ell\) la fonction affine de valeurs \(\log m(x)+96\log c_0(x)\) en \(x=a,b\). On multiplie chaque partition brute de volume \(V\) en plaquettes par \(\exp(-V\ell/96)\). Dans la suite, sauf mention explicite, les quantités sont à cette échelle. Les flux, les inégalités de puissances et les deux tests restent compatibles par homogénéité des volumes. Par convexité, \(W_2\le1\). Pour passer du poids normalisé à cette échelle on multiplie par \(R^{V/96}\), avec \(R=c_0^{96}e^{-\ell}\). Sur une sous-cellule \([l,r]\),
\[
 R\ge\min_{x\in\{l,r\}}\exp\{96\log c_0(x)-\ell(x)-12(r-l)^2\},
\]
puisque \((\log c_0)''\le1\) par la même variance.

## 3. Encadrements entre les nœuds

Pour un \(T_{\nu,k}\), on utilise la corde des majorants du logarithme, puis le maximum aux deux extrémités de la sous-cellule. Pour minorer \(T_{1,k}\) on peut prolonger au-delà de son extrémité une sécante du logarithme sur l'intervalle précédent ou suivant. L'extrémité proche reçoit un minorant et l'extrémité éloignée un majorant, car son coefficient est négatif. On prend le minimum aux extrémités de la sous-cellule. Une autre minoration vient de la corde des minorants diminuée de \((24k)^2(b-a)^2/8\) dans le logarithme. Enfin, sur la section \(2\times4\), l'essai constant dans \(D^{1/2}W_\nu D^{1/2}\) donne en poids normalisé
\[
 \lambda_0\ge \int W_\nu=\sum_{j\ge0}(-1)^{\nu j}u_j^8
 \ge1-(r/4)^8-2(r^2/24)^8.
\]
La formule du tore et la queue sont justifiées au § 5. On garde le maximum avec zéro avant d'élever à la puissance \(k\) et on utilise le minorant de \(R^{k/4}\).

Les nœuds voisins fournissent un autre encadrement pour les mêmes fonctions. Pour \(2m\) points distincts \(x_i\), le reste de Lagrange vaut
\[
 F(x)-P(x)=\frac{F^{(2m)}(\xi)}{(2m)!}\prod_i(x-x_i).
\]
Sur l'intervalle central d'un groupe de quatre nœuds on a donc \(P\le F\), et sur l'intervalle central de six nœuds \(F\le P\). La conclusion vaut aussi aux extrémités par continuité. Les coefficients de chaque base de Lagrange ont un signe fixe dans l'intervalle ouvert. On choisit, nœud par nœud, la borne d'entrée appropriée à ce signe. Le polynôme résultant est évalué en arithmétique d'intervalles, par Horner en \(x-a\) sur toute la sous-cellule. Le programme utilise si possible les nœuds extérieurs à une ou deux positions successives de part et d'autre. Il prend le meilleur des majorants de \(W_2\) obtenus directement à six nœuds, par les traces séparées ou par la borne 1.

Les fichiers C3 par cellules certifient pour chaque signe un minorant log-affine de la valeur propre principale **brute** sur \(3\times4\). Les champs `mu34_raw_a` et `mu34_raw_b` en sont les valeurs aux deux bords. Si son logarithme est \(g_\nu\), on a donc
\[
 W_3\ge \tfrac12\sum_{\nu=0}^1\min_{x\in\{l,r\}}\exp\{4g_\nu(x)-3\ell(x)/2\}.
\]
Le facteur 4 vient de quatre pas de 36 plaquettes. Le minimum est bien celui d'une exponentielle de fonction affine. Le calcul principal utilise ces données et aucune hypothèse de convexité sur une somme tronquée de Ritz.

Un mode auxiliaire du programme accepte des minorants normalisés ponctuels `mu34`. On obtient alors un minorant de \(W_3\) au point par la demi-somme des puissances quatrièmes. Pour quatre nœuds on complète les données aux nœuds extérieurs par les majorations \(X_{\pm,3}\le X_{\pm,2}^{3/2}\) et les cordes de \(\log X_{\pm,2}\). La minoration de Lagrange ou la perte \(144^2h^2/8\) sur la corde des logarithmes, pour une maille \(h\), s'appliquent alors à la vraie partition. Ce mode peut servir de recoupement.

## 4. Les deux signes et les flux à deux bits

Soient \(A,B,C\) les majorants issus des demi-différences \((T_{0,k}-T_{1,k})/2\) pour \(k=2,3,4\). Ils majorent respectivement
\[
 w_{100}(2,2,4),\qquad w_{100}(3,2,4),\qquad w_{010}(2,4,4)
\]
par permutation des axes. Par le lemme 4 de 1bis, tous les flux ici utilisés sont positifs ou nuls. Sur chaque boîte, un flux à deux bits est majoré par chacun des deux flux à un bit correspondants. En écrivant \(K_v(z)=(2z)^v/2\), les majorants utilisables sont
\[
 H_2\le 2A^2,\qquad
 H_3\le B^2+\min\{B,K_{3/2}(A)\}^2.
\]
En effet, on double le côté de longueur 2 de \((t,2,4)\). La correction à deux bits dans le cas \(t=3\) est majorée par \(w_{010}(3,2,4)\le K_{3/2}(w_{010}(2,2,4))\), puis par symétrie. À un nœud, \(A\) peut être remplacé par le minimum avec `w224`, la demi-somme des deux majorants de trace chargée de puissance 4 sur \(2\times2\). Si une borne \(g\) du flux à deux bits est également fournie, \(A^2+\min(A,g)^2\) convient. Ainsi, par corde de \(\log X_{+,2}\), on peut majorer \(X_{+,2}\) sur tout \([a,b]\) par le plus grand des deux nombres \(1+H_{2,\mathrm{maj}}(x)/m(x)\), pour \(x=a,b\) en poids normalisé.

Sur \((2,4,4)\), \(w_{110}\le\min(w_{010},H_2)\). En allongeant le premier côté par le facteur \(3/2\) et en gardant les deux poids distincts, on trouve, avec \(J=\min(C,H_{2,\mathrm{maj}})\),
\[
 \varphi\le \frac{(C+J)^{3/2}+(C-J)^{3/2}}{2 W_{3,\mathrm{min}}}.
\]
La demi-somme des puissances croît en ses deux arguments de base et d'écart sur \(0\le J\le C\). Pour comparer, on augmente d'abord le premier argument.

Notons \(U_\pm\) les majorants de \(X_{\pm,2}\) et \(L_\pm\) les minorants de \(X_{\pm,3}\). On utilise donc
\[
 U_+=W_{2,\mathrm{maj}}+H_{2,\mathrm{maj}},\quad U_-=W_{2,\mathrm{maj}},\qquad
 L_+=W_{3,\mathrm{min}},\quad L_-=W_{3,\mathrm{min}}-H_{3,\mathrm{maj}},
\]
en prenant aussi pour \(U_+\) le minimum avec la corde précédente. L'option `--flux-parts p` découpe chaque intervalle \([0,H_{t,\mathrm{maj}}]\) en \(p\) parts et réinjecte séparément les extrémités favorables dans les quatre bornes. Elle n'est pas nécessaire ici.

## 5. Quinze états excités sans calcul de réseau de spins

Cette partie correspond à `--plaquettes`. On travaille d'abord avec le poids normalisé. Sur le tore spatial \(4\times4\), soit \(Z_p=s_p\chi_1(U_p)\) et \(Z_S=\prod_{p\in S}Z_p\). Les caractères sont numérotés par le double du spin, \(\chi_1=\operatorname{tr}\). On utilise la formule du tore à deux dimensions
\[
 \int\prod_p f_p(s_pU_p)\,dU
 =\sum_{j\ge0}(-1)^{\nu j}\prod_p\frac{\int f_p\chi_j}{j+1}.
\]
En développant chaque fonction centrale en caractères, l'orthogonalité sur chaque lien impose la même représentation aux faces voisines et apporte \((j+1)^{-1}\) par lien. Les boucles d'indices aux sommets rendent un facteur \(j+1\) par sommet. Sur un tore le nombre de liens moins le nombre de sommets égale le nombre de faces. Les signes de centre contribuent \((-1)^{\nu j}\). Les fonctions utilisées sont des polynômes en caractères multipliés par des exponentielles, avec séries absolument convergentes.

Les produits \(Z_S\) de cardinal \(k=1,2,3\) sont de norme 1 sous Haar, car pour le calcul de cette norme une face vide impose \(j=0\). Avec la constante ils ont des supports électriques disjoints. En effet, la parité sur un lien est la parité du nombre de faces choisies qui le bordent. Deux choix ayant la même parité sur tous les liens coïncident ou sont complémentaires par connexité du graphe dual. Le second cas est exclu par leurs tailles. Ces produits sont invariants de jauge et neutres. Pour \(e\) adjacences intérieures de \(S\), les \(4k-2e\) liens de bord ont l'indice 1 et les \(e\) liens doubles ont l'indice 0 ou 2. Le graphe carré périodique de côté 4 est simple et sans triangle, donc \(e\le k-1\). Sur ce support,
\[
 D\ge d_k=u_1^{4k}\min(1,u_2/u_1^2)^{k-1}.
\]
Ainsi \(D\) domine la projection sur la constante plus \(\sum_{k=1}^3 d_k\sum_{|S|=k}|Z_S\rangle\langle Z_S|\). À \(\beta=0\) on prend le minorant nul pour les états excités.

On teste \(W_\nu^{1/2} D W_\nu^{1/2}\) avec \(W_\nu^{1/2}(z+Y)\), où \(Y=\sum_p c_p Z_p\) et \(\sum c_p=0\). Pour \(j\ge0\), notons \(u_j,a_j,b_j\) les coefficients \(\int f\chi_j/(j+1)\) pour \(f=w,\chi_1w,\chi_1^2 w\) respectivement. La différence des intégrales de \(Z_S Z_i W_\nu\) selon que \(i\in S\) ou \(i\notin S\) vaut
\[
 A_k=\sum_{j\ge0}(-1)^{\nu j}a_j^{k-1}u_j^{15-k}(b_j u_j-a_j^2).
\]
Par conséquent \(\langle Z_S,W_\nu Y\rangle=A_k\sum_{p\in S}c_p\), et \(\langle Y,W_\nu Y\rangle=A_1\sum|c_p|^2\). Les termes croisés avec la constante s'annulent au dénominateur et dans le numérateur minoré par la somme de projections ci-dessus. En effet, \(\langle Z_S,W_\nu 1\rangle\) ne dépend que de \(k\) et \(\sum_{|S|=k}\sum_{p\in S}c_p=0\). Enfin
\[
 \sum_{|S|=k}\Big|\sum_{p\in S}c_p\Big|^2
 =\binom{14}{k-1}\sum_p|c_p|^2
\]
en distinguant termes diagonaux et croisés. Le principe du minimum-maximum sur cet espace de dimension 16 donne pour chacune des quinze premières valeurs propres excitées, dans chacun des deux secteurs, le minorant
\[
 \min\left(\int W_\nu,\; \frac{\sum_{k=1}^3\binom{14}{k-1}d_k A_k^2}{A_1}\right).
\]

Les termes initiaux sont \(a_0=2u_1, b_0=1+3u_2,a_1=b_0/2,b_1=a_0+2u_3\). Par la série positive, \(u_j\le (r/2)^j/(j+1)!\) sur la sous-cellule. Pour \(j\ge2\) les majorants ont un rapport au plus \(1/2\) puisque \(r\le4\). En utilisant \(|a_j|\le2, |b_j|\le4, u_j\le1\), le reste de \(A_k\) à partir de 2 est en valeur absolue au plus \(2^{k+3}(r^2/24)^{15-k}\). On soustrait aussi la valeur absolue du terme de rang 1 au terme de rang 0 et on tronque le minorant à zéro avant élévation au carré. Pour la norme on majore \(A_1\) en ajoutant les deux erreurs. Pour la constante on emploie \(\int W_\nu\ge1-u_1^{16}-2(r^2/24)^{16}\). Le changement d'échelle final multiplie chaque minorant de valeur propre par un minorant de \(R^{1/2}\), car il y a 48 plaquettes par pas sur \(4\times4\).

Un mode auxiliaire accepte aussi des bornes de Ritz ponctuelles `mu44`. Pour \(\beta\ge x\) les coefficients électriques bruts \(c_j\) croissent et le poids spatial brut est minoré par son poids en \(x\) multiplié par \(e^{-16(\beta-x)}\). Les formes isospectrales \(D^{1/2}W_\nu D^{1/2}\) et \(W_\nu^{1/2}D W_\nu^{1/2}\) permettent d'appliquer le minimum-maximum successivement à chaque facteur. Il suffit donc de multiplier le minorant normalisé en \(x\) par le minimum de \(c_0(x)^{48}e^{-16(\beta-x)-\ell(\beta)/2}\) sur la sous-cellule. Cette option ne contribue pas au journal principal.

## 6. Deux traces pour majorer le défaut

Fixons l'un des signes. Pour les valeurs propres \(y_0\ge y_1\ge\cdots\ge0\) à l'échelle du § 2, écrivons \(f(t)=\sum y_i^t\), \(f(2)\le U\), \(f(3)\ge L>0\). Soit \(m_i\) un minorant de \(y_i^2\) pour \(i\ge1\), décroissant et nul au-delà d'un rang fini. Posons
\[
 a=y_0^2,\quad c=U-\sum_{i\ge2}m_i,\quad M=\sum_{i\ge2}m_i^{3/2}.
\]
Alors \(a\ge(L/U)^2\). Par convexité,
\[
 \sum_{i\ge1}y_i^3\le(c-a)^{3/2}+M.
\]
En effet, pour \(e_i=y_i^2-m_i\ge0\), la fonction \((m+e)^{3/2}-m^{3/2}\) augmente avec \(m\) et est convexe en \(e\), nulle à zéro. La somme des accroissements est majorée en plaçant tout le surplus disponible sur \(m_1\). Le passage à une somme infinie suit par monotonie.

Soit \(h(z)=z^{3/2}+(c-z)^{3/2}+M\). On a \(L\le h(a)\). Le programme arrondit \(c,M\) par excès, vérifie \((L/U)^2>c/2\) et cherche \(z\) dans \([c/2,c]\) tel que \(h(z)\le L\). La croissance sur cet intervalle donne \(a\ge z\) et
\[
 \sum_{i\ge1}(y_i/y_0)^3\le\rho=\frac{(c-z)^{3/2}+M}{z^{3/2}}.
\]
Le calcul fait 45 itérations de bissection, chacune soumise à une comparaison dirigée. Seule la validité de l'extrémité retenue importe.

On dispose ainsi de \(\rho_+,\rho_-\). La moyenne des deux quantités \((1+\rho_\pm)y_{0,\pm}^3\) majore \(W_3\). Hölder d'exposants 4 et \(4/3\), puis la minoration de \(W_4\) par la moyenne des \(y_{0,\pm}^4\), donnent
\[
 \alpha=\log(W_3^4/W_4^3)\le
 \log\left(\tfrac12\sum_{\pm}(1+\rho_\pm)^4\right).
\]
Le journal donne aussi le diagnostic \(\tfrac32\log U_+-\log L_-\).

## 7. Contrôles numériques et raccord au théorème

Les décimales d'entrée sont lues exactement. Les opérations sur les bornes utilisent `decimal.Context` avec 48 chiffres significatifs et arrondi vers le bas ou vers le haut selon le sens de l'inégalité. Le logarithme, l'exponentielle et la racine carrée sont supposés correctement arrondis au plus proche et élargis d'un nombre représentable de chaque côté, avec les cas exacts 0 ou 1 traités séparément. La série de \(c_j\) est sommée de 0 à 48 inclus. Le rapport des termes ultérieurs est inférieur à \(1/2\), donc le dernier terme retenu majore la queue. Les bornes imprimées sont arrondies par excès à huit décimales. Une erreur de provenance ou un défaut dans les bornes de C1 à C3 ne seraient pas réparés par ces précautions.

La paire \((0{,}040,0{,}080)\) du tableau 3 de [1bis v4](../../../redaction/texte_1bis_v4/05b_larger.tex) convient à toutes les cellules. Les couples demandés \((0{,}036,0{,}100)\) et \((0{,}030,0{,}120)\) sont aussi admissibles, le second par la ligne à \(0{,}031\). Le théorème 7 se prolonge à \(n=2\) pour Wilson. Les hypothèses (S) et (T) valent sur tous les côtés entiers au moins égaux à 2 d'après le [§ 5](../../../redaction/texte_1bis_v4/03_wilson.tex). Aux étapes 0 à 3 du § 8 les longueurs sont des multiples de \(1/4\) en unités de \(2n=4\) et mesurent au moins 3. À l'étape 4, \(N=in\) avec \(i\ge4\) et \(sN=kn/2\) entier strictement supérieur à \(N\). À partir de \(N=36n\), les temps \(3N/2\) et les doubles suivants sont aussi entiers. Ainsi les longueurs impaires ne posent aucune restriction et l'itération donne le taux \(1/(12n)=1/24\).

## 8. Variante courte au seuil initial et amélioration par Cauchy

Le second programme `resserre.py` reprend les entrées, la normalisation et l'arithmétique par intervalles du premier. Son SHA-256 est `079dc49f69fe74ca2186036dad59fa7901541469ca7528c524e95e60496ced5f`. Dans le calcul suivant on peut se limiter aux cordes, prolongements de sécantes et minorants de courbure du § 3, avec la même minoration analytique du § 5. L'option `--chords` écarte les interpolations polynomiales de C2 et les entrées de C3 sont uniquement les cellules. Le maximum de \(\alpha\) est inférieur à \(\log(1{,}026)\) et celui de \(\varphi\) inférieur à \(0{,}1\). Ainsi le théorème 1 de 1bis suffit pour cette variante.

Le renforcement de C5 est le suivant. Pour chaque signe, une fois \(z,\rho\) du § 6 obtenus, posons
\[
 t=\sum_{i\ge1}(y_i/y_0)^3\le\rho,\qquad
 T=\max\{U/z-1,(3\rho+\rho^2)/2\}.
\]
Par Cauchy,
\[
 t^2\le\left(\sum_{i\ge1}(y_i/y_0)^2\right)\left(\sum_{i\ge1}(y_i/y_0)^4\right)
 \le T\sum_{i\ge1}(y_i/y_0)^4 .
\]
On obtient donc
\[
 \frac{f(3)^4}{f(4)^3}\le\frac{(1+t)^4}{(1+t^2/T)^3}
 \le Q=\frac{(1+\rho)^4}{(1+\rho^2/T)^3}.
\]
La dérivée a le signe de \(4T-6t-2t^2\), positif ou nul par le choix de \(T\). Le cas où \(T\) vaut zéro est immédiat, et le programme utilise toujours une borne strictement positive. On applique Hölder aux deux signes sous la forme \(X_{\pm,3}\le Q_\pm^{1/4} X_{\pm,4}^{3/4}\). Il vient \(\alpha\le\log((Q_++Q_-)/2)\). La variante fait 38 comparaisons de bissection, avec les mêmes garanties qu'au § 6.

Le calcul `102625-25b` donne sur 480 cellules
\[
 \alpha\le0{,}02438941,\qquad \varphi\le0{,}01901323.
\]
Il utilise un seul encadrement de C2 par nœud, sans couplage extérieur à l'intervalle. Les 35 nœuds sont 0, les multiples de 0,05 jusqu'à 0,2, les multiples de 0,1 de 0,3 à 1,6, et les multiples de 0,05 de 1,65 à 2,4. Les deux compléments proviennent de `102310-47d0` et de `102132-595a`. Le journal `minimal24.sortie.txt`, SHA-256 `e029b0881ac28e8fcf2a910a7850d21c92f85610a6e4a514b58b283cd3b58a64`, contient les sommes de contrôle individuelles.

~~~sh
I=verifications/YM55/intervalle
B=verifications/YM55/bas
python3 -I -B "$I/resserre.py" "$I/zero.json" \
  "$I"/essai_101745/final_*.json "$I"/essai_102310/final_*.json \
  "$I"/essai_101621/final_{2.05,2.1,2.15,2.2,2.25}.json \
  "$I"/essai_102132/final_{2.3,2.35,2.4}.json \
  "$B"/c3_E{20,22}_K7_cellules.json --chords --plaquettes
~~~

## 9. Deux autres sources de minorants pour C4

**Modes de translation.** Les cellules de `c4_E16_K6_cellules.json` fournissent des minorants log-affines bruts par mode, comme expliqué dans [la méthode variationnelle](../bas/METHODE.md). Pour chaque mode, si \(g\) est le logarithme du minorant brut, prendre le minimum de \(\exp(g-\ell/2)\) aux deux extrémités de la sous-cellule courante. Trier alors ces minorants par ordre décroissant et écarter le premier rang. En effet, si au moins \(j\) modes distincts ont des quotients certifiés supérieurs à \(t\), le principe du minimum-maximum donne au moins \(j\) valeurs propres supérieures à \(t\). Les rangs restants sont donc des minorants simultanés des états excités. Si plusieurs familles de minorants sont disponibles, le maximum par rang convient. Les modes d'un même fichier doivent être dans le même ordre aux deux bords. Le programme effectue le tri après l'interpolation.

**Produits de sept plaquettes au plus.** L'option `--tree` étend le § 5 à \(1\le k\le7\), conservant la distinction des parités puisque \(2k<16\). Pour un ensemble \(S\), prendre une forêt couvrante à \(t\) arêtes du graphe dual induit. Il y a \(e\) arêtes intérieures au total. Si \(P_{0,J}\) est le produit des projections sur l'indice électrique 0 des liens correspondant à une partie \(J\) de la forêt, alors
\[
 \|P_{0,J}Z_S\|_2^2=4^{-|J|}.
\]
En effet, chaque intégration d'un lien fusionne les contours de deux amas distincts avec un facteur \(1/2\), par l'orthogonalité fondamentale. Pour vérifier que le produit de caractères résiduel est de norme 1, contracter les arêtes de \(J\) dans le graphe dual complet. Le graphe reste connexe. En partant d'une face vide, effacer les amas actifs dans l'ordre d'un parcours en largeur. Chaque amas a une arête vers un parent déjà effacé, utilisée une seule fois dans le contour courant et absente des autres facteurs encore présents. L'intégrale de \(\chi_1^2\) sur ce lien vaut 1. L'argument s'applique même lorsque le contour a des auto-intersections.

Sur chaque lien intérieur de la forêt, le facteur dans \(D^{-1}\) est \(P_0+u_2^{-1}(1-P_0)\). Les observations précédentes donnent les moments de tous les sous-ensembles de projections, donc le produit des moyennes sur la forêt. En majorant chacun des autres facteurs intérieurs par \(1/u_2\), on obtient
\[
 \langle Z_S,D^{-1}Z_S\rangle\le
 u_1^{-4k+2e}u_2^{-e+t}\left(\tfrac14+\tfrac{3}{4u_2}\right)^t .
\]
L'inverse est pris sur le support électrique fini de \(Z_S\), à \(\beta>0\). Cauchy pondéré donne le coefficient inverse comme minorant pour la projection sur \(Z_S\). Le graphe est biparti. En ajoutant des arêtes entre composantes de couleurs compatibles jusqu'à connexité, on a \(e-t+k-1\le\lfloor k^2/4\rfloor\), puisque le graphe complet biparti de tailles \(j,k-j\) a \(j(k-j)\) arêtes. Si une seule couleur est présente, \(e=t=0\) et l'inégalité tient aussi. Avec \(t\le k-1\), un coefficient commun valable est donc
\[
 d_k=u_1^{4k}
 \min\left(1,\frac{4u_2}{(3+u_2)u_1^2}\right)^{k-1}
 \min\left(1,\frac{u_2}{u_1^2}\right)^{\lfloor k^2/4\rfloor-k+1}.
\]
Le reste de l'argument du § 5, y compris les majorants de queue, est inchangé.

## 10. Couverture jusqu'à 2,6 par les seules cordes pour C2

Le calcul `102825-61c7` complète le § 8 avec le même `resserre.py`, les minorants de C3 à énergie 24 et les cellules par modes de C4 à énergie 16. Les sept fichiers de C2 proviennent uniquement de `102132-595a`. On utilise les majorations et minorations de C2 par cordes et par courbure du § 3, avec la contribution de l'état constant à la section \(2\times4\). L'option `--flux-parts 3` du § 4 examine les neuf combinaisons. Dans chacune, si \(U_\pm^{3/2}<L_\pm\) ou \(U_-\le0\), alors cette combinaison est incompatible avec une somme de puissances positive. Le maximum est pris sur toutes les combinaisons conservées. Seuls les modes numériques du § 9 interviennent pour C4 sur cette partie.

~~~sh
I=verifications/YM55/intervalle
B=verifications/YM55/bas
python3 -I -B "$I/resserre.py" "$I"/essai_102132/final_*.json \
  "$B/c3_E24_K7_cellules.json" "$B/c4_E16_K6_cellules.json" \
  --chords --left 2.4 --flux-parts 3
~~~

Le SHA-256 de `minimal26.sortie.txt` est `78bcb54d69420c0bdb56ac66fcb4d413accaea06b3ae14b1003bd818f25a6b8f`. Avec `minimal24.sortie.txt` du § 8, les 39 nœuds distincts suffisent. Aucun nœud de C2 au-delà de 2,6 n'est utilisé.

| Couplages | Cellules | Majorant de \(\alpha\) | Majorant de \(\varphi\) | Raccord 1bis v4 |
|---|---:|---:|---:|---|
| 0 à 2,4 | 480 | 0,02438941 | 0,01901323 | théorème 1 |
| 2,4 à 2,45 | 10 | 0,01837686 | 0,01705967 | théorème 1 |
| 2,45 à 2,5 | 10 | 0,02278094 | 0,02084818 | théorème 1 |
| 2,5 à 2,55 | 10 | 0,02850866 | 0,02547996 | théorème 7 |
| 2,55 à 2,6 | 10 | 0,03639113 | 0,03801653 | théorème 7 |

Un contrôle additionnel `102750-1bdb` emploie les nœuds jusqu'à 3, y compris les quatre nœuds de `102208-62d0`, et les interpolations polynomiales. Il confirme sur 0 à 2,6 les deux majorants 0,03777845 et 0,02850209 avec les seuls modes numériques de C4 à partir de 2 et sans découpage des flux. Le journal correspondant est `complet26.sortie.txt`. Il n'est pas nécessaire pour le tableau.

## 11. Optimisation exacte pour chaque signe séparément

Le programme `optimum.py`, SHA-256 `7653ce6c4068200b4699ca346c15b1691d230bbd42cda126d42a78a21a2a1a22`, remplace le calcul de C5 par le lemme suivant. Les estimations de C1 à C4 restent inchangées.

**Lemme.** Sous les hypothèses du § 6, supposons \(L>U^{3/2}/\sqrt{2}\). Posons
\[
 C=U-\sum_{j\ge2}m_j,\qquad
 h(a)=a^{3/2}+(C-a)^{3/2}+\sum_{j\ge2}m_j^{3/2},\qquad
 g(a)=a^2+(C-a)^2+\sum_{j\ge2}m_j^2 .
\]
Pour tout \(z\in[C/2,C]\) avec \(z\ge m_1\) et \(h(z)\le L\), on a
\[
 \frac{f(3)^4}{f(4)^3}\le \frac{h(z)^4}{g(z)^3}.
\]
Avec le témoin exact \(h(z)=L\) cette borne est atteinte dès que les contraintes sont compatibles.

**Preuve.** Posons \(x_j=U y_j^2/f(2)\), de sorte que \(\sum_j x_j=U\), \(x_j\ge m_j\) pour \(j\ge1\), et \(v=\sum_j x_j^{3/2}\ge L\). Le rapport étudié vaut \(v^4/(\sum_j x_j^2)^3\). Le maximum \(a=x_0\) vérifie \(a\ge (v/U)^2>U/2\), par conséquent \(a>x_1\).

Fixons \(j\ge2\) et posons \(b=x_1\), \(d=x_j\). Tant que \(d>m_j\), diminuons \(d\) en suivant le champ
\[
 (\dot a,\dot b,\dot d)=
 (-(\sqrt b-\sqrt d),\ \sqrt a-\sqrt d,\ -(\sqrt a-\sqrt b)).
\]
La masse et la somme des puissances \(3/2\) sont constantes. La dérivée de la somme des carrés est
\[
 -2(\sqrt a-\sqrt b)(\sqrt a-\sqrt d)(\sqrt b-\sqrt d)\le0.
\]
Le deuxième terme \(b\) augmente et reste au moins égal à toute autre coordonnée distincte de \(a\). Une collision de \(a\) avec \(b\) est impossible, car tant que \(a\) est le maximum, il reste au moins égal à \((v/U)^2\), strictement supérieur à \(U/2\). L'écart \(\sqrt a-\sqrt b\) est donc minoré par une constante strictement positive. Le champ est régulier tant que \(d>0\), et le bord \(m_j\), même nul, est atteint en temps fini par continuité.

Répétons ce transfert pour chaque rang \(j\ge2\). Dans une suite infinie, \(a\) décroît et \(b\) croît vers leurs limites. La masse de la queue restant à traiter est majorée par la queue de la suite initiale, qui tend vers zéro. Le passage à la limite conserve donc les sommes de puissances considérées. Il en résulte une suite de la forme \((a,C-a,m_2,m_3,\ldots)\) avec \(h(a)=v\) et \(g(a)\le\sum_j x_j^2\) pour la suite initiale. Comme \(a\ge C/2\), la croissance de \(h\) donne \(a\ge z\). Pour \(w\in[z,a]\),
\[
 \frac{d}{dw}\log\frac{h(w)^4}{g(w)^3}
 =6(\sqrt w-\sqrt{C-w})\left(\frac1{h(w)}
 -\frac{\sqrt w+\sqrt{C-w}}{g(w)}\right)\le0,
\]
car chaque coordonnée de la suite définissant \(h(w),g(w)\) est au plus \(w\) et donc \(g(w)\le\sqrt w\,h(w)\). Cela démontre la borne. Pour l'égalité, la compatibilité des contraintes assure \(h(C/2)\le U^{3/2}/\sqrt2<L\), puisque le maximum de la suite au centre est \(C/2\). D'autre part \(h(a)\ge L\). À la racine \(z\le a\), on a \(C-z\ge C-a\ge m_1\) et \(z\ge C/2\ge m_1\). La suite correspondante est donc admissible et réalise l'égalité.

Le calcul encadre \(C\) des deux côtés et retient un témoin \(z\) choisi par 38 comparaisons, avec une borne haute pour \(h(z)\) et une borne basse pour \(g(z)\). On reprend la combinaison des signes de Hölder du § 8. L'optimalité du lemme concerne une paire de moments et des minorants de valeurs propres pour un seul signe. Elle ne s'étend ni aux encadrements de C1 à C4 ni au traitement des deux signes ensemble.

Il n'est pas nécessaire de retrier les coordonnées d'indice au moins 2 pendant les transferts. Les minorants y restent attachés à leur rang initial. Dans les trois programmes, les constantes de repli 99 ou 100 appelées en cas d'échec d'une condition de C5 sont des signaux d'échec. Les lignes concernées ne peuvent pas être acceptées. Une valeur de diagnostic calculée à partir d'un tel signal ne doit pas être interprétée comme une borne.

Le journal `optimum27.sortie.txt` de la tâche `102928-7bbc` vérifie, avec les cellules C3 d'énergie 24 et C4 d'énergie 18 à quinze modes excités, les quatre intervalles ci-dessous. La tentative complète jusqu'à 2,7 échoue. Les bornes de chaque ligne sont indépendantes de la réussite des lignes suivantes. Le journal `optimum30.sortie.txt` teste seulement les nœuds, avec quatre parts de flux. Le point 2,65 y passe isolément avec \(\alpha\le0{,}03924632\) et \(\varphi\le0{,}03460192\).

| Couplages | Majorant de \(\alpha\) | Majorant de \(\varphi\) |
|---|---:|---:|
| 2,4 à 2,45 | 0,01534388 | 0,01465995 |
| 2,45 à 2,5 | 0,01950724 | 0,01839775 |
| 2,5 à 2,55 | 0,02495425 | 0,02296048 |
| 2,55 à 2,6 | 0,03210990 | 0,02850209 |

Pour reproduire les lignes retenues, utiliser la commande suivante. La borne droite dans la tentative complète était 2,7. Le calcul utilise les nœuds extérieurs du fait des interpolations de Lagrange.

~~~sh
I=verifications/YM55/intervalle
B=verifications/YM55/bas
python3 -I -B "$I/optimum.py" "$I"/essai_102132/final_*.json \
  "$I"/essai_102208/final_*.json "$B/c3_E24_K7_cellules.json" \
  "$B/c4_E18_K6_cellules.json" --left 2.4 --right 2.6 --flux-parts 3
~~~
