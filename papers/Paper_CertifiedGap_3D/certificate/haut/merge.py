"""Join compatible C1 interval enclosures and lower Ritz lists at identical beta."""
from pathlib import Path
import sys,json,hashlib
from decimal import Decimal as D
from itertools import zip_longest
sys.path.insert(0,str(Path(__file__).parent))
from trace import ok,pack
def load(p):
    t=p.read_bytes()
    print('SHA256',hashlib.sha256(t).hexdigest(),p)
    return json.loads(t,parse_float=D)
out=Path(sys.argv[1]); out.mkdir(parents=True,exist_ok=True)
m={}
for folder in sys.argv[2:]:
    for p in sorted(Path(folder).glob('c*.json')):
        k,token=p.stem.split('_')
        b=D(token)
        m.setdefault(b,{}).setdefault(k,[]).append(load(p))
for b,entries in sorted(m.items()):
    if not all(j in entries for j in ('c10','c11','c2')):continue
    S=[]
    for h in ('c10','c11'):
        a=[]
        for rows in zip(*entries[h]):
            lo,hi=zip(*rows)
            pair=max(map(D,lo)),min(map(D,hi))
            ok(pair[0]<=pair[1],'disjoint C1')
            a.append(pair)
        S.append(a)
    L=[]
    for rows in zip(*entries['c2']):
        L.append([max(map(D,q)) for q in zip_longest(*rows,fillvalue='0')])
    res=pack(b,S,L)
    (out/('final_'+str(b)+'.json')).write_text(json.dumps(res,indent=2))

