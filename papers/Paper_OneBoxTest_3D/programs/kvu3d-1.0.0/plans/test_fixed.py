"""Run from the kvu3d folder with python3 plans/test_fixed.py"""

import contextlib
import io
import json
import math
from pathlib import Path
import sys
import unittest
from unittest import mock

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bennett
import fixed


class TestFixed(unittest.TestCase):
    def test_exact_discrete_law_at_arbitrary_offsets(self):
        counts = np.array([[6, 2], [4, 4], [1, 7]])
        states = np.array([np.repeat([0, 1], n) for n in counts])
        O = np.eye(2)[states].reshape(3, 4, 2, 2)
        K = np.log(counts / 8) + np.array([-.7, .2, 1.5])[:, None]
        left, right = bennett.from_raw(O, K)
        for b in ([0., 0.], [1.7, -2.], [-3., .2]):
            data = fixed.reduce(left, right, b)
            out = fixed.estimate(data, b)
            np.testing.assert_allclose(out["edge_values"], [.9, 1.3], atol=1e-14)
            self.assertAlmostEqual(out["value"], 2.2, places=13)
            json.dumps(out, allow_nan=False)

    def test_reduction_layout_precision_and_extremes(self):
        fields = np.zeros((3, 4, 4, 2), dtype="<f4")
        left, right = fields[..., 0], fields[..., 1]
        right[0] = [1., 3., 1200., -1200.]
        left[1] = [-1., -1., 1., 1.]
        left[0] = right[-1] = np.nan
        copy = fields.copy()
        reduced = fixed.reduce(left, right, [1., -2.])
        np.testing.assert_equal(fields, copy)
        self.assertEqual(reduced.shape, (3, 4, 2, 2))
        self.assertEqual(reduced.dtype, np.dtype("<f8"))
        self.assertTrue(reduced.flags.c_contiguous)
        p = 1/(1+math.exp(-2))
        np.testing.assert_allclose(reduced[:, 1], [[[0, (.5+p)/2], [0, .5]],
                                                   [[.5, p], [p, p]],
                                                   [[1-p, 0], [1-p, 0]]],
                                   rtol=2e-15, atol=1e-16)

    def test_bennett_values_at_fitted_offsets(self):
        rng = np.random.default_rng(20261227)
        left, right = rng.normal(size=(2, 5, 6, 10))
        bar = bennett.estimate(left, right)
        b = bar["edge_values"]
        out = fixed.estimate(fixed.reduce(left, right, b), b)
        for key in ("value", "edge_values", "overlaps"):
            np.testing.assert_allclose(out[key], bar[key], rtol=0, atol=1e-13)
        # The empirical slope of Bennett differs from the overlap at finite size.
        self.assertGreater(abs(out["se"] - bar["se"]), 1e-5)
        self.assertAlmostEqual(out["se"]**2, sum(np.square(out["edge_se"]))
                               + 2 * sum(out["adjacent_cov"]))

    def test_cli_writes_little_endian(self):
        x = np.zeros((2, 4, 2), dtype="<f4")
        y = np.ones_like(x)
        y[-1] = 0  # no neighbour to the right of the last point
        dest = io.BytesIO()
        with mock.patch.object(fixed.np, "loadtxt", return_value=np.array([.5])), \
                mock.patch.object(bennett, "load", return_value=(x, y)), \
                mock.patch.object(fixed, "open", return_value=contextlib.nullcontext(dest),
                                  create=True) as output:
            fixed.main(["f.voisins.f32", "b.txt", "f.pont.f64", "--shape", "2", "4", "2"])
        output.assert_called_once_with("f.pont.f64", "xb")
        result = np.frombuffer(dest.getvalue(), dtype="<f8").reshape(2, 4, 2, 2)
        np.testing.assert_array_equal(result, fixed.reduce(x, y, [.5]))

    def test_cli_bad_endpoint(self):
        x = np.zeros((2,4,2),dtype='<f4')
        y = np.ones_like(x)
        with mock.patch.object(fixed.np,'loadtxt',return_value=np.array([.5])), \
                mock.patch.object(bennett,'load',return_value=(x,y)), \
                contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as exc:
            fixed.main(['f.voisins.f32','b.txt','f.pont.f64','--shape','2','4','2'])
        self.assertEqual(exc.exception.code,2)

    def test_replica_blocks(self):
        # 257 replicas × 4096 measurements are just above one block.
        fields = np.random.default_rng(42).standard_normal((2,257,4096),dtype=np.float32)
        reduced = fixed.reduce(fields,fields,[0.3125])
        np.testing.assert_array_equal(reduced[0,:,:,1],fixed._halves(fields[0],-.3125))
        np.testing.assert_array_equal(reduced[1,:,:,0],fixed._halves(fields[1],.3125))

    def test_shared_replica_and_time_differences(self):
        data = np.zeros((3, 4, 2, 2))
        d = np.array([.125, .375, .625, .875])
        data[0, :, :, 1] = data[2, :, :, 0] = .5
        data[1, :, :, :] = d[:, None, None]
        out = fixed.estimate(data, [0., 0.])
        self.assertAlmostEqual(out["se"], 0.)
        self.assertLess(out["adjacent_cov"][0], 0.)
        self.assertEqual(out["point_se"], [0.]*3)
        data[1, :, 0, 1] = .5
        data[1, :, 1, 1] = 1-d
        out = fixed.estimate(data, [0., 0.])
        # The influences on the total log-ratio are −(d−.5)/.5, then twice that.
        expected = d.std(ddof=1) / (2 * .5)
        self.assertAlmostEqual(out["early_late"]["se"], expected)
        self.assertAlmostEqual(out["se"], 1.5*expected)
        self.assertAlmostEqual(out["cold_hot"]["gap"], math.log(5))
        self.assertAlmostEqual(out["half_bias"], .5 * math.log(1.25))
        self.assertAlmostEqual(out["cold_hot"]["z"], math.log(5) / out["cold_hot"]["se"])

    def test_weak_and_invalid(self):
        data = np.zeros((2, 4, 2, 2))
        data[0, :, :, 1] = data[1, :, :, 0] = .05
        out = fixed.estimate(data, [.3])
        self.assertFalse(out["ok"])
        self.assertEqual(out["weak_edges"], [0])
        self.assertIsNone(out["early_late"]["z"])
        self.assertAlmostEqual(out["value"], .3)
        self.assertRaises(ValueError, fixed.estimate, data, [1., 2.])
        self.assertRaises(ValueError, fixed.estimate, data, [np.nan])
        self.assertRaises(ValueError, fixed.estimate, data[:, :2], [1.])
        self.assertRaises(ValueError, fixed.reduce, data[..., 0], data[..., 1], [])
        data[1, :, 0, 0] = 0.
        self.assertRaisesRegex(ValueError, "nulle", fixed.estimate, data, [1.])
        data[1, 0, 0, 0] = 1.2
        self.assertRaisesRegex(ValueError, "finie", fixed.estimate, data, [1.])


if __name__ == "__main__":
    unittest.main(verbosity=2)
