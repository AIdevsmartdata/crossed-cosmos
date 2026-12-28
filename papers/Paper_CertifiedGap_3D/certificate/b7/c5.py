"""C5 : conclusion. alpha = 4 log W(3,4,4) - 3 log W(4,4,4) et phi = w010/W sur 3x4x4, n = 2, a partir de
C2b (section 2x4 : encadrements de Tr T_nu^2,3,4, eux-memes appuyes sur C1, section 2x2), C3 (section 3x4 : minorants), C4 (section 4x4 : etats excites).
Combinaisons en arithmetique d'intervalles (mpmath). Lemmes 1 et 2 du rapport.   usage : c5.py beta fichier_34 fichier_44|- [nombre d'etats excites utilises]"""
import sys, json, numpy as np
from mpmath import iv, mpf
iv.dps=30; I=lambda x: iv.mpf(float(x)); beta=sys.argv[1]; d='/root/physique/verifications/eventail/B7_spectres/'; haut=lambda x:iv.mpf(x).b; bas=lambda x:iv.mpf(x).a
import os, glob
som=lambda l,t:sum((x**t for x in l),iv.mpf(0)); B={0:{},1:{}}     # B[nu][k] = [minorant, majorant] de Tr T_nu^k sur la section 2x4, le meilleur des voies disponibles
def mets(n,k,lo,hi):
    a=B[n].setdefault(k,[mpf(0),mpf('inf')]); a[0]=max(a[0],bas(lo)) if lo is not None else a[0]; a[1]=min(a[1],haut(hi)) if hi is not None else a[1]; assert a[0]<=a[1],('incoherence',n,k,a)
c1={q:json.load(open(d+f'C1_b{beta}_22_{q}.json')) for q in ('00','10')}; S=lambda q,nu,b:iv.mpf(repr(c1[q][f'nu{nu}']['T4'][b]))
S2=[(S('00',0,1)+S('00',1,1)+S('10',0,1)+S('10',1,1))/2, (S('00',0,1)+S('00',1,1)-S('10',0,0)-S('10',1,0))/2]     # Tr T_nu^2 (2x4) par Tr T^4 (2x2), symetrie des axes
for n in (0,1): mets(n,'T2',None,S2[n])
if os.path.exists(d+f'C2b_b{beta}_24.json'):          # voie par blocs
    c=json.load(open(d+f'C2b_b{beta}_24.json'))
    for n in (0,1):
        for k in ('T2','T3','T4'): mets(n,k,I(c[f'nu{n}'][k][0]),I(c[f'nu{n}'][k][1]))
        print(f'2x4 nu={n}, blocs : Tr T^4 dans',c[f'nu{n}']['T4'])
fr=sorted(glob.glob(d+f'ritz_b{beta}_24_00_s*.npz'))      # voie Ritz + regle de somme : lambda_i >= mu_i (le meilleur des espaces d'essai, rang par rang), somme lambda^2 <= S2
for n in (0,1):
    if not fr: break
    L_=[np.sort(np.load(f)[f'mu{n}'])[::-1] for f in fr]; k=max(map(len,L_)); mu=np.max([np.pad(x,(0,k-len(x))) for x in L_],axis=0); mu=[I(x) for x in mu]
    de=iv.mpf(haut(S2[n]-som(mu,2))); assert de.b>=0,'incoherence S2'; a=mu[0]**2+de; mets(n,'T4',som(mu,4),a**2+som(mu[1:],4)); mets(n,'T3',som(mu,3),a*iv.sqrt(a)+som(mu[1:],3)); mets(n,'T2',som(mu,2),None)
    print(f'2x4 nu={n}, Ritz ({len(fr)} espaces) : l0 >= {float(mu[0].a):.6f}, Tr T^2 <= {float(haut(S2[n])):.6f}, non resolu {float(de.b):.5f}, Tr T^4 <= {float(haut(a**2+som(mu[1:],4))):.6f}')
