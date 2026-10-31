"""Exercise the pure parts of the App Store asset composer without Xcode or Chrome."""

from pathlib import Path
import struct
import sys
import re
import unittest

sys.path.insert(0, str(Path(__file__).parents[1]))
import store_assets  # noqa: E402

REPO = Path(__file__).parents[2]


def png_bytes(width, height, color_type):
    header = struct.pack(">IIBBBBB", width, height, 8, color_type, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + struct.pack(">I", 13) + b"IHDR" + header + b"\0\0\0\0"


class AttachmentSelectionTests(unittest.TestCase):
    def test_exported_attachment_names_map_to_shot_ids(self):
        self.assertEqual(store_assets.shot_id("store-emom_0_266D65EA-1D8E-4A14-9C6B-1F2A3B4C5D6E.png"), "emom")
        self.assertEqual(store_assets.shot_id("store-watch-setup.png"), "watch-setup")
        self.assertIsNone(store_assets.shot_id("emom-running_0_266D65EA-1D8E-4A14-9C6B-1F2A3B4C5D6E.png"))

    def test_newest_duplicate_capture_wins_and_other_attachments_are_ignored(self):
        manifest = [
            {
                "testIdentifier": "StoreScreenshotTests/testEmom()",
                "attachments": [
                    {"exportedFileName": "A.png", "suggestedHumanReadableName": "store-emom_0_A.png", "timestamp": 10.0},
                    {"exportedFileName": "B.png", "suggestedHumanReadableName": "store-emom_1_B.png", "timestamp": 20.0},
                    {"exportedFileName": "C.png", "suggestedHumanReadableName": "emom-running_0_C.png", "timestamp": 30.0},
                ],
            },
            {"testIdentifier": "StoreScreenshotTests/testModes()",
             "attachments": [{"exportedFileName": "store-modes_0_D.png", "timestamp": 5.0}]},
        ]
        self.assertEqual(store_assets.select_captures(manifest), {"emom": "B.png", "modes": "store-modes_0_D.png"})


class GeometryTests(unittest.TestCase):
    def test_fit_preserves_aspect_on_both_axes(self):
        self.assertEqual(store_assets.fit((1320, 2868), (1014, 2210)), (1014, 2203))
        self.assertEqual(store_assets.fit((2752, 2064), (2388, 1668)), (2224, 1668))
        self.assertEqual(store_assets.fit((416, 496), (541, 645)), (541, 645))
        self.assertEqual(store_assets.fit((100, 50), (1000, 1000)), (1000, 500))

    def test_png_header_reads_size_and_color_type(self):
        data = png_bytes(1320, 2868, 2)
        self.assertEqual(store_assets.png_size(data), (1320, 2868))
        self.assertEqual(store_assets.png_color_type(data), 2)
        with self.assertRaises(ValueError):
            store_assets.png_size(b"not a png")


class CompositionTests(unittest.TestCase):
    def test_every_shot_names_its_slot_captures_and_canvas(self):
        slots = {shot.slot for shot in store_assets.SHOTS.values()}
        self.assertEqual(slots, {"iphone-6.9", "ipad-13"})
        self.assertEqual(store_assets.SHOTS["emom"].canvas, (1320, 2868))
        self.assertEqual(store_assets.SHOTS["ipad"].canvas, (2752, 2064))
        self.assertEqual(store_assets.SHOTS["watch"].captures, ["watch-emom", "watch-amrap", "watch-setup", "watch-intervals"])
        self.assertEqual(store_assets.CAPTURE_SIZES["emom"], (1320, 2868))
        self.assertEqual(store_assets.CAPTURE_SIZES["ipad-emom"], (2752, 2064))
        self.assertEqual(store_assets.CAPTURE_SIZES["watch-setup"], (416, 496))

    def test_html_carries_captions_theme_fonts_and_fitted_capture(self):
        html = store_assets.render_html("emom", {"emom": "/raw/store-emom.png"}, REPO)
        self.assertIn("Read it from", html)
        self.assertIn("across the gym.", html)
        self.assertIn("#FF6B1A", html)
        self.assertIn("Every minute, on the minute.", html)
        self.assertIn("file:///raw/store-emom.png", html)
        self.assertIn("width: 1014px; height: 2203px", html)
        self.assertIn("BarlowCondensed-ExtraBold.ttf", html)
        self.assertIn("Barlow-Medium.ttf", html)
        self.assertIn("width: 1320px; height: 2868px", html)

    def test_watch_shot_places_four_captures_and_the_icon_footer(self):
        images = {name: f"/raw/{name}.png" for name in store_assets.SHOTS["watch"].captures}
        html = store_assets.render_html("watch", images, REPO)
        for name in images:
            self.assertIn(f"file:///raw/{name}.png", html)
        self.assertIn("Works offline. No account.", html)
        self.assertIn("AppIcon-1024.png", html)

    def test_ipad_shot_is_landscape_with_side_by_side_captions(self):
        html = store_assets.render_html("ipad", {"ipad-emom": "/raw/ipad.png"}, REPO)
        self.assertIn("width: 2752px; height: 2064px", html)
        self.assertIn("width: 2224px; height: 1668px", html)
        self.assertIn("Bigger numbers.", html)

    def test_chrome_command_sets_window_output_and_private_profile(self):
        command = store_assets.chrome_command("/chrome", Path("/html/a.html"), Path("/out/a.png"), (1320, 2868), Path("/profile"))
        self.assertEqual(command[0], "/chrome")
        self.assertIn("--window-size=1320,2868", command)
        self.assertIn("--screenshot=/out/a.png", command)
        self.assertIn("--user-data-dir=/profile", command)
        self.assertIn("--headless=new", command)
        self.assertEqual(command[-1], "file:///html/a.html")

    def test_listing_copy_matches_app_defaults_and_store_limits(self):
        listing = store_assets.listing_markdown()
        self.assertIn("Defaults to 90 seconds", listing)
        self.assertNotIn("2 minutes", listing)
        self.assertLessEqual(len(store_assets.LISTING["subtitle"]), 30)
        self.assertLessEqual(len(store_assets.LISTING["promotional_text"]), 170)
        self.assertLessEqual(len(store_assets.LISTING["keywords"]), 100)
        self.assertLessEqual(len(store_assets.LISTING["description"]), 4000)

    def test_listing_copy_describes_stored_presets_and_haptics(self):
        description = store_assets.LISTING["description"]
        self.assertIn("presets", description)
        self.assertIn("haptic", description)
        # Presets live only on iPhone and iPad; the copy must not imply watch presets or sync.
        self.assertNotIn("sync", description.lower())
        # Settings are stored on the device; "no data collected" must stay true and visible.
        self.assertIn("no data collected", description)

    def test_spanish_listing_copy_matches_app_defaults_and_store_limits(self):
        listing = store_assets.LISTING_ES
        self.assertLessEqual(len(listing["subtitle"]), 30)
        self.assertLessEqual(len(listing["promotional_text"]), 170)
        self.assertLessEqual(len(listing["keywords"]), 100)
        self.assertLessEqual(len(listing["description"]), 4000)
        self.assertNotIn(", ", listing["keywords"])
        description = listing["description"]
        self.assertIn("90 segundos", description)
        self.assertIn("preajustes", description)
        self.assertIn("vibración", description)
        self.assertNotIn("sincroniz", description.lower())
        self.assertIn("no se recopila ningún dato", description)

    def test_every_supported_language_has_a_listing_within_store_limits(self):
        project = (REPO / "FitnessTimer.xcodeproj" / "project.pbxproj").read_text()
        block = re.search(r"knownRegions = \((.*?)\);", project, re.S).group(1)
        languages = {region.strip().strip('"') for region in block.split(",") if region.strip()} - {"Base", "en"}
        listed = {name[len("listing-"):-len(".md")] for name in store_assets.LISTING_FILES if name != "listing.md"}
        self.assertEqual(listed, languages)
        for name, listing in store_assets.LISTING_FILES.items():
            with self.subTest(name=name):
                self.assertLessEqual(len(listing["subtitle"]), 30)
                self.assertLessEqual(len(listing["promotional_text"]), 170)
                self.assertLessEqual(len(listing["keywords"]), 100)
                self.assertLessEqual(len(listing["description"]), 4000)
                self.assertNotIn(", ", listing["keywords"])
                # The app ships in many languages; copy written for two would now be wrong.
                self.assertNotIn("en español y en inglés", listing["description"])

    def test_committed_listing_files_match_the_generator(self):
        for name, listing in store_assets.LISTING_FILES.items():
            with self.subTest(name=name):
                committed = (REPO / "Marketing" / "AppStore" / name).read_text()
                self.assertEqual(committed, store_assets.listing_markdown(listing))


if __name__ == "__main__":
    unittest.main()
