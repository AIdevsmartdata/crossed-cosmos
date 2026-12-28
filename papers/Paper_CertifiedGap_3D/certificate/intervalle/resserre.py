"""Refinement of the YM55 certificate on intervals and at single nodes.
python3 -B -I resserre.py --left 0 --right 2.4 --tree zero.json ... C3_cellules.json
See METHODE.md. Uses the interpolation and interval arithmetic of propagation.py.
"""
import argparse
import hashlib
import json
import math
import sys
from pathlib import Path
from functools import lru_cache

sys.path.insert(0,str(Path(__file__).resolve().parent))
import propagation as p
from propagation import D, I, ZERO, ONE, check, character, show


def load(paths):
    """Optional C4 files bound individual modes by log-affine functions."""
    modes,other = [],[]
    for path in paths:
        contents = Path(path).read_bytes()
        if b'"mu44_raw_a"' not in contents:
            other.append(path)
            continue
        print('SHA256',hashlib.sha256(contents).hexdigest(),path)
        data = json.loads(contents,parse_int=D,parse_float=D)
        for row in data if isinstance(data,list) else [data]:
            a,b = p.coord(row['a']),p.coord(row['b'])
            v,w = row['mu44_raw_a'],row['mu44_raw_b']
            check(a<b and len(v)==len(w)==2,'C4 cell',a,b)
            mode = []
            for x,y in zip(v,w):
                check(len(x)==len(y) and len(x)>1,'C4 shape',a,b)
                mode.append([(p.dec(u),p.dec(t)) for u,t in zip(x,y)])
                check(all(min(pair)>=0 for pair in mode[-1]),'C4 sign',a,b)
            modes.append((a,b,mode))
    G = p.Grid(*p.read(other))
    G.cuts.extend(x for a,b,_ in modes for x in (a,b))
    G.modes = modes
    return G


def insert_modes(S,l,r,m):
    for a,b,mode in S.G.modes:
        if a<=l and r<=b:
            for row,items in zip(m,mode):
                lower = []
                for u,v in items:
                    if min(u,v)<=0:
                        lower.append(ZERO)
                        continue
                    f,g = I(u).log(),I(v).log()
                    lower.append(min((p.affine(a,b,f,g,x)-S.shift(x)/2).exp().l
                                     for x in (l,r)))
                # Sorting the mode-by-mode lower bounds gives ordered lower
                # bounds on the full spectrum. Only excited states are needed.
                for k,v in enumerate(sorted(lower,reverse=True)[1:]):
                    if k>=len(row):
                        row.append(v)
                    else:
                        row[k] = max(row[k],v)


