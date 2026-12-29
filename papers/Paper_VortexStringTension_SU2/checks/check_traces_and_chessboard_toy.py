# Toy model with exact sums (N=1, short links frozen, long links in {1,i,-1,-i}): Lemma 3(a),(c),(d), symmetry M<->t,
# the chessboard step of Lemma 5 on a 2x2 torus, the identity behind (20), and the exponent 2 of sigma in this model (Section 9 (i)).
# Run: python3 -I check_traces_and_chessboard_toy.py      (needs numpy)
"""Weight of a link c: exp(-beta s(c)), s(+-1)=0, s(+-i)=2; weight of a plaquette: exp(-beta(1 - tau Re(c c c^-1 c^-1))).
The model is reflection positive and symmetric under 3<->4, and S_* = 2 (one plaquette of sign -1, the other links 1)."""
import numpy as np, itertools, time, math
t0=time.time()
C=np.array([1,1j,-1,-1j])
def s(c): return np.where(np.abs(C[c].imag)>.5,2.0,0.0)
IDX=np.arange(4)
RE=np.array([1.0,0,-1.0,0])   # Re(i^k)
def transfer(M,beta,tw=0):
    """T_M(c,c') on Z_4^M; tw=1: one plaquette of sign -1 (column x=0)."""
    st=np.array(list(itertools.product(range(4),repeat=M)))          # states (c_1..c_M)
    w=np.exp(-beta*s(IDX))
    # for each h=c-c': g(h)=sum_d prod w(d_x) prod exp(-beta(1-tau Re i^(h_x+d_{x+1}-d_x)))
    P=np.exp(-beta*(1-RE[(IDX[:,None,None]+IDX[None,None,:]-IDX[None,:,None])%4]))   # P[h,d,d']
    Pm=np.exp(-beta*(1+RE[(IDX[:,None,None]+IDX[None,None,:]-IDX[None,:,None])%4]))
    A=[np.sqrt(w)[:,None]*P[h]*np.sqrt(w)[None,:] for h in range(4)]
    Am=[np.sqrt(w)[:,None]*Pm[h]*np.sqrt(w)[None,:] for h in range(4)]
    g=np.zeros(4**M)
    for k,h in enumerate(st):
        X=Am[h[0]] if tw else A[h[0]]
        for x in h[1:]: X=X@A[x]
        g[k]=np.trace(X)
    pw=4**np.arange(M-1,-1,-1)
    D=((st[:,None,:]-st[None,:,:])%4)@pw
    e=np.exp(-0.5*beta*s(st).sum(1))
    return e[:,None]*g[D]*e[None,:]
def flux(M):
    """C_3: changes the sign of the link c_M (seam)."""
    st=np.array(list(itertools.product(range(4),repeat=M)));pw=4**np.arange(M-1,-1,-1)
    st2=st.copy();st2[:,-1]=(st2[:,-1]+2)%4
    return st2@pw
def spectra(M,beta):
    T=transfer(M,beta);p=flux(M);n=len(p)
    rep=np.where(np.arange(n)<p)[0]
    Tp=T[np.ix_(rep,rep)]+T[np.ix_(rep,p[rep])];Tm=T[np.ix_(rep,rep)]-T[np.ix_(rep,p[rep])]
    a=np.linalg.eigvalsh((Tp+Tp.T)/2)[::-1];b=np.linalg.eigvalsh((Tm+Tm.T)/2)[::-1]
    return a,b
print('--- (2) trace inequalities, toy model')
for beta in (0.7,1.5,3.0):
    Mx=5;sp={M:spectra(M,beta) for M in range(1,Mx+1)}
    mn=min(min(a.min(),b.min()) for a,b in sp.values());
    lam={M:sp[M][0][0] for M in sp};mu={M:sp[M][1][0] for M in sp}
    tr=lambda M,t,e:np.sum(np.clip(sp[M][e],0,None)**t)
    sym=max(abs(tr(M,t,e)/tr(t,M,e)-1) for M in sp for t in sp for e in (0,1))
    x=lambda M,t:tr(M,t,0)/lam[M]**t-1
    r=lambda M,t:tr(M,t,1)/tr(M,t,0)
    a1=max(r(M1+M2,t)/(r(M1,t)*r(M2,t)*(1+x(t,M1))*(1+x(t,M2))) for M1 in sp for M2 in sp if M1+M2<=Mx for t in sp)
    De={M:math.log(lam[M]/mu[M]) for M in sp}
    a2=max(De[M]*(t1-t2)-(-math.log(r(M,t1))+math.log(1+x(M,t2))) for M in sp for t1 in sp for t2 in sp if t2<t1)
    a3=max(-math.log(r(M,t1))-(M*De[t1]+math.log(1+x(t1,M))) for M in sp for t1 in sp)
    print(f'beta={beta}: smallest eigenvalue {mn:.1e}; symmetry M<->t {sym:.1e}; max of the ratio in Lemma 3(a) {a1:.4f} (<=1); Lemma 3(c) {a2:.2e} (<=0); Lemma 3(d) {a3:.2e} (<=0)')
    print('    Delta(M)/M =',' '.join(f'{De[M]/M:.6f}' for M in sp),f'  tanh bound: {-math.log(math.tanh(beta)):.6f}')
print('--- (5) exponent of sigma, toy model: -log(Delta(M)/M)/beta')
for beta in (4.,6.,8.):
    a,b=spectra(4,beta);print(f'beta={beta}: {-math.log(math.log(a[0]/b[0])/4)/beta:.4f}   prefactor: (Delta(4)/4) e^(2beta) = {math.log(a[0]/b[0])/4*math.exp(2*beta):.4f}')
