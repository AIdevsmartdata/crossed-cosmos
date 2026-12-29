# Error e^{-cP} of input (I2) at Gaussian order, one and two blocking steps of size 3 (Sections 7 and 11): the fibre part f(q) is smooth in the coarse momentum,
# so its sum over a grid of period P depends on the twist only exponentially little. f(q) = -1/2 sum_m log lambda((q+2 pi m)/L) - 1/2 log lambda_c(q) - 1/2 log det_T(P_T Sigma_B(q) P_T).
# Run: python3 -I check_blocking_gaussian_3d.py   (needs numpy)
import numpy as np, itertools, time
t0=time.time()
def f(q,L):
    # q : (N,3) ; returns f(q) up to a constant
    ms=np.array(list(itertools.product(range(L),repeat=3)))
    out=np.zeros(len(q)); h=(L-1)//2; s=np.arange(-h,h+1); t=np.arange(L)
    for a in range(0,len(q),64):
        Q=q[a:a+64]; k=(Q[:,None,:]+2*np.pi*ms[None])/L            # (B,M,3)
        d=np.exp(1j*k)-1; lam=(abs(d)**2).sum(-1)
        u=np.prod(np.exp(1j*k[...,None]*s).sum(-1)/L,-1)
        v=np.exp(1j*k[...,None]*t).sum(-1)
        M=u[...,None]*v                                           # coefficient of component i
        # covariance of B: sum_k M_i conj(M_j) (delta_ij - d_i conj d_j/lam)/lam
        T=np.einsum('bmi,bmj,ij,bm->bij',M,M.conj(),np.eye(3),1/lam)
        md=M*d; T=T-np.einsum('bmi,bmj,bm->bij',md,md.conj(),1/lam**2)
        dc=np.exp(1j*Q)-1; lc=(abs(dc)**2).sum(-1); n=dc/np.sqrt(lc)[:,None]
        PT=np.eye(3)[None]-np.einsum('bi,bj->bij',n,n.conj())
        S=PT@T@PT+np.einsum('bi,bj->bij',n,n.conj())              # det_T = det(S)
        out[a:a+64]=-.5*np.log(lam).sum(1)-.5*np.log(lc)-.5*np.log(np.linalg.det(S).real)
    return out
def total(P,sh,L):
    g=[2*np.pi*(np.arange(P)+c)/P for c in sh]
    q=np.stack(np.meshgrid(*g,indexing='ij'),-1).reshape(-1,3)
    return f(q,L).sum()
def brut(P,sh):   # same sum with -1/2 log lambda only (no fibre): no exponential decay
    g=[2*np.pi*(np.arange(P)+c)/P for c in sh]
    q=np.stack(np.meshgrid(*g,indexing='ij'),-1).reshape(-1,3)
    return -.5*np.log((4*np.sin(q/2)**2).sum(-1)).sum()
A=(0,0,.5); B=(.5,0,.5); C=(.5,.5,.5)
for L in (3,9):
    print("L = p^J =",L)
    for P in ((2,4,6,8,10,12) if L==3 else (2,4,6)):
        a,b,c=[total(P,s,L) for s in (A,B,C)]
        print("  P=%2d  differences between twists: %.2e  %.2e   | without fibre: %.2e"%(P,a-b,a-c,brut(P,A)-brut(P,C)))
q=np.array([[1e-3,0,0],[1e-3,2e-3,0],[1e-3,1e-3,1e-3],[.01,.02,.03],[.1,.2,.3]])
print("f near q=0 (finite, no singularity):",f(q,3)-f(np.array([[1e-3,0,0]]),3))
print("time",round(time.time()-t0,1),"s")
