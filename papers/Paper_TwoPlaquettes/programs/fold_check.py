# OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 OMP_NUM_THREADS=1 python3 -I -B fold_check.py > fold_check.output.txt
"""Two plaquettes on a common link. Deterministic checks with NumPy and SciPy.

rho_d is maximal correlation restricted to real polynomials of degree at most d
in each trace separately. The printed quadrature estimates are not certificates.
"""
import numpy as np
from numpy.polynomial.chebyshev import chebvander
from scipy.special import i0, i1, roots_legendre

DEGREES = (1, 2, 4, 8, 16, 32)
TOL = 2e-10


def quadrature(group, n):
    """Haar coordinates (x,v), residual radius and weights."""
    angle = 2 * np.pi * np.arange(4 * n) / (4 * n)
    if group == "SU(2)":
        # Squared radius is uniform on [0,1] for the uniform disk.
        nodes, weights = roots_legendre(n)
        radius = np.sqrt((1 + nodes) / 2)
        weights = weights / 2
    else:
        radius, weights = np.ones(1), np.ones(1)
    r = np.repeat(radius, len(angle))
    phi = np.tile(angle, len(radius))
    w = np.repeat(weights, len(angle)) / len(angle)
    return r * np.cos(phi), r * np.sin(phi), np.sqrt(1 - r*r), w


def correlations(group, c, h, n):
    x, v, residual, w = quadrature(group, n)
    y = c*x + np.sqrt(1 - c*c)*v
    # h = (h_1, h_2, |h_perp|). Integrate the remaining angle exactly.
    w *= np.exp(h[0]*x + h[1]*v) * i0(h[2]*residual)
    length = np.linalg.norm(h)
    normalizer = 2*i1(length)/length if group == "SU(2)" and length else i0(length)
    np.testing.assert_allclose(w.sum(), normalizer, rtol=TOL)
    root = np.sqrt(w / w.sum())

    def basis(t):
        # Unpivoted QR preserves each degree cutoff. Drop the constant column.
        matrix = root[:, None] * chebvander(t, max(DEGREES))
        return np.linalg.qr(matrix, mode="reduced")[0][:, 1:]

    cross = basis(x).T @ basis(y)
    return np.array([np.linalg.svd(cross[:d, :d], compute_uv=False)[0]
                     for d in DEGREES])


def check(group, c, beta, transverse):
    s = np.sqrt(1 - c*c)
    # The other two staples cancel or both point along a third axis.
    h = (beta*(1 + c), beta*s, 2*beta if transverse else 0)
    rho = correlations(group, c, h, 48)
    np.testing.assert_allclose(rho, correlations(group, c, h, 32), rtol=0, atol=TOL)
    assert np.min(np.diff(rho)) >= -TOL and rho[-1] <= 1 + TOL
    if not beta:
        if group == "SU(2)":
            exact = [abs(c)] + [max(abs(c), abs(4*c*c - 1)/3)] * (len(DEGREES) - 1)
        else:
            modes = np.abs(np.cos(np.arange(1, max(DEGREES)+1) * np.arccos(c)))
            exact = [max(modes[:d]) for d in DEGREES]
        np.testing.assert_allclose(rho, exact, rtol=0, atol=TOL)
    if group == "SU(2)":
        # In these examples the two transverse field lengths coincide.
        assert 1 - rho[-1]**2 >= s*s / (69 + 4*np.hypot(h[1], h[2])) - TOL
    elif c == 0:
        # X^2 + Y^2 = 1 on this circle even under the Wilson tilt.
        np.testing.assert_allclose(rho[1:], 1, rtol=0, atol=TOL)
    print(f"{group:5} {c:10.6f} {beta:5} {h[2]:7}", *(f"{r:10.7f}" for r in rho))


if __name__ == "__main__":
    print("Polynomial correlation estimates by degree (beta = 0 denotes Haar)")
    print("group          c  beta  h_perp", *(f"{d:10}" for d in DEGREES))
    # A right angle and an irrational multiple of pi.
    for cosine in (0., np.cos(np.pi * (np.sqrt(5) - 1) / 2)):
        for coupling in (0, 3):
            for name in ("SU(2)", "U(1)"):
                check(name, cosine, coupling, False)
        check("SU(2)", cosine, 3, True)
    print("Checks passed: normalization, Haar formulas, SU(2) loss and grid refinement.")
