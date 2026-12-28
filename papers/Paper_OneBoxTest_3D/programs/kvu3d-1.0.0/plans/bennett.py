"""Log Z(final) − log Z(initial) by the Bennett identity.

From the kvu3d folder, python3 plans/bennett.py
    file.voisins.f32 --shape Q R M
    file.npz                    # left and right of shape (Q,R,M)
    file.npz --raw              # O of shape (Q,R,M,C), K of shape (Q,C)

The M measurements of one replica may be autocorrelated. The replicas
and the points must be independent, without exchanges between points.
A mean of O, or the series of O* in place of O, is not suitable.
"""

import argparse
import json
import math
import os

import numpy as np


MIN_OVERLAP = 0.1  # Refinement criterion of an early pilot, on the scale 0 to 1/2.


def _real(a):
    a = np.asarray(a)
    if a.dtype.kind not in "iuf":
        raise ValueError("tableau numérique réel attendu")
    return a


def from_raw(O, K):
    """Rebuilds the two raw log-weight differences at each measurement."""
    O, K = _real(O), _real(K).astype(float, copy=False)
    if O.ndim != 4 or K.shape != (O.shape[0], O.shape[3]) or not O.shape[3]:
        raise ValueError("formes attendues O(Q,R,M,C) et K(Q,C), C >= 1")
    delta = np.diff(K, axis=0)
    left = np.zeros(O.shape[:3])
    right = np.zeros_like(left)
    for q, dk in enumerate(delta):
        right[q] = np.einsum("rmc,c->rm", O[q], dk, dtype=float)
        left[q+1] = np.einsum("rmc,c->rm", O[q+1], -dk, dtype=float)
    return left, right


def _logmeanexp(a):
    top = a.max()
    return top + math.log(np.exp(a - top).mean())


def _side(z):
    """Logit of the mean of g(z), derivative under translation, and g for each measurement.

    The two logits have the same value exactly when the means coincide.
    Computing with logarithms makes it possible to diagnose even jumps of ±1000.
    """
    logp = -np.logaddexp(0.0, -z)
    logq = logp - z
    lp, lq = _logmeanexp(logp), _logmeanexp(logq)
    derivative = math.exp(_logmeanexp(logp + logq) - lp - lq)
    return lp - lq, derivative, np.exp(logp)


def _fit(x, y):
    """With x = Δ at the starting point and y = −Δ at the end point, A(f) = B(f).

    A = mean of g(x−f), B = mean of g(y+f). Root bracketed by the
    extrema of the Δ of both series. Newton's method made safe by bisection.
    """
    lo, hi = min(x.min(), -y.max()), max(x.max(), -y.min())
    f = 0.5 * lo + 0.5 * hi
    for _ in range(100):
        a, da, p = _side(x - f)
        b, db, t = _side(y + f)
        error = a - b
        if error == 0 or hi - lo <= 4e-15 * (1 + abs(f)):
            break
        if error > 0:
            lo = f
        else:
            hi = f
        new = f + error / (da + db) if da + db else math.inf
        if abs(new - f) <= 2e-15 * (1 + abs(f)):
            break
        f = new if lo < new < hi else 0.5 * lo + 0.5 * hi
    else:
        raise ArithmeticError("échec de la résolution de l'équation de Bennett")
    # −d(A−B)/df. The derivatives of the logits serve only to find the root.
    slope = (p * (1 - p)).mean() + (t * (1 - t)).mean()
    overlap = 0.5 * (p.mean() + t.mean())
    return float(f), float(overlap), float(slope), p.mean(axis=1), t.mean(axis=1)


def _errors(influence, *, with_influence=False):
    """influence[e,side,r] is centred and divided by sqrt(R(R−1))."""
    node = np.zeros((len(influence) + 1, influence.shape[2]))
    node[:-1] += influence[:, 0]
    node[1:] += influence[:, 1]
    # Two adjacent edges share exactly one point.
    cov = (influence[:-1, 1] * influence[1:, 0]).sum(axis=1)
    result = dict(se=float(np.linalg.norm(node)),
                  point_se=np.linalg.norm(node, axis=1).tolist(),
                  edge_se=np.linalg.norm(influence, axis=(1, 2)).tolist(),
                  adjacent_cov=cov.tolist())
    if with_influence:
        result["influence"] = node.tolist()
    return result


def _jackknife(x, y, f):
    """Removal of one replica at a single point, the other side stays complete."""
    r = len(x)
    diff = np.empty((2, r))
    weak = False
    for i in range(r):
        keep = np.arange(r) != i
        for side, (a, b) in enumerate(((x[keep], y), (x, y[keep]))):
            root, overlap, slope, *_ = _fit(a, b)
            diff[side, i] = root - f
            weak |= overlap < MIN_OVERLAP or slope <= 1e-14
    return diff, weak


