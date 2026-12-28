import ctypes, numpy as np, os
from mpmath import mp, mpf, besseli
_d=os.path.dirname(os.path.abspath(__file__)); libs={3:ctypes.CDLL(os.path.join(_d,'libb7col3.so')),4:ctypes.CDLL(os.path.join(_d,'libb7col4.so'))}; lib=libs[4]
dp=np.ctypeslib.ndpointer(dtype=np.float64,flags='C_CONTIGUOUS'); ip=np.ctypeslib.ndpointer(dtype=np.int32,flags='C_CONTIGUOUS'); up=np.ctypeslib.ndpointer(dtype=np.uint64,flags='C_CONTIGUOUS')
for _l in libs.values():
    _l.col_init.argtypes=[ctypes.c_int]*3+[dp]; _l.col_run.argtypes=[ip,ip,ctypes.c_int,ctypes.c_int,ctypes.c_double,ctypes.c_double,ctypes.c_void_p]; _l.col_run.restype=ctypes.c_long
    _l.col_get.argtypes=[up,dp,dp,dp,dp,dp]; _l.col_pic.restype=ctypes.c_long; _l.col_sixj.restype=ctypes.c_double
def u_exact(beta,n=40):
    mp.dps=40; b=mpf(str(beta)); i1=besseli(1,b); return [besseli(k+1,b)/i1 for k in range(n)]
class Colonnes:
    def __init__(s,L1,L2,beta,K=14):
        s.L1,s.L2,s.V=L1,L2,L1*L2; s.nw=3 if s.V<=12 else 4; s.lib=libs[s.nw]; s.um=u_exact(beta); s.cf=np.array([float((k+1)*s.um[k]) for k in range(K+1)]); assert s.lib.col_init(L1,L2,K,s.cf)==0
        s.ordre=np.array([i*L2+j for j in range(L2) for i in range(L1)],np.int32)   # ligne par ligne le long de l'axe 2
        s.u=np.array([float(x) for x in s.um])
    def colonne(s,src,Ef,tau=1e-13,tauk=1e-18,p0=0,cible=None):
        c=None if cible is None else np.asarray(cible,np.int32)
        n=s.lib.col_run(np.asarray(src,np.int32),s.ordre,p0,Ef,tau,tauk,None if c is None else c.ctypes.data); assert n>=0,'source trop haute'; k=np.empty((n,s.nw),np.uint64); x0,x1,r=(np.empty(n) for _ in range(3)); e2,el=np.empty(s.V),np.empty(s.V)
        s.lib.col_get(k,x0,x1,r,e2,el); return k,x0,x1,r,np.sqrt(e2),el,s.lib.col_pic()
    def etiquettes(s,k):
        L=np.empty((len(k),3*s.V),np.int32)
        for e in range(3*s.V): L[:,e]=(k[:,e//12]>>np.uint64(5*(e%12)))&np.uint64(31)
        return L
def cle(lab):
    lab=np.atleast_2d(lab); k=np.zeros((len(lab),4),np.uint64)
    for e in range(lab.shape[1]): k[:,e//12]|=lab[:,e].astype(np.uint64)<<np.uint64(5*(e%12))
    return k
