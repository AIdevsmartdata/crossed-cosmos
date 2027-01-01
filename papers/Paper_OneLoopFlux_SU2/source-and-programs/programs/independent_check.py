"""Independent check, written in a separate session of a language model that had only the text of Sections 1 to 3.

The real Hessian of the Wilson action around the uniform flux is built from quaternion products; the gauge directions
are removed by an orthogonal projection (no tree gauge).  Nothing here is a proof.
Part 1  Gamma against the determinants of Section 2 at the finite holonomies 0, 0.7 and 1.9 on 13 boxes
        (differences from holonomy 0);
Part 2  the second derivative at 0 against the formula of Theorem 1 on 8 boxes (finite differences).
Usage: python3 independent_check.py  (needs one_loop.py in the same directory).
"""
import itertools
import os
import sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from one_loop import coefficient


def qm(p,q):
    a,b,c,d=p; e,f,g,h=q
    return np.array([a*e-b*f-c*g-d*h,a*f+b*e+c*h-d*g,a*g-b*h+c*e+d*f,a*h+b*g-c*f+d*e])
I=np.eye(4)
def qexp(t): return np.array([np.cos(t),np.sin(t),0,0])
def build(a,b,T,Th):
    F=Th/(a*b); dims=2+len(T)
    sites=list(itertools.product(range(a+1),range(b+1),*[range(l) for l in T]))
    def step(x,mu):
        y=list(x); y[mu]+=1
        if mu>=2: y[mu]%=T[mu-2]
        return tuple(y)
    interior=lambda x:0<x[0]<a and 0<x[1]<b
    links={}
    for x in sites:
        for mu in range(dims):
            if (mu==0 and x[0]<a and 0<x[1]<b) or (mu==1 and x[1]<b and 0<x[0]<a) or (mu>=2 and interior(x)):
                links[(x,mu)]=len(links)
    A=lambda x,mu: F*x[0] if mu==1 else 0.0
    n=len(links); H=np.zeros((3*n,3*n)); G=np.zeros(3*n); S=0
    plaqs=[]
    for x in sites:
        for mu,nu in itertools.combinations(range(dims),2):
            if mu==0 and x[0]>=a: continue
            if (mu==1 or nu==1) and x[1]>=b: continue
            if mu>=2 and not interior(x): continue
            # plaquettes entirely in the wall are constants
            ls=[(x,mu,1),(step(x,mu),nu,1),(step(x,nu),mu,-1),(x,nu,-1)]
            if not any((l[0],l[1]) in links for l in ls): continue
            plaqs.append(ls)
    for ls in plaqs:
        # factors: list of (quaternion, linkindex or None, sign)
        fac=[]
        for (y,m,s) in ls:
            k=links.get((y,m))
            E=(qexp(s*A(y,m)),None,0)
            Y=(None,k,s)
            if s==1: fac+= ([Y] if k is not None else [])+[E]
            else: fac+= [E]+([Y] if k is not None else [])
        var=[i for i,f in enumerate(fac) if f[1] is not None]
        def prod(ins):
            r=I[0]
            for i,f in enumerate(fac):
                q=f[0] if f[1] is None else ins.get(i,I[0])
                r=qm(r,q)
            return r[0]
        S+=1-prod({})
        for i in var:
            ki,si=fac[i][1],fac[i][2]
            for c in range(3):
                G[3*ki+c]+=-si*prod({i:I[c+1]})
                for j in var:
                    kj,sj=fac[j][1],fac[j][2]
                    for d in range(3):
                        if i==j: v=prod({i:-I[0]}) if c==d else 0.0
                        else: v=si*sj*prod({i:I[c+1],j:I[d+1]})
                        H[3*ki+c,3*kj+d]+=-v
    # gauge directions
    ins=[x for x in sites if interior(x)]
    D=np.zeros((3*n,3*len(ins))); idx={x:i for i,x in enumerate(ins)}
    for (x,mu),k in links.items():
        if step(x,mu) in idx:
            j=idx[step(x,mu)]; e=qexp(A(x,mu)); ec=e*np.array([1,-1,-1,-1])
            for c in range(3): D[3*k:3*k+3,3*j+c]+=qm(qm(e,I[c+1]),ec)[1:]
        if x in idx:
            j=idx[x]; D[3*k:3*k+3,3*j:3*j+3]-=np.eye(3)
    return H,D,G,S,n,len(ins)
