"""Apply exactly the test from Section 8, also on the indicated additional pair."""
import sys, hashlib
from pathlib import Path
src=Path(__file__).resolve().parent
sys.path[:0]=[str(src),str(src.parent/'seuil')]
import optimum, propagation, resserre, larger_constants
for path in [Path(__file__),*[Path(m.__file__) for m in (propagation,resserre,optimum,larger_constants)]]:
    print('SHA256',hashlib.sha256(path.read_bytes()).hexdigest(),path,flush=True)
alpha,phi,J="0.04446","0.050",16
value=larger_constants.check(alpha,phi,J,True)
print('1bis sec.8 checked',alpha,phi,J,'R_Z <',larger_constants.up(value,10),flush=True)
propagation.PAIRS.append((propagation.D(alpha),propagation.D(phi)))
if __name__=="__main__":
    sys.exit(optimum.main())
