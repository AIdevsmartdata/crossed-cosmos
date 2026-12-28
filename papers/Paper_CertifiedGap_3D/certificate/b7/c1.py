"""C1 : section 2 x L2 (L2 = 2, 3, ...), secteur (px,py), nu = 0,1 : encadrement de Tr P T_nu^t, t = 3, 4.
T' = W^{1/2} D W^{1/2} = A + B, A : etats E <= EP (matrice exacte M), B : le reste. p = Tr AB.
  Tr A^t <= Tr T^t ;  Tr T^3 <= Tr A^3 + 3 Tr A^2 B + 3|B| p + |B| Tr B^2 ;  Tr T^4 <= Tr A^4 + 4 Tr A^3 B + 6|A||B| p + 4|B|^2 p + |B|^2 Tr B^2 ;
  avec C = D_P^{1/2} W D_Q^{1/2} : Tr A^3 B = |M C|_F^2 et Tr A^2 B = Tr C^T M C, calcules exactement pour les etats Qa (EP < E <= EP+4) et majores par |A|^2 pb, |A| pb pour le reste.
usage : c1.py beta px py [limite_s] [EP] [L2]"""
import sys; sys.path.insert(0,'.')
import numpy as np, b7cert, b7col, time, json, os, math
from b7cert import G, gam, haut, iv
beta=sys.argv[1]; px,py=int(sys.argv[2]),int(sys.argv[3]); lim=float(sys.argv[4]) if len(sys.argv)>4 else 200; t0=time.time()
EP=int(sys.argv[5]) if len(sys.argv)>5 else 12; coupure=lambda E:18 if E<=4 else 16 if E<=8 else max(14,EP+2); tau=1e-11; EQ1=EP+6; L1=2; L2=int(sys.argv[6]) if len(sys.argv)>6 else 2
S=b7cert.Section(L1,L2,beta); P=S.P; V=S.V
etP=S.etats(EP,px,py); rep=S.orbites(etP); EE=lambda x:int(np.array(x)[S.liens].sum())
print(f'2x{L2} secteur',px,py,'P :',len(etP),'etats,',len(rep),'representants',flush=True)
rep.sort(key=lambda r:EE(r[0]))
for Ef in (18,16,max(14,EP+2)):
    if not b7cert.colonnes(S,[x for x,im in rep if coupure(EE(x))==Ef],Ef,tau,max(1,lim-(time.time()-t0))): sys.exit(3)
# ---- diagonale de W^2 : <s|W^2|s>, meme moteur avec le poids w^2, arrivee imposee
class P2: pass
w2=P2(); iv.dps=40; b2=2*iv.mpf(beta); i1=b7cert.bessel_iv(1,b2); u2=[b7cert.bessel_iv(k+1,b2)/i1 for k in range(40)]; c2=P.m2; K=17
cf2=np.array([float(((k+1)*u2[k]*c2).mid) for k in range(K+1)])
i4=b7cert.bessel_iv(1,4*iv.mpf(beta)); w4=2*i4/(4*iv.mpf(beta))/P.c0**4      # integrale de w^4
tK2=haut(sum(((k+1)**2*u2[k] for k in range(K+1,40)),iv.mpf(0))*c2)+1e-15
def diagW2(liste):
    assert S.C.lib.col_init(L1,L2,K,cf2)==0; r=np.empty((len(liste),2)); m4=math.sqrt(haut(w4))*(1+1e-14); sup2=haut(P.wmax)**2
    for q,x in enumerate(liste):
        k,y0,y1,rr,eta,el,_=S.C.colonne(x,10**6,1e-6,1e-6,0,x); f=float(np.prod(np.array(x)[S.liens]+1.0))
        C=sum((eta[g]+el[g])*(1+1e-9)*m4**(V-1-g) for g in range(V)); e=(rr[0] if len(rr) else 0)+math.sqrt(f)*C+f*V*tK2*sup2**(V-1)*0+ (sup2**(V-1))*V*tK2
        r[q]=[(abs(y0[0]) if len(y0) else 0)+e,(abs(y1[0]) if len(y1) else 0)+e]
    assert S.C.lib.col_init(L1,L2,P.K,P.cf)==0; return r*(1+1e-9)
fd=os.path.join(b7cert.CACHE,f'c1diag{L2}_b{beta}_{px}{py}_{EP}_{EQ1}.npz')
if not os.path.exists(fd):
    et2=S.etats(EQ1,px,py); Q1=et2[S.E(et2)>EP]; repQ=S.orbites(Q1); print('diagonale de W^2 :',len(rep),'+',len(repQ),flush=True)
    dP=diagW2([x for x,im in rep]); dQ=diagW2([x for x,im in repQ]); DQ=np.array([S.D(np.array([x]))[0]*len(im) for x,im in repQ]); np.savez(fd,dP=dP,sQ=(DQ[:,None]*dQ).sum(0)*G,DflP=0)
