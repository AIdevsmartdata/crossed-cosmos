"""C3, minoration sur chaque cellule et aux points de la demi-grille.
Voir production.sh pour les commandes, les arguments sont décimaux.
"""
import json, sys, time
from decimal import Decimal
from functools import lru_cache
from fractions import Fraction
from math import factorial
from pathlib import Path
from mpmath import iv

iv.dps=55
Q=10**54

def grid(a,b,h):
    a,b,h=map(Decimal,(a,b,h))
    assert 0<=a<b<=4 and h>0 and (b-a)%h==0 and 1<=int((b-a)/h)<5000
    return [a+h*j/2 for j in range(2*int((b-a)/h)+1)]

def trials(points,K):
    """Le choix des coefficients ne requiert aucune garantie de précision.
    Les nombres effectivement passés à profils sont les coefficients de F.
    """
    import numpy as np
    from scipy.special import iv as bess
    print(len(points))
    for point in points:
        b=float(point)
        if b==0:
            f=[1.]+[0.]*K
        else:
            c=bess(np.arange(1,2*K+2),b)/bess(1,b)
            w=c*np.arange(1,2*K+2)*(-1.)**np.arange(2*K+1)
            G=np.array([[sum(w[abs(i-j):i+j+1:2]) for i in range(K+1)]
                         for j in range(K+1)])
            cc=2*c[1]**5
            m=np.interp(b,[0.,1.4,1.8,2.,2.2,2.4,2.6,2.8,3.,3.2,4.],
                          [1.,1.04,1.1,1.13,1.17,1.21,1.25,1.29,1.33,1.36,1.4])
            v=np.zeros(K+1);v[:3]=[1.,cc*m,.30*cc**2]
            f=np.linalg.solve(G,v)
            f=np.maximum(0.,f/f[0])
        print(*(float(x).hex() for x in f))

