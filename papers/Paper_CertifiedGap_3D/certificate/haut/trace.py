"""YM55. Independent SU(2) transfer trace bounds. See haut/lot.sh for invocation.
All mathematical inputs are the decimal beta, the lattice size and the columns
computed by ind/porte.cpp. No eigenvector or eigenvalue is assumed correct."""
import sys, os, math, json, time, itertools, importlib.util
from decimal import Decimal as D, getcontext
from collections import Counter
from functools import lru_cache
from pathlib import Path
import numpy as np
from scipy.linalg import eigh
getcontext().prec=72
np.seterr(over='raise',invalid='raise',divide='raise', under='ignore')
# Entries of a ball are doubles, radii absolute. Positive guards are far
# larger than the individual IEEE errors. See the accompanying proof.
pad=1.e-155
def ok(x,what='check'):
    if not bool(x): raise ValueError(what)
def safe(a):
    ok(np.isfinite(a).all() and np.max(np.abs(a),initial=0)<1.e32,'range')
def tr(a):return a[0].T,a[1].T
def plus(a,b):
    ca,ra=a; cb,rb=b
    return ca+cb,(ra+rb+3.e-16*(np.abs(ca)+np.abs(cb)))*(1.+2.e-15)+pad
def mul(a,b):
    x,r=a;y,s=b
    p=x*y
    return p,((np.abs(x)+r)*s+r*np.abs(y)+3.e-16*np.abs(p))*(1.+3.e-15)+pad
def dot(a,b):
    x,r=a;y,s=b
    for v in x,r,y,s:safe(v)
    m=x.shape[1];ok(m==y.shape[0] and 1<=m<=2000000,'dot inner dimension')
    # Standard classical BLAS dot products in binary64, arbitrary sum order.
    # Split the magnitudes + perturbations to avoid cancellation in the bound.
    ax=np.abs(x);ay=np.abs(y)
    q=1.e-15*(m+4)
    ab=ax@ay
    return x@y,((ax+r)@s+r@ay+q*ab)*(1+q)+pad
def bound(a):
    x,r=a
    return np.nextafter(x-r,-np.inf),np.nextafter(x+r,np.inf)
def diag_sum(a):
    lo,hi=bound(a); n=len(lo)
    l=math.fsum(lo.diagonal()); h=math.fsum(hi.diagonal())
    return float(np.nextafter(l,-np.inf)),float(np.nextafter(h,np.inf))