z=np.load(fd); dP,sQ=z['dP'],z['sQ']; print(f'diagonales faites {time.time()-t0:.0f}s ; somme_Q1 D (W^2) =',sQ,flush=True)
# ---- somme de D(s) fl(s)^2 sur tous les etats, par matrice de transfert des sommets (termes positifs), etiquettes <= 24
nm=24; n=nm+1; u=np.array([float(P.u[k].b) for k in range(n)])*(1+1e-14); w=u*(np.arange(n)+1.0)
def somme(poids):   # 2 x L2 : matrice de transfert T[n0 n1 ; s0 s1] = somme_{e,f} w_e w_f w_n0 w_n1 mult(e,n0;f,s0) mult(f,n1;e,s1) ; sommets (E,N,W,S)
    a=np.arange(n); sm=a[:,None]+a[None,:]; df=np.abs(a[:,None]-a[None,:]); lo=np.maximum(df[:,:,None,None],df[None,None,:,:]); hi=np.minimum(sm[:,:,None,None],sm[None,None,:,:])
    mu=np.where((sm[:,:,None,None]+sm[None,None,:,:])%2==0,np.maximum(0,(hi-lo)//2+1),0).astype(float)   # mu[E,N,W,S]
    A=mu*poids[:,None,None,None]*poids[None,:,None,None]                                       # w_E w_N
    A0=A.transpose(1,3,0,2).reshape(n*n,n*n)       # [n0,s0 ; e,f]  (site 0 : E=e, W=f)
    A1=A.transpose(2,0,1,3).reshape(n*n,n*n)       # [e,f ; n1,s1]  (site 1 : E=f, W=e)
    B=(A0@A1).reshape(n,n,n,n).transpose(0,2,1,3)  # [n0,n1,s0,s1]
    par=(a[:,None]+a[None,:])%2; B=np.where((par[:,:,None,None]==py)&(par[None,None,:,:]==py),B,0); M=B.reshape(n*n,n*n); return float(np.trace(np.linalg.matrix_power(M,L2)))
# la parite px (flux le long de l'axe 1) n'est pas imposee ici : on majore par la somme sur px
tot=somme(w)*(1+1e-10); et2=S.etats(EQ1,px,py); fini=float((S.D(et2)*S.fl(et2)**2).sum()); 
autre=S.etats(EQ1,1-px,py); fini2=float((S.D(autre)*S.fl(autre)**2).sum()); sQ2=max(0.,tot-(fini+fini2)*(1-1e-10)); print('somme D fl^2 : totale',tot,' E<=%d'%EQ1,fini,fini2,' reste <=',sQ2,flush=True)
# ---- assemblage
u1=float(P.u[1].b)*(1+1e-14); Eetat=S.E(etP); res={}
base=b7cert.Base(etP); N=len(etP); M=[np.zeros((N,N)),np.zeros((N,N))]; eM=np.zeros((N,N)); p=[0.,0.]; pa=[0.,0.]; F=[0.,0.]; qa=S.etats(EP+4,px,py); qa=qa[S.E(qa)>EP]; bq=b7cert.Base(qa); Nq=len(qa); C=[np.zeros((N,Nq)),np.zeros((N,Nq))]; eC=np.zeros((N,Nq)); flq=S.fl(bq.lab); DQa=S.D(bq.lab); DP=S.D(base.lab); I2=None; flP=S.fl(base.lab)
for q,(x,im) in enumerate(rep):
    Ef=coupure(EE(x)); lab,x0,x1,er=b7cert.lit(S,x,Ef,tau); Cx=b7cert.absents(S,lab,er); El=S.E(lab); Dl=S.D(lab); assert Ef>=EP+4; inQ=(El>EP)&(El<=EP+4); d0=float(S.D(np.array([x]))[0]); inP=El<=EP
    for nu,y in ((0,x0),(1,x1)):
        hautp=float((Dl[~inP]*(np.abs(y[~inP])+er[~inP])**2).sum())*G; vu=float((np.maximum(np.abs(y)-er,0)**2).sum())*(1-1e-9)
        pa[nu]+=len(im)*d0*(float((Dl[inQ]*(np.abs(y[inQ])+er[inQ])**2).sum())*G+Cx**2*tot)*(1+1e-9)
        p[nu]+=len(im)*d0*(hautp+Cx**2*tot+u1**(Ef+2)*max(0.,dP[q,nu]-vu))*(1+1e-9)
    for a,b,yy in im:
        g=lab[inP][:,S.perm(a,b)]; i=base.indice(g); j=base.indice(np.array([yy],np.int32))[0]; assert (i>=0).all() and j>=0
        ch=S.chemin(a,b); sg=1-2*(g[:,ch].astype(np.int64).sum(axis=1)%2) if ch else 1; sy=1-2*(sum(yy[l] for l in ch)%2) if ch else 1
        gq=lab[inQ][:,S.perm(a,b)]; iq=bq.indice(gq); assert (iq>=0).all(); sq_=1-2*(gq[:,ch].astype(np.int64).sum(axis=1)%2) if ch else 1; eC[j,:]=flq*Cx; C[0][j,iq]=x0[inQ]; C[1][j,iq]=x1[inQ]*sq_*sy; eC[j,iq]=er[inQ]
        eM[:,j]=flP*Cx; M[0][i,j]=x0[inP]; M[1][i,j]=x1[inP]*sg*sy; eM[i,j]=er[inP]
sq=np.sqrt(DP); vac=np.where(~base.lab.any(axis=1))[0]
I2=[None,None]
if len(vac): 
    qv=[k for k,(x,im) in enumerate(rep) if not np.array(x).any()][0]; I2=list(dP[qv])
else: I2=[float(v) for v in np.load(os.path.join(b7cert.CACHE,f'c1diag{L2}_b{beta}_00_{EP}_{EQ1}.npz'))['dP'][0]]   # integrale de W^2 (source vide du secteur neutre)
for nu in (0,1):
    m=sq[:,None]*M[nu]*sq[None,:]; asy=float(np.abs(m-m.T).max()); eps=float(np.linalg.norm(sq[:,None]*eM*sq[None,:]))*G+1e-13*float(np.linalg.norm(m)); m=(m+m.T)/2
    m2=m@m; f2=float(np.linalg.norm(m2)); nF=float(np.linalg.norm(m)); g=gam(N+2)*nF**2; nA=math.sqrt(f2+g)+eps
    A4h=(f2+g+2*nA*eps+eps**2)**2*G; A4b=max(0.,f2-g-2*nA*eps-eps**2)**2/G; t3=float((m2*m).sum()); d3=(3*(nF+eps)**2*eps+2*gam(N*2)*nF**3)*G; 
    w=np.linalg.eigvalsh(m); nAA=min(nA,(A4h)**0.25)
    trB2=(u1**(EP+2)*sQ[nu]+2*u1**(EQ1+2)*sQ[nu]+u1**(EQ1+2)*sQ2*max(I2))*G; nB=math.sqrt(trB2); pp=p[nu]
    # termes croises exacts sur Qa ; pb : poids croise du reste (E > EP+4 et restes de colonnes)
    c=sq[:,None]*C[nu]*np.sqrt(DQa)[None,:]; eps_c=float(np.linalg.norm(sq[:,None]*eC*np.sqrt(DQa)[None,:]))*G+1e-13*float(np.linalg.norm(c)); mc=m@c; ar=gam(N+2)*nF*float(np.linalg.norm(c))
    A3B=(float(np.linalg.norm(mc))+ar+nAA*eps_c+eps*(float(np.linalg.norm(c))+eps_c))**2*G; A2B=(float((c*mc).sum())+(2*nAA*eps_c*float(np.linalg.norm(c))+nAA*eps_c**2+eps*(float(np.linalg.norm(c))+eps_c)**2)+2*ar*float(np.linalg.norm(c)))*G
    ca=float((c**2).sum())*(1-1e-9); pb=max(0.,pp-max(0.,math.sqrt(ca)-eps_c)**2)
    T4=[A4b,A4h+(4*(A3B+nAA**2*pb)+(6*nAA*nB+4*nB**2)*pp)*(1+1e-12)+nB**2*trB2*(1+1e-12)]; T3=[t3-d3,t3+d3+3*(A2B+nAA*pb+nB*pp)*(1+1e-12)+nB*trB2*(1+1e-12)]
    res[nu]=dict(T3=T3,T4=T4,p=pp,trB2=trB2,nA=nAA,l0=float(w[-1]),TrA2=nF**2); print(f'nu={nu} l0(A)={w[-1]:.7f} TrA2={nF**2:.7f} p<={pp:.2e} (reste pb {pb:.1e}) A3B<={A3B:.3e} contre |A|^2 p={nAA**2*pp:.3e} TrB2<={trB2:.2e} eps={eps:.1e} asym={asy:.1e}  T^3 dans [{T3[0]:.7f}, {T3[1]:.7f}]  T^4 dans [{T4[0]:.7f}, {T4[1]:.7f}]',flush=True)
json.dump(dict(beta=beta,section=[L1,L2],secteur=[px,py],nu0=res[0],nu1=res[1]),open(f'../B7_spectres/C1_b{beta}_2{L2}_{px}{py}.json','w'),indent=1); print(f'{time.time()-t0:.0f}s')