def Gamma(a,b,T,Th,check=False):
    H,D,G,S,n,m=build(a,b,T,Th)
    w=np.linalg.eigvalsh(H)
    assert np.all(np.abs(w[:3*m])<1e-9) and w[3*m]>1e-3 if m else w[0]>1e-3
    if check:
        ab=a*b; Tn=int(np.prod(T)) if T else 1
        print(" grad",np.abs(G).max(),"H D",np.abs(H@D).max() if m else 0,"S",S-ab*Tn*(1-np.cos(Th/ab)))
    ld=np.sum(np.log(w[3*m:]))
    ldD=np.linalg.slogdet(D.T@D)[1] if m else 0
    return 0.5*ld-0.5*ldD


def minus_gamma_text(a,b,T,Th):
    F=Th/(a*b); d=2+len(T); c=np.cos(F)
    Tn=list(itertools.product(*[range(l) for l in T]))
    def tr(t,m,s):
        t=list(t); t[m]=(t[m]+s)%T[m]; return tuple(t)
    sites=[(i,j,t) for i in range(1,a) for j in range(1,b) for t in Tn]
    def ix(keys): return {k:n for n,k in enumerate(keys)}
    s=ix(sites)
    l0=ix([(i,j,t) for i in range(a) for j in range(1,b) for t in Tn])  # link (i->i+1, j)
    l1=ix([(i,j,t) for i in range(1,a) for j in range(b) for t in Tn])  # link (i, j->j+1)
    # Delta_1 charged on directions 0,1 from the text: L0+L1 + sum S_x (original variables, A1=F x0)
    n0,n1=len(l0),len(l1); M=np.zeros((n0+n1,n0+n1),complex)
    def form(v,coef,w,off=0):  # add Re[coef conj(v) w] to the form z*Mz ; v,w sparse dicts
        for p,x in v.items():
            for q,y in w.items():
                M[p,q]+=coef*np.conj(x)*y/2; M[q,p]+=np.conj(coef*np.conj(x)*y)/2
    def z0(i,j,t): return {l0[(i,j,t)]:1} if (i,j,t) in l0 else {}
    def z1(i,j,t): return {n0+l1[(i,j,t)]:1} if (i,j,t) in l1 else {}
    def add(*vs):
        r={}
        for cf,v in vs:
            for k,x in v.items(): r[k]=r.get(k,0)+cf*x
        return r
    def sq(v,co=1): form(v,co,v)
    # diagonal operators: hopping terms |a - e c|^2, divergence and transverse
    for i in range(a):
        for j in range(b):
            for t in Tn:
                if i>=0:
                    sq(add((1,z0(i,j,t)),(-np.exp(1j*F)*np.exp(2j*F*i),z0(i,j+1,t))))
                    sq(add((1,z1(i+1,j,t)),(-np.exp(1j*F),z1(i,j,t))))
    for (i,j,t) in sites:
        sq(add((1,z0(i-1,j,t)),(-1,z0(i,j,t))))
        sq(add((np.exp(-2j*F*i),z1(i,j-1,t)),(-1,z1(i,j,t))))
    for m in range(len(T)):
        for k in l0:
            i,j,t=k; sq(add((1,z0(i,j,tr(t,m,1))),(-1,z0(i,j,t))))
        for k in l1:
            i,j,t=k; sq(add((1,z1(i,j,tr(t,m,1))),(-1,z1(i,j,t))))
    for k,n in l0.items(): M[n,n]-=2*(1-c)
    for k,n in l1.items(): M[n0+n,n0+n]-=2*(1-c)
    for (i,j,t) in sites:
        p0=z0(i,j,t); m0=z0(i-1,j,t)   # T0* z0(x)=z0(x-0)
        p1=z1(i,j,t); m1=add((np.exp(-2j*F*i),z1(i,j-1,t)))
        # 2 sin F Im[conj(a) b] = Re[-2i sin F conj(a) b]
        form(add((1,p0),(1,m0)),-2j*np.sin(F),add((1,p1),(1,m1)))
        form(add((1,p0),(-1,m0)),2*(1-c),add((1,p1),(-1,m1)))
    # Lperp
    N=len(sites); P=np.zeros((N,N),complex)
    for (i,j,t),n in s.items():
        P[n,n]+=4
        for q,ph in (((i+1,j,t),1),((i-1,j,t),1),((i,j+1,t),np.exp(2j*F*i)),((i,j-1,t),np.exp(-2j*F*i))):
            if q in s: P[n,s[q]]-=ph
        for m in range(len(T)):
            P[n,n]+=2
            for sg in (1,-1): P[n,s[(i,j,tr(t,m,sg))]]-=1
    # neutral 01 part
    R=np.zeros((n0+n1,n0+n1))
    def col(v): 
        r=np.zeros(n0+n1)
        for k,x in v.items(): r[k]+=x
        return r
    for t in Tn:
        for i in range(a):
            for j in range(b):
                v=col(add((1,z0(i,j,t))))+col(add((1,z1(i+1,j,t))))-col(add((1,z0(i,j+1,t))))-col(add((1,z1(i,j,t))))
                R+=c*np.outer(v,v)
    for (i,j,t) in sites:
        v=col(add((1,z0(i-1,j,t))))-col(z0(i,j,t))+col(z1(i,j-1,t))-col(z1(i,j,t)); R+=np.outer(v,v)
    for m in range(len(T)):
        for l,z in ((l0,z0),(l1,z1)):
            for (i,j,t) in l:
                v=col(z(i,j,tr(t,m,1)))-col(z(i,j,t)); R+=np.outer(v,v)
    ld=lambda A: np.linalg.slogdet(A)[1] if len(A) else 0
    assert np.linalg.eigvalsh(M)[0]>0
    return -0.5*ld(R)-ld(M)+(4-d)*ld(P)


