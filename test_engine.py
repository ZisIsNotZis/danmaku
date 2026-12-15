"""Run with python3 -m unittest test_engine (no display needed)."""
import os
import unittest
from unittest.mock import Mock, patch

import danmaku_engine as engine


class LaneTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with patch.dict(os.environ, QT_QPA_PLATFORM="offscreen"):
            cls.app = engine.QApplication.instance() or engine.QApplication([])

    def setUp(self):
        self.e = engine.Engine()
        self.e.W = 1280
        self.e.clock = Mock()
        self.e.clock.elapsed.return_value = 0
        self.e.lanes = self.e.lanes[:2]
        shape = patch.object(engine, "force_empty_input_shape")
        shape.start()
        self.addCleanup(shape.stop)

    def tearDown(self):
        self.e.clock.elapsed.return_value = 2 * engine.LIFETIME_MS
        self.e.tick()

    def test_wider_follower(self):
        for size in ("small", "large"):
            with self.subTest(size=size):
                e = self.e
                for lane in e.lanes:
                    lane.update(last_start=0, last_w=50)
                e.clock.elapsed.return_value = 2 * engine.LIFETIME_MS
                e.tick()
                fm = e.fm_l if size == "large" else e.fm_s
                pad = 5 if size == "large" else 4
                width = fm.horizontalAdvance("MMMMMMMM") + 2 * pad
                threshold = engine.LIFETIME_MS * width / (1280 + width)
                e.clock.elapsed.return_value = int(threshold) - 1
                e.push("MMMMMMMM", size=size)
                self.assertFalse(any(d["w"] == width for d in e.active))
                for lane in e.lanes:
                    lane.update(last_start=0, last_w=50)
                e.clock.elapsed.return_value = int(threshold) + 3
                e.push("MMMMMMMM", size=size)
                self.assertEqual(e.active[-1]["w"], width)

    def test_wider_leader(self):
        lane = dict(last_start=100, last_w=320)
        self.assertFalse(self.e._can_enter(lane, 1901, 80))
        self.assertTrue(self.e._can_enter(lane, 1902, 80))

    def test_fallback_and_expiry(self):
        e = self.e
        e.push("first")
        e.push("second", size="large")
        e.push("third")
        self.assertEqual(e.stats, dict(placed=2, skipped=1, large=0, fallback_small=1))
        e.clock.elapsed.return_value = 4500
        e.tick()
        for d in e.active:
            self.assertEqual(d["win"].x(), int((e.W - d["w"]) / 2))
        e.clock.elapsed.return_value = 9000
        e.tick()
        self.assertFalse(e.active)
