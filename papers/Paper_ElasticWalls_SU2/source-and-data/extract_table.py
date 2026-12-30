from pathlib import Path
import re
from decimal import Decimal
p=Path(__file__).resolve().parent
r={}
lines=(p/'res.txt').read_text().splitlines()
assert len(lines)==144 and sum(' grp=1 ' in line for line in lines)==72
for line in lines:
    m=re.match(r'lam=([.\d]+) R=4 d=4 b=([.\d]+) grp=2 J_R=([-\d.]+) \(([.\d]+)\)',line)
    if m:
        w,b,x,s=map(Decimal,m.groups())
        assert (b,w) not in r and ' Q=144 ' in line
        r[b,w]=f'{x:.4f}({int(s*10000)})'
assert set(r)=={(b,w) for b in [0.5,1,1.5,2,2.5,3,4,8] for w in [0,0.5,1,2,4,8,16,32,64]}
cols=[0,1,4,16,64]
out=[r'\begin{tabular}{c|ccccc}',r'$\beta\backslash\lambda$ & 0 & 1 & 4 & 16 & 64 \\ \hline']
for b in sorted(set(k[0] for k in r)):
    out.append(' & '.join([f'{b:.1f}']+[r[b,w] for w in cols])+r' \\')
out.append(r'\end{tabular}')
(p/'table.tex').write_text('\n'.join(out)+'\n')

