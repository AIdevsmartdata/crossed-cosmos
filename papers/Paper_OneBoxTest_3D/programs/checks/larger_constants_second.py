"""Second program for the numerical part of the proof of Theorem 7 (Section 8), written separately from larger_constants.py.

    python3 larger_constants_second.py | diff - larger_constants_second.output.txt      no output means: equal to the archived output

Optional arguments: alpha phi J. Without arguments the seven pairs of Table 3 are checked. Needs only mpmath.
All strict inequalities are checked with intervals. Conversions to float serve only to choose between candidates which
have already passed the comparisons, and for printing. The numbers x have eight digits here, nine in the other program,
and the lengths in step 4 are chosen from four lists.
Kévin Rémondière (ORCID 0009-0008-2443-7166). Licence: Apache-2.0.
"""
from mpmath import iv
iv.dps=38
I,log,exp=iv.mpf,iv.ln,iv.exp
a,b,one=I(3)/4,I(3)/2,I(1)
def lt(x,y):
    if not x<y: raise ArithmeticError((x,y))
def ge_max(x,y):
    if x>y:return x
    if y>x:return y
    return (x+y+abs(x-y))/2
def K(v,x): return (2*x)**v/2
def F(h,x): return ((1+x)**h+(1-x)**h)/2
def d(s,t,x): return log(1+x**s)/s-log(1+x**t)/t
def inv(s,t,D):
    lt(0,D)
    u=10**8
    l=0
    while u-l>1:
        m=(l+u)//2
        if D<d(s,t,I(m)/10**8): u=m
        else: l=m
    x=I(u)/10**8
    lt(x,one)
    lt(D,d(s,t,x))
    return x
def mu(s,t,w,x): return d(t,w,x)/d(s,t,x)
def corr(s,t,L,C,G):
    lt(G,L)
    return ge_max(log(1+C/L**(s/t))/s,-log(1-G/L)/t)
def show(*args):
    print(*(round(float(I(z).mid),10) for z in args),flush=True)
def trial(j,N,verbose,al,ph):
    al,ph=I(al),I(ph)
    A=exp(al/4)
    q=ph*A
    Q=K(1/a,q)
    lt(Q,1)
    p0,p=Q*j/N,Q*(j+1)/N
    ha=A-(1-p)**a
    ha0=ge_max(I(0),(1+p0)**a-A)
    D0=log(A*A-ha0**2)/a-log(1-p*p)
    x0=inv(a,one,D0)
    def low(w):
        m=mu(a,one,w,x0)
        l=1+w*m/a
        k=w*(1+m)/l
        lt(1,k)
        return exp(-w*m*al/3)*F(k,p0)**l
    def H(w):
        if w==one: return p
        return (1+p)**w-low(w)
    B1=low(b)
    U1=A**b*F(b,ph)
    lt(K(b,q),U1)
    U2=U1**b*F(b,K(b,q)/U1)
    D1=log(U1)/a-log(B1)
    lt(0,D1)
    x1=inv(a,one,D1+corr(a,one,B1,K(b,ha),K(b,p)))
    B2=B1**b*exp(-b*mu(a,one,b,x1)*D1)
    D=log(U2)/a-log(B2)
    lt(0,D)
    x=inv(a,one,D+corr(a,one,B2,K(b*b,ha),K(b*b,p)))
    if verbose: show(p,B1,x0,x1,B2,D,x)
    L,r,t=B2,a,one
    def flux(w,u,v):
        if max(u,v)<2: return K(u*v,H(w))
        return K(u*v/2,H(w)**2+K(w,p)**2)
    for c,u,s in [(b,2,one),(2,2.5,1.25),(2.5,3,b),
                  (3,3.5,1.75),(3.5,4,2)]:
        c,u,s=map(I,(c,u,s))
        h=u/c
        for v in (c,u):
            if not (r<=s and t<u and s<c): raise ArithmeticError('order of the times')
            m=mu(r,t,u,x)
            if s==t: M=m*D
            elif s==r: M=(1+m)*D
            else: M=d(s,u,x)
            L=(L*exp(-t*m*D))**(u/t)
            E=flux(c,s,v)
            U=exp(s*M)*L**(s/u)
            lt(E,U)
            D=h*M+log(F(h,E/U))/s
            lt(0,D)
            x=inv(s,c,D+corr(s,c,L,flux(s,u,v),flux(c,u,v)))
            r,t=s,c
            if verbose: show(u,v,L,D,x)
    rho=x**2
    ell=L**(2/t)/(1+rho)
    G1=H(4)**2+K(4,p)**2
    G2=G1**2+K(8,p)**2
    G=G2**2+K(8,H(2))**2
    C=flux(2,4,4)
    lt(G+C,ell)
    if verbose: show(rho,ell,G,C)
    return rho+3*(G+C)/ell
def finish(r,grid):
    rows=[]
    for i,j in zip(grid,grid[1:]):
        if r<I('0.00519'): return rows
        options=[]
        h=I(j)/i
        for twice_k in range(2*i+1,min(2*j,4*i-1)+1):
            s=I(twice_k)/(2*i)
            A=(-log(r)>1 and (s-1)/(1+r**s)>r**(2-s))
            p=h*d(s,2*h,r) if A else h*log(1+r**s)/s
            if not p<d(s,2,one): continue
            x=inv(s,2,p)
            q=h*d(s,2*h,x)
            if not q<d(s,2,one): continue
            y=inv(s,2,q)
            if -log(y)>I(i)/12:
                options.append((y**h,twice_k,x,y,A))
        if not options: return None
        r,twice_k,x,y,A=min(options,key=lambda o:float(o[0].mid))
        rows.append((i,j,twice_k,x,y,int(A),r))
    if r<I('0.00519'): return rows
    return None
def check(al,ph,N):
    print('alpha',al,'phi',ph,'intervals',N,flush=True)
    for N in [N]:
        R=I(0)
        for j in range(N):
            v=trial(j,N,N==1,al,ph)
            R=ge_max(R,v)
        print('J, bound of R_Z',N,R,flush=True)
        for k in range(1,1001):
            if R<I(k)/10000: break
        else: continue
        r=I(k)/10000
        lt(R,r)
        if r<=I('0.056'):
            print('r =',k,'/10000 : step 6 of Section 4 from N = 4n')
            return
        for grid in [(4,6,9,18,36),(4,5,6,7,8,9,12,16,24,36),
                     (4,5,6,8,10,12,15,20,26,34), tuple(range(4,37))]:
            rows=finish(r,grid)
            if rows is not None:
                print('r =',k,'/10000 ; i, j, 2is, x, y, (21), next r')
                for row in rows: show(*row)
                print('last row of Table 1 from N/n =', rows[-1][1])
                return
    raise ArithmeticError('no certificate')
if __name__=='__main__':
    import sys
    cases=[('0.040','0.080',4),('0.036','0.100',4),
           ('0.034','0.110',16),('0.031','0.120',16),
           ('0.0297','0.125',16),('0.028','0.130',16),('0.026','0.135',16)]
    if len(sys.argv)==4:
        cases=[(sys.argv[1],sys.argv[2],int(sys.argv[3]))]
    elif len(sys.argv)!=1:
        raise SystemExit('arguments: alpha phi J')
    print('python3 larger_constants_second.py',*sys.argv[1:],flush=True)
    successes=0
    for al,ph,N in cases:
        if N<1: raise ValueError('N')
        try:
            check(al,ph,N)
        except ArithmeticError as err:
            print('not certified',err,flush=True)
        else:
            successes+=1
    print('certified',successes,'of',len(cases),flush=True)
    if successes!=len(cases): raise SystemExit(1)
