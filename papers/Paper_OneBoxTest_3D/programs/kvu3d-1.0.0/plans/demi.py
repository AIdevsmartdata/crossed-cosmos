"""Prepares five pilots, or a single main run, at half precision on α.
See plans/README.md. Never runs the engine.
"""
import argparse
import json
from pathlib import Path
import sys
import tempfile
sys.path.insert(0,str(Path(__file__).resolve().parent))
import budget,commands,plan,scale

POINTS = {'b606':(None,.003), 's19':(1.9,.003), 's18':(1.8,.006),
          's16':(1.6,.006), 's14':(1.4,.006)}
EXE = './kvu3d/bin/kvu3d_cuda_f32'


def describe(key,temporal):
    s,alpha = POINTS[key]
    return dict(n=4,beta=6.06 if s is None else scale.beta(4,s),targets=[alpha,.001],
                batch=int(temporal),steps=16384 if temporal else 4096,
                local_F=8 if temporal else 0,spec='1.4' if temporal else '1.2')


def write(file,data):
    with file.open('x') as f:
        json.dump(data,f,indent=2,allow_nan=False)
        f.write('\n')


def build(root,exe=EXE,temporal=False):
    if root.exists() and any(root.iterdir()):
        raise FileExistsError('utiliser un dossier neuf')
    records = {}
    for key in POINTS:
        settings = describe(key,temporal)
        d = root/key/'plans'
        info = plan.generate(d,4,settings['beta'],temporal=temporal)
        run = commands.prepare(d,root/key/'pilote',exe,spec=settings['spec'],
                               batch=settings['batch'],steps=settings['steps'],
                               locals3=(0,0,settings['local_F']))
        records[key] = dict(**settings,manifest=run['manifest'],pilot_updates=run['total'],
                            pilot_bytes=commands.binary_bytes(info,run))
    write(root/'campagne.json',dict(temporal=temporal,points=records))
    return records


def config(root,key):
    campaign=json.loads((root/'campagne.json').read_text())
    row=campaign['points'][key]
    expected=describe(key,campaign['temporal'])
    if any(row[k]!=v for k,v in expected.items()):
        raise ValueError('cibles ou paramètres de campagne modifiés')
    d=root/key/'plans'
    info=plan.read(d)
    if (commands.digest(d/'manifest.json')!=row['manifest'] or info['n']!=4 or
            info['beta']!=row['beta'] or info['method']!='bar' or
            [j['id'] for j in info['jobs']]!=plan.IDS):
        raise ValueError('jeu de plans incohérent')
    return row,info


def principal(root,key,pilot,cap,exe=EXE):
    """The pilot is the JSON report produced by analyse.py. The phases have distinct seeds."""
    row,info=config(root,key)
    ref=json.loads(pilot.read_text())
    if (any(ref[k]!=row[k] for k in ('n','beta','manifest','batch')) or
            ref['total']!=row['pilot_updates'] or ref['phase']!='pilot' or
            not ref['ok'] or ref['alarms'] or not ref['complete'] or
            list(ref['paths'])!=plan.IDS):
        raise ValueError('pilote incomplet, en alarme ou incompatible')
    for i,name in enumerate(plan.IDS):
        path=ref['paths'][name]
        cfg=path['config']
        expected=dict(R=32,T=1024,S=row['steps'],m=1,k=1,
                      local=row['local_F'] if name=='F' else 0,
                      seed=plan.seed(4,row['beta'],'pilot',row['batch'],i))
        if (any(cfg.get(k,0)!=v for k,v in expected.items()) or path['alarms'] or
                len(path['edge_values'])!=info['jobs'][i]['Q']-1):
            raise ValueError(f'paramètres de pilote incompatibles sur {name}')
    alloc=budget.reprice(ref,*row['targets'])
    alloc.update(manifest=row['manifest'],pilot_sha256=commands.digest(pilot),
                 beta=row['beta'],n=row['n'])
    out=root/key/'principal'
    with tempfile.TemporaryDirectory(dir=root/key) as tmp:
        file=Path(tmp)/'allocation.json'
        write(file,alloc)
        run=commands.prepare(root/key/'plans',out,exe,phase='main',batch=row['batch'],
                             allocation=file,pilot=pilot,cap=cap,spec=row['spec'])
        write(out/'allocation.json',alloc)
    return run,commands.binary_bytes(info,run)


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    sub=p.add_subparsers(dest='action',required=True)
    b=sub.add_parser('plans')
    b.add_argument('root',type=Path)
    b.add_argument('--temporal',action='store_true')
    b.add_argument('--exe',default=EXE)
    a=sub.add_parser('principal')
    a.add_argument('root',type=Path)
    a.add_argument('key',choices=POINTS)
    a.add_argument('--pilot',type=Path,required=True)
    a.add_argument('--cap',type=int,required=True,help='mises à jour disponibles pour ce principal')
    a.add_argument('--exe',default=EXE)
    args=p.parse_args()
    if args.action=='plans':
        for name,rec in build(args.root,args.exe,args.temporal).items():
            print(name,rec['beta'],rec['targets'],rec['pilot_updates'],'mises à jour pilote')
    else:
        run,size=principal(args.root,args.key,args.pilot,args.cap,args.exe)
        print(run['total'],'mises à jour du principal,',size,'octets de binaires')
    print('Préparation seule. Ne pas cumuler avec le principal nominal aux mêmes graines.')
