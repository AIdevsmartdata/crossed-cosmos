"""Checks of the raw and integrated observations of kvu3d (FORMAT.md, section 4)."""
import math
from pathlib import Path
import numpy as np


def check_text(path, job, repl):
    """Independent recomputation from the replicas, point by point."""
    q,r,_,_,c = repl.shape
    couplings = np.asarray(job['k0']) + np.asarray(job['t'])[:,None]*job['dk']
    if couplings.shape!=(q,c) or (q>1 and not (np.diff(job['t'])>0).all()):
        raise ValueError(f'grille non ordonnée dans {path}')
    largest = 0.
    with path.open() as f:
        lines = (s.split() for s in f if s.strip() and not s.startswith('#'))

        def row(label, size):
            parts = next(lines,[])
            if parts[:len(label)]!=label or len(parts)!=len(label)+size:
                raise ValueError(f'{path}, point {i}, ligne inattendue pour {label}')
            return np.array(parts[len(label):],dtype=float)

        def compare(label, value):
            got = row([label],c)
            if not np.allclose(got,value,rtol=2e-10,atol=2e-11):
                raise ValueError(f'{path}, point {i}, {label} incompatible avec les répliques')

        def stats(prefix, samples):
            avg = samples.mean(axis=0)
            d = samples-avg
            n = len(samples)
            cov = (d.T@d)/(n*(n-1))
            err = np.sqrt(np.diag(cov))
            for s,name in enumerate(('brut','integre')):
                compare(prefix+name,avg[s*c:(s+1)*c])
            for s,name in enumerate(('brut','integre')):
                compare(prefix+'err_'+name,err[s*c:(s+1)*c])
            return cov

        for i in range(q):
            row(['point',str(i)],0)
            if not np.array_equal(row(['couplages'],c),couplings[i]):
                raise ValueError(f'{path}, couplages hors ordre au point {i}')
            halves = repl[i].reshape(r,2,2*c)
            all_reps = halves.mean(axis=1)
            cov = stats('',all_reps)
            row(['covariance'],0)
            got = np.array([row([],2*c) for _ in range(2*c)])
            if not np.allclose(got,cov,rtol=2e-9,atol=2e-13):
                raise ValueError(f'{path}, covariance incohérente au point {i}')
            largest = max(largest,float(np.max(np.abs(got-cov))))
            stats('moitie0_',halves[:,0])
            stats('moitie1_',halves[:,1])
            stats('froid_',all_reps[:r//2])
            stats('chaud_',all_reps[r//2:])
        if next(lines,None) is not None:
            raise ValueError(f'{path}, points surnuméraires')
    return {'points':q, 'covariance_max_abs_error':largest}


def check_series(path, repl, m):
    """Compares each raw half series with its F64 mean, taking the F32 storage into account."""
    q,r,_,_,c = repl.shape
    path = Path(path)
    shape = (q,r,m,c)
    if m%2 or path.stat().st_size != 4*math.prod(shape):
        raise ValueError(f'taille incohérente de {path}')
    raw = np.memmap(path,mode='r',dtype='<f4',shape=shape)
    block = max(1,(1<<20)//(m*c))
    largest = 0.
    for i in range(q):
        for start in range(0,r,block):
            part = slice(start,start+block)
            a = raw[i,part].reshape(-1,2,m//2,c)
            if not np.isfinite(a).all():
                raise ValueError(f'{path}, série non finie au point {i}')
            err = np.abs(a.mean(axis=2,dtype=float)-repl[i,part,:,0,:])
            # Half a unit of F32 rounding per measurement, plus a margin
            # for the sequential sum of the values in double precision.
            peak = np.max(np.abs(a),axis=2)
            limit = np.spacing(peak).astype(float)/2 + np.maximum(1.,peak.astype(float))*(m+4)*np.finfo(float).eps
            if (err>limit).any():
                raise ValueError(f'{path}, série incompatible avec les répliques au point {i}')
            largest = max(largest,float(err.max()))
    return largest
