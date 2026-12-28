"""Independent comparisons after both runs. No new bounds borrowed from B7."""
from pathlib import Path
import json,sys,hashlib
from decimal import Decimal as D
sys.path.insert(0,str(Path(__file__).parent/'intervalle'))
from propagation import I,check
root=Path(__file__).parent/'resultats'
def load(path):
    t=path.read_bytes()
    print('SHA256',hashlib.sha256(t).hexdigest(),path)
    return json.loads(t,parse_float=D)
def show(name,z):
    print(name,z.l,z.h)
def overlap(x,y):
    i=I(*x);j=I(*y)
    print("B7",float(j.l),float(j.h),"new",float(i.l),float(i.h))
    check(i.h>=j.l and j.h>=i.l,'disjoint')
for beta,sub in [('2.0','ind0'),('2.2','ind2'),('2.3','ind26'),('2.35','ind26'),('2.4','ind26'),('2.6','ind26')]:
    b=root/('b7'+beta.replace('.','')); d=root/sub
    if not b.exists(): continue
    print('beta',beta)
    A=[]
    for h in range(2):
        data=load(b/'B7_spectres'/('C1_b'+beta+'_22_'+str(h)+'0.json'))
        row=load(d/('c1'+str(h)+'_'+beta+'.json'))
        for nu in range(2):
            overlap(row[nu],data['nu'+str(nu)]['T4'])
        A.append([I(*pair) for pair in row])
    T=load(d/('final_'+beta+'.json'))['T24']
    T0,T1=T
    if (b/'replay.json').exists():
        S=load(b/'replay.json')['T24']
        for nu in range(2):
            for v,w in zip(T[nu],S[nu]):overlap(v,w)
    if beta=='2.4':
        a,c=A[0];f,g=A[1]
        show("w001/W224",(a-c)/(a+c))
        show("w100/W224",(f+g)/(a+c))
        show("w101/W224",(f-g)/(a+c))
        show("logW224",((a+c)/2).log())
        a,c=I(*T0[2]),I(*T1[2])
        show("logW244",((a+c)/2).log())
        show("w001/W244",(a-c)/(a+c))
print('All intervals checked above intersect.')
