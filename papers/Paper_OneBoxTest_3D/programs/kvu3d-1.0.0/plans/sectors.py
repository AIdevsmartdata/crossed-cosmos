"""Independent log-ratios → observables, and checks of the inequalities of the article.

The edges are oriented from the first triplet to the second, log[Z(end)/Z(start)].
The names D6 and D8 denote the short box and the cube even if n differs from 4.
The first bit is time.
"""

import math

import numpy as np


SHORT_EDGES = ("000010", "010011", "100110", "110111",
               "000100", "010110", "011111")
CUBE_EDGES = ("000100", "100110", "110111")
_VERTICES = ("000", "010", "011", "100", "110", "111")
_SECTORS = tuple(format(h, "03b") for h in range(8))
_WALSH = np.array([[(-1)**((k & h).bit_count()) for k in range(8)]
                   for h in range(8)])


def _short_fit():
    # log r_000 = 0. Equal weights fixed before the measurements, even if the
    # errors of the seven edges are different.
    eye = np.eye(6)
    incidence = np.array([eye[_VERTICES.index(e[3:])] - eye[_VERTICES.index(e[:3])]
                          for e in SHORT_EDGES])
    return np.vstack((np.zeros((1, 7)), np.linalg.pinv(incidence[:, 1:])))


_SHORT = _short_fit()
# The three edges of the cube form a tree, hence the cumulative sums.
_CUBE = np.tri(4, 3, k=-1)
# Columns of characters summed over each symmetry class.
_CH_SHORT = _WALSH @ np.eye(6)[[0, 1, 1, 2, 3, 4, 4, 5]]
# Positive sums W ± w_100 for (7) and (9), without subtracting values
# close to each other when the log-ratios differ by a very large amount.
_CH_SHORT = np.vstack((_CH_SHORT, _CH_SHORT[0] + _CH_SHORT[4],
                       _CH_SHORT[0] - _CH_SHORT[4]))
_CH_CUBE = _WALSH @ np.eye(4)[[k.bit_count() for k in range(8)]]


def _box(y, fit, chars):
    """A row contains the value, then its gradient with respect to y."""
    logs = fit @ y
    peak = logs.max()
    ratios = np.exp(logs - peak)
    total = chars[0] @ ratios
    p = ratios / total
    # p contains one entry per representative, repeated with its multiplicity
    # in the product by chars[0]. The factor 1/8 stays in D.
    log_d = np.r_[peak + math.log(total / 8), (chars[0]*p) @ fit]
    d = math.exp(log_d[0]) * np.r_[1., log_d[1:]]
    weights = np.column_stack((chars @ p, chars @ (p[:, None]*(fit - log_d[1:]))))
    weights[0] = 0.
    weights[0, 0] = 1.  # w_000 / W is constant
    return d, log_d, weights


def _checks(y, se, short, cube, alpha):
    """(6) is split into two smooth inequalities, also at zero flux."""
    checks = {}

    def check(key, row):
        if row is None:
            checks[key] = dict(value=None, se=None, jacobian=None,
                               reason="base négative hors du domaine de (8)")
        else:
            checks[key] = dict(value=float(row[0]), jacobian=row[1:].tolist(),
                               se=float(np.linalg.norm(se * row[1:])))

    # Circulations before the fit. The two rectangles share the edge 5.
    for k in (0, 1):
        grad = np.zeros_like(y)
        grad[[k, k+5, k+2, k+4]] = [1, 1, -1, -1]
        check(f"cycle_{k+1}", np.r_[grad @ y, grad])

    def positivity(box, w):
        for axis, bit in (("", 4), ("_x", 2), ("_y", 1)):
            for h in range(8):
                if h & bit:
                    continue
                key = f"eq6_{box}{axis}_{_SECTORS[h]}"
                check(key + "_plus", w[h] + w[h+bit])
                check(key + "_minus", w[h] - w[h+bit])

    if cube is None:
        positivity("short", short)  # units of W_short, for lack of a gluing
        return checks

    # The normalisation W_cube=1 implies W_short=exp(alpha/4).
    w = short.copy()
    w[:, 1:] += w[:, :1] * (alpha[1:] / 4)
    w *= math.exp(alpha[0]/4)
    positivity("short", w)
    positivity("cube", cube)
    v = 4/3

    def power(row):
        x = float(row[0])
        return np.r_[x**v, v * x**(v-1) * row[1:]]

    # W ± w_100 is a sum of positive Z in the reconstruction.
    plus, minus = power(w[8]), power(w[9])
    check("eq7", (plus + minus)/2 - cube[0])
    for j in (1, 2):
        # If a measured flux is negative, keep the sign in (6) and
        # report that the function K_v of the lemma does not apply.
        check(f"eq8_{_SECTORS[j]}", power(2*w[j])/2 - cube[j] if w[j, 0] >= 0 else None)
    check("eq9", plus - cube[0] - cube[4])
    return checks


def evaluate(y, se):
    """Takes the 7 SHORT_EDGES, or these 7, then the 3 CUBE_EDGES, then F.

    se contains the standard errors of the independent log-ratios, one per
    edge of the graph of sectors, then that of F if present. The covariance
    returned is linearised (delta method), in the order of names. The
    checks use the same gradients. The cycles must vanish,
    the margins eq6 to eq9 must be positive or zero. No sign
    constraint is used to estimate the weights.
    """
    y, se = np.asarray(y), np.asarray(se)
    if y.shape not in ((7,), (11,)) or y.shape != se.shape:
        raise ValueError("deux vecteurs de taille 7 ou 11 attendus")
    if any(v.dtype.kind not in "iuf" or not np.isfinite(v).all() for v in (y, se)):
        raise ValueError("vecteurs réels finis attendus")
    if (se < 0).any():
        raise ValueError("erreurs-types négatives")
    y, se = y.astype(float), se.astype(float)
    d6, log6, short = _box(y, np.pad(_SHORT, ((0, 0), (0, y.size-7))), _CH_SHORT)
    cube = alpha = None
    if y.size == 11:
        d8, log8, cube = _box(y, np.pad(_CUBE, ((0, 0), (7, 1))), _CH_CUBE)
        f = np.r_[y[-1], np.zeros(10), 1.]
        alpha = f + 4*log6 - 3*log8
        observables = dict(F=f, D6=d6, D8=d8, alpha=alpha)
    else:
        observables = dict(D6=d6)
    observables["phi"] = short[2]
    for name, weights in (("short", short), ("cube", cube)):
        if weights is not None:
            observables.update((f"{name}_{h}", weights[i]) for i, h in enumerate(_SECTORS))
    rows = np.array(list(observables.values()))
    jac = rows[:, 1:]
    weighted = jac * se
    cov = weighted @ weighted.T
    return dict(names=list(observables), values=rows[:, 0].tolist(),
                se=np.sqrt(cov.diagonal()).tolist(), jacobian=jac.tolist(),
                cov=cov.tolist(), checks=_checks(y, se, short, cube, alpha))