def ceildiv(x,y):return -((-x)//y)

@lru_cache(maxsize=32)
def bessel(point):
    """Q c_n, c_n=2 I_{n+1}/beta. Série à termes positifs.
    r=beta/2, t_{n,j}=r^(n+2j)/(j!(n+j+1)!).
    Après j=48, le rapport est inférieur à 1/2.
    """
    r=Fraction(point)/2
    a,b=r.numerator,r.denominator
    aa,bb=a*a,b*b
    lo=[];hi=[]
    x=y=Q
    for n in range(52):
        if n:
            x=x*a//(b*(n+1));y=ceildiv(y*a,b*(n+1))
        l=x;u=y;t=x;v=y
        for j in range(1,49):
            den=bb*j*(j+n+1)
            t=t*aa//den;v=ceildiv(v*aa,den)
            l+=t;u+=v
        lo.append(l); hi.append(u+v)
    return lo,hi

def numerator_hints(rows,values,point):
    """Jensen pour H, les poids normalisés sont proportionnels à
    h_s prod c_n^-(m), h_s arrondi vers le bas. H, E moyen, et pente
    moyenne après extraction de beta^E, en nombres entiers.
    """
    c,d=bessel(point)
    slopes=[(Q*c[i+1]//d[i],ceildiv(Q*d[i+1],c[i])) if c[i] else (0,0)
            for i in range(len(c)-1)]
    H=E=L=U=0
    for row,h in zip(rows,values,strict=True):
        if not h:continue
        w=h;e=l=u=0
        for n,k in row:
            w*=c[n]**k
            e+=k*n
            l+=k*slopes[n][0];u+=k*slopes[n][1]
        H+=w;E+=w*e;L+=w*l;U+=w*u
    assert H>0 and U>=L>=0
    return H,E,L,U

def square(F):
    """Coefficients de caractères F² et dénominateur commun exact."""
    ds=[x.as_integer_ratio() for x in F]
    den=max(b for _,b in ds)
    a=[x*(den//d) for x,d in ds]
    g=[0]*(2*len(a)-1)
    for i,x in enumerate(a):
        for j,y in enumerate(a):
            p=x*y
            for k in range(abs(i-j),i+j+1,2):g[k]+=p
    return g,den*den

def denominator_upper(g,den,point):
    """N_nu = somme (-1)^(nu*n) q_n^12,
    q_n = int F² exp(-beta tr/2) chi_n/(n+1).
    En sortie, majorants multipliés par Q^12.
    """
    c,d=bessel(point)
    P=[0]*54;R=[0]*54
    for j in range(52):
        x,y=(-d[j],-c[j]) if j%2 else (c[j],d[j])
        P[j]=P[j-2]+(j+1)*x;R[j]=R[j-2]+(j+1)*y
    # n>=32 implique k>=32-2K dans e^{-beta tr/2}.
    # c_k <= 2 * 2^k/(k+1)! (k>=16, beta<=4).
    cut=32;start=cut-(len(g)-1)
    assert start>=16
    tail=ceildiv(Q*4*2**start*sum(x*(i+1) for i,x in enumerate(g)),
                 den*factorial(start))
    A=B=tail**12
    for n in range(cut):
        l=u=0
        for i,x in enumerate(g):
            t=abs(n-i)-2
            l+=x*(P[n+i]-R[t]);u+=x*(R[n+i]-P[t])
        assert l<=u
        bound=ceildiv(max(abs(l),abs(u)),den*(n+1))**12
        lower=(max(l,-u,0)//(den*(n+1)))**12
        A+=bound
        B+= -lower if n%2 else bound
    assert A>=B>0
    return A,B

def exact_lower(x,y):
    # 32 chiffres après la virgule, sans conversion flottante.
    assert x>0 and y>0
    a,b=divmod(x*10**32//y,10**32)
    return str(a)+'.'+str(b).zfill(32)

def exp_correction(a,m,r):
    """Minorant de Q*exp(E/H log(a/m) + R/H (a-m))."""
    H,E,L,U=r
    if a==0 or a==m:
        # Pour a=0, on traite séparément H(0) sur la cellule entière.
        assert a==m
        return Q
    if m==0:
        assert E==0
        return Q
    x=iv.mpf(str(a));t=iv.mpf(str(m))
    slope=U if a<m else L
    z=(iv.log(x/t)*E+(x-t)*slope/Q)/H
    return int((iv.exp(z)*Q).a)

def read_rows(file,K,m):
    """Écrêtage au pas 1/Q par défaut des coefficients de profils.cpp."""
    with open(file) as h:
        E,k,n,r=map(int,h.readline().split())
        assert k==K and n==m
        rows=[]; W=[[[],[]] for _ in range(m)]
        for line in h:
            parts=line.split()
            indices=list(map(int,parts[:2*K+1]))
            assert sum(indices)==24 and min(indices)>=0
            assert sum(i*x for i,x in enumerate(indices))<=E
            rows.append([(i,x) for i,x in enumerate(indices) if x])
            assert len(parts)==2*K+1+2*m
            for t in range(2):
                for j in range(m):
                    a,b=Decimal(parts[2*K+1+t*m+j]).as_integer_ratio()
                    assert a>=0
                    W[j][t].append(a*Q//b)
        assert len(rows)==len({tuple(p) for p in rows})==r
    return rows,W

def bounds(points,K,trial_file,h_file,name):
    with open(trial_file) as f:
        assert int(f.readline())==len(points)
        v=[list(map(float.fromhex,row.split())) for row in f]
        assert len(v)==len(points) and all(len(z)==K+1 for z in v)
        assert all(0<=x<=16 for z in v for x in z)
    rows,W=read_rows(h_file,K,len(points))
    # H en unités Q^-25, N en unités Q^-12.
    singles=[];intervals=[]
    for j,m in enumerate(points):
        g,den=square(v[j])
        R=[numerator_hints(rows,w,m) for w in W[j]]
        N=denominator_upper(g,den,m)
        c0max=bessel(m)[1][0]
        lam=[exact_lower(r[0]*Q**23,n*c0max**36) for r,n in zip(R,N)]
        singles.append(dict(beta=str(m),mu34=lam))
        if (m*10)%1==0:
            print('point',str(m),*lam,flush=True)
        if j%2==0:continue
        a,b=points[j-1],points[j+1]
        if a==0:
            # La partie du numérateur associée à l'état vide suffit.
            g,den=square(v[0])
            R=[numerator_hints(rows,w,points[0]) for w in W[0]]
            m=points[0]
        def edge(x):
            N=denominator_upper(g,den,x)
            return [exact_lower(r[0]*exp_correction(x,m,r),n*Q**14)
                    for r,n in zip(R,N)]
        intervals.append(dict(a=str(a),b=str(b),mu34_raw_a=edge(a),mu34_raw_b=edge(b)))
    for suffix,data in [('points',singles),('cellules',intervals)]:
        path=Path(name+'_'+suffix+'.json')
        path.write_text(json.dumps(data,indent=1)+'\n')

if __name__=='__main__':
    mode,start,end,h,k,*args=sys.argv[1:]
    points=grid(start,end,h)
    K=int(k);assert 2<=K<=8
    if mode=='essais':
        trials(points,K)
    else:
        assert mode=='bornes' and len(args)==3
        t=time.time()
        bounds(points,K,*args)
        print('bornes sur',len(points)//2,'cellules en',round(time.time()-t,2),'s')
