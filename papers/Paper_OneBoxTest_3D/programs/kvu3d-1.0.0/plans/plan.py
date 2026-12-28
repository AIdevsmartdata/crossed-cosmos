"""Writes the plans of a measurement. From the kvu3d folder: python3 plans/plan.py FOLDER --n 4 --beta 6.06"""
import argparse
import hashlib
import json
import math
from pathlib import Path
import sys
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import geometry
import scale

IDS = [f's{i}' for i in range(7)] + [f'c{i}' for i in range(3)] + ['F']
EDGES = ('000-010','010-011','100-110','110-111','000-100','010-110','011-111',
         '000-100','100-110','110-111')
PHASES = {'pilot': 0, 'main':1, 'check':2}
def seed(n, beta, phase, batch, j):
    if not (0 <= batch < 100000 and phase in PHASES and 0 <= j < 11):
        raise ValueError('phase, lot ou arête invalide')
    # Injective coding of the tuple for the usual working sizes.
    if n >= 1000 or beta >= 100:
        raise ValueError('étendre le codage des graines au-delà de n=999 ou bêta=99')
    return (((n * 100000001 + round(beta*1e6))*3 + PHASES[phase])*100000+batch)*11+j

def steps(n,beta,bridge):
    mult = max(1., beta/6.06) * (n/4 if bridge else math.sqrt(n/4))
    return 2*math.ceil((48 if bridge else 8)*mult)

def mesh(n,beta,bridge,bound,method):
    if method == 'bar':
        u = np.linspace(0,1,steps(n,beta,bridge)+1)
        t = 0.5*(1-np.cos(np.pi*u) if bridge else 1+np.sinh(2.5*(2*u-1))/np.sinh(2.5))
        t[0],t[-1] = 0.,1.
        # Non-uniform trapezoids, used only to check the derivatives.
        w = 0.5*(np.r_[np.diff(t),0]+np.r_[0,np.diff(t)])
        return t,w,{'quadrature_bound':0.,'weights_for':'derivative_check_only'}
    if method != 'gauss':
        raise ValueError('méthode inconnue')
    panels = max(1,math.ceil(bound))
    q = 1
    while 56*bound*4.**(-q) >= 1e-7:
        q += 1
    x,w = np.polynomial.legendre.leggauss(q)
    t = ((np.arange(panels)[:,None]+(1+x)/2)/panels).ravel()
    return t, np.tile(w/(2*panels),panels), dict(panels=panels,order=q,
           quadrature_bound=56*bound*4.**(-q),weights_for='integral')

def one(directory,n,beta,j,method,temporal=False):
    bridge = j == 10
    if bridge:
        N,rows,meta = geometry.bridge(n)
        k0,dk = [beta,beta,0.],[0.,-beta,beta]
    else:
        N,rows,meta = geometry.twist(n,'short' if j<7 else 'cube',*EDGES[j].split('-'))
        k0,dk = [beta,-beta,beta],[0.,0.,-2*beta]
    B = sum(m*abs(k) for m,k in zip(meta['counts'],dk))
    t,w,extras = mesh(n,beta,bridge,B,method)
    K = np.array(k0) + t[:,None]*dk
    name = IDS[j]
    path = directory/(name+'.plan')
    with path.open('w',encoding='ascii',newline='\n') as f:
        f.write(f'kvu3d-plan 1\nnliens {N}\nnplaq {len(rows)}\nnclasses 3\nnpoints {len(t)}\nplaquettes\n')
        f.writelines('%d %d %d %d %d %d\n'%row for row in rows)
        f.write('points\n')
        f.writelines('%.17g %.17g %.17g\n'%tuple(row) for row in K)
        if temporal and bridge:
            chosen = sorted({abs(row[i]) for row in rows if row[4] in (1,2) for i in (0,2)})
            f.write('locaux %d\n'%len(chosen))
            f.writelines('%d\n'%link for link in chosen)
            extras.update(local_links=len(chosen),temporal_only=True)
    return dict(id=name,j=j,N=N,C=3,Q=len(t),k0=k0,dk=dk,B=B,meta=meta,
                t=t.tolist(),weights=w.tolist(),sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                **extras)

def generate(directory,n,beta,method='bar',only=None,temporal=False):
    if not (math.isfinite(beta) and beta >= 0):
        raise ValueError('β fini positif ou nul attendu')
    directory = Path(directory)
    chosen = IDS if only is None else list(only)
    if not chosen or len(set(chosen))!=len(chosen) or set(chosen)-set(IDS):
        raise ValueError('liste de plans invalide')
    directory.mkdir(parents=True,exist_ok=True)
    file = directory/'manifest.json'
    if file.exists() or any((directory/(name+'.plan')).exists() for name in chosen):
        raise FileExistsError('utiliser un dossier neuf')
    jobs = [one(directory,n,beta,j,method,temporal) for j,key in enumerate(IDS) if key in chosen]
    data = dict(format=1,n=n,beta=beta,method=method,jobs=jobs)
    file.write_text(json.dumps(data,indent=1,allow_nan=False)+'\n')
    return data

def read(directory):
    directory = Path(directory)
    info = json.loads((directory/'manifest.json').read_text())
    for item in info['jobs']:
        path = directory/(item['id']+'.plan')
        if hashlib.sha256(path.read_bytes()).hexdigest()!=item['sha256']:
            raise ValueError(f'plan modifié {path}')
    return info

if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('directory')
    p.add_argument('--n',type=int,default=4)
    g = p.add_mutually_exclusive_group()
    g.add_argument('--beta',type=float)
    g.add_argument('--size',type=float)
    p.add_argument('--only',nargs='+',choices=IDS)
    p.add_argument('--method',choices=['bar','gauss'],default='bar')
    p.add_argument('--temporal',action='store_true',help='sur F, limiter les pas locaux aux raccords temporels')
    a = p.parse_args()
    b = scale.beta(a.n,a.size) if a.size is not None else (6.06 if a.beta is None else a.beta)
    info = generate(a.directory,a.n,b,a.method,a.only,a.temporal)
    for job in info['jobs']:
        print(job['id'],job['N'],job['Q'],job['sha256'],seed(a.n,b,'pilot',0,job['j']))
