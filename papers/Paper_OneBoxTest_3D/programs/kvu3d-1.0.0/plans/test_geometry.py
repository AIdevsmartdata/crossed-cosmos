"""Run from the kvu3d folder with python3 plans/test_geometry.py"""

import json
import math
import random
import sys
import unittest
from collections import Counter
from itertools import combinations, product
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import geometry


def tori(shape, period, links):
    """Builds each torus separately from its vertices and oriented edges.

    The links are identified by their two vertices. The second call reuses
    the numbers of the first one if the two vertices coincide (common gluings).
    """
    _, nx, ny = shape
    for start in range(0, shape[0], period):
        steps = (period, nx, ny)
        sites = list(product(*(range(d) for d in steps)))
        edges = {}
        for p in sites:
            for i in range(3):
                q = list(p)
                q[i] = (q[i] + 1) % steps[i]
                pair = ((p[0] + start, *p[1:]), (q[0] + start, *q[1:]))
                edges[p, i] = links.setdefault(pair, len(links) + 1), tuple(q)
        for p in sites:
            for i, j in combinations(range(3), 2):
                a, pi = edges[p, i]
                d, pj = edges[p, j]
                b, r = edges[pi, j]
                c, s = edges[pj, i]
                if r != s:
                    raise AssertionError("carré ouvert")
                yield (a, b, -c, -d), p, i, j


def mul(q, r):
    a, b, c, d = q
    w, x, y, z = r
    return (a*w - b*x - c*y - d*z, a*x + b*w + c*z - d*y,
            a*y - b*z + c*w + d*x, a*z + b*y - c*x + d*w)


def inv(q):
    a, b, c, d = q
    return a, -b, -c, -d


def trace(face, field):
    q = (1, 0, 0, 0)
    for e in face:
        q = mul(q, field[e] if e > 0 else inv(field[-e]))
    return q[0]


class TestGeometry(unittest.TestCase):
    def check_touches(self, rows, variable, multiplicity):
        chosen = Counter()
        for *face, cls, touch in rows:
            if cls in variable:
                self.assertIn(touch, range(4))
                chosen[abs(face[touch])] += 1
            else:
                self.assertEqual(touch, -1)
        self.assertEqual(set(chosen.values()), {multiplicity})
        for *face, cls, _ in rows:
            count = sum(abs(e) in chosen for e in face)
            self.assertLessEqual(count, 1)
            if multiplicity == 4 or cls in variable:
                self.assertEqual(count, int(cls in variable))

    def test_bridge_endpoints(self):
        for n in (2, 4, 6):
            links = {}
            count, rows, meta = geometry.bridge(n)
            shape = [6*n, 2*n, 2*n]
            area = (2*n)**2
            self.assertEqual(meta["shape"], shape)
            self.assertEqual(meta["counts"], [(18*n-12)*area, 12*area, 12*area])
            self.assertEqual(count, (18*n+6)*area)
            self.assertEqual(json.loads(json.dumps(meta)), meta)
            if n == 4:
                self.assertEqual(meta["cuts"], [5, 7, 11, 15, 17, 23])
                self.assertEqual(meta["old"], [6, 0, 12, 8, 18, 16])
                self.assertEqual(meta["new"], [0, 8, 6, 16, 12, 18])
            for cls, length in ((1, 2*n), (2, 3*n//2)):
                expected = {p for p, *_ in tori(shape, length, links)}
                active = [r[:4] for r in rows if r[4] in (0, cls)]
                self.assertEqual(len(active), len(expected))
                self.assertEqual(set(active), expected)
                degree = Counter(abs(e) for p in active for e in p)
                self.assertEqual(len(degree), 3*math.prod(shape))
                self.assertEqual(set(degree.values()), {4})
            self.assertEqual(len(links), count)
            self.check_touches(rows, {1, 2}, 4)
            starts = {e: p for (p, _), e in links.items()}
            for *face, cls, touch in rows:
                if cls:
                    _, x, y = starts[abs(face[touch])]
                    self.assertIn(touch, (0, 2))
                    self.assertEqual((x + y) % 2, 0)

    def test_gauge(self):
        rng = random.Random(1804)

        def unit():
            q = [rng.gauss(0, 1) for _ in range(4)]
            norm = math.hypot(*q)
            return tuple(x/norm for x in q)

        for plan, periods in ((geometry.bridge(2), [4, 3]),
                              (geometry.twist(2, "short", "011", "111"), [3])):
            _, rows, meta = plan
            links = {}
            for length in periods:
                list(tori(meta["shape"], length, links))
            gauge = {p: unit() for p, _ in links}
            before = {e: unit() for e in links.values()}
            after = {e: mul(mul(gauge[p], before[e]), inv(gauge[q]))
                     for (p, q), e in links.items()}
            for *face, _, _ in rows:
                self.assertAlmostEqual(trace(face, before), trace(face, after), delta=4e-15)

    def test_twists(self):
        for n, box in product((2, 4, 6), ("short", "cube")):
            shape = [3*n//2 if box == "short" else 2*n, 2*n, 2*n]
            expected = list(tori(shape, shape[0], {}))
            size = 3*math.prod(shape)
            count, rows, meta = geometry.torus(n, box)
            self.assertEqual(count, size)
            self.assertEqual(meta["counts"], [size])
            self.assertEqual(rows, [(*face, 0, -1) for face, *_ in expected])
            # The 24 oriented edges at n=2, the three orientations beyond.
            for mask, k in product(range(8 if n == 2 else 1), range(3)):
                source = format(mask, "03b")
                target = format(mask ^ (4 >> k), "03b")
                count, rows, meta = geometry.twist(n, box, source, target)
                self.assertEqual(count, size)
                self.assertEqual(len(rows), size)
                self.assertEqual(meta["axis"], k)
                self.assertEqual(meta["shape"], shape)
                self.assertEqual(json.loads(json.dumps(meta)), meta)
                fixed = sum(shape[d] for d in range(3) if d != k and source[d] == "1")
                self.assertEqual(meta["counts"], [size-fixed-shape[k], fixed, shape[k]])
                self.check_touches(rows, {2}, 1)
                for tag, sector in (("source", source), ("target", target)):
                    signs = (1, -1, meta["sign_" + tag])
                    neg = set()
                    for row, (face, p, i, j) in zip(rows, expected):
                        self.assertEqual(row[:4], face)
                        normal, = {0, 1, 2} - {i, j}
                        twisted = p[i] == p[j] == 0 and sector[normal] == "1"
                        self.assertEqual(signs[row[4]] == -1, twisted)
                        if twisted:
                            neg.add((normal, p[normal]))
                    self.assertEqual(neg, {(d, z) for d in range(3) if sector[d] == "1"
                                           for z in range(shape[d])})

    def test_inputs(self):
        for n in (0, -2, 3, 4.0, True):
            with self.assertRaises(ValueError):
                geometry.bridge(n)
        with self.assertRaises(ValueError):
            geometry.torus(2, "long")
        for target in ("000", "011", "0a1", "01", 1):
            with self.assertRaises(ValueError):
                geometry.twist(2, "short", "000", target)


if __name__ == "__main__":
    unittest.main()
