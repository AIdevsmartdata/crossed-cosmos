"""Numbers in the proof of the proposition for a=b=2, beta>=7 (Section 6)."""
import numpy as np
from scipy.special import ive
def rho(v): return ive(2,v)/ive(1,v)
def lA(v): return np.log(ive(1,v)/(v/2))+v
def logM(b): t=np.linspace(.5,8*b,300); r=rho(t); return (lA(t)-t*r+2*b*r+2*b*r*r).max()
def lower_m(b): s=31/160/b; return 1-1.5*s-23.5*s*s-np.exp(2*b-logM(b))
def B(b): e=np.sqrt(7*b/(7*b+6)); return b*e-b*e*e/(24*b+3)
print('beta=7: m >=',round(lower_m(7),4),' B/beta =',round(B(7)/7,4))
b=np.linspace(7,40,60); g=b-np.array([B(x) for x in b]); d=b*(1-np.array([lower_m(x) for x in b]))
print('beta-B increasing:',bool((np.diff(g)>0).all()),' beta(1-lower bound) decreasing:',bool((np.diff(d)<0).all()),' least margin:',(g-d).min())
G=lambda L,M:(1/((2-2*np.cos(2*np.pi*np.arange(L)/L))[:,None]+(2-2*np.cos(2*np.pi*np.arange(M)/M))[None,:]+2)).mean()
print('160 G(4,4) =',160*G(4,4),' largest other even periods:',max(G(L,M) for L in (4,6,8,12) for M in (4,6,8,12) if (L,M)!=(4,4))*160)
y=np.linspace(.5,10,20000); print('120 min (e^{y/2}-1)/y^2 =',120*((np.exp(y/2)-1)/y**2).min())
