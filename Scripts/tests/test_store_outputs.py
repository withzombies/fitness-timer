"""Guard the committed App Store screenshots and app icons: exact sizes and no alpha channel."""

from pathlib import Path
import sys
import tempfile
import unittest

from test_store_assets import png_bytes

sys.path.insert(0, str(Path(__file__).parents[1]))
import store_assets  # noqa: E402


class CommittedOutputTests(unittest.TestCase):
    def test_committed_store_assets_match_their_slots_without_alpha(self):
        problems = store_assets.check_all(Path(__file__).parents[2] / "Marketing" / "AppStore")
        self.assertEqual(problems, [])

    def test_committed_icons_are_opaque_1024_squares(self):
        self.assertEqual(store_assets.check_icons(Path(__file__).parents[2]), [])

    def test_an_icon_with_an_alpha_channel_is_reported(self):
        with tempfile.TemporaryDirectory() as folder:
            repo = Path(folder)
            for icon in store_assets.ICONS.values():
                (repo / icon).parent.mkdir(parents=True)
                (repo / icon).write_bytes(png_bytes(1024, 1024, 6))
            problems = store_assets.check_icons(repo)
        self.assertEqual(problems, [f"{icon}: has an alpha channel" for icon in store_assets.ICONS.values()])


if __name__ == "__main__":
    unittest.main()
