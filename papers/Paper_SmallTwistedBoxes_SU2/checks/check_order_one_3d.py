# Section 11: coefficient a1 of 1/beta in log Z_kappa - log Z^lin_kappa at the flat twisted field (Landau gauge); test that a1 = w1 |L| + O(n)
# with the same w1 for the twists, cubes n <= 9. The n = 9 values are hard-coded from a separate 6 s computation and are not recomputed here.
# Run: python3 -I check_order_one_3d.py   (needs numpy)
import numpy as np, itertools, math, time, sys
t0=time.time()
def qmul(a,b):
    w1,x1,y1,z1=a; w2,x2,y2,z2=b
    return np.array([w1*w2-x1*x2-y1*y2-z1*z2,w1*x2+x1*w2+y1*z2-z1*y2,w1*y2-x1*z2+y1*w2+z1*x2,w1*z2+x1*y2-y1*x2+z1*w2])
E=[np.array([0,1.,0,0]),np.array([0,0,1.,0]),np.array([0,0,0,1.])]
R3=np.zeros((3,3,3)); R4=np.zeros((3,)*4)
for a in range(3):
    for b in range(3):
        for c in range(3):
            R3[a,b,c]=qmul(qmul(E[a],E[b]),E[c])[0]
            for d in range(3): R4[a,b,c,d]=qmul(qmul(E[a],E[b]),qmul(E[c],E[d]))[0]
eps=-R3   # epsilon_{abc}
cr=np.array([[[eps[c,a,d] for d in range(3)] for c in range(3)] for a in range(3)])  # (e_a x u)_c = cr[a][c,d] u_d
def signs(kappa):
    # signs Ad(P_i) per colour (i,j,k): P1=i, P2=j, P0=i^k1 j^k2
    Ai=np.array([1,-1,-1]); Aj=np.array([-1,1,-1]); o=np.ones(3,int)
    return [(Ai if kappa[1] else o)*(Aj if kappa[2] else o),Ai,Aj]
