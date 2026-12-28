"""Recalculate the neutral 2x4 moment bounds from an isolated B7 replay.
python3 -I extract.py B7_spectres 2.4 --output replay.json
The NPZ values are assumed to be lower bounds stored in binary64, and the
C1 decimals to be outward bounds. No computation of matrix entries here.
"""
import argparse
import hashlib
import json
from decimal import Decimal as D
from itertools import zip_longest
from pathlib import Path
import numpy as np
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent))
from propagation import I, check


def audit(f):
    print('SHA256',hashlib.sha256(f.read_bytes()).hexdigest(),f)
    return f


def spectrum(files):
    check(files,'no Ritz data')
    candidates = [[],[]]
    for f in files:
        with np.load(audit(f),allow_pickle=False) as z:
            for n in (0,1):
                data = z['mu'+str(n)]
                check(data.dtype == np.float64 and data.ndim == 1 and np.isfinite(data).all(), f)
                candidates[n].append(sorted((max(D(0),D.from_float(float(u))) for u in data),
                                            reverse=True))
    return [[max(col) for col in zip_longest(*rows,fillvalue=D(0))] for rows in candidates]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('directory',type=Path)
    parser.add_argument('beta')
    parser.add_argument('--output',type=Path,required=True)
    parser.add_argument('--no-c4',action='store_true')
    args = parser.parse_args()
    root,b = args.directory,args.beta
    print('Command:',*sys.argv)
    audit(Path(__file__))
    audit(Path(__file__).with_name('propagation.py'))
    def mean(q):
        f = audit(root/f'C1_b{b}_22_{q}.json')
        row = json.loads(f.read_text(),parse_float=D)
        check(D(row['beta'])==D(b) and row['section']==[2,2] and
              row['secteur']==[int(i) for i in q],f)
        def outward(data):
            # Also cover a possible shortest-representation conversion from binary64.
            lo,hi = map(D,data)
            return I(min(lo,D.from_float(float(lo))),max(hi,D.from_float(float(hi))))
        return sum((outward(row['nu'+str(n)]['T4']) for n in (0,1)),I(0))/2
    W,w = mean('00'),mean('10')
    mu = spectrum(sorted(root.glob(f'ritz_b{b}_24_00_s*.npz')))
    table = []
    for S,row in zip((W+w,W-w),mu):
        powers = [sum((I(x)**k for x in row[1:]),I(0)) for k in (2,3,4)]
        rest = (I(S.h)-powers[0]).h
        check(rest>0 and rest>=(I(row[0])**2).l,'inconsistent Ritz and C1')
        moments = []
        for k,r,p in zip((2,3,4),powers,(I(rest),I(rest).pow32(),I(rest)**2)):
            lo = (I(row[0])**k+r).l
            hi = (p+r).h
            if k==2:
                lo,hi = max(lo,S.l), S.h
            check(lo<=hi, k,lo,hi)
            moments.append([lo,hi])
        table.append(moments)
    result = dict(beta=b,T24=table,w224=w.h)
    f = root/f'etat_b{b}_34.npz'
    if f.exists():
        result['mu34'] = [row[0] for row in spectrum([f])]
    c4 = sorted(root.glob(f'ritz_b{b}_44_00_s*.npz'))
    if c4 and not args.no_c4:
        result['mu44'] = spectrum(c4)
    args.output.write_text(json.dumps(result,default=str,indent=2)+'\n')
    audit(args.output)


if __name__=='__main__':
    main()
