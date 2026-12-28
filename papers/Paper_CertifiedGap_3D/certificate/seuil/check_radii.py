"""Check the 116 rectangles and the subsequent square sizes for Section A.
Contrôle dyadique des témoins, aucun nouvel appel à mpmath.
Les rayons sont les décimales du journal, sans recherche de racine.
"""
import sys
import pathlib
from functools import lru_cache
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
import independent_intervals as ar
from independent_intervals import Iv,Fr,log,exp,lt,imax,imin,K
if not __debug__:raise RuntimeError('Assertions désactivées')
I=Iv.of
def pw(x,y):
    if isinstance(y,(int,Fr)) and int(y)==y and 1<=y<=16:
        z=I(x)
        for j in range(1,int(y)):z=z*x
        return z
    return ar.pw(x,y)
def d(s,t,x):return log(1+pw(x,s))/s-log(1+pw(x,t))/t
def F(h,v):return (pw(1+v,h)+pw(1-v,h))/2
def radius(xs,s,t,D):
    x=I(next(xs))
    lt(0,x);lt(x,1);lt(D,d(s,t,x),'radius')
    return x
a,b=Fr(3,4),Fr(5,4)
def trial(A,q,Q,j,J,xs,hlo=0,hhi=1):
    p=Q*j/J
    low=Q*(j-1)/J
    HA=A-pw(1-p,a)
    ha=HA*hhi
    h0=imax(HA*hlo,pw(1+low,a)-A)
    x0=radius(xs,a,1,log(A*A-h0*h0)/a-log(1-p*p))
    @lru_cache(None)
    def B(w):
        m=d(1,w,x0)/d(a,1,x0)
        l=1+m*w/a
        k=(1+m)*w/l
        lt(1,k)
        return pw(A,1-l)*pw(F(k,low),l)
    @lru_cache(None)
    def h(w):return p if w==1 else pw(1+p,w)-B(w)
    def H(w,i,j):
        if w==a:return K(i*j,ha)
        assert min(w,i,j)>=1
        z=h(w)
        lt(0,z)
        if max(i,j)<2:return K(i*j,z)
        u=K(w,p)
        return K(i*j/2,z*z+u*u)
    r,t=a,Fr(1)
    U=A
    L=B(b)
    g=low
    for v,m in ((1,q),(b,K(b,q))):
        lt(m,U)
        U=(pw(U+m,b)+pw(U-m,b))/2
        if v==b:L=pw(L*exp(-D*d(1,b,x)/d(a,1,x)),b)
        g=g*g/m
        D=log(U)/a-log(L)
        lt(0,D)
        C=K(v*b,ha);G=K(v*b,p)
        lt(G,L)
        x=radius(xs,a,1,imax(log(U+C)/a-log(L+g),log(U)/a-log(L-G)))
    for i,kk in enumerate([3,3,4,5,5,6,6,7,7,8,8],5):
        c,u,s=Fr(i,4),Fr(i+1,4),Fr(kk,4)
        for v in (c,u):
            assert r<=s<c and u>t and v>=1
            mu=d(t,u,x)/d(r,t,x)
            M=d(s,u,x)
            if s==t:M=imin(M,mu*D)
            if s==r:M=imin(M,(1+mu)*D)
            L=pw(L*exp(-mu*t*D),u/t)
            if s==a:
                def direct(w,z):
                    V=(pw(A+q,w)+pw(A-q,w))/2
                    G=K(w,q)
                    lt(G,V)
                    return (pw(V+G,z)+pw(V-G,z))/2
                D=log(imin(direct(v,u),direct(u,v)))/s-log(L)/c
            else:
                E=H(c,s,v)
                U=pw(L,s/u)*exp(M*s)
                lt(E,U)
                D=M*(u/c)+log(F(u/c,E/U))/s
            lt(0,D)
            C=H(s,u,v);G=H(c,u,v)
            lt(G,L)
            r,t=s,c
            x=radius(xs,r,t,D+imax(log(1+C/pw(L,r/t))/r,-log(1-G/L)/t))
    assert next(xs,None)==None and r==2 and t==Fr(15,4)
    ell=pw(L,2/t)/(1+x*x)
    G=h(Fr(4))*h(Fr(4))+pw(K(4,p),2)
    G=G*G+pw(K(8,p),2)
    G=G*G+pw(K(8,h(Fr(2))),2)
    C=H(Fr(2),Fr(4),Fr(4))
    lt(G+C,ell)
    return x*x+3*(G+C)/ell

def read(path):
    lines=iter(pathlib.Path(path).read_text().splitlines())
    line=next(z for z in lines if z.startswith('alpha '))
    worst=I(0)
    assert line.split()[:8] == ["alpha","0.04600","phi","0.050","J","116","N","8"]
    while line.startswith('alpha '):
        fields=line.split()
        al,ph,J=fields[1],fields[3],int(fields[5])
        cap=fields[6]=='N'
        N=int(fields[7]) if cap else 1
        assert J>0 and cap in (0,1)
        A=exp(I(al)/4)
        q=A*I(ph)
        Q=K(Fr(4,3),q)
        lt(Q,1)
        if cap:
            z=A-pw(1-Q,a)
            lt(z,q)
            Q=(pw(q+z,Fr(4,3))+pw(q-z,Fr(4,3)))/2
        lt(Q,1);lt(Q,fields[-1])
        current=I(0)
        x=y=Fr(0)
        for j in range(1,J+1):
            values=next(lines).split()
            if cap:
                k,n,l,u=map(int,values[:4])
                assert len(values)==33
                v=values[3:]
            else:
                assert int(values[0])==j and len(values)==30
                k,n,l,u=j-1,J,0,1
                v=values
            assert 0<=k<n and 0<=l<u<=N and Fr(k,n)==x and Fr(l,N)==y
            if l==0:right=Fr(k+1,n)
            assert right==Fr(k+1,n)
            if u==N:x=right;y=Fr(0)
            else:y=Fr(u,N)
            z=trial(A,q,Q,k+1,n,iter(v[5:]),Fr(l,N),Fr(u,N))
            lt(z,v[3])
            current=imax(current,z)
        assert x==1 and y==0
        result=next(lines).split()
        lt(current,result[-1])
        worst=imax(worst,current)
        print(al,ph,J,cap,'R_Z <',result[-1],flush=True)
        line=next(lines,"")
    i=Fr(4)
    lt(worst,"0.0638716214")
    steps=iter([9,10,11,12,14,16,18,20,23,27,32,38,46,57,72])
    r=worst
    while i<36:
        el=line.split()
        assert Fr(el[0])==i
        j=Fr(el[1]);k=int(el[2])
        h=j/i;s=Fr(k)/(2*i)
        assert k==next(steps)==2*j and s==h
        assert 1<s<2 and s<=h and (2*i).denominator==(2*j).denominator==1
        lt(1,-log(r));lt(pw(r,2-s),(s-1)/(1+pw(r,s)))
        x=radius(iter([el[3]]),s,2,d(s,2*h,r)*h)
        y=radius(iter([el[4]]),s,2,d(s,2*h,x)*h)
        lt(i/12,-log(y))
        r=pw(y,h)
        lt(r,el[-1])
        i=j
        line=next(lines,"")
    assert i==36
    lt(r,"0.0051892176")
    lt(r,'0.00519')
    print(path,'OK at 36n, r <',el[-1],flush=True)
