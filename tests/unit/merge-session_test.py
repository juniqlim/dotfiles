import importlib.util
import json
import pathlib
import sys
import unittest

sys.dont_write_bytecode = True
path = pathlib.Path(__file__).resolve().parents[2] / "claude" / "merge-session.py"
spec = importlib.util.spec_from_file_location("merge_session", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)


def talk(name, ts):
    return json.dumps({"type": "user", "uuid": name, "timestamp": ts}) + "\n"


def meta(name):
    return json.dumps({"type": name}) + "\n"


BASE = [talk("1", "2026-01-01T01"), meta("mode")]
A = [talk("a", "2026-01-01T02")]
B = [talk("b", "2026-01-01T03")]


class MergeSessionTest(unittest.TestCase):
    def test_newer_conversation_goes_last_on_either_side(self):
        self.assertEqual(m.merge(BASE, BASE + A, BASE + B), BASE + A + B)
        self.assertEqual(m.merge(BASE, BASE + B, BASE + A), BASE + A + B)

    def test_metadata_only_side_is_older(self):
        tail = [meta("cost-state")]
        self.assertEqual(m.merge(BASE, BASE + tail, BASE + B), BASE + tail + B)
        self.assertEqual(m.merge(BASE, BASE + B, BASE + tail), BASE + tail + B)

    def test_round_trip_after_other_side_already_merged(self):
        x = [talk("x", "2026-01-01T04")]
        self.assertEqual(
            m.merge(BASE + B, BASE + B + x, BASE + A + B), BASE + B + A + x)

    def test_superset_is_kept(self):
        self.assertEqual(m.merge(BASE, BASE + A, BASE + A + B), BASE + A + B)

    def test_rewritten_history_is_rejected(self):
        with self.assertRaises(ValueError):
            m.merge(BASE, BASE[1:] + A, BASE + B)

    def test_broken_line_is_rejected(self):
        with self.assertRaises(ValueError):
            m.merge(BASE, BASE + ["{broken\n"], BASE + B)
        with self.assertRaises(ValueError):
            m.merge(BASE, BASE + ['{"type":"mode"}'], BASE + B)  # 줄바꿈 없는 마지막 줄


if __name__ == "__main__":
    unittest.main()