T=lambda n,k,b:iv.mpf(B[n][k][b])
W2=(T(0,'T4',1)+T(1,'T4',1))/2; w010_2=(T(0,'T4',1)-T(1,'T4',0))/2; w3=(T(0,'T3',1)-T(1,'T3',0))/2; w2=(T(0,'T2',1)-T(1,'T2',0))/2
assert bas(T(0,'T2',0))>haut(T(1,'T2',1)),'identification de T_0'       # l'etiquette 0 est la torsion nulle : Tr T_0^2 > Tr T_1^2
for x in (w010_2,w3,w2): assert haut(x)>0
H2=(2*w2)**2/2; H3=(2*w3)**2/2                          # inegalite (8) du texte 1bis : w100(2,4,4) <= K_2(w100(2,2,4)), w100(3,4,4) <= K_2(w100(3,2,4))
z34=np.load(d+sys.argv[2]); l=[I(max(z34['mu0'])),I(max(z34['mu1']))]; W3=(l[0]**4+l[1]**4)/2; phi=(2*w010_2)*iv.sqrt(2*w010_2)/2/W3     # (8) : w010(3,4,4) <= K_{3/2}(w010(2,4,4))
U=iv.mpf(haut(W2+H2)); L=iv.mpf(bas(W3-H3))
print(f'W(2,4,4) dans [{float(bas((T(0,"T4",0)+T(1,"T4",0))/2)):.6f}, {float(haut(W2)):.6f}]  w100(2,4,4) <= {float(haut(H2)):.5f}  W(3,4,4) >= {float(bas(W3)):.6f}  w100(3,4,4) <= {float(haut(H3)):.5f}  1.5 log U - log L = {float(haut(1.5*iv.log(U)-iv.log(L))):.6f}')
print(f'w001/W sur 2x4x4 dans [{float(bas((T(0,"T4",0)-T(1,"T4",1))/2/W2)):.5f}, {float(haut(w010_2/((T(0,"T4",0)+T(1,"T4",0))/2))):.5f}]')
s32=lambda x:(lambda y:y*iv.sqrt(y))(iv.mpf([max(mpf(0),x.a),max(mpf(0),x.b)])); rhos=[]
for n in (0,1):
    m=[iv.mpf(0)]
    if sys.argv[3]!='-': z=np.load(d+sys.argv[3]); m=[I(x)**2 for x in np.sort(z[f'mu{n}'])[::-1][1:]]; m=m[:int(sys.argv[4])] if len(sys.argv)>4 else m
    M2=sum(m,iv.mpf(0)); M3=iv.mpf(haut(sum((s32(x) for x in m[1:]),iv.mpf(0)))); cc=iv.mpf(haut(U-M2+m[0])); h=lambda a:s32(a)+s32(cc-a)+M3
    assert bas((L/U)**2)>haut(cc/2); lo,hi=mpf(haut(cc/2)),mpf(bas(cc)); assert haut(h(iv.mpf(lo)))<=L.a, 'h(c/2) > L'
    if haut(h(iv.mpf(hi)))<=L.a: lo=hi
    else:
        for _ in range(60):
            mid=(lo+hi)/2
            if haut(h(iv.mpf(mid)))<=L.a: lo=mid
            else: hi=mid
    a=iv.mpf(lo); rho=(s32(cc-a)+M3)/s32(a); rhos.append(haut(rho)); print(f'4x4 operateur {n} : etats excites resolus {len(m) if sys.argv[3]!="-" else 0} (somme l^2/l0^2 = {float((M2/a).a):.5f}), l0^2 >= {float(lo):.6f}, poids excite au temps 3 <= {float(haut(rho)):.6f}')
al=haut(4*iv.log(1+iv.mpf(max(rhos)))); ph=haut(phi)
print(f'RESULTAT beta={beta} n=2 : alpha <= {float(al):.6f} (seuil 0.0258)   phi <= {float(ph):.6f} (seuil 0.1)   ',"LE TEST PASSE" if al<mpf('0.0258') and ph<mpf('0.1') else "le test ne passe pas avec ces bornes")