if __name__ == '__main__':
    print('1. determinants at finite flux: a b periods, two differences that should vanish')
    for a, b, T in [(2, 2, [2]), (3, 2, [2]), (2, 3, []), (3, 3, []), (3, 4, []), (3, 2, [1]), (2, 2, [3]), (3, 3, [1, 3]),
                    (2, 1, [2]), (1, 3, []), (3, 1, [2, 2]), (2, 3, [2, 1]), (4, 3, [2])]:
        r = [minus_gamma_text(a, b, T, Th) + Gamma(a, b, T, Th) for Th in (0.0, 0.7, 1.9)]
        print('  ', a, b, '%-7s' % T, '%9.1e %9.1e' % (r[1] - r[0], r[2] - r[0]))
    print('2. a b periods   direct        formula       difference')
    for a, b, T in [(2, 2, [2]), (3, 2, [2]), (2, 3, []), (2, 1, [2]), (3, 3, []), (4, 3, []), (2, 2, [1, 3]), (2, 2, [2, 3])]:
        h = 0.04
        G = [Gamma(a, b, T, k * h) for k in range(3)]
        num = -(-2 * G[2] + 32 * G[1] - 30 * G[0]) / (12 * h * h)
        c = coefficient(a, b, T, 700)[0]
        print('  ', a, b, '%-7s' % T, '%.9f   %.9f   %8.1e' % (num, c, num - c))
