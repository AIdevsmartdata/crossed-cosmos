"""Run from the kvu3d folder with python3 plans/test_sectors.py"""

import json
import math
import sys
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sectors


SHORT = [1., .63, .63, .48, .52, .33, .33, .24]
CUBE = [1., .68, .68, .47, .68, .47, .47, .35]
F = .25
Y = np.r_[np.log([.63, .48/.63, .33/.52, .24/.33, .52, .33/.63, .24/.48,
                  .68, .47/.68, .35/.47]), F]
SE = np.arange(1, 12) / 100


def flux(z, h):
    # Direct sum over eight Z, without grouping the classes.
    return sum((-1)**((k & h).bit_count()) * x for k, x in enumerate(z)) / sum(z)


class TestSectors(unittest.TestCase):
    def test_explicit(self):
        answer = sectors.evaluate(Y, SE)
        json.dumps(answer, allow_nan=False)
        d6, d8 = sum(SHORT)/8, sum(CUBE)/8
        alpha = F + math.log(d6**4/d8**3)
        expected = dict(F=F, D6=d6, D8=d8, alpha=alpha, phi=flux(SHORT, 2))
        for box, z in (("short", SHORT), ("cube", CUBE)):
            expected.update({f"{box}_{h:03b}": flux(z, h) for h in range(8)})
        self.assertEqual(answer["names"], list(expected))
        np.testing.assert_allclose(answer["values"], list(expected.values()), atol=3e-15)
        w = [flux(SHORT, h) * math.exp(alpha/4) for h in range(8)]
        u = [flux(CUBE, h) for h in range(8)]
        v = 4/3
        margins = {"cycle_1": 0., "cycle_2": 0.,
                   "eq7": ((w[0]+w[4])**v + (w[0]-w[4])**v)/2 - 1,
                   "eq8_001": (2*w[1])**v/2 - u[1],
                   "eq8_010": (2*w[2])**v/2 - u[2],
                   "eq9": (w[0]+w[4])**v - 1 - u[4]}
        for box, weights in (("short", w), ("cube", u)):
            for h in range(8):
                for bit, axis in ((4, ""), (2, "_x"), (1, "_y")):
                    if not h & bit:
                        key = f"eq6_{box}{axis}_{h:03b}"
                        margins[key+"_plus"] = weights[h] + weights[h | bit]
                        margins[key+"_minus"] = weights[h] - weights[h | bit]
        self.assertEqual(set(answer["checks"]), set(margins))
        for key, margin in margins.items():
            self.assertAlmostEqual(answer["checks"][key]["value"], margin, places=14)

    def test_gradients_and_covariance(self):
        for size in (7, 11):
            # Close the cycles imperfectly, to check the fit as well.
            y, se = Y[:size] + .003*np.arange(size), SE[:size]
            out = sectors.evaluate(y, se)
            checks = list(out["checks"].values())
            jac = np.vstack([out["jacobian"]] + [item["jacobian"] for item in checks])

            def vector(x):
                res = sectors.evaluate(x, se)
                return np.r_[res["values"], [c["value"] for c in res["checks"].values()]]

            step = 1e-5
            numeric = np.array([(vector(y+d) - vector(y-d))/(2*step)
                                for d in step*np.eye(size)]).T
            np.testing.assert_allclose(jac, numeric, atol=1e-9, rtol=1e-9)
            cov = numeric @ np.diag(se**2) @ numeric.T
            m = len(out["names"])
            np.testing.assert_allclose(out["cov"], cov[:m, :m], atol=2e-10)
            np.testing.assert_allclose(np.r_[out["se"], [c["se"] for c in checks]],
                                       np.sqrt(cov.diagonal()), atol=2e-10)

    def test_cycles_and_fit(self):
        # Adding a pure circulation does not change the least squares with equal weights.
        original = sectors.evaluate(Y[:7], SE[:7])
        delta = np.array([1., 0, -1, 0, -1, 1, 0]) / 10
        noisy = sectors.evaluate(Y[:7] + delta, SE[:7][::-1])
        self.assertEqual(noisy["names"][:2], ["D6", "phi"])
        self.assertEqual(len(noisy["names"]), 10)
        self.assertEqual(len(noisy["checks"]), 26)
        np.testing.assert_allclose(original["values"], noisy["values"], atol=1e-15)
        self.assertAlmostEqual(noisy["checks"]["cycle_1"]["value"], .4)
        self.assertAlmostEqual(noisy["checks"]["cycle_2"]["value"], -.1)

    def test_zero_and_negative(self):
        out = sectors.evaluate([0]*11, [0]*11)
        self.assertEqual(out["values"], [0, 1, 1, 0, 0] + [1, 0, 0, 0, 0, 0, 0, 0]*2)
        self.assertEqual(out["se"], [0.]*21)
        out = sectors.evaluate(-Y, SE)
        self.assertLess(out["values"][out["names"].index("phi")], 0)
        self.assertIsNone(out["checks"]["eq8_010"]["value"])
        self.assertLess(out["checks"]["eq6_short_010_plus"]["value"], 0)
        json.dumps(out, allow_nan=False)

    def test_validation(self):
        for y, se in ((Y, SE[:7]), (Y[:10], SE[:10]), (Y, -SE),
                      ([math.inf]*7, [1]*7), ([0]*7, [math.nan]*7)):
            with self.assertRaises(ValueError):
                sectors.evaluate(y, se)


if __name__ == "__main__":
    unittest.main()
