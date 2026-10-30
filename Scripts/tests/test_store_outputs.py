"""Guard the committed App Store screenshots: exact slot sizes and no alpha channel."""

from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).parents[1]))
import store_assets  # noqa: E402


class CommittedOutputTests(unittest.TestCase):
    def test_committed_store_assets_match_their_slots_without_alpha(self):
        problems = store_assets.check_outputs(Path(__file__).parents[2] / "Marketing" / "AppStore")
        self.assertEqual(problems, [])


if __name__ == "__main__":
    unittest.main()