# Profiles count all intertwiners with fixed labels on the eight outer edges.
# Traverse the undirected square 0->1->3->2->0, two edges on each side.
# Parity of all side sums is the same. For odd sums, reversing the
# pair on either side toggles precisely one of the two electric fluxes.
@lru_cache(None)
def profiles(cut):
    out=[Counter() for _ in range(4)]
    den=math.lcm(*range(1,cut+2))
    @lru_cache(None)
    def contraction(L):
        # A normalized 4-valent intertwiner in the parallel-pair basis,
        # regarded as a matrix, is a rank-d partial isometry divided by
        # sqrt(d). Use the lowest rank to take the trace around the square.
        return sum(min(d)**2*math.prod(den//j for j in d)
                   for d in itertools.product(*(range(a+1,b+2,2) for a,b in L)))
    def rec(pairs,e,par,mul):
        if len(pairs)==4:
            ranges=[]
            for i,(a,b) in enumerate(pairs):
                c,d=pairs[i-1]
                l=max(b-a,d-c); h=min(a+b,c+d)
                if l>h:return
                ranges.append((l,h))
            key=tuple(sorted(sum(pairs,())))
            q=math.prod((b-a)//2+1 for a,b in ranges)
            weight=contraction(tuple(sorted(ranges)))
            ok(0<weight<=q*den**4)
            if par:
                ok(mul%4==0)
                for hx in (0,1):
                    out[hx][key]+=q*(mul//4)
                    out[hx+2][key]+=weight*(mul//4)
            elif (pairs[1][0]+pairs[3][0])%2==0:
                hx=(pairs[0][0]+pairs[2][0])%2
                out[hx][key]+=q*mul
                out[hx+2][key]+=weight*mul
            return
        for t in range(par,e+1,2):
            if pairs and t<pairs[-1][1]-pairs[-1][0]:continue
            for i in range(t//2+1):
                if pairs and t-2*i>sum(pairs[-1]):continue
                rec(pairs+[(i,t-i)],e-t,par,mul*(1+(2*i<t)))
    for par in range(2):rec([],cut,par,1)
    return out+[den**4]
@lru_cache(None)
def bessel(b,n):
    # c_n=2 I_{n+1}/beta. b<=6. Positive series, tail at k>=60
    # at most the last term since ratio <= 9/(61*62).
    a=b/2
    z=a**n/D(math.factorial(n+1)) if n else D(1)
    total=z
    for k in range(1,61):
        z=z*a*a/(k*(k+n+1));total+=z
    ok(z<=D('1e-60')*total)
    return total
@lru_cache(None)
def u(b,n):
    return bessel(b,n)/bessel(b,0)
def up(x):
    ok(x>=0);return x*(1+D('1e-40'))+D('1e-80')
def flo(x):
    return float(np.nextafter(float(x),np.inf))
@lru_cache(None)
def weight_stats(b,hx,ec,ef,cut):
    ok(0<=b<=3 and ec%2==ef%2==0 and cut%2==0 and ec<=ef<=cut and cut<=36)
    U=[u(b,n) for n in range(49)]
    # For 2x2 the normalized 2D character integral has multiplicity 1.
    # The next terms after 48 are below 1e-70 in both series by ratios.
    norm=(b.exp()/bessel(b,0))**4
    w2=(bessel(2*b,0)/bessel(b,0)**2)**4*sum(u(2*b,n)**4 for n in range(49))+D('1e-65')
    def maxD(e):
        # The maximum over eight unconstrained labels of sum >= e
        # is at sum e since each u_n is decreasing.
        tab=U[:e+1]
        for j in range(7):
            tab=[max(tab[i-l]*U[l] for l in range(i+1)) for i in range(e+1)]
        return tab[e]
    # Near modes: checkerboard contraction bounds the squared network
    # at each field by product of link dimensions. Beyond cut: use the
    # whole (unprojected) Peter-Weyl eigenspace instead of any enumeration.
    tab=profiles(cut)[hx+2]
    tail=D(0)
    for k,v in tab.items():
        if sum(k)<=ec:continue
        d=math.prod(U[i] for i in k)
        tail+=v*d*d*math.prod(i+1 for i in k)
    tail/=profiles(cut)[4]
    z=D(44)/(1+b*b)
    gen=sum((i+1)**2 * r*r*z**i for i,r in enumerate(U))+D('1e-53')
    far=gen**8/z**(cut+2)
    op=norm*maxD(ec+2)
    omitted=norm*maxD(ef+2)
    if os.getenv("COND")=="1":
        spec=importlib.util.spec_from_file_location('cond',Path(__file__).with_name('cond.py'))
        cond=importlib.util.module_from_spec(spec);spec.loader.exec_module(cond)
        with __import__('decimal').localcontext():
            upper=cond.norms(b,ec,ef)
        op=min(op,D.from_float(upper[0]))
        omitted=min(omitted,D.from_float(upper[1]))
        ok(op>=0 and omitted>=0)
    c4=op*op*w2*(tail+far)
    return tuple(map(lambda x:flo(up(x)),(op,omitted,c4,w2,tail,far)))
def load(directory,k,x,y,hx,ec,ef):
    p=Path(directory); nc,nf=map(int,(p/'info').read_text().split())
    v=x*y
    s=np.fromfile(p/'etats.bin',np.uint8).reshape(nf,3*v)
    E=np.sum(s[:,:2*v],axis=1)
    ok(np.all(E[:-1]<=E[1:]) and E[nc-1]==ec and E[-1]==ef and np.count_nonzero(E<=ec)==nc)
    ok(np.unique(s,axis=0).shape==s.shape,'duplicate state')
    ex,ey,h=np.split(s.astype(np.int32),3,axis=1)
    ex=ex.reshape(nf,y,x); ey=ey.reshape(nf,y,x);h=h.reshape(nf,y,x)
    ok(np.all(np.sum(ex[:,:,-1],axis=1)%2==hx) and np.all(np.sum(ey[:,-1,:],axis=1)%2==0),'sector')
    for l,r in [(ex,ey),(np.roll(ex,1,axis=2),np.roll(ey,1,axis=1))]:
        ok(np.all((np.abs(l-r)<=h)&(h<=l+r)&((l+r+h)%2==0)),'triangle')
    if v==4:
        found=Counter(tuple(t) for t in np.sort(s[:,:8],axis=1).tolist())
        expected=Counter({t:n for t,n in profiles(CUT)[hx].items() if sum(t)<=ef})
        ok(found==expected,'2x2: incomplete list of spin networks')
    path=p/('B%d.bin'%k)
    if (p/'orbits').exists():
        spec=importlib.util.spec_from_file_location('compact',Path(__file__).with_name('compact.py'))
        compact=importlib.util.module_from_spec(spec);spec.loader.exec_module(compact)
        return s[:,:2*v],compact.Orbits(path,nc,nf,s,x,y)
    ok(path.stat().st_size==nc*nf*32,'size')
    data=np.memmap(path,mode='r',dtype=np.float64,shape=(nc,nf,2,2))
    return s[:,:2*v],data
def weights(b,states):
    a=np.array([float(u(b,j)) for j in range(int(states.max())+1)])
    w=np.prod(a[states],axis=1)
    ok(len(states[0])<=32)
    return w,1.e-14*w+pad
def sqrtw(w):
    s=np.sqrt(w[0])
    return s,2.e-14*s+1.e-75
def rows(d):
    return d[0][:,None],d[1][:,None]
def cols(d):
    return d[0][None,:],d[1][None,:]
def sl(d,i,j):
    return d[0][i:j],d[1][i:j]
def Wdata(data,nu):
    W,R=[np.ascontiguousarray(data[:,:,nu,j]) for j in range(2)]
    safe(W);safe(R);ok(np.all(R>=0))
    n=len(W)
    A=W[:,:n];B=R[:,:n]
    ok(np.all(np.abs(A-A.T)<=1.00000001*(B+B.T)+pad),'gate symmetry')
    return W,R
def block_trace(b,state,data,hx,ec,ef):
    n=len(data);d=weights(b,state)
    op,gamma,h4,w2,tail,far=weight_stats(b,hx,ec,ef,CUT)
    print('tails',hx,ec,ef,op,gamma,h4,w2,tail,far,flush=True)
    t=sqrtw(d);result=[]
    for nu in range(2):
        if hasattr(data,'moments'):
            W,G=data.moments(nu,d,n,globals())
            def scale(Q):
                return mul(mul(Q,rows(sl(t,0,n))),cols(sl(t,0,n)))
            A=scale(W);R=scale(G)
        else:
            W=Wdata(data,nu)
            T=mul(mul(W,rows(sl(t,0,n))),cols(t))
            A=(T[0][:,:n],T[1][:,:n]); X=(T[0][:,n:],T[1][:,n:])
            R=dot(X,tr(X))
        A2=dot(A,A)
        # Tr A^4, Tr A²R, Tr R², Tr AR, Tr R, Tr A³, Tr A², Tr A
        def ip(P,Q):
            c,r=mul(P,tr(Q))
            # non-directed sums: bound arbitrarily ordered sums by gamma_(n*n)
            m=c.size;ok(m<10**8)
            e=1.e-15*(m+1)
            err=(r.sum()+e*np.abs(c).sum())*(1+e)+1.e-140
            return float(np.nextafter(c.sum()-err,-np.inf)),float(np.nextafter(c.sum()+err,np.inf))
        z=[ip(A2,A2),ip(A2,R),ip(R,R),ip(A,R),diag_sum(R),ip(A2,A),diag_sum(A2),diag_sum(A)]
        lo,hi=([D.from_float(p[j]) for p in z] for j in (0,1))
        a4,a2r,r2,ar,r0,a3,a2,a1=hi
        ok(all(abs(v)<D("1e20") for v in lo+hi),"C1 range")
        g=D.from_float(gamma); c=D.from_float(op)
        base=a4+4*a2r+2*r2
        # For the unseen columns S, 0 <= S <= gamma A in Loewner order.
        delta=4*g*a3+4*g*ar+2*g*g*a2
        middle=4*c*(ar+g*a2)+4*c*c*(r0+g*a1)
        upper=base+delta+middle+D.from_float(h4)+D('1e-25')
        lower=max(D(0),lo[0]+4*lo[1]+2*lo[2]-D('1e-25'))
        print('C1',str(b),hx,nu,'base/outer/middle/B4',*[float(t) for t in (base,delta,middle,h4)],'interval',float(lower),float(upper),flush=True)
        result.append((lower,upper))
    return result
def shift(B,side):
    # Symmetric upper or lower bound in quadratic form. Each symmetric
    # matrix entry lies in both enclosures, so use the smaller radius.
    x,r=B
    upper=np.triu(r<=r.T,1)
    use=(upper | np.tril(~upper.T))
    cen=np.where(use,x,x.T)
    eps=np.minimum(r,r.T)
    q=eps.sum(axis=1)*(1+1.e-10)+pad
    diag=np.diag_indices(len(cen))
    cen[diag]=np.nextafter(cen[diag]+side*q,side*np.inf)
    ok(np.array_equal(cen,cen.T) and len(cen)<10000)
    return cen,np.zeros_like(cen)
def ritz(b,state,data):
    n=len(data);d=weights(b,state);result=[]
    for nu in range(2):
        if hasattr(data,'moments'):
            N,H=data.moments(nu,d,0,globals())
        else:
            W=Wdata(data,nu)
            N=(W[0][:,:n],W[1][:,:n])
            H=dot(mul(W,cols(d)),tr(W))
        N=shift(N,1)
        H=shift(H,-1)
        # scipy is solely a source of trial directions.
        y,V=eigh((H[0]+H[0].T)*.5,(N[0]+N[0].T)*.5)
        safe(V);V=(V,np.zeros_like(V))
        def red(B):
            cen,rad=dot(tr(V),dot(B,V))
            off=np.abs(cen)+rad; np.fill_diagonal(off,0)
            q=(off.sum(axis=1)+np.diag(rad))*(1+1.e-11)+pad
            return bound((np.diag(cen),q))
        nl,nh=red(N);hl,hh=red(H)
        ok(nl.min()>0,'definite trial space')
        ys=np.sort(np.maximum(0,np.nextafter(hl/nh,-np.inf)))[::-1]
        print('C2',str(b),nu,len(ys),'Gram floor',nl.min(),'mu0',ys[0],'sum2',ys@ys,flush=True)
        result.append([str(D.from_float(float(t))) for t in ys])
    return result
def pack(b,S,L):
    out={'beta':str(b),'T24':[]}
    avg=[[sum(pair[k] for pair in block)/2 for k in range(2)] for block in S]
    err=D('1e-20')
    out['w224']=str(avg[1][1]+err)
    for n in range(2):
        top=avg[0][1]+(-1)**n*avg[1][1-n]+err
        base=avg[0][0]+(-1)**n*avg[1][n]-err
        v=[D(x) for x in L[n]]
        ok(0 < len(v) < 10000 and D(0)<=v[-1]<=v[0]<D("1e8") and all(i>=j for i,j in zip(v,v[1:])) and abs(top)+abs(base)<D("1e20"),"C2 range")
        gap=top-sum(x*x for x in v)
        ok(gap>=0,'incompatible bounds')
        r=v[0]*v[0]+gap
        boxes=[]
        for t in (2,3,4):
            q=sum(x**t for x in v[1:])
            low=max(q+v[0]**t,base if t==2 else D(0))
            high=q+[None,None,r,r*r.sqrt(),r*r][t]
            ok(high+err>=low)
            boxes.append([str(max(D(0),low-err)),str(high+err)])
        print('T24',str(b),n,'delta',float(gap),[[float(x) for x in row] for row in boxes],flush=True)
        out['T24'].append(boxes)
    return out
CUT=int(os.environ.get("PROFCUT","20"))
def main(argv):
    part,root,out,ec,ef,*betas=argv
    out=Path(out);ec,ef=int(ec),int(ef); start=time.time()
    for k,t in enumerate(betas):
        b=D(t);ok(0<=b<=3)
        dest=out/(part+'_'+t+'.json')
        if part=='c2':
            a,w=load(root,k,2,4,0,ec,ef)
            dest.write_text(json.dumps(ritz(b,a,w)))
        elif part in ('c10','c11'):
            hx=int(part[-1])
            a,w=load(root,k,2,2,hx,ec,ef)
            vals=block_trace(b,a,w,hx,ec,ef)
            dest.write_text(json.dumps(vals,default=str))
        elif part=='final':
            S=[json.loads((out/('c1%d_'%i+t+'.json')).read_text()) for i in range(2)]
            S=[[[D(z) for z in pair] for pair in block] for block in S]
            L=json.loads((out/('c2_'+t+'.json')).read_text())
            dest.write_text(json.dumps(pack(b,S,L),indent=2))
        else:raise ValueError(part)
        print('finished',part,t,'elapsed',time.time()-start,flush=True)
if __name__=='__main__':main(sys.argv[1:])