def estimate(left, right, *, jackknife=False, with_influence=False):
    """Estimates the total log-ratio without quadrature, with an error from the replicas.

    left[q,r,m] and right[q,r,m] are the log-weights of the neighbour minus that
    of the current point, on *the same measurement*. Use raw weights, or weights
    marginalised over the same links on both sides of an edge. The ends
    left[0] and right[-1] are ignored.

    se is the linearised standard error. point_se[q] is the contribution of
    point q, to be summed in quadrature. adjacent_cov[e] concerns the edges e and e+1.
    If the slope is numerically zero, se and its components are None.
    with_influence adds influence[q][r], centred and divided by sqrt(R(R−1)),
    in order to compare paired estimates. Its norm is se.
    ok tests only the observed overlap, with no guarantee of equilibrium.
    The optional jackknife estimates the finite-sample bias in O(Q R² M).
    value remains the sum of the initial solutions, even with this option.
    """
    left, right = _real(left), _real(right)
    if left.ndim != 3 or left.shape != right.shape:
        raise ValueError("left et right doivent avoir la même forme (Q,R,M)")
    Q, R, M = left.shape
    if Q < 2 or R < 2 or M < 1:
        raise ValueError("il faut Q >= 2, R >= 2 et M >= 1")
    values, overlaps = [], []
    weak, disjoint, singular = [], [], []
    influence = np.zeros((Q-1, 2, R))
    if jackknife:
        delta, jk_weak = np.empty_like(influence), []
    for q in range(Q-1):
        # Conversion to double edge by edge, for large mapped files.
        x = right[q].astype(float, copy=False)
        y = left[q+1].astype(float, copy=False)
        if not (np.isfinite(x).all() and np.isfinite(y).all()):
            raise ValueError(f"différence de log-poids non finie sur l'arête {q}")
        f, overlap, slope, a, b = _fit(x, y)
        values.append(f)
        overlaps.append(overlap)
        if overlap < MIN_OVERLAP:
            weak.append(q)
        if x.max() < -y.max() or -y.min() < x.min():
            disjoint.append(q)
        if slope <= 1e-14:
            singular.append(q)
            continue
        # δf = (δA − δB) / slope. The two columns keep the order
        # of the replicas, for the covariance between the two neighbours of a point.
        norm = slope * math.sqrt(R * (R - 1))
        influence[q, 0] = (a - a.mean()) / norm
        influence[q, 1] = (b.mean() - b) / norm
        if jackknife:
            delta[q], bad = _jackknife(x, y, f)
            if bad:
                jk_weak.append(q)

    result = dict(value=math.fsum(values), edge_values=values, overlaps=overlaps,
                  min_overlap=min(overlaps), weak_edges=weak, disjoint_edges=disjoint,
                  singular_edges=singular, ok=not (weak or disjoint or singular),
                  shape=[Q, R, M])
    if singular:
        result.update(se=None, point_se=None, edge_se=None, adjacent_cov=None)
        if with_influence:
            result["influence"] = None
    else:
        result.update(_errors(influence, with_influence=with_influence))
    if jackknife:
        result.update(jackknife_bias=None, jackknife_value=None, jackknife_se=None,
                      jackknife_weak_edges=jk_weak)
        if not singular:
            avg = delta.mean(axis=2, keepdims=True)
            bias = (R - 1) * float(avg.sum())
            errors = _errors((delta - avg) * math.sqrt((R - 1) / R))
            result.update(jackknife_bias=bias, jackknife_value=result["value"] - bias,
                          jackknife_se=errors["se"])
    return result


def load(path, *, raw=False, shape=None):
    """Opens a .voisins.f32 file (interface SPEC 1.1) or a NumPy archive."""
    if shape is not None:
        if raw or len(shape) != 3 or min(shape) < 1:
            raise ValueError("--shape Q R M est réservé à .voisins.f32")
        if os.path.getsize(path) != 8 * math.prod(shape):
            raise ValueError("taille incompatible avec Q×R×M×2 float32")
        data = np.memmap(path, mode="r", dtype="<f4", shape=(*shape, 2))
        return data[..., 0], data[..., 1]
    with np.load(path, allow_pickle=False) as data:
        if raw:
            return from_raw(data["O"], data["K"])
        return data["left"], data["right"]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file", help="archive .npz ou sortie .voisins.f32")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--raw", action="store_true", help="reconstruire depuis O et K")
    group.add_argument("--shape", nargs=3, type=int, metavar=("Q", "R", "M"))
    parser.add_argument("--jackknife", action="store_true", help="réestimer par retraits")
    args = parser.parse_args(argv)
    try:
        series = load(args.file, raw=args.raw, shape=args.shape)
        print(json.dumps(estimate(*series, jackknife=args.jackknife), allow_nan=False, indent=2))
    except (OSError, KeyError, ValueError, ArithmeticError, TypeError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
