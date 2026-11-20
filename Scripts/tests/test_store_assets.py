"""Exercise the pure parts of the App Store asset composer without Xcode or Chrome."""

from pathlib import Path
import struct
import re
import sys
import unittest
import zlib

from test_string_catalog import translated_languages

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


class IconTests(unittest.TestCase):
    def test_watch_icon_background_stands_out_against_the_black_launcher(self):
        icon = REPO / "FitnessTimerWatch/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
        data = icon.read_bytes()
        self.assertEqual(store_assets.png_size(data), (1024, 1024))
        self.assertEqual(store_assets.png_color_type(data), 2)  # Opaque RGB, never a premasked circle.
        self.assertEqual(data[24], 8)  # Eight bits per channel.
        self.assertEqual(data[28], 0)  # Noninterlaced.
        compressed = bytearray()
        offset = 8
        while offset < len(data):
            length = struct.unpack(">I", data[offset:offset + 4])[0]
            if data[offset + 4:offset + 8] == b"IDAT":
                compressed.extend(data[offset + 8:offset + 8 + length])
            offset += length + 12
        # The full-bleed background reaches the upper-left pixel. On the first row, every PNG
        # filter leaves that pixel unchanged because its left and upper neighbors are zero.
        background = zlib.decompress(compressed)[1:4]
        self.assertEqual(len(background), 3)
        for channel in background:
            self.assertGreater(channel, 128, "Watch icon needs a light background to reveal its circular edge")


