"""C4, bloc uniforme de dimension deux et 15 directions non uniformes.
Voir production17.sh, les fichiers de sortie portent le préfixe c4b.
"""
import json,sys,time,math
from decimal import Decimal
from fractions import Fraction
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import c3,c4,entiers
from c3 import Q,ceildiv,bessel,exact_lower,numerator_hints
from c4 import product,power
from entiers import correction

def matrixN(g,x):
    (a,A),(b,B),(c,C)=[c4.coeffs(*z,x) for z in g]
    tails=[a**16,4*a**15*b,a**15*c+15*a**14*b*b]
    out=[[[-v,v] for v in tails] for t in (0,1)]
    for n in range(32):
        p,q=power(A[n],16)
        l,u=product(power(A[n],15),B[n])
        r,s=product(power(A[n],15),C[n])
        v,w=product(power(A[n],14),power(B[n],2))
        for t in (0,1):
            for z,(low,high) in enumerate([(p,q),(4*l,4*u),(r+15*v,s+15*w)]):
                if t and n%2:low,high=-high,-low
                out[t][z][0]+=low;out[t][z][1]+=high
    return out

def matrixH(rows,wt,point):
    c,d=bessel(point)
    a=b=g=h=x=y=0
    for j,row in enumerate(rows):
        l=u=1
        for n,k in row:
            l*=c[n]**k;u*=d[n]**k
        a+=wt[0][j]*l; b+=wt[16][j]*u
        g+=wt[17][j]*l; h+=wt[18][j]*u
        x+=wt[19][j]*l; y+=wt[20][j]*u
    assert 0<a<=b and 0<g<=h and 0<x<=y
    # Intervalle sur 2 H_01 par polarisation.
    return (a,b),(x-b-h,y-a-g),(g,h)

def small(H,N):
    (a,b),c,(g,h)=H
    (p,q),r,(v,w)=N
    assert 0<p<=q and 0<v<=w
    t=b*w+h*q-product(c,r)[0]
    det4=4*a*g-max(map(abs,c))**2
    dn=p*v-max(map(abs,r))**2
    assert t>0 and det4>0 and dn>0 and t*t>=det4*dn
    # 2 det H / (tr(adj H N)+sqrt(tr(adj H N)^2 - 4 det H det N)).
    return det4, 2*(t+math.isqrt(t*t-det4*dn)+1)

def read(file,K,J):
    with open(file) as h:
        E,k,n,r=map(int,h.readline().split());assert k==K and J==n
        rows=[];W=[[[[] for z in range(21)] for t in (0,1)] for j in range(J)]
        for line in h:
            parts=line.split();indices=list(map(int,parts[:2*K+1]))
            assert sum(indices)==32 and min(indices)>=0
            assert sum(i*x for i,x in enumerate(indices))<=E
            rows.append([(i,x) for i,x in enumerate(indices) if x])
            assert len(parts)==2*K+1+42*J
            start=2*K+1
            for t in (0,1):
                for j in range(J):
                    for z in range(21):
                        a,b=Decimal(parts[start]).as_integer_ratio()
                        assert a>=0
                        W[j][t][z].append(ceildiv(a*Q,b) if z in (16,18,20) else a*Q//b)
                        start+=1
    assert len(rows)==len({tuple(p) for p in rows})==r
    return rows,W

def bounds(points,K,trial_file,h_file,name):
    with open(trial_file) as f:
        assert int(f.readline())==len(points)
        v=[list(map(float.fromhex,row.split())) for row in f]
        assert len(v)==2*len(points) and all(len(z)==K+1 for z in v)
        assert all(0<=x<=16 for z in v[:len(points)] for x in z)
        assert all(0<=x<=64 for z in v[len(points):] for x in z)
    rows,W=read(h_file,K,len(points))
    singles=[];intervals=[]
    for j,m in enumerate(points):
        g=c4.pairs(v[j],v[j+len(points)])
        R=[[numerator_hints(rows,w,m) for w in ww[:16]] for ww in W[j]]
        N=c4.denominators(g,m)
        c0max=bessel(m)[1][0]
        lam=[[exact_lower(r[0]*Q**31,n*c0max**48) for r,n in zip(rr,nn,strict=True)]
             for rr,nn in zip(R,N,strict=True)]
        for label,(wt,n) in enumerate(zip(W[j],matrixN(g,m),strict=True)):
            num,den=small(matrixH(rows,wt,m),n)
            lam[label].append(exact_lower(num*Q**31,den*c0max**48))
        singles.append(dict(beta=str(m),mu44=lam))
        if (m*10)%1==0:
            s=sorted(map(float,lam[0]),reverse=True)
            print('point',str(m),'uniform mode lower',lam[0][-1],lam[1][-1],
                  'approx sum of squares',sum(x*x for x in s[1:]),flush=True)
        if j%2==0:continue
        a,b=points[j-1],points[j+1]
        left=[matrixH(rows,wt,a) for wt in W[j]]
        c,d=bessel(a)
        def edge(x):
            N=c4.denominators(g,x)
            u=[[exact_lower(r[0]*correction(x,m,r),n*Q**18)
                for r,n in zip(rr,nn,strict=True)] for rr,nn in zip(R,N,strict=True)]
            delta=Fraction(x)-Fraction(a)
            corr=entiers.exp_lower((entiers.D*32*c[1]*delta.numerator)//(d[0]*delta.denominator))
            for z,(h,n) in enumerate(zip(left,matrixN(g,x),strict=True)):
                num,den=small(h,n)
                u[z].append(exact_lower(num*corr,den*Q**18))
            return u
        intervals.append(dict(a=str(a),b=str(b),mu44_raw_a=edge(a),mu44_raw_b=edge(b)))
    for suffix,data in [('points',singles),('cellules',intervals)]:
        path=Path(name+'_'+suffix+'.json')
        path.write_text(json.dumps(data,indent=1)+'\n')

if __name__=='__main__':
    start,end,h,k,*args=sys.argv[1:]
    K=int(k);assert 2<=K<=8
    points=c3.grid(start,end,h);assert points[0]>0
    assert len(args)==3
    t=time.time();bounds(points,K,*args)
    print('bornes sur',len(points)//2,'cellules en',round(time.time()-t,2),'s')