@lru_cache(None)
def forest(l,r):
    """Improved analytic Ritz trial, with up to 7 plaquettes per product.
    Projecting the trivial electric representation on a forest of internal
    links divides the squared norm by 4 per link. Weighted Cauchy applied
    to D^{-1} bounds the loss per tree edge by min(1,4u2/((3+u2)u1^2)).
    """
    if l<=0:
        return ZERO
    def u(n):
        return I((character(l,n)/character(r,0)).l,
                 (character(r,n)/character(l,0)).h)
    u1,u2,u3 = u(1),u(2),u(3)
    m,q = 2*u1,1+3*u2
    v = q-m**2
    if v.l<=0 or u1.l<=0:
        return ZERO
    tree = min(ONE,(4*u2/((3+u2)*u1**2)).l)
    extra = min(ONE,(u2/(u1**2)).l)
    total = I(0)
    z = I(r)**2/24
    for k in range(1,8):
        n1 = (q/2)**(k-1) * u1**(15-k) * ((m+2*u3)*u1-(q/2)**2)
        err = I(max(n1.h,n1.l.copy_negate())) + (2**(k+3))*z**(15-k)
        leading = m**(k-1)*v
        lower = max(ZERO,(leading-err).l)
        if k==1:
            norm = (leading+err).h
        power = I(u1.l)**(4*k)*I(tree)**(k-1)*I(extra)**(k*k//4-k+1)
        total += math.comb(14,k-1)*power*I(lower)**2
    vacuum = (1-u1**16-2*z**16).l
    return max(ZERO,min(vacuum,(total/norm).l))


def sign_ratio(U,L,mu):
    """An upper bound on X3^4/X4^3 for one sign.
    Cauchy forces X4 to have an excited contribution if X3 has one.
    """
    c = (I(U)-sum((I(x)**2 for x in mu[1:]),I(0))).h
    M = sum((I(x)**3 for x in mu[1:]),I(0)).h
    check(c>0,'nonpositive top bound')
    lo,hi = (I(c)/2).h,c
    def h(a):
        return (I(a).pow32()+(I(c)-a).pow32()+M).h
    if ((I(L)/U)**2).l<=lo or h(lo)>L:
        return I(100)
    for _ in range(38):
        x = (lo+hi)/2
        if h(x)<=L:
            lo=x
        else:
            hi=x
    rho = I((((I(c)-lo).pow32()+M)/I(lo).pow32()).h)
    # If t is the actual excited mass at time 3 divided by the ground term,
    # the fourth-power tail is >= t^2/T. The last choice makes the resulting
    # rational bound increasing on [0,rho] by direct differentiation.
    T = I(max((I(U)/lo-1).h, ((3*rho+rho**2)/2).h))
    check(T.l>0,'empty tail')
    return (1+rho)**4 / (1+rho**2/T)**3


def verify(S,l,r,args):
    t,w2 = S.count24(l,r)
    A,B,C = [(I(p.flux(t,k))/2).h for k in range(3)]
    H2 = (2*I(A)**2).h
    if l==r and l in S.G.t:
        z = (96*p.logc0(l)-S.shift(l)).exp()
        H2 = min(H2, (S.point_h2(l)*z).h)
        if l in S.G.charges:
            A = min(A,(I(S.G.charges[l][0])*z.sqrt()).h)
    G3 = min(B, ((2*I(A)).pow32()/2).h)
    H3 = (I(B)**2+I(G3)**2).h
    W3 = S.lower3(l,r)
    check(W3>0,'no W3 lower bound',l,r)
    J = min(H2,C)
    ph = (((I(C)+J).pow32()+(I(C)-J).pow32())/(2*I(W3))).h
    U,L = min(S.X,(I(w2)+H2).h),(I(W3)-H3).l
    if L<=0:
        return D(99),ph
    m = S.mu44(l,r,args.plaquettes)
    insert_modes(S,l,r,m)
    if args.tree:
        v = (I(forest(l,r))*I(S.normalized_factor(l,r)).sqrt()).l
        for row in m:
            row.extend([ZERO]*max(0,15-len(row)))
            row[:15] = [max(u,v) for u in row[:15]]
    alpha = ZERO
    count = args.flux_parts
    for i in range(count):
        u0 = min(U,(I(w2)+(i+1)*I(H2)/count).h)
        u1 = (I(w2)-i*I(H2)/count).h
        for j in range(count):
            l0 = (I(W3)+j*I(H3)/count).l
            l1 = (I(W3)-(j+1)*I(H3)/count).l
            if u1<=0 or I(u0).pow32().h<l0 or I(u1).pow32().h<l1:
                continue
            q0 = sign_ratio(u0,l0,m[0])
            q1 = sign_ratio(u1,l1,m[1])
            alpha = max(alpha,((q0+q1)/2).log().h)
    check(alpha>0,'incompatible fluxes',l,r)
    return alpha,ph


def label(a,b):
    if a<=D('.0258') and b<=D('.10'):
        return '0.0258/0.100'
    return p.passes(a,b)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('paths',nargs='+')
    parser.add_argument('--left',type=p.coord)
    parser.add_argument('--right',type=p.coord)
    parser.add_argument('--step',type=p.dec,default=D('.005'))
    parser.add_argument('--details',action='store_true')
    parser.add_argument('--flux-parts',type=int,default=1)
    parser.add_argument('--plaquettes',action='store_true')
    parser.add_argument('--tree',action='store_true')
    parser.add_argument('--chords',action='store_true')
    parser.add_argument('--nodes',action='store_true')
    args = parser.parse_args()
    print('Command:',*sys.argv)
    for path in (__file__,p.__file__):
        print('SHA256',hashlib.sha256(Path(path).read_bytes()).hexdigest(),path)
    G = load(args.paths)
    left = args.left if args.left is not None else G.x[0]
    right = args.right if args.right is not None else G.x[-1]
    check(G.x[0]<=left<=right<=G.x[-1] and args.flux_parts>0 and args.step>0,'domain')
    print('left right pieces alpha<= phi<= threshold gap>=',flush=True)
    total = [ZERO,ZERO]
    success = True
    sections = {}
    pieces = p.pieces(G.cuts,left,right,args.step)
    if args.nodes:
        pieces = [(x,x) for x in G.x if left<=x<=right]
    check(pieces,'empty domain')
    for l,r in pieces:
        ab = p.bracket(G.x,(l+r)/2)
        check(ab and ab[0]<=l<=r<=ab[1],'T24 cut',l,r)
        if ab not in sections:
            S = p.Section(G,*ab)
            if args.chords:
                S.P = [[] for _ in range(6)]
                S.w2 = []
            sections[ab] = S,[]
        S, rows = sections[ab]
        al,ph = verify(S,l,r,args)
        rows.append((l,r,al,ph))
        if args.details:
            print('piece',l,r,show(al),show(ph),label(al,ph))
    for _,rows in sections.values():
        u,v = (max(row[k] for row in rows) for k in (2,3))
        total = list(map(max,total,[u,v]))
        a,b = rows[0][0],rows[-1][1]
        ok = all(label(x,y)!='FAIL' for _,_,x,y in rows)
        success &= ok
        marker = label(u,v)
        if marker=='FAIL' and ok:
            marker='mixed'
        print(a,b,len(rows),show(u),show(v),marker,'1/24' if ok else '-',flush=True)
        if not ok:
            for l,r,x,y in rows:
                if label(x,y)=='FAIL':
                    print('first failure',l,r,show(x),show(y))
                    break
    print('NODES' if args.nodes else 'TOTAL',left,right,*map(show,total),
          'PASS 1/24' if success else 'FAIL',flush=True)
    return 0 if success else 1


if __name__=='__main__':
    sys.exit(main())
