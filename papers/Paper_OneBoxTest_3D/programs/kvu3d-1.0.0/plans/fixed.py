"""Bridge statistics with offsets b fixed by an independent pilot run.

Sides 0 and 1 of f.pont.f64 are respectively the left (G) and the right (D).
For the edge q, the population ratio is exp(b[q]) E_q[D]/E_{q+1}[G].
The choice of b affects the variance. The errors assume that b was fixed outside
the series analysed, and that replicas and points are independent.

Fallback reduction from the kvu3d folder, using the file
b.txt of the option --pont and the dimensions in the header of the engine.
    python3 plans/fixed.py f.voisins.f32 b.txt f.pont.f64 --shape Q R M
"""

import argparse
import math

import numpy as np

if __package__:
    from . import bennett, diagnostics
else:
    import bennett
    import diagnostics


def _offsets(b, Q):
    b = bennett._real(b).astype(float, copy=False)
    if Q < 2 or b.shape != (Q-1,) or not np.isfinite(b).all():
        raise ValueError("Q >= 2 et un décalage fini par arête sont requis")
    return b


def _halves(series, offset):
    # A single buffer per block of replicas; nothing is written into the series.
    z = np.array(series, dtype=np.float64, order="C", copy=True)
    if not np.isfinite(z).all():
        raise ValueError("différence de log-poids non finie")
    with np.errstate(over="ignore", under="ignore"):
        z += offset
        np.negative(z, out=z)
        np.logaddexp(0., z, out=z)
        np.negative(z, out=z)
        np.exp(z, out=z)
    return z.reshape(len(z), 2, -1).mean(axis=2)


def reduce(left, right, b):
    """Converts the views of f.voisins.f32 into means Q×R×2×2 for f.pont.f64."""
    left, right = bennett._real(left), bennett._real(right)
    if left.ndim != 3 or left.shape != right.shape:
        raise ValueError("left et right doivent avoir la même forme (Q,R,M)")
    Q, R, M = left.shape
    b = _offsets(b, Q)
    if R < 1 or M < 2 or M % 2:
        raise ValueError("R >= 1 et M pair >= 2 requis")
    result = np.zeros((Q, R, 2, 2), dtype="<f8")
    block = max(1, (1 << 20)//M)
    for q in range(Q):
        for start in range(0,R,block):
            part = slice(start,start+block)
            if q:
                result[q,part,:,0] = _halves(left[q,part], b[q-1])
            if q < Q-1:
                result[q,part,:,1] = _halves(right[q,part], -b[q])
    return result


def _summary(data, b, *, paired=False):
    """One value per point, replica and side, after the mean over time."""
    Q, R, _ = data.shape
    d, g = data[:-1, :, 1], data[1:, :, 0]
    D, G = d.mean(axis=1), g.mean(axis=1)
    bad = np.flatnonzero((D <= 0) | (G <= 0))
    if bad.size:
        raise ValueError(f"moyenne de pont nulle sur les arêtes {bad.tolist()}")
    values = b + np.log(D) - np.log(G)
    overlap = (D + G) / 2
    weak = np.flatnonzero(overlap < bennett.MIN_OVERLAP).tolist()
    # Variation of the logarithm. The two contributions from the same point
    # keep the same replica number, for the covariance between neighbours.
    influence = np.empty((Q-1, 2, R))
    influence[:, 0] = (d - D[:, None]) / D[:, None]
    influence[:, 1] = (G[:, None] - g) / G[:, None]
    influence /= math.sqrt(R * (R-1))
    out = dict(value=math.fsum(values), edge_values=values.tolist(),
               overlaps=overlap.tolist(), min_overlap=float(overlap.min()),
               weak_edges=weak, ok=not weak, singular_edges=[], disjoint_edges=None)
    out.update(bennett._errors(influence, with_influence=paired))
    return out


def estimate(reduced, b):
    """Log Z(final) − log Z(initial) and diagnostics for a mixed start.

    shape counts the two halves stored. The number of measurements per half
    and the individual ranges of Δ are unknown after the reduction.
    overlaps is the half-sum of the two logistic means. It coincides
    with the Bennett overlap when b solves the Bennett equation.
    ok checks only its threshold. The statistical bias of the logarithm and
    the approach to equilibrium remain to be checked.
    """
    a = bennett._real(reduced).astype(float, copy=False)
    if a.ndim != 4 or a.shape[2:] != (2, 2):
        raise ValueError("forme attendue (Q,R,2 moitiés,2 côtés)")
    Q, R = a.shape[:2]
    b = _offsets(b, Q)
    if R < 4 or R % 2:
        raise ValueError("R pair >= 4 requis pour les diagnostics")
    if not np.isfinite(a).all() or a.min() < 0 or a.max() > 1:
        raise ValueError("chaque moyenne de pont doit être finie dans [0,1]")
    if a[0, :, :, 0].any() or a[-1, :, :, 1].any():
        raise ValueError("les côtés absents aux extrémités doivent être nuls")
    means = a.mean(axis=2)
    out = _summary(means, b)
    cold = _summary(means[:, :R//2], b)
    hot = _summary(means[:, R//2:], b)
    early = _summary(a[:, :, 0, :], b, paired=True)
    late = _summary(a[:, :, 1, :], b, paired=True)
    out["shape"] = [Q, R, 2]
    out["cold_hot"] = diagnostics._compare(cold, hot, paired=False)
    out["early_late"] = diagnostics._compare(early, late, paired=True)
    out["half_bias"] = (cold["value"] + hot["value"]) / 2 - out["value"]
    return out


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("voisins", help="série .voisins.f32")
    parser.add_argument("offsets", help="fichier des Q−1 décalages du pilote")
    parser.add_argument("pont", help="nouveau fichier .pont.f64")
    parser.add_argument("--shape", nargs=3, type=int, required=True, metavar=("Q", "R", "M"))
    args = parser.parse_args(argv)
    try:
        b = np.loadtxt(args.offsets, ndmin=1)
        left, right = bennett.load(args.voisins, shape=args.shape)
        if left[0].any() or right[-1].any():
            raise ValueError('bord de --voisins non nul')
        reduced = reduce(left, right, b)
        with open(args.pont, "xb") as target:
            target.write(memoryview(reduced))
    except (OSError, ValueError, ArithmeticError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
