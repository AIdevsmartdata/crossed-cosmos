"""Run from the kvu3d folder with python3 plans/test_diagnostics.py"""

import json
import math
from pathlib import Path
import sys
import unittest

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bennett
import diagnostics


def paired_series():
    # Non-contiguous test data, in the binary order of SPEC 1.1.
    fields = np.zeros((2, 4, 2, 2), dtype="<f4")
    left, right = fields[..., 0], fields[..., 1]
    d = np.array([-1., -.5, .5, 1.])
    right[0, :, 0] = 2 + d
    left[1, :, 0] = -2 + d
    right[0, :, 1] = -1 - d
    left[1, :, 1] = 1 - d
    return left, right


class TestDiagnostics(unittest.TestCase):
    def test_paired_anticorrelation(self):
        left, right = paired_series()
        out = diagnostics.bar(left, right)
        early = bennett.estimate(left[..., :1], right[..., :1])
        diff = out["early_late"]
        np.testing.assert_allclose(diff["values"], [2., -1.])
        self.assertAlmostEqual(diff["gap"], 3)
        # g(−d) = 1−g(d), hence opposite influences for the two halves.
        self.assertAlmostEqual(diff["se"], 2 * early["se"])
        self.assertAlmostEqual(diff["z"], 3 / diff["se"])
        self.assertNotIn("influence", out)
        self.assertEqual({k: out[k] for k in early}, bennett.estimate(left, right))
        json.dumps(out, allow_nan=False)

    def test_independent_starts_and_identical_halves(self):
        left, right = paired_series()
        d = np.array([-.25, .25, -2., 2.])[:, None]
        offset = np.array([2., 2., -1., -1.])[:, None]
        right[0] = d + offset
        left[1] = d - offset
        out = diagnostics.bar(left, right)
        diff = out["cold_hot"]
        np.testing.assert_allclose(diff["values"], [2., -1.])
        self.assertAlmostEqual(diff["gap"], 3.)
        cold = bennett.estimate(left[:, :2], right[:, :2])
        hot = bennett.estimate(left[:, 2:], right[:, 2:])
        self.assertAlmostEqual(diff["se"], math.hypot(cold["se"], hot["se"]))
        self.assertAlmostEqual(diff["z"], 3./diff["se"])
        self.assertAlmostEqual(out["half_bias"], .5 - out["value"])
        self.assertGreater(abs(out["half_bias"]), .01)
        self.assertGreater(out["se"], 0)
        self.assertEqual(out["early_late"]["se"], 0.)
        self.assertIsNone(out["early_late"]["z"])

    def test_singular_half(self):
        left, right = paired_series()
        left[1, :, 0] = right[0, :, 0] = -1200.
        out = diagnostics.bar(left, right)
        self.assertIsNone(out["early_late"]["se"])
        self.assertIsNone(out["early_late"]["z"])
        json.dumps(out, allow_nan=False)

    def test_invalid_shape(self):
        for shape in ((2, 2, 2), (2, 5, 2), (2, 4, 0), (2, 4, 3), (2, 4)):
            self.assertRaises(ValueError, diagnostics.bar, np.zeros(shape), np.zeros(shape))
        left, right = paired_series()
        self.assertRaises(ValueError, diagnostics.bar, left, right[:, :2])


if __name__ == "__main__":
    unittest.main(verbosity=2)
