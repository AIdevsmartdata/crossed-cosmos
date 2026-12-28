"""Projection of the variance and allocation of the replicas. Never runs the engine. From the kvu3d folder:
python3 plans/budget.py --pilot PILOT.json --alpha 0.003 --phi 0.001
"""
from pathlib import Path
import sys
import argparse
import hashlib
import json
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan, scale, sectors, diagnostics

HERE = Path(__file__).resolve().parent
BASE = HERE.parents[1]/'verifications'/'YM18_pilote.sortie.txt'
RATE = 1.e10
PILOT = dict(R=32,T=1024,S=4096,m=1,k=1)

def trial():
    data = np.loadtxt(BASE,skiprows=1)
    if data.shape!=(1602,132):
        raise ValueError('micro-pilote incomplet')
    for j,key in enumerate(plan.IDS):
        a = data[data[:,0]==j]
        q = (97 if j==10 else 17)
        if not (np.array_equal(a[:,1],np.repeat(np.arange(q),6)) and
                np.array_equal(a[:,2],np.tile(np.arange(6),q)) and
                np.all(a[:,3]==links(4)[j])):
            raise ValueError('indices incohérents')
        e = a[:,4:].reshape(q,6,64,2)
        yield key, diagnostics.bar(e[...,0],e[...,1])

def links(n):
    return np.array([18*n**3]*7+[24*n**3]*3+[(18*n+6)*(2*n)**2],dtype=float)

def cost(n,b,T=1024,S=4096,k=1):
    """Updates per replica at all the points of a path."""
    return links(n)*(T+S)*(1+k)*np.array([plan.steps(n,b,j==10)+1 for j in range(11)])

def proxy(v0,n,b):
    # Central model, relative to the short pilot walk, at unchanged correlation.
    return v0*(1.25/1.75)*(b/6.06)**2*links(n)/links(4)*np.array([n/4]*10+[(n/4)**2])

def gradients(y):
    d = sectors.evaluate(y,np.ones(11))
    return np.array([d['jacobian'][d['names'].index(k)] for k in ('alpha','phi')])

def optimal(v,g,targets):
    """Minimum of sum U_j with sum v_j g_ij²/U_j <= target_i² (two constraints)."""
    if not np.all(np.isfinite(targets)) or min(targets)<=0:
        raise ValueError("cibles strictement positives et finies requises")
    a,p = np.asarray(v)*(np.asarray(g)/np.asarray(targets)[:,None])**2
    if not (np.all(np.isfinite(a+p)) and min(a.min(),p.min())>=0):
        raise ValueError('variances invalides')
    lo,hi = 0.,1.
    for _ in range(70):
        t = (lo+hi)/2
        w = np.sqrt(t*a+(1-t)*p)
        slope = np.divide(a-p,w,out=np.zeros_like(w),where=w>0).sum()
        if slope > 0:
            lo=t
        else:
            hi=t
    w = np.sqrt(lo*a+(1-lo)*p)
    return w*w.sum()

def allocation(v,y,unit,ta,tp=.001,minimum=32):
    g = gradients(y)
    u = optimal(v,g,[ta,tp])
    reps = np.maximum(minimum,4*np.ceil(u/(4*unit))).astype(np.int64)
    real = reps*unit
    errors = np.sqrt((g*g)@(v/real))
    each = (np.abs(g)@np.sqrt(v))**2/np.array([ta,tp])**2
    return dict(R=reps.tolist(),updates=real.tolist(),total=float(real.sum()),
                separate=each.tolist(),continuous=float(u.sum()),se=errors.tolist(),
                targets=[ta,tp],v=v.tolist(),g=g.tolist())

def reprice(report,ta,tp):
    if report['phase']!='pilot' or report['method']!='bar':
        raise ValueError('pilote BAR requis')
    if not report['ok'] or sorted(report['paths'])!=sorted(plan.IDS):
        raise ValueError('pilote incomplet ou alarmes, diagnostic requis')
    a = [report['paths'][key] for key in plan.IDS]
    y = [r['value'] for r in a]
    v = np.array([r['se']**2*r['updates'] for r in a])
    unit = np.array([r['updates']/r['config']['R'] for r in a])
    return allocation(v,y,unit,ta,tp)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--pilot',type=Path)
    parser.add_argument('--alpha',type=float,default=.0015)
    parser.add_argument('--phi',type=float,default=.001)
    args = parser.parse_args()
    if args.pilot:
        info = json.loads(args.pilot.read_text())
        result = reprice(info,args.alpha,args.phi)
        result['pilot_sha256'] = hashlib.sha256(args.pilot.read_bytes()).hexdigest()
        for key in ('n','beta','manifest'):
            result[key] = info[key]
        print(json.dumps(result,indent=2,allow_nan=False))
        return
    print('Micro-pilote CPU. Chemin | log rapport | ET | min recouvrement | z départ | z temps | biais demi')
    rows = list(trial())
    for key,r in rows:
        print('%2s % 10.5f %8.5f %8.5f % 8.3f % 8.3f % 10.6f'%(
            key,r['value'],r['se'],r['min_overlap'],r['cold_hot']['z'],r['early_late']['z'],r['half_bias']))
    v0 = np.array([a['se']**2 for _,a in rows])*cost(4,6.06,48,64)*6
    print('Variances × mises à jour du micro-pilote',v0.tolist())
    print('Devis conditionnel, gradients à l’origine. Débit supposé 1e10 mises à jour/s.')
    print('n s beta U(alpha=.001) U(phi=.001) U(deux=.001) heures(deux) cible_alpha U(priorités) heures(priorités) cumul[h] pilote[h]')
    cumulative = 0.
    for n,s,ta in [(4,None,.0015),(4,1.9,.0015),(4,1.8,.003),(4,1.6,.003),(4,1.4,.003),(6,1.93,.0015),(4,1.93,.0015)]:
        b = 6.06 if s is None else scale.beta(n,s)
        v = proxy(v0,n,b)
        unit = cost(n,b)
        a = allocation(v,np.zeros(11),unit,.001)
        d = allocation(v,np.zeros(11),unit,ta)
        h = RATE*3600
        pilot = 32*unit.sum()/h
        cumulative += d['total']/h + pilot
        print('%d %.6f %.8f %.5g %.5g %.5g %.4f %.4f %.5g %.4f %.4f %.4f'%(
             n,s or scale.size_at(n,b),b,*a['separate'],a['total'],a['total']/h,ta,d['total'],d['total']/h,cumulative,pilot))
        print('  R',*d['R'],'parts courtes/cubes/F',*(round(sum(u)/d['total'],4)
            for u in (d['updates'][:7],d['updates'][7:10],d['updates'][10:])),
            'ET prévus',*('%.6g'%e for e in d['se']))
    print('La dernière ligne est un point de comparaison n=4 hors du programme à six tailles.')
    for label,targets in [('nominal',[.0015]*2+[.003]*3),('réduit',[.002]*2+[.003]*3),
                          ('priorité seuil',[.0015]*2+[.006]*3),('demi-précision',[.003]*2+[.006]*3)]:
        hours = []
        for s,ta in zip((None,1.9,1.8,1.6,1.4),targets):
            b = scale.beta(4,s) if s else 6.06
            unit = cost(4,b)
            result = allocation(proxy(v0,4,b),np.zeros(11),unit,ta)
            hours.append((result['total']+32*unit.sum())/(RATE*3600))
        print(label,'heures pilotes inclus',*(round(v,4) for v in hours),'total',round(sum(hours),4))
if __name__=='__main__':
    main()
