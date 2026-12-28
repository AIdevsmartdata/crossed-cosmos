"""Geometries for kvu3d-plan 1. Axes (time, x, y), twist bits in this order.

Each constructor returns (number of links, plaquettes, JSON metadata).
A plaquette is a tuple of four signed links, class and touched position.
The ordinary links are numbered 1 + 3*((t*Lx + x)*Ly + y) + direction.
"""

from itertools import combinations, product
from math import prod


def _shape(n, box):
    if type(n) is not int or n < 2 or n % 2:
        raise ValueError("n doit être un entier pair >= 2")
    if box not in ("short", "cube"):
        raise ValueError("boîte attendue 'short' ou 'cube'")
    return [3*n//2 if box == "short" else 2*n, 2*n, 2*n]


def _successors(length, period):
    # Each consecutive interval of length period is a cycle.
    return [t - t % period + (t + 1) % period for t in range(length)]


def _faces(shape, old, extra=None):
    """The entries of extra are the slices t with a second set of links.

    The pair (arrival, rank) identifies the target slice and the block of
    additional temporal links, numbered after the 3*volume ordinary links.
    """
    nt, nx, ny = shape
    area = nx*ny
    for t, x, y in product(range(nt), range(nx), range(ny)):
        r = x*ny + y
        site = t*area + r
        up = (old[t]*area + r,
              site + ny if x + 1 < nx else site + ny - area,
              site + 1 if y + 1 < ny else site + 1 - ny)
        for i, j in combinations(range(3), 2):
            cut = i == 0 and extra is not None and t in extra
            face = (3*site + 1 + i, 3*up[i] + 1 + j,
                    -(3*up[j] + 1 + i), -(3*site + 1 + j))
            yield (t, x, y), i, j, int(cut), face
            if cut:
                arrival, rank = extra[t]
                link = 3*nt*area + rank*area + r + 1
                face = (link, 3*(arrival*area + r) + 1 + j,
                        -(link + up[j] - site), -(3*site + 1 + j))
                yield (t, x, y), i, j, 2, face


def _result(links, rows, classes, **metadata):
    counts = [0]*classes
    for row in rows:
        counts[row[4]] += 1
    return links, rows, dict(metadata, counts=counts)


def bridge(n):
    """Three cubes B towards four short boxes A. Classes (common, B, A).

    For a cross-section (2n)², six gluings are modified. The even squares of the
    checkerboard select exactly one temporal link in each modified plaquette.
    """
    cube, nx, ny = _shape(n, "cube")
    short = _shape(n, "short")[0]
    shape = [3*cube, nx, ny]
    old = _successors(shape[0], cube)
    new = _successors(shape[0], short)
    cuts = [t for t in range(shape[0]) if old[t] != new[t]]
    extra = {t: (new[t], rank) for rank, t in enumerate(cuts)}
    rows = []
    for (_, x, y), _, _, cls, face in _faces(shape, old, extra):
        touch = 2*((x + y) % 2) if cls else -1
        rows.append((*face, cls, touch))
    links = 3*prod(shape) + len(cuts)*nx*ny
    return _result(links, rows, 3, n=n, shape=shape, cuts=cuts,
                   old=[old[t] for t in cuts], new=[new[t] for t in cuts])


def torus(n, box):
    """Torus without twist, single class, no local integration."""
    shape = _shape(n, box)
    old = _successors(shape[0], shape[0])
    rows = [(*face, 0, -1) for *_, face in _faces(shape, old)]
    return _result(3*prod(shape), rows, 1, n=n, shape=shape, box=box)


def twist(n, box, source, target):
    """Oriented edge of the cube of twists. Classes (+ fixed, − fixed, variable).

    The coefficient of class 2 goes from β*sign_source to β*sign_target.
    The stack normal to k has its two other coordinates equal to zero. Two
    neighbouring layers choose different positions, also where an odd stack
    closes. Even a fixed plaquette contains at most one chosen link.
    """
    shape = _shape(n, box)
    for sector in (source, target):
        if not isinstance(sector, str) or len(sector) != 3 or set(sector) - set("01"):
            raise ValueError("secteur attendu sous forme de trois bits, p. ex. '010'")
    changed = [k for k in range(3) if source[k] != target[k]]
    if len(changed) != 1:
        raise ValueError("les secteurs doivent différer d'un seul bit")
    axis, = changed
    sign = 1 - 2*int(source[axis])
    old = _successors(shape[0], shape[0])
    rows = []
    for pos, i, j, _, face in _faces(shape, old):
        cls, touch = 0, -1
        if pos[i] == pos[j] == 0:
            k = 3 - i - j
            if k == axis:
                cls = 2
                layer = pos[k]
                touch = 1 if shape[k] % 2 and layer == shape[k]-1 else 2*(layer % 2)
            else:
                cls = int(source[k])
        rows.append((*face, cls, touch))
    return _result(3*prod(shape), rows, 3, n=n, shape=shape, box=box,
                   source=source, target=target, axis=axis,
                   sign_source=sign, sign_target=-sign)
