"""Test a deux cubes : D_N' = 96 N^4 (P_N - P_2N) = 16 A(N^4) - A((2N)^4), A = somme moyenne des demi-traces ; temoins de moyenne nulle. Puis D_N(b) - D_N(premier b) par integration (trapezes). usage : lire_cubes.py fichier..."""
import sys,collections,numpy as np
R=collections.defaultdict(list)
for fic in sys.argv[1:]:
    for l in open(fic):
        f=l.split()
        if len(f)!=33 or len(set(f[:4]))!=1: continue
        m=np.array([float(x) for x in f[6:12]]); C=np.zeros((6,6)); it=iter(f[12:])
        for i in range(6):
            for j in range(i,6): C[i,j]=C[j,i]=float(next(it))
        R[(float(f[4]),int(f[0]))].append((int(f[5]),m,C))
def A(b,L):
    X=R.get((b,L))
    if not X: return None
    B=sum(x[0] for x in X); C=sum((x[0]-1)*x[2] for x in X)/max(1,B-len(X)); m=sum(x[0]*x[1] for x in X)/B
    P=np.array([[1.,1,0,0,0,0]]); K=np.eye(6)[2:]; a=np.linalg.solve(K@C@K.T,(P@C@K.T).T).T; Q=P-a@K
    return (Q@m)[0], (Q@C@Q.T)[0,0]/B, len(X)
thr=np.log(1.01402)
for N in sorted({k[1] for k in R}):
    T=[(b,A(b,N),A(b,2*N)) for b in sorted({k[0] for k in R}) if R.get((b,N)) and R.get((b,2*N))]
    if not T: continue
    print(f"N = {N}   (cubes {N}^4 et {2*N}^4)\n    b     P(N)-P(2N)              D_N'                 b x D_N'          signif.    D_N(b)-D_N(b0)")
    I=0.; pts=[]
    for b,x,y in T:
        d=16*x[0]-y[0]; v=256*x[1]+y[1]; s=v**.5; pts.append((b,d,v))
        if len(pts)>1: I+=(b-pts[-2][0])/2*(d+pts[-2][1])
        # variance de la somme : chaque point interieur entre dans deux trapezes (correction de Codex, 19 h 15)
        w=[((pts[i][0]-pts[i-1][0] if i else 0)+(pts[i+1][0]-pts[i][0] if i+1<len(pts) else 0))/2 for i in range(len(pts))]; V=sum(c*c*q[2] for c,q in zip(w,pts))
        print(f"  {b:5.2f}  {d/(96*N**4):.3e} ({s/(96*N**4):.0e})   {d:9.3f} ({s:.3f})   {b*d:9.2f} ({b*s:.2f})   {d/s:6.1f}   {I:9.3f} ({V**.5:.3f})")
print(f"seuil du test : D_N <= {thr:.5f}")
