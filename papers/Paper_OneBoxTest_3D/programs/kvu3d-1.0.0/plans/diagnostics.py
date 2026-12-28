"""Comparisons between starts and between halves in time, for the series of the interface SPEC 1.1."""

import math

import numpy as np

if __package__:
    from . import bennett
else:
    import bennett


def _compare(first, second, *, paired):
    values = [first["value"], second["value"]]
    gap = values[0] - values[1]
    if first["se"] is None or second["se"] is None:
        se = None
    elif paired:
        # At each point, the same number denotes the same replica.
        # Subtracting before taking the norm keeps the covariance in time.
        diff = np.subtract(first["influence"], second["influence"])
        se = float(np.linalg.norm(diff))
    else:
        se = math.hypot(first["se"], second["se"])
    return dict(values=values, gap=gap, se=se, z=gap/se if se else None)


def bar(left, right):
    """Bennett estimate and two stability diagnostics, mixed start.

    The first R/2 replicas are cold and the others hot. Each half
    in time contains M/2 measurements of each of the R replicas.
    half_bias = mean of the cold and hot estimates minus the complete
    estimate. An imbalance between the starts can also affect this diagnostic.
    The field ok of Bennett concerns only the global overlap.
    """
    left, right = np.asarray(left), np.asarray(right)
    if left.ndim != 3 or left.shape != right.shape:
        raise ValueError("left et right doivent avoir la même forme (Q,R,M)")
    _, R, M = left.shape
    if R < 4 or R % 2 or M < 2 or M % 2:
        raise ValueError("R pair >= 4 et M pair >= 2 requis")
    r, m = R//2, M//2
    out = bennett.estimate(left, right)
    cold = bennett.estimate(left[:, :r], right[:, :r])
    hot = bennett.estimate(left[:, r:], right[:, r:])
    early = bennett.estimate(left[..., :m], right[..., :m], with_influence=True)
    late = bennett.estimate(left[..., m:], right[..., m:], with_influence=True)
    out["cold_hot"] = _compare(cold, hot, paired=False)
    out["early_late"] = _compare(early, late, paired=True)
    out["half_bias"] = (cold["value"] + hot["value"]) / 2 - out["value"]
    return out