def a1(L,kappa):
    s=signs(kappa); sites=list(itertools.product(*[range(l) for l in L])); idx={x:i for i,x in enumerate(sites)}; V=len(sites)
    def step(x,i):
        y=list(x); y[i]+=1; r=np.ones(3)
        if y[i]==L[i]: y[i]=0; r=s[i].astype(float)
        return idx[tuple(y)],r
    # everything is diagonal in colour: one matrix per colour
    G=[];G0=[];K=[];DGD=[]
    d0s=[]
    for c in range(3):
        d0=np.zeros((3*V,V)); s0=np.zeros((3*V,V)); d1=np.zeros((3*V,3*V))
        for x in sites:
            n=idx[x]
            st=[step(x,i) for i in range(3)]
            for i in range(3):
                y,r=st[i]; d0[3*n+i,y]+=r[c]; d0[3*n+i,n]-=1; s0[3*n+i,y]+=r[c]; s0[3*n+i,n]+=1
            for f,(i,j) in enumerate([(0,1),(0,2),(1,2)]):
                yi,ri=st[i]; yj,rj=st[j]
                d1[3*n+f,3*n+i]+=1; d1[3*n+f,3*yi+j]+=ri[c]; d1[3*n+f,3*yj+i]-=rj[c]; d1[3*n+f,3*n+j]-=1
        D0=d0.T@d0; g0=np.linalg.inv(D0)
        # Landau propagator: (d1^T d1 + d0 d0^T)^-1 - d0 g0^2 d0^T
        g=np.linalg.inv(d1.T@d1+d0@d0.T)-d0@(g0@g0)@d0.T
        G.append(g); G0.append(g0); K.append(s0@g0@d0.T); DGD.append(d0@g0@d0.T)
    # faces: 4 links (index, sign, rotation per colour)
    pairs=[(0,1),(0,2),(1,2)]
    def face(x,f):
        i,j=pairs[f]; n=idx[x]; yi,ri=step(x,i); yj,rj=step(x,j)
        return [3*n+i,3*yi+j,3*yj+i,3*n+j], np.array([np.ones(3),ri,-rj,-np.ones(3)])   # coefficients per colour
    x0=(0,0,0); tot=0.
    F0=[face(x0,f) for f in range(3)]
    # quartic
    q=0.
    for ix,cf in F0:
        C=np.zeros((4,4,3))
        for c in range(3): C[:,:,c]=cf[:,c][:,None]*cf[:,c][None]*G[c][np.ix_(ix,ix)]
        for w in itertools.combinations_with_replacement(range(4),4):
            co=1/np.prod([math.factorial(w.count(i)) for i in range(4)])
            i1,i2,i3,i4=w
            q+=co*(np.einsum('aacc,a,c',R4,C[i1,i2],C[i3,i4])+np.einsum('abab,a,b',R4,C[i1,i3],C[i2,i4])+np.einsum('abba,a,b',R4,C[i1,i4],C[i2,i3]))
    S4=-q
    # cubic: S3_f = sum_{i<j<k} b_i.(b_j x b_k) ; <S3^2> = sum_ff' (sum over complete pairings)
    trip=[(i,j,k) for i in range(4) for j in range(i+1,4) for k in range(j+1,4)]
    S33=0.
    allf=[face(x,f) for x in sites for f in range(3)]
    IX=np.array([a[0] for a in allf]); CF=np.array([a[1] for a in allf])      # (Nf,4), (Nf,4,3)
    perms=[(p,np.linalg.det(np.eye(3)[list(p)])) for p in itertools.permutations(range(3))]
    for ix,cf in F0:
        # H[c][a, f', b] = <b_a^c b'_b^c>
        H=[cf[:,c][:,None,None]*CF[None,:,:,c]*G[c][np.array(ix)][:,IX] for c in range(3)]   # (4,Nf,4)
        for t1 in trip:
            for t2 in trip:
                # sum_{abc,a'b'c'} eps_abc eps_a'b'c' <b1a b2b b3c b1a' b2b' b3c'>: each b1 pairs with a b' of the same colour
                for col,sg in perms:          # colours (col[0],col[1],col[2]) of the first three fields
                    for p,sp in perms:        # field r of vertex 1 <-> field p[r] of vertex 2; sign eps' = sg*sp
                        S33+=sp*(H[col[0]][t1[0],:,t2[p[0]]]*H[col[1]][t1[1],:,t2[p[1]]]*H[col[2]][t1[2],:,t2[p[2]]]).sum()
    # ghosts and measure
    m2=0.; haar=0.; m11=0.
    for e in range(3):
        C=np.array([G[c][e,e] for c in range(3)]); X=(4*(C-C.sum()))/12
        m2+=sum(X[c]*DGD[c][e,e] for c in range(3)); haar-=C.sum()/3
        # tr[cr_a K_ee' cr_b K_e'e] G_ee'^{ab}, K,G diagonal in colour -> a=b
        for a in range(3):
            for c in range(3):
                for d in range(3):
                    if cr[a][c,d]!=0:   # (cr_a)_{cd} K^d_{ee'} (cr_a)_{dc} K^c_{e'e}
                        m11+=(G[a][e]*cr[a][c,d]*K[d][e]*cr[a][d,c]*K[c][:,e]).sum()
    return V*(-S4+.5*S33+m2-.5*m11+haar), V
r,V=a1((1,1,1),(1,0,0)); print("single site: a1 =",round(r,5)," (exact integral: 0.938 to 0.940)")
res=[]
for L,k in [((4,4,4),(1,0,0)),((4,4,4),(1,1,0)),((4,4,4),(1,1,1)),((8,4,4),(1,0,0)),((5,5,5),(1,0,0)),((5,5,5),(1,1,1)),((6,6,6),(1,0,0)),((6,6,6),(1,1,1)),((7,7,7),(1,0,0)),((7,7,7),(1,1,1)),((8,8,8),(1,0,0)),((8,8,8),(1,1,1))]:
    r,V=a1(L,k); res.append((L,k,r,V)); print(L,k,"a1/V = %.8f"%(r/V),"  t=%.1f s"%(time.time()-t0)); sys.stdout.flush()
print("n = 9, separate computation (6 s): (1,0,0) 0.69739475   (1,1,1) 0.69691446")
A={(1,0,0):{9:.69739475},(1,1,1):{9:.69691446}}
for L,k,r,V in res:
    if k in A and L[0]==L[1]: A[k][L[0]]=r/V
for k,X in A.items():
    ns=sorted(X)[-4:]
    M=np.array([[1,n**-2.,n**-4.,n**-6.] for n in ns]); s=np.linalg.solve(M,[X[n] for n in ns])
    M2=np.array([[1,n**-2.,n**-2.*np.log(n),n**-4.] for n in ns]); s2=np.linalg.solve(M2,[X[n] for n in ns])
    print(k,"cube: a1 = w1 n^3 + c n + ...: w1 = %.6f, c = %.4f ; if an n log n term is allowed, its coefficient is %.4f"%(s[0],s[1],s2[2]))
    w1=s[0]
for L,k,r,V in res: print(L,k,"(a1 - w1 V)/n = %.4f"%((r-w1*V)/L[1]))