class CompositionTests(unittest.TestCase):
    def test_every_shot_names_its_slot_captures_and_canvas(self):
        slots = {shot.slot for shot in store_assets.SHOTS.values()}
        self.assertEqual(slots, {"iphone-6.9", "ipad-13", "iphone-duo"})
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

    def test_every_app_language_has_captions_for_every_shot(self):
        self.assertEqual(store_assets.languages()[0], "en")
        self.assertEqual(set(store_assets.languages()), {*translated_languages(), "en"})
        for language in store_assets.languages():
            for key in store_assets.SHOTS:
                with self.subTest(language=language, shot=key):
                    caption = store_assets.caption(key, language)
                    self.assertTrue(caption.sub)
                    self.assertTrue(all(text.strip() for line in caption.headline for text, _ in line))
                    self.assertTrue(all(color in (None, "orange", "blue") for line in caption.headline
                                        for _, color in line))
                    # Work and Rest keep their phase colors in every language.
                    if key == "intervals":
                        self.assertEqual([color for _, color in caption.headline[0]], ["orange", "blue"])
            self.assertTrue(store_assets.caption("watch", language).footer)

    def test_localized_html_sets_the_language_and_translated_captions(self):
        html = store_assets.render_html("emom", {"emom": "/raw/store-emom.png"}, REPO, "ja")
        self.assertIn('<html lang="ja">', html)
        self.assertNotIn("across the gym", html)
        for text, _ in store_assets.caption("emom", "ja").headline[1]:
            self.assertIn(text, html)
        english = store_assets.render_html("emom", {"emom": "/raw/store-emom.png"}, REPO)
        self.assertIn('<html lang="en">', english)

    def test_captions_are_escaped_for_html(self):
        self.assertEqual(store_assets.escape_caption("A & B <C>"), "A &amp; B &lt;C&gt;")

    def test_english_keeps_the_slot_folders_and_other_languages_get_their_own(self):
        english = store_assets.expected_outputs("en")
        german = store_assets.expected_outputs("de")
        self.assertIn(Path("iphone-6.9") / "01-modes.png", english)
        self.assertIn(Path("de") / "iphone-6.9" / "01-modes.png", german)
        self.assertIn(Path("de") / "watch-46mm" / "04-intervals.png", german)
        self.assertIn(Path("de") / "search" / "01-modes.png", german)
        # The text-free header is one file for every language; only English lists it.
        self.assertEqual(len(english), len(german) + 1)

    def test_duo_shots_frame_open_inner_display_captures_under_the_phone_captions(self):
        # App Store Connect's iPhone Duo slot takes 2853 x 2007, the open inner display at 3x, in landscape.
        duo = [key for key, shot in store_assets.SHOTS.items() if shot.slot == "iphone-duo"]
        self.assertEqual(duo, ["duo-amrap", "duo-emom", "duo-intervals"])
        for key in duo:
            self.assertEqual(store_assets.SHOTS[key].canvas, (2853, 2007))
            self.assertEqual(store_assets.CAPTURE_SIZES[key], (2853, 2007))
            self.assertEqual(store_assets.caption(key, "de"), store_assets.caption(key[len("duo-"):], "de"))
        self.assertEqual(store_assets.expected_outputs("ja")[Path("ja") / "iphone-duo" / "01-amrap.png"], (2853, 2007))
        html = store_assets.render_html("duo-amrap", {"duo-amrap": "/raw/duo.png"}, REPO)
        self.assertIn('class="page duo"', html)
        self.assertIn("width: 2853px; height: 2007px", html)
        self.assertIn("width: 2331px; height: 1640px", html)
        self.assertIn("Tap to count", html)
        self.assertIn("file:///raw/duo.png", html)

    def test_capture_one_pixel_short_from_fractional_points_is_filled_but_others_fail(self):
        # The inner display is 950.67 x 668.67 points, so XCTest saves 2852 x 2006 pixels.
        self.assertTrue(store_assets.fills_to((2852, 2006), (2853, 2007)))
        self.assertTrue(store_assets.fills_to((2853, 2007), (2853, 2007)))
        self.assertFalse(store_assets.fills_to((2006, 2852), (2853, 2007)))
        self.assertFalse(store_assets.fills_to((2850, 2007), (2853, 2007)))
        self.assertFalse(store_assets.fills_to((2854, 2007), (2853, 2007)))

    def test_slot_filter_selects_only_those_outputs_and_their_captures(self):
        duo = store_assets.expected_outputs("de", {"iphone-duo"})
        names = ("01-amrap", "02-emom", "03-intervals")
        self.assertEqual(set(duo), {Path("de") / "iphone-duo" / f"{name}.png" for name in names})
        self.assertEqual(store_assets.required_captures({"iphone-duo"}), {"duo-amrap", "duo-emom", "duo-intervals"})
        self.assertEqual(store_assets.required_captures({"header"}), set())
        self.assertEqual(store_assets.required_captures({"watch-46mm"}),
                         {"watch-setup", "watch-emom", "watch-amrap", "watch-intervals"})
        self.assertEqual(store_assets.required_captures(None), set(store_assets.CAPTURE_SIZES))
        self.assertEqual(store_assets.expected_outputs("en", None), store_assets.expected_outputs("en"))
        self.assertIn("iphone-duo", store_assets.slots())
        self.assertIn("header", store_assets.slots())

    def test_watch_slot_lists_the_four_raw_captures_in_upload_order(self):
        names = ("01-setup", "02-emom", "03-amrap", "04-intervals")
        self.assertEqual(store_assets.expected_outputs("de", {"watch-46mm"}),
                         {Path("de") / "watch-46mm" / f"{name}.png": (416, 496) for name in names})
        self.assertEqual(store_assets.WATCH_FILES["01-setup.png"], "watch-setup")

    def test_creative_assets_use_the_app_store_connect_sizes(self):
        # Product page header: 21:9 at exactly 3840 x 1646. Search results: 3:2, 1920 x 1280 to 3840 x 2560.
        header = store_assets.CREATIVES["header"]
        search = store_assets.CREATIVES["search"]
        self.assertEqual(header.canvas, (3840, 1646))
        self.assertEqual(search.canvas, (3840, 2560))
        self.assertEqual(store_assets.expected_outputs("en")[Path("header") / "01-header.png"], (3840, 1646))
        self.assertEqual(store_assets.expected_outputs("en")[Path("search") / "01-modes.png"], (3840, 2560))
        self.assertNotIn(Path("de") / "header" / "01-header.png", store_assets.expected_outputs("de"))

    def test_header_is_the_text_free_running_timer(self):
        html = store_assets.render_creative_html("header", {}, REPO, "ja")
        self.assertIn("width: 3840px; height: 1646px", html)
        self.assertIn("0:42", html)
        self.assertIn("BarlowCondensed-Bold.ttf", html)
        self.assertEqual(len(re.findall(r'class="round[ "]', html)), 10)
        # No caption in any language: the same file fits every localization.
        for language in store_assets.languages():
            for line in store_assets.caption("modes", language).headline:
                for text, _ in line:
                    self.assertNotIn(store_assets.escape_caption(text.strip()), html)

    def test_search_result_shows_four_running_modes_under_the_localized_modes_caption(self):
        images = {name: f"/raw/{name}.png" for name in store_assets.CREATIVES["search"].captures}
        self.assertEqual(list(images), ["emom", "amrap", "intervals", "rest"])
        english = store_assets.render_creative_html("search", images, REPO)
        self.assertIn("width: 3840px; height: 2560px", english)
        # The two caption lines share one line: a space between them, except in Japanese and Chinese.
        self.assertIn(">Every timer. </span>", english)
        self.assertIn(">Zero fuss.</span>", english)
        self.assertIn("width: 760px; height: 1651px", english)
        for name in images:
            self.assertIn(f"file:///raw/{name}.png", english)
        japanese = store_assets.render_creative_html("search", images, REPO, "ja")
        self.assertIn('<html lang="ja">', japanese)
        self.assertNotIn("Every timer.", japanese)
        self.assertIn(">どのタイマーも</span>", japanese)
        korean = store_assets.render_creative_html("search", images, REPO, "ko")
        self.assertIn(">모든 타이머를 </span>", korean)
        for line in store_assets.caption("modes", "ja").headline:
            for text, _ in line:
                self.assertIn(store_assets.escape_caption(text), japanese)

    def test_chrome_command_sets_window_output_and_private_profile(self):
        command = store_assets.chrome_command("/chrome", Path("/html/a.html"), Path("/out/a.png"), (1320, 2868), Path("/profile"))
        self.assertEqual(command[0], "/chrome")
        self.assertIn("--window-size=1320,2868", command)
        self.assertIn("--screenshot=/out/a.png", command)
        self.assertIn("--user-data-dir=/profile", command)
        self.assertIn("--headless=new", command)
        self.assertEqual(command[-1], "file:///html/a.html")

    def test_listing_copy_matches_app_defaults(self):
        listing = store_assets.listing_markdown(store_assets.LISTINGS["en"])
        self.assertIn("Defaults to 90 seconds", listing)
        self.assertNotIn("2 minutes", listing)

    def test_listing_copy_describes_stored_presets_and_haptics(self):
        description = store_assets.LISTINGS["en"]["description"]
        self.assertIn("presets", description)
        self.assertIn("haptic", description)
        # Presets live only on iPhone and iPad; the copy must not imply watch presets or sync.
        self.assertNotIn("sync", description.lower())
        # Settings are stored on the device; "no data collected" must stay true and visible.
        self.assertIn("no data collected", description)

    def test_spanish_listing_copy_matches_app_defaults(self):
        description = store_assets.LISTINGS["es"]["description"]
        self.assertIn("90 segundos", description)
        self.assertIn("preajustes", description)
        self.assertIn("vibración", description)
        self.assertNotIn("sincroniz", description.lower())
        self.assertIn("no se recopila ningún dato", description)

    def test_every_supported_language_has_a_listing_within_store_limits(self):
        self.assertEqual(set(store_assets.LISTINGS), {*translated_languages(), "en"})
        self.assertEqual(store_assets.listing_file("en"), "listing.md")
        self.assertEqual(store_assets.listing_file("pt-BR"), "listing-pt-BR.md")
        for language, listing in store_assets.LISTINGS.items():
            with self.subTest(language=language):
                for field, limit in store_assets.LIMITS.items():
                    self.assertLessEqual(len(listing[field]), limit, field)
                self.assertNotIn(", ", listing["keywords"])
                # The app ships in many languages; copy written for two would now be wrong.
                self.assertNotIn("en español y en inglés", listing["description"])

    def test_committed_listing_files_match_the_generator(self):
        for language, listing in store_assets.LISTINGS.items():
            with self.subTest(language=language):
                committed = (REPO / "Marketing" / "AppStore" / store_assets.listing_file(language)).read_text()
                self.assertEqual(committed, store_assets.listing_markdown(listing))


if __name__ == "__main__":
    unittest.main()
