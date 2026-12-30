"""Integrates dF/dt (midpoint rule, step 1 in A) and compares the free box of side 2n with 16 boxes of side n with pinned walls, at the same t.
D(A) = 16[F_n(A/4)-F_n(0)] + (plaquettes of the walls) - [F_2n(A)-F_2n(0)]; the wall plaquettes give beta(1-cos t)(Q_2n-16 Q_n), Q_L=L^2(L-1)^2.
The column 2D/A^2 tends to J_n-J_2n as A tends to 0. Labels: libre = free, murs = pinned walls."""
import re,collections,math
d=collections.defaultdict(list)
for l in open('box_flux.out.txt'):
    m=re.match(r'L=(\d+) b=([\d.]+) grp=(\d) t=([\d.]+) A=([\d.]+) dF/dt=([-\d.]+) \(([\d.]+)\)',l)
    if m: L,b,g,t,A,f,e=m.groups(); d[(int(g),float(b),int(L),round(float(t),5))].append((float(f),float(e)))
Q=lambda L:L*L*(L-1)**2
def moy(v): w=[1/max(e,1e-9)**2 for f,e in v]; return sum(f*x for (f,e),x in zip(v,w))/sum(w), sum(w)**-.5
for g in (2,1):
  for b in sorted({k[1] for k in d if k[0]==g}):
    for n in (2,3):
      ts=sorted(k[3] for k in d if k[:3]==(g,b,2*n)); h=1/(2*n)**2; F=G=0.;vF=vG=0.; out=[]
      for i,t in enumerate(ts):
        if abs(t-(i+.5)*h)>1e-4 or (g,b,n,t) not in d: break
        f,e=moy(d[(g,b,2*n,t)]); F+=f*h; vF+=(e*h)**2
        f,e=moy(d[(g,b,n,t)]); G+=16*f*h; vG+=(16*e*h)**2; A=i+1; T=A*h
        Gm=G+b*(1-math.cos(T))*(Q(2*n)-16*Q(n)); D=Gm-F; er=(vF+vG)**.5
        if A in (1,2,4,8,10,12,16,20,24): out.append((A,F,Gm,D,er,2*D/A**2,2*er/A**2))
      if out:
        print('grp=%d beta=%.1f n=%d->%d'%(g,b,n,2*n))
        for o in out: print('  A=%2d F_libre=%8.3f F_murs=%8.3f  D=%7.3f (%.3f)  2D/A^2=%.4f (%.4f)  exp(-F_libre)=%.2e'%(o+(math.exp(-o[1]),)))
