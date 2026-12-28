"""Analyses the outputs of one run. From the kvu3d folder: python3 plans/analyse.py PLANS_FOLDER OUTPUT_FOLDER"""
import argparse
import json
import math
from pathlib import Path
import re
import sys
import numpy as np
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan, commands, bennett, fixed, diagnostics, sectors, output_checks

def header(file,job,cfg):
    with file.open() as f:
        lines = []
        for line in f:
            if not line.startswith('#') and line.strip():
                break
            lines.append(line)
    data = ''.join(lines)
    # The plan and the offsets have two different fingerprints. The presence
    # of some fingerprint in the command line is not enough.
    fields = {}
    for line in lines:
        rec = re.fullmatch(r'#\s*(\w+)\s*=\s*(.*)',line.strip())
        if rec:
            k,value=rec.groups()
            if k in fields:
                raise ValueError(f'champ en double {k} dans {file}')
            fields[k]=value.strip()
    if fields.get('sha256_plan',fields.get('plan_sha256')) != job['sha256']:
        raise ValueError(f'empreinte du plan absente ou différente dans {file}')
    legacy = cfg.get('spec')=='1.1' or ('local' not in cfg and 'b_sha256' not in cfg)
    v12 = cfg.get('spec')=='1.2'
    if fields.get('sha256_pont') != (None if legacy else cfg.get('b_sha256')) and not (
            v12 and 'sha256_pont' not in fields):
        raise ValueError(f'empreinte des décalages incompatible dans {file}')
    if fields.get('graine',fields.get('seed')) != str(cfg['seed']):
        raise ValueError(f'graine absente ou différente dans {file}')
    count = cfg['T'] + cfg['S']
    local = cfg.get('local',0)
    full = (count + local)//(1 + local)
    expected = dict(Q=job['Q'],R=cfg['R'],M=cfg['S']//cfg['m'],C=job['C'])
    counters = dict(locaux=local,pas_complets=full,pas_locaux=count-full,
                    maj_liens=cfg['updates'])
    if (legacy or v12) and (local or 'local_links' in job):
        raise ValueError(f'pas locaux incompatibles avec cette interface dans {file}')
    if not (legacy or v12) or fields.keys() & counters.keys():
        expected.update(counters)
    if 'local_links' in job:
        expected['liens_locaux'] = job['local_links']
    for label,value in expected.items():
        if fields.get(label) != str(value):
            raise ValueError(f'{label} incohérent dans {file}')
    args = fields.get('arguments','').split()
    if legacy and ('--pont' in args or '--locaux' in args):
        raise ValueError(f'arguments incompatibles avec SPEC 1.1 dans {file}')
    if v12:
        if '--locaux' in args or ('--pont' in args) != ('b_sha256' in cfg):
            raise ValueError(f'arguments incompatibles avec SPEC 1.2 dans {file}')
        if 'b_sha256' in cfg:
            bf = [Path(y).name for x,y in zip(args,args[1:]) if x=='--pont']
            if bf != [job['id']+'.b']:
                raise ValueError(f'fichier de décalages différent dans {file}')
    if cfg.get('series') and '--series' not in args:
        raise ValueError(f'--series absent dans {file}')
    for label,value in [('therm',cfg['T']),('pas',cfg['S']),('mesure',cfg['m']),
                        ('nor',cfg['k']),('depart','mixte')]:
        if [y for x,y in zip(args,args[1:]) if x=='--'+label] != [str(value)]:
            raise ValueError(f'--{label} incohérent dans {file}')
    return data

def mapped(path,shape):
    if path.stat().st_size != 8*math.prod(shape):
        raise ValueError(f'taille incohérente de {path}')
    return np.memmap(path,mode='r',dtype='<f8',shape=shape)

def linear(x):
    # x of shape Q,R. Independence between points and between replicas.
    return dict(value=float(x.mean(axis=1).sum()),se=float(np.sqrt(x.var(axis=1,ddof=1).sum()/x.shape[1])))

def compare(gap,se):
    return dict(gap=gap,se=se,z=gap/se if se else None)

def ti(job,repl):
    if not np.isfinite(repl).all():
        raise ValueError('moyenne non finie')
    w = np.asarray(job['weights'])
    h = (repl @ np.asarray(job['dk']))*w[:,None,None,None]
    x = h.mean(axis=2)
    raw,cond = x[:,:,0],x[:,:,1]
    d = linear(raw-cond)
    c = linear(cond)
    a,b = linear(cond[:,:cond.shape[1]//2]), linear(cond[:,cond.shape[1]//2:])
    e = linear(h[:,:,0,1]-h[:,:,1,1])
    return dict(**c,raw=linear(raw),raw_minus_cond=compare(d['value'],d['se']),
                cold_hot=compare(a['value']-b['value'],math.hypot(a['se'],b['se'])),
                early_late=compare(e['value'],e['se']),ok=True,
                weights_for=job['weights_for'],half_bias=0.)

def alarm(d):
    return abs(d['gap']) > 4*d['se']+1e-10

def path(out,job,cfg,method):
    name = job['id']
    base = out/(name+'.out')
    q,r,m,c = job['Q'],cfg['R'],cfg['S']//cfg['m'],job['C']
    meta = header(base,job,cfg)
    repl = mapped(out/(name+'.out.repl.f64'),(q,r,2,2,c))
    integral = ti(job,repl)
    verified = output_checks.check_text(base,job,repl)
    if cfg.get('series') or '--series' in meta.split():
        verified['series_max_abs_error'] = output_checks.check_series(out/(name+'.out.series.f32'),repl,m)

    def neighbors():
        left,right = bennett.load(out/(name+'.out.voisins.f32'),shape=(q,r,m))
        if left[0].any() or right[-1].any():
            raise ValueError('bord de --voisins non nul')
        return left,right

    if method=='gauss':
        fit = integral.copy()
        fit['quadrature_bound'] = job['quadrature_bound']
    elif 'b_sha256' in cfg:
        bf = out/(name+'.b')
        if commands.digest(bf)!=cfg['b_sha256']:
            raise ValueError(f'décalages du pilote modifiés, {name}')
        b = np.loadtxt(bf,ndmin=1)
        if cfg.get('spec')=='1.1':
            reduced = fixed.reduce(*neighbors(),b)
        else:
            reduced = mapped(out/(name+'.out.pont.f64'),(q,r,2,2))
        fit = fixed.estimate(reduced,b)
    else:
        fit = diagnostics.bar(*neighbors())
    fit.update(header=meta,config=cfg,integral=integral,updates=cfg['updates'],seed=cfg['seed'],
               verified=verified)
    errors = []
    if not fit['ok'] or fit['se'] is None:
        errors.append('recouvrement')
    for k in ('cold_hot','early_late'):
        if fit[k]['se'] is None or alarm(fit[k]):
            errors.append(k)
    if alarm(integral['raw_minus_cond']):
        errors.append('raw_minus_cond')
    fit['alarms'] = errors
    return fit

def summarize(run,paths):
    report = {k:run[k] for k in ('n','beta','manifest','method','phase','batch','total')}
    report['paths'] = paths
    alarms = [key+':'+e for key,r in paths.items() for e in r['alarms']]
    complete = list(paths) in (plan.IDS,plan.IDS[:7])
    if complete and all(r['se'] is not None for r in paths.values()):
        y = np.array([r['value'] for r in paths.values()])
        se = np.array([r['se'] for r in paths.values()])
        data = sectors.evaluate(y,se)
        report['sectors'] = data
        for key,row in data['checks'].items():
            if row['value'] is None:
                # If K_v is not defined, keep the check (6) of the same quantity.
                continue
            err = abs(row['value']) if key.startswith('cycle') else -row['value']
            if err > 4*row['se']+1e-10:
                alarms.append(key)
        report['tests'] = tests = {}
        for name,threshold,ref,refse in [('alpha',math.log(1.02),.0144,.0014),('phi',.1,.0781,.0003)]:
            if name not in data['names']:
                continue
            i = data['names'].index(name)
            v,s = data['values'][i],data['se'][i]
            g = np.array(data['jacobian'][i])
            hb = float(g @ np.array([r['half_bias'] for r in paths.values()]))
            d = dict(value=v,se=s,threshold=threshold,half_bias=hb,
                     interval_3se=[v-3*s,v+3*s],side='below' if v+3*s<threshold else
                     'above' if v-3*s>threshold else 'undecided')
            if run['n']==4 and run['beta']==6.06:
                d['z_table'] = (v-ref)/math.hypot(s,refse)
            if run['phase']=='main':
                target = run['targets'][int(name=='phi')]
                d['target'] = target
                if s>target:
                    alarms.append(name+':precision')
                if abs(hb)>1e-4:
                    alarms.append(name+':half_bias')
                if abs(d.get('z_table',0.))>3:
                    alarms.append(name+':table')
            tests[name] = d
    report.update(alarms=alarms,ok=not alarms,complete=complete)
    return report

def analyse(plans,out):
    info = plan.read(plans)
    run = json.loads((out/'run.json').read_text())
    if (commands.digest(plans/'manifest.json')!=run['manifest'] or
        any(info[k]!=run[k] for k in ('n','beta','method')) or
        list(run['jobs'])!=[j['id'] for j in info['jobs']]):
        raise ValueError('plans et exécution incompatibles')
    if run['total'] != sum(j['updates'] for j in run['jobs'].values()):
        raise ValueError('nombre total de mises à jour incohérent')
    paths = {}
    for j in info['jobs']:
        cfg = run['jobs'][j['id']]
        if ('b_sha256' in cfg) != (run['phase']=='main'):
            raise ValueError('phase et décalages de pont incohérents')
        if cfg['seed']!=plan.seed(info['n'],info['beta'],run['phase'],run['batch'],j['j']):
            raise ValueError('graine différente du protocole')
        paths[j['id']] = path(out,j,cfg,info['method'])
    return summarize(run,paths)

if __name__=='__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('plans',type=Path)
    p.add_argument('out',type=Path)
    args = p.parse_args()
    result = analyse(args.plans,args.out)
    print(json.dumps(result,indent=2,allow_nan=False))
    if not result['ok']:
        print('Alarmes',*result['alarms'],file=sys.stderr)
        sys.exit(2)
