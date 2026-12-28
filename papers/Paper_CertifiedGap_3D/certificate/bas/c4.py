"""C4, 15 modes de translation sur la section 4x4.
Voir production44.sh. Le mode 'sonde' compare plusieurs essais au même point.
"""
import json,sys,time,math
from decimal import Decimal
from fractions import Fraction
from pathlib import Path
from math import factorial
sys.path.insert(0,str(Path(__file__).resolve().parent))
import c3
from c3 import Q,ceildiv,bessel,exact_lower,numerator_hints
from entiers import correction

def trials(points,K,mults):
    import numpy as np
    from scipy.special import iv
    Fs=[];Ts=[]
    for point,t in zip(points,mults,strict=True):
        b=float(point)
        assert b>0
        c=iv(np.arange(1,2*K+2),b)/iv(1,b)
        w=c*np.arange(1,2*K+2)*(-1.)**np.arange(2*K+1)
        G=np.array([[sum(w[abs(i-j):i+j+1:2]) for i in range(K+1)]
                     for j in range(K+1)])
        cc=2*c[1]**5*t
        v=np.zeros(K+1);v[:3]=[1.,cc,.2*cc**2]
        f=np.linalg.solve(G,v); f=f/f[0]
        assert min(f)>0 and max(f)<16
        T=(np.r_[0.,f[:-1]]+np.r_[f[1:],0.])/f
        assert min(T)>=0 and max(T)<=64
        Fs.append(f); Ts.append(T)
    print(len(points))
    for arr in Fs+Ts:print(*(float(x).hex() for x in arr))

def pair_product(X,Y):
    dx=max(x.denominator for x in X);dy=max(y.denominator for y in Y)
    g=[0]*(len(X)+len(Y)-1)
    for i,x in enumerate(X):
        for j,y in enumerate(Y):
            v=int(x*dx)*int(y*dy)
            for k in range(abs(i-j),i+j+1,2):g[k]+=v
    return g,dx*dy

def pairs(v,t):
    f=list(map(Fraction,v));h=[z*Fraction(u) for z,u in zip(f,t,strict=True)]
    return [pair_product(x,y) for x,y in [(f,f),(f,h),(h,h)]]

def coeffs(g,den,point):
    c,d=bessel(point)
    P=[0]*54;R=[0]*54
    for j in range(52):
        a,b=(-d[j],-c[j]) if j%2 else (c[j],d[j])
        P[j]=P[j-2]+(j+1)*a;R[j]=R[j-2]+(j+1)*b
    s=32-(len(g)-1)
    assert s>=16
    tail=ceildiv(Q*4*2**s*sum(x*(i+1) for i,x in enumerate(g)),den*factorial(s))
    q=[]
    for n in range(32):
        l=u=0
        for i,x in enumerate(g):
            t=abs(n-i)-2
            l+=x*(P[n+i]-R[t]);u+=x*(R[n+i]-P[t])
        assert l<=u
        q.append((l//(den*(n+1)),ceildiv(u,den*(n+1))))
    return tail,q

def power(q,n):
    l,u=q
    if n%2:return l**n,u**n
    return max(0,l,-u)**n,max(abs(l),abs(u))**n

def product(q,r):
    a,b=q;c,d=r
    z=[a*c,a*d,b*c,b*d]
    return min(z),max(z)

def denominators(g,point):
    # A,B,C coefficients of F^2, F*H, H^2, all times exp(-beta*x)
    (a,A),(b,B),(c,C)=[coeffs(*z,point) for z in g]
    vacuum=[a**16]*2
    mode=[a**15*c+a**14*b*b]*2
    for n in range(32):
        v,w=power(A[n],16)
        l,u=product(power(A[n],15),C[n])
        x,y=product(power(A[n],14),power(B[n],2))
        vacuum[0]+=w;mode[0]+=u-x
        vacuum[1]+= -v if n%2 else w
        mode[1]+= y-l if n%2 else u-x
    assert min(vacuum+mode)>0
    return [[v]+[w]*15 for v,w in zip(vacuum,mode)]

def read(file,K,J):
    with open(file) as h:
        E,k,n,r=map(int,h.readline().split());assert k==K and J==n
        rows=[];W=[[[[] for z in range(16)] for t in (0,1)] for j in range(J)]
        for line in h:
            parts=line.split();indices=list(map(int,parts[:2*K+1]))
            assert sum(indices)==32 and min(indices)>=0
            assert sum(i*x for i,x in enumerate(indices))<=E
            rows.append([(i,x) for i,x in enumerate(indices) if x])
            assert len(parts)==2*K+1+32*J
            start=2*K+1
            for t in (0,1):
                for j in range(J):
                    for z in range(16):
                        a,b=Decimal(parts[start]).as_integer_ratio()
                        assert a>=0
                        W[j][t][z].append(a*Q//b)
                        start+=1
    assert len(rows)==len({tuple(p) for p in rows})==r
    return rows,W

def bounds(points,K,trial_file,h_file,name,only_sonde=False):
    with open(trial_file) as f:
        assert int(f.readline())==len(points)
        v=[list(map(float.fromhex,row.split())) for row in f]
        assert len(v)==2*len(points) and all(len(z)==K+1 for z in v)
        assert all(0<=x<=16 for z in v[:len(points)] for x in z)
        assert all(0<=x<=64 for z in v[len(points):] for x in z)
    rows,W=read(h_file,K,len(points))
    singles=[];intervals=[]
    for j,m in enumerate(points):
        g=pairs(v[j],v[j+len(points)])
        R=[[numerator_hints(rows,w,m) for w in ww] for ww in W[j]]
        N=denominators(g,m)
        c0max=bessel(m)[1][0]
        lam=[[exact_lower(r[0]*Q**31,n*c0max**48) for r,n in zip(rr,nn)]
             for rr,nn in zip(R,N)]
        singles.append(dict(beta=str(m),mu44=lam))
        if only_sonde or (m*10)%1==0:
            s=sorted(map(float,lam[0]),reverse=True)
            print('point',str(m),'col',j,'lambda0',s[0],'excited',s[1],s[-1],
                  'rms',math.sqrt(sum(x*x for x in s[1:])/15),
                  'sum of squares',sum(x*x for x in s[1:]),flush=True)
        if only_sonde or j%2==0:continue
        a,b=points[j-1],points[j+1]
        def edge(x):
            N=denominators(g,x)
            return [[exact_lower(r[0]*correction(x,m,r),n*Q**18)
                    for r,n in zip(rr,nn)] for rr,nn in zip(R,N)]
        intervals.append(dict(a=str(a),b=str(b),mu44_raw_a=edge(a),mu44_raw_b=edge(b)))
    if only_sonde:return
    for suffix,data in [('points',singles),('cellules',intervals)]:
        path=Path(name+'_'+suffix+'.json')
        path.write_text(json.dumps(data,indent=1)+'\n')

if __name__=='__main__':
    mode,start,end,h,k,*args=sys.argv[1:]
    K=int(k);assert 2<=K<=8
    if mode=='sonde':
        points=[Decimal(start)]*9
        if not args:trials(points,K,[.2,.4,.6,.8,1.,1.1,1.2,1.3,1.4])
        else:bounds(points,K,*args,only_sonde=True)
    else:
        points=c3.grid(start,end,h);assert points[0]>0
        if mode=='essais':trials(points,K,[1.1]*len(points))
        else:
            assert mode=='bornes' and len(args)==3
            t=time.time();bounds(points,K,*args)
            print('bornes sur',len(points)//2,'cellules en',round(time.time()-t,2),'s')
