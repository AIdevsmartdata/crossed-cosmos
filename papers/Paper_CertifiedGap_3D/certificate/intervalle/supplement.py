"""Verify the additional pair and apply it to the last twenty closed cells."""
from pathlib import Path
import hashlib, sys
src=Path(__file__).resolve().parent
sys.path[:0]=[str(src),str(src.parent/'seuil')]
import optimum, propagation, check_radii, independent_intervals
if not __debug__:
    raise RuntimeError("Enable assertions")
radii=src.parent/'seuil/radii.txt'
for p in (Path(__file__),Path(check_radii.__file__),Path(independent_intervals.__file__),radii):
    print("SHA256",hashlib.sha256(p.read_bytes()).hexdigest(),p)
check_radii.read(radii)
D=propagation.D
propagation.PAIRS.append((D("0.04600"),D("0.050")))
argv=sys.argv[:]
for l,r,h,p in (("2.73","2.74",".0025",16),("2.74","2.745",".001",22),
                ("2.745","2.748",".001",36),("2.748","2.75",".00025",52)):
    sys.argv=argv+["--left",l,"--right",r,"--step",h,"--flux-parts",str(p),"--details"]
    if optimum.main():
        raise SystemExit(1)
print("Closed interval [2.73,2.75] PASS 1/24")
