"""Sharp optimization of X3^4/X4^3 from a moment pair and excited-state floors.
Use the command line of resserre.py, e.g. python3 -I optimum.py FILES --flux-parts 3.
"""
import argparse
import hashlib
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import propagation as p
import resserre as ext
from propagation import D, I, ZERO, ONE, check, show
from resserre import forest, insert_modes, label, load


def sign_ratio(U,L,mu):
    """Scale x_i = y_i^2 U / f(2). For v=sum x_i^(3/2)>=L>U^(3/2)/sqrt(2),
    minimizing sum x_i^2 fixes x_i=mu[i-1]^2 at all i>=2. See METHODE.md.
    """
    check(U>0 and L>0,'nonpositive moment')
    if ((I(L)/U)**2).l <= (I(U)/2).h:
        return I(100)
    C = I(U)-sum((I(x)**2 for x in mu[1:]),I(0))
    M3 = sum((I(x)**3 for x in mu[1:]),I(0))
    M4 = sum((I(x)**4 for x in mu[1:]),I(0))
    lo,hi = (C/2).h,C.l
    if mu:
        lo = max(lo,(I(mu[0])**2).h)
    if lo>hi or lo<=0:
        return I(100)
    def h(a):
        return I(a).pow32()+(C-a).pow32()+M3
    if h(lo).h>L:
        return I(100)
    for _ in range(38):
        x = (lo+hi)/2
        if h(x).h<=L:
            lo=x
        else:
            hi=x
    # h(a)^4/g(a)^3 is nonincreasing for a>=C/2 and a>=all fixed floors.
    g = I(lo)**2 + (C-lo)**2 + M4
    return h(lo)**4 / g**3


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
    for path in (__file__,ext.__file__,p.__file__):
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
