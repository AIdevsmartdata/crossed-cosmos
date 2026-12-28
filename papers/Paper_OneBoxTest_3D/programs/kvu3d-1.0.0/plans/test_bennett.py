"""Run from the kvu3d folder with python3 plans/test_bennett.py."""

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


def two_states():
    # Each row represents exactly the wanted law on the two states.
    counts = np.array([[6, 2], [4, 4], [1, 7]])
    log_z = np.array([-.7, .2, 1.5])
    p = counts / 8
    states = np.array([np.repeat([0, 1], n) for n in counts])
    O = np.eye(2)[states].reshape(3, 4, 2, 2)
    K = np.log(p) + log_z[:, None]
    return O, K, p, log_z


class TestBennett(unittest.TestCase):
    def test_exact_discrete_law_and_reversal(self):
        O, K, p, log_z = two_states()
        left, right = bennett.from_raw(O, K)
        left[0], right[-1] = np.nan, np.inf  # neighbours that do not exist
        out = bennett.estimate(left, right)
        overlap = (p[:-1] * p[1:] / (p[:-1] + p[1:])).sum(axis=1)
        self.assertTrue(out["ok"])
        self.assertAlmostEqual(out["value"], 2.2, places=13)
        np.testing.assert_allclose(out["edge_values"], np.diff(log_z), atol=1e-14)
        np.testing.assert_allclose(out["overlaps"], overlap, atol=1e-14)
        back = bennett.estimate(right[::-1], left[::-1])
        self.assertAlmostEqual(back["value"], -out["value"], places=13)
        self.assertAlmostEqual(back["se"], out["se"], places=13)
        # The slope on these exact samples is the overlap itself.
        score = np.zeros((3, 4))
        for i in range(2):
            g = p[i+1] / (p[i] + p[i+1])
            score[i] += O[i].mean(axis=1) @ g / overlap[i]
            score[i+1] -= O[i+1].mean(axis=1) @ (1-g) / overlap[i]
        known_se = score.std(axis=1, ddof=1) / 2
        np.testing.assert_allclose(out["point_se"], known_se, atol=1e-14)
        self.assertAlmostEqual(out["se"], np.linalg.norm(known_se), places=13)
        self.assertAlmostEqual(out["se"]**2, sum(np.square(out["edge_se"]))
                               + 2 * sum(out["adjacent_cov"]), places=13)

    def test_shared_point_cancels(self):
        # The ends have the same mean in all the replicas.
        # The two contributions of the middle have opposite fluctuations.
        endpoints = np.tile([0, 1, 0, 1], (4, 1))
        middle = np.repeat([[0], [0], [0], [1]], 4, axis=1)
        O = np.eye(2)[np.stack((endpoints, middle, endpoints))]
        K = np.log([[.5, .5], [.75, .25], [.5, .5]])
        out = bennett.estimate(*bennett.from_raw(O, K), jackknife=True)
        self.assertGreater(min(out["edge_se"]), .1)
        self.assertAlmostEqual(out["adjacent_cov"][0], -out["edge_se"][0]**2)
        for key in ("value", "se", "jackknife_bias", "jackknife_se"):
            self.assertAlmostEqual(out[key], 0, places=13)

    def test_jackknife_one_point_at_a_time(self):
        x = np.zeros((2, 2, 1))
        x[0, 1] = math.log(3)
        out = bennett.estimate(np.zeros_like(x), x, jackknife=True)
        # Removals at the start giving log(3)/2 and 0. At the end nothing changes.
        self.assertAlmostEqual(out["jackknife_bias"], math.log(3)/4 - out["value"])
        self.assertAlmostEqual(out["jackknife_value"], 2*out["value"] - math.log(3)/4)
        self.assertAlmostEqual(out["jackknife_se"], math.log(3)/4)

    def test_repeated_measurements_do_not_increase_precision(self):
        O, K, *_ = two_states()
        plain = bennett.estimate(*bennett.from_raw(O, K))
        repeated = bennett.estimate(*bennett.from_raw(np.repeat(O, 50, axis=2), K))
        for key in ("value", "se", "point_se", "adjacent_cov"):
            np.testing.assert_allclose(plain[key], repeated[key], atol=2e-14)

    def test_plaquette_integrated_exactly(self):
        # One integrated link on an isolated plaquette gives a deterministic Δ.
        # J(z) = 2 I₁(z)/z = sum of (z²/4)^k / (k! (k+1)!).
        def log_j(z):
            return math.log(math.fsum((z*z/4)**k / (math.factorial(k)*math.factorial(k+1))
                                      for k in range(40)))
        zs = [0, -2, 2, 6.06]
        log_z = np.array(list(map(log_j, zs)))
        left = np.zeros((4, 4, 4))
        right = np.zeros_like(left)
        right[:-1] = np.diff(log_z)[:, None, None]
        left[1:] = -right[:-1]
        out = bennett.estimate(left, right)
        self.assertEqual(out["se"], 0)
        self.assertEqual(out["overlaps"], [.5]*3)
        self.assertAlmostEqual(out["value"], log_j(6.06))
        self.assertEqual(out["edge_values"][1], 0)

    def test_overlap_diagnostics(self):
        for gap in (3., 1200.):
            left = np.full((2, 3, 2), -gap - 1)
            right = np.full_like(left, -gap + 1)
            out = bennett.estimate(left, right)
            self.assertFalse(out["ok"])
            self.assertEqual(out["weak_edges"], [0])
            self.assertEqual(out["disjoint_edges"], [0])
            self.assertAlmostEqual(out["value"], 1.)
            if gap > 1000:
                self.assertEqual(out["singular_edges"], [0])
                self.assertIsNone(out["se"])
            json.dumps(out, allow_nan=False)

    def test_npz_cli_and_binary_layout(self):
        O, K, *_ = two_states()
        left, right = bennett.from_raw(O, K)
        for raw, data in [(True, dict(O=O, K=K)), (False, dict(left=left, right=right))]:
            archive = io.BytesIO()
            np.savez(archive, **data)
            archive.seek(0)
            result = bennett.estimate(*bennett.load(archive, raw=raw))
            self.assertAlmostEqual(result["value"], 2.2)
        # Reproduces the order of SPEC 1.1 without a working file.
        fields = np.stack((left, right), axis=-1).astype("<f4")
        stdout = io.StringIO()
        with mock.patch.object(bennett.os.path, "getsize", return_value=fields.nbytes), \
                mock.patch.object(bennett.np, "memmap", return_value=fields) as memmap, \
                contextlib.redirect_stdout(stdout):
            bennett.main(["x.voisins.f32", "--shape", "3", "4", "2", "--jackknife"])
        memmap.assert_called_once_with("x.voisins.f32", mode="r", dtype="<f4", shape=fields.shape)
        parsed = json.loads(stdout.getvalue())
        self.assertAlmostEqual(parsed["value"], 2.2, places=6)
        self.assertIn("jackknife_se", parsed)

    def test_invalid_inputs(self):
        for shape in ((2, 1, 3), (2, 3, 0), (1, 8, 8), (3, 4)):
            self.assertRaises(ValueError, bennett.estimate, np.ones(shape), np.ones(shape))
        a = np.zeros((2, 4, 5))
        self.assertRaises(ValueError, bennett.estimate, a, a[:, :, :-1])
        self.assertRaises(ValueError, bennett.from_raw, a, np.zeros((2, 1)))
        a[1, 0, 0] = np.nan
        self.assertRaises(ValueError, bennett.estimate, a, a)


if __name__ == "__main__":
    unittest.main(verbosity=2)
