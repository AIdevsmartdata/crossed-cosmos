"""Theorem 5.1: the estimates of the proof, evaluated in double precision on a grid of angles.

k(a,b) = [e^{B cos(a-b)} - e^{B cos(a+b)}]/(2 pi I_1(B)),  omega = (pi/2) k^28/(sin a sin b),  R = omega k^4 (product of the two kernels),
T = k^2 R k^2,  G = sum n^2 q_n^28,  eps = 0.1,  O = [eps, pi-eps],  gamma = 1/(2(1-eps)),  s = sqrt(B log B).
All kernels are products of positive kernels, so there is no cancellation.  Columns:
 l+/G and G/B^{3/2}                    Lemma 5.3(a): both stay between positive constants;
 norm k   sup_a int k(a,b) e^{s|a-b|} db / exp(gamma s^2/B)                 Lemma 5.3(b), first bound: at most 3;
 norm R   sup_a int_O R(a,b) e^{s|a-b|} db / ((G/B) exp(3.5 gamma s^2/B))   Lemma 5.3(b), second bound: bounded for fixed eps
          (for large B at most about 2 x 14/sin^2(eps), which is 2800);
 4J/l+ >= 1 - l-/l+, where J = (psi 1_{<pi/2}, T 1_{>pi/2} psi);
 rate     -log(J/l+)/sqrt(B log B): its lower limit for B -> infinity is at least 2 pi/sqrt 15 = 1.6223.
In double precision 1 - l-/l+ is lost in rounding for larger B; see removed_characters.py.
Run: python -I removed_proof.py
"""
import math
import numpy as np
from scipy.special import ive

print('    B     l+/G    G/B^1.5     norm k   norm R      1-l-/l+       4J/l+       rate')
for B in (32, 64, 128, 256):
    N = 1200; h = math.pi/N; t = (np.arange(N)+.5)*h; n = np.arange(1, 400); q = ive(n, B)/ive(1, B)
    k = (np.exp(B*(np.cos(t[:, None]-t[None])-1))-np.exp(B*(np.cos(t[:, None]+t[None])-1)))/(2*math.pi*ive(1, B))
    k2 = k@k*h; k4 = k2@k2*h; k8 = k4@k4*h; k28 = k8@k8@k8@k4*h**3; omega = math.pi/2*k28/np.outer(np.sin(t), np.sin(t)); R = omega*k4
    T = k2@R@k2*h*h; T = (T+T.T)/2; G = float((n*n*q**28).sum())
    even = (T+T[::-1, ::-1]+T[:, ::-1]+T[::-1, :])/4*h; odd = (T+T[::-1, ::-1]-T[:, ::-1]-T[::-1, :])/4*h
    e, v = np.linalg.eigh(even); lp = e[-1]; psi = np.abs(v[:, -1]); lm = np.linalg.eigvalsh(odd)[-1]
    s = math.sqrt(B*math.log(B)); eps = .1; gamma = 1/(2*(1-eps)); w = np.exp(np.minimum(s*np.abs(t[:, None]-t[None]), 650.))
    nk = (k*w*h).sum(1).max()/math.exp(gamma*s*s/B); O = (t >= eps) & (t <= math.pi-eps)
    nr = (R*w*h)[np.ix_(O, O)].sum(1).max()/(G/B*math.exp(3.5*gamma*s*s/B)); left = t < math.pi/2; J = float((psi*left)@(T*h)@(psi*~left))
    print(f'{B:5d}  {lp/G:7.4f}  {G/B**1.5:8.6f}  {nk:8.4f}  {nr:8.4f}   {1-lm/lp:.4e}   {4*J/lp:.4e}   {-math.log(J/lp)/s:.4f}')
