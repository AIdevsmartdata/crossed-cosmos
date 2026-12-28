"""Prepares the commands of the engine, without running them. See plans/README.md."""
from pathlib import Path
import sys
import argparse
import hashlib
import json
import shlex
import math
sys.path.insert(0,str(Path(__file__).resolve().parent))
import plan, budget

def digest(file):
    return hashlib.sha256(Path(file).read_bytes()).hexdigest()

def binary_bytes(info,run):
    """Size of the binary outputs, without the texts and the offsets."""
    total = 0
    for item in info['jobs']:
        cfg = run['jobs'][item['id']]
        c,m = item['C'],cfg['S']//cfg['m']
        size = 32*c
        if run['method']=='bar':
            native = run['phase']=='main' and cfg.get('spec')!='1.1'
            size += 32 if native else 8*m
        if cfg.get('series'):
            size += 4*m*c
        total += item['Q']*cfg['R']*size
    return total

def prepare(plans,out,exe,phase='pilot',batch=0,allocation=None,pilot=None,lot=None,cap=None,steps=None,locals3=None,
            spec='1.4',series=False):
    info = plan.read(plans)
    n,b,method = info['n'],info['beta'],info['method']
    manifest = digest(plans/'manifest.json')
    if spec not in ('1.1','1.2','1.4'):
        raise ValueError('interface attendue 1.1, 1.2 ou 1.4')
    if spec!='1.4' and any('local_links' in i for i in info['jobs']):
        raise ValueError('les plans avec une liste de liens locaux exigent SPEC 1.4')
    if phase=='main' and (not allocation or not pilot or cap is None):
        raise ValueError('production : fournir pilote, allocation et plafond en mises à jour')
    if phase!='main' and (allocation or pilot):
        raise ValueError("les décalages de production sont réservés à --phase main")
    if lot is not None and lot<1:
        raise ValueError('lot positif requis')
    if allocation and (steps or locals3):
        raise ValueError('le principal doit reprendre les paramètres du pilote')
    if steps is not None and (steps<2 or steps%2):
        raise ValueError('nombre pair de pas attendu')
    if locals3 is not None and (len(locals3)!=3 or min(locals3)<0):
        raise ValueError('trois entiers positifs ou nuls requis')
    if allocation:
        alloc = json.loads(allocation.read_text())
        ref = json.loads(pilot.read_text())
        if alloc['manifest']!=manifest or ref['manifest']!=manifest:
            raise ValueError('plans du pilote différents')
        if budget.reprice(ref,*alloc['targets'])['R']!=alloc['R']:
            raise ValueError('allocation différente de celle du pilote')
        if alloc['pilot_sha256']!=digest(pilot):
            raise ValueError('mauvais fichier pilote')
    run = dict(n=n,beta=b,manifest=manifest,phase=phase,batch=batch,method=method,
               jobs={},total=0)
    if allocation:
        run.update(targets=alloc['targets'],pilot_sha256=digest(pilot))
    lines = ['#!/bin/sh','set -eu']
    for item in info['jobs']:
        j,key = item['j'],item['id']
        r = alloc['R'][j] if allocation else budget.PILOT['R']
        cfg = dict(budget.PILOT,R=r,seed=plan.seed(n,b,phase,batch,j))
        if allocation:
            for param in ('S','T','m','k','local'):
                cfg[param] = ref['paths'][key]['config'].get(param,0)
        else:
            cfg['S'] = steps or cfg['S']
            cfg['local'] = (locals3 or (0,0,0))[0 if j<7 else 1 if j<10 else 2]
        if spec!='1.4':
            if cfg['local']:
                raise ValueError(f'pas locaux incompatibles avec SPEC {spec}')
            cfg['spec'] = spec
        if series:
            cfg['series'] = True
        if cfg['local'] and not item.get('local_links') and not any(item['dk']):
            raise ValueError(f'aucun lien local sur le chemin {key} à couplages constants')
        L = item.get('local_links', 4*item['meta']['counts'][2] if j<10 else
                     (32 if n==2 else 36)*(2*n)**2)
        period = cfg['local']+1
        length = cfg['S']+cfg['T']
        full = (length+period-1)//period
        cfg['updates'] = r*item['Q']*(item['N']*full+L*(length-full))*(1+cfg['k'])
        run['total'] += cfg['updates']
        # Batches of points; the copy number of each chain does not change.
        size = lot or min(item['Q'],max(1,int(2e8/(r*item['N']))))
        args = [exe,'--plan',plans/(key+'.plan'),'--sortie',out/(key+'.out'),
                '--repliques',r,'--therm',cfg['T'],'--pas',cfg['S'],'--mesure',cfg['m'],
                '--nor',cfg['k'],'--depart','mixte','--graine',cfg['seed'],'--lot',min(item['Q'],size)]
        if cfg['local']:
            args += ['--locaux',cfg['local']]
        if series:
            args += ['--series']
        if allocation and spec!='1.1':
            args += ['--pont',out/(key+'.b')]
        elif method=='bar':
            args += ['--voisins']
        lines.append(shlex.join(list(map(str,args))))
        run['jobs'][key] = cfg
    if cap is not None and (not math.isfinite(cap) or run['total']>cap):
        raise ValueError(f"plafond dépassé, besoin de {run['total']} mises à jour")
    out.mkdir(parents=True,exist_ok=True)
    if any(out.iterdir()):
        raise FileExistsError('sortie non vide, utiliser un nouveau dossier')
    if allocation:
        for key,cfg in run['jobs'].items():
            f = out/(key+'.b')
            f.write_text(''.join('%.17g\n'%x for x in ref['paths'][key]['edge_values']))
            cfg['b_sha256'] = digest(f)
    (out/'run.json').write_text(json.dumps(run,indent=2,allow_nan=False)+'\n')
    (out/'run.sh').write_text('\n'.join(lines)+'\n')
    return run

if __name__=='__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('plans',type=Path)
    p.add_argument('out',type=Path)
    p.add_argument('--exe',default='./kvu3d/kvu3d')
    p.add_argument('--spec',choices=('1.1','1.2','1.4'),default='1.4',
                   help='en 1.1 le principal écrit les voisins et la réduction utilise les b du pilote')
    p.add_argument('--series',action='store_true',help='écrire aussi les séries brutes pour contrôle')
    p.add_argument('--phase',choices=plan.PHASES,default='pilot')
    p.add_argument('--batch',type=int,default=0)
    p.add_argument('--allocation',type=Path)
    p.add_argument('--pilot',type=Path)
    p.add_argument('--lot',type=int)
    p.add_argument('--cap',type=float)
    p.add_argument('--steps',type=int,help='S du pilote, repris par le principal')
    p.add_argument('--locals3',type=int,nargs=3,metavar=('S0','C0','F'))
    a = p.parse_args()
    run = prepare(**vars(a))
    print(run['total'],'mises à jour prévues, aucune lancée.',a.out/'run.sh')
    print(binary_bytes(plan.read(a.plans),run),'octets de sorties binaires prévus.')