print(f'time {time.time()-t0:.1f} s')
# (1),(3),(4): 2x2 torus and blocks
print('--- (1) Z[tau] on the 2x2 torus, sum over 4^8 configurations')
beta=1.3
c=np.array(list(itertools.product(range(4),repeat=8)),dtype=np.int8)   # links (x,mu): x=(i,j), i,j in {0,1}; number 2*(2i+j)+mu
def L(i,j,mu): return c[:,2*(2*(i%2)+(j%2))+mu].astype(int)
cases=[(i,j) for i in range(2) for j in range(2)]
hol={q:RE[(L(q[0],q[1],0)+L(q[0]+1,q[1],1)-L(q[0],q[1]+1,0)-L(q[0],q[1],1))%4] for q in cases}
links=sum(s(c[:,k].astype(int)) for k in range(8))
def Z(tau): return np.exp(-beta*(links+sum(1-tau[q]*hol[q] for q in cases))).sum()/4**8
vals={}
for sg in itertools.product((1,-1),repeat=4): vals.setdefault(int(np.prod(sg)),[]).append(Z(dict(zip(cases,sg))))
for k in vals: print(f'   product {k:+d}: {len(vals[k])} choices, relative spread {max(vals[k])/min(vals[k])-1:.1e}, value {vals[k][0]:.8f}')
a,b=spectra(2,beta); print(f'   by the transfer matrix: Z0={(a**2).sum()+(b**2).sum():.8f} Z1={(a**2).sum()-(b**2).sum():.8f}  (normalisation: /4^4 per step x2)',)
Y=np.mean([np.mean(v) for v in vals.values()])
print('--- (3) chessboard on the 2x2 torus: max over U of E_Q[exp(beta S_U)] / Y^(-|U|/4)')
sl=[s(c[:,k].astype(int)) for k in range(8)]
def Sq(q,tau):
    i,j=q;ls=[(i,j,0),(i+1,j,1),(i,j+1,0),(i,j,1)]
    return (1-tau*hol[q])+0.5*sum(s(L(*l)) for l in ls)
mx=0
for r_ in range(5):
    for U in itertools.combinations(cases,r_):
        tot=0
        for sg in itertools.product((1,-1),repeat=4):
            ta=dict(zip(cases,sg));S={q:Sq(q,ta[q]) for q in cases}
            tot+=np.exp(-beta*sum(S[q] for q in cases if q not in U)).sum()/4**8/16
        mx=max(mx,(tot/Y)/Y**(-r_/4))
print(f'   maximum {mx:.6f} (must be <= 1, equality for U empty and U full)')
print(f'time {time.time()-t0:.1f} s')

print('--- (4) identity behind (20): 4x4 torus, four 2x2 blocks, one sign per block; exact contraction')
beta=1.3;w=np.exp(-beta*s(IDX))
def kernel(sg):
    """Z_B^sg (bottom, top, left, right): each side = 2 links = index 0..15; sum over the 4 inner links."""
    f=lambda ta:np.exp(-beta*(1-ta*RE))
    # plaquette (bottom b, right d, top h, left g): i^(b+d-h-g)
    P=lambda ta:f(ta)[(IDX[:,None,None,None]+IDX[None,:,None,None]-IDX[None,None,:,None]-IDX[None,None,None,:])%4]
    P1=P(sg);P0=P(1)
    # inner links: v0=(1,0,4), v1=(1,1,4), h0=(0,1,3), h1=(1,1,3)
    # plaquettes: q00(b0,v0,h0,g0) q10(b1,d0,h1,v0) q01(h0,v1,t0,g1) q11(h1,d1,t1,v1)
    W=np.diag(w)
    A=np.einsum('bvhg,vV,hH->bVHg',P1,W,W)      # q00 with the weights of v0,h0
    B=np.einsum('bdhv,hH->bdHv',P0,W)           # q10 with the weight of h1
    Cc=np.einsum('hvtg,vV->hVtg',P0,W)          # q01 with the weight of v1
    D=P0                                        # q11
    low=np.einsum('avhg,bdHv->abdhHg',A,B)      # (b0,b1,d0,h0,h1,g0)
    high=np.einsum('hvtG,HDTv->hHDtTG',Cc,D)    # (h0,h1,d1,t0,t1,g1)
    K=np.einsum('abdhHg,hHDtTG->abtTgGdD',low,high)
    return K.reshape(16,16,16,16)
Zp,Zm=kernel(1),kernel(-1)
w2=np.kron(w,w)                                 # weight of a side of 2 links (counted once: bottom and left)
def torus(K4):
    K=[k*w2[:,None,None,None]*w2[None,None,:,None] for k in K4]   # [bottom,top,left,right]
    # blocks (0,0),(1,0),(0,1),(1,1)
    r0=np.einsum('abgd,ABdg->aAbB',K[0],K[1]);r1=np.einsum('abgd,ABdg->aAbB',K[2],K[3])
    return np.einsum('aAbB,bBaA->',r0,r1)
P_,M_=(Zp+Zm)/2,(Zp-Zm)/2
Yb=torus([P_]*4);Db=torus([M_]*4)
a,b_=spectra(4,beta)
print(f'   Y  : blocks {Yb:.10e}  transfer {(np.clip(a,0,None)**4).sum():.10e}')
print(f'   (Z0-Z1)/2 : blocks {Db:.10e}  transfer {(np.clip(b_,0,None)**4).sum():.10e}')
X=M_/P_;print(f'   r = {Db/Yb:.10f} ; X_B between {X.min():.4f} and {X.max():.4f}, |X_B| <= 1 : {bool(np.abs(X).max()<=1)}')
print(f'time {time.time()-t0:.1f} s')
