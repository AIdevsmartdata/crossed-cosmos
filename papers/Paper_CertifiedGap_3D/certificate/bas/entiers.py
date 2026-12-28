"""Vérification en entiers des évaluations log et exp de c3.py.
python3 -I entiers.py 0 3 0.005 7 c3_E20_K7
Le préfixe désigne les fichiers .essais, .carres, _points.json et _cellules.json.
"""
from decimal import Decimal
from fractions import Fraction
from pathlib import Path
import tempfile,sys,json
sys.path.insert(0,str(Path(__file__).resolve().parent))
import c3
D=10**90
def log_lower(t):
    # log(x) = 2 atanh(t), t=(x-1)/(x+1).
    assert abs(t)<=Fraction(1,5)
    x,y=t.numerator,t.denominator
    p,q=x,y
    z=0
    for j in range(65):
        z+=(2*D*p)//((2*j+1)*q)
        p*=x*x;q*=y*y
    # Erreur de série < 2*(1/5)^131 / (131*(1-1/25)) < 10^-90.
    return z-1

def exp_lower(z):
    # Taylor d'ordre impair en 0, par défaut quel que soit le signe.
    x=abs(z)
    a=b=w=D
    for j in range(1,146):
        a=(a*x)//(D*j)
        b=-((-b*x)//(D*j))
        w+= -b if z<0 and j%2 else a
    assert w>0
    return (w*c3.Q)//D

def correction(a,m,r):
    H,E,L,U=r
    if a==m or m==0:return c3.Q
    x=Fraction(a);y=Fraction(m)
    b=log_lower((x-y)/(x+y))
    d=x-y;slope=U if d<0 else L
    z=(b*E+D*slope*d.numerator//(c3.Q*d.denominator))//H
    return exp_lower(z)

if __name__=='__main__':
    a,b,h,k,prefix=sys.argv[1:]
    points=c3.grid(a,b,h)
    c3.exp_correction=correction
    with tempfile.TemporaryDirectory(dir='.') as tmp:
        name=tmp+'/entiers'
        c3.bounds(points,int(k),prefix+'.essais',prefix+'.carres',name)
        source=lambda p,s:json.loads(Path(p+'_'+s+'.json').read_text())
        assert source(name,'points')==source(prefix,'points')
        n=0
        for row,ref in zip(source(name,'cellules'),source(prefix,'cellules'),strict=True):
            for edge in ['a','b']:
                assert row[edge]==ref[edge]
                term='mu34_raw_'+edge
                for new,old in zip(row[term],ref[term],strict=True):
                    assert Decimal(new)>=Decimal(old),(row,ref)
                    n+=1
        print('Recalcul entier',prefix,n,'extrémités, toutes les bornes sont confirmées')
