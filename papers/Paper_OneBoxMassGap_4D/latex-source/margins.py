"""Recheck the rational arithmetic of Section 3 with Python 3.10+.

This is an auxiliary check of the displayed numbers. It uses no proof
assistant and supplies no evidence for hypothesis (B) at physical scales.
"""

import re
from fractions import Fraction as Q
from itertools import pairwise
from math import factorial
from pathlib import Path


def unique(pattern, source):
    match, = re.findall(pattern, source)
    return match


def radius(cell):
    base, _, power = cell.partition("^")
    return Q(base) ** int(power or 1)


def margin(delta):
    """Return n such that n < 10^10 delta <= n + 1, using integers only."""
    if delta <= 0:
        raise ValueError(f"Nonpositive difference {delta}")
    return (10**10 * delta.numerator - 1) // delta.denominator


if not __debug__:
    raise RuntimeError("Remove -O to enable all checks")
folder = Path(__file__).resolve().parent
statement = (folder / "statement.tex").read_text(encoding="utf-8")
proof = (folder / "proof.tex").read_text(encoding="utf-8")
section = proof.split(r"\label{sec:box-trace}")[1].split(r"\section{")[0]
compact = "".join(section.split())
test = statement.split(r"\label{eq:test}")[1].split(r"\end{equation*}")[0]
threshold = Q(unique(r"\\le\s*(\d+\.\d+)", test))
value, first = unique(r"(\d+\.\d+)<f_\{3,4\}\((\d+\.\d+)\)", section)
R = Q(first)
assert Q(value) == threshold == Q("1.01402") and 0 < R < 1
assert r"f_{u,a}(x)=\frac{(1+x^u)^a}{(1+x^a)^u}" in compact
assert Q(unique(r"k_0=3,\\ R=(\d+\.\d+)", section)) == R
print("Section 3 | Strict lower bounds on the margins in units of 10⁻¹⁰")
print(f"f₃,₄({first}) − {value} >", margin((1 + R**3)**4 / (1 + R**4)**3 - threshold), "× 10⁻¹⁰")

# Match radii and scales, then subtract the left side from the right.
assert r"(1+R^u)^A(1+x^a)^u\le(1+x^u)^a" in compact
table = section.split(r"\hline")[1].split(r"\end{array}")[0]
rows = table.strip().split(r"\\")
assert len(rows) == 6
scale = Q(1, 2)  # h/r
print("(3.4)    h/r   a→A   u       side 1     side 2     side 3")
for i, row in enumerate(rows, 1):
    cells = row.split("&")
    a, A, u = map(int, cells[:3])
    assert (a, A, u) == ((4, 6, 3) if i % 2 else (6, 8, 4))
    radii = list(map(radius, cells[3:]))
    assert len(radii) == 4 and radii[0] == R and all(0 < x < 1 for x in radii)
    gaps = [margin((1 + x**u)**a - (1 + y**u)**A * (1 + x**a)**u)
            for y, x in pairwise(radii)]
    print(f"{i:4} {str(scale):>7}   {a}→{A}   {u}", *(f"{g:10}" for g in gaps))
    R = radii[-1]
    if i % 2 == 0:
        scale *= 2
        R = R**2

rho = Q(unique(r"\\rho=(\d+\.\d+)", section))
c = Q(unique(r"c=(\d+\.\d+)", section))
factors = unique(r"\\alpha,\\eta\\\) in \\\(([\d.,]+)\\\)", section)
coeff = list(map(Q, factors.split(",")))
steps = unique(r"(\d+\.\d+)R,(\d+\.\d+)R,cR", section)
assert coeff == [1, *map(Q, steps), c] and 0 < rho < 1 and c == Q(9, 4)
assert r"(a,A,u)=(4,8,3)" in section
assert r"(8\alpha^3+3\eta^4\rho)(2+\eta^3\rho^3)\le8\eta^3" in compact
# The left side increases on [0, rho]. At radius zero, (3.4) holds with equality.
uniform = []
for alpha, eta in pairwise(coeff):
    assert 0 < alpha < eta and eta * rho < 1
    uniform.append(margin(8*eta**3 - (8*alpha**3 + 3*eta**4*rho)*(2 + eta**3*rho**3)))
print("Three margins at ρ", *uniform)
assert scale == 4 and R == radius(unique(r"with radius \\\(([\d.]+\^2)\\\)", section))
assert R == radius(unique(r"([\d.]+\^2)<\\rho", section))
print("ρ − R₀ >", margin(rho - R), "× 10⁻¹⁰ | ρ − (cρ)² >", margin(rho - (c*rho)**2), "× 10⁻¹⁰")

# For x = 4/5, the alternating series gives P₅(x) < exp(−x).
start, q, power, exponent = unique(
    r"c\^2\\,([\d.]+\^2)\\le\((\d+/\d+)\)\^\{(\d+)\}\\le e\^\{-(\d+/\d+)\}", section)
assert R == radius(start) and Q(exponent) == scale / 5
bound = Q(q)**int(power)
x = Q(exponent)
assert 0 < x < 1
lower = sum((-x)**k / factorial(k) for k in range(6))
print(f"({q})^{power} − c²R₀ >", margin(bound - c*c*R),
      f"× 10⁻¹⁰ | P₅({exponent}) − ({q})^{power} >", margin(lower - bound), "× 10⁻¹⁰")
print("P₅ is the degree-five Taylor polynomial of exp(−x) at zero.")
print("Rational checks passed. This does not verify (B) or the analytic argument.")
