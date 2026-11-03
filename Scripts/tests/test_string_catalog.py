"""Check that every string in the shared String Catalog is translated into every supported language.

The supported languages are the `knownRegions` of the native Xcode project, so adding a region without
translations fails here. Plural variants must use exactly the CLDR cardinal categories of each language.
"""

import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).parents[2]
CATALOG = ROOT / "FitnessTimer" / "Resources" / "Localizable.xcstrings"
INFO_PLIST_CATALOG = ROOT / "FitnessTimer" / "Resources" / "InfoPlist.xcstrings"
PHONE_INFO_PLIST = ROOT / "Configuration" / "FitnessTimer-Info.plist"
PROJECT = ROOT / "FitnessTimer.xcodeproj" / "project.pbxproj"
STORE_LANGUAGES = ROOT / "UITestSupport" / "StoreLanguage.swift"
STORE_LANGUAGE = re.compile(r'StoreLanguage\(code: "([^"]+)", locale: "[^"]+", work: "([^"]+)", rest: "([^"]+)"\)')
SPECIFIER = re.compile(r"%(?:\d+\$)?(lld|@)")

# Cardinal plural categories from the Unicode CLDR language plural rules chart:
# https://www.unicode.org/cldr/charts/latest/supplemental/language_plural_rules.html
# The "many" form of es, fr, it and pt is for millions ("1000000 de rondas"); the app never shows it, but
# Foundation falls back to "other" without it, which is wrong for those numbers.
PLURAL_CATEGORIES = {
    "de": {"one", "other"},
    "en": {"one", "other"},
    "es": {"one", "many", "other"},
    "fr": {"one", "many", "other"},
    "it": {"one", "many", "other"},
    "ja": {"other"},
    "ko": {"other"},
    "pt": {"one", "many", "other"},
    "ru": {"one", "few", "many", "other"},
    "zh": {"other"},
}


def specifiers(text):
    return sorted(SPECIFIER.findall(text))


def values(localization):
    if "stringUnit" in localization:
        return {"": localization["stringUnit"]}
    return {form: entry["stringUnit"] for form, entry in localization["variations"]["plural"].items()}


def known_regions():
    block = re.search(r"knownRegions = \((.*?)\);", PROJECT.read_text(), re.S).group(1)
    return [region.strip().strip('"') for region in block.split(",") if region.strip()]


def translated_languages():
    """Every supported language except the English source and the Base pseudo-region."""
    return [region for region in known_regions() if region not in ("Base", "en")]


def plural_categories(language):
    return PLURAL_CATEGORIES[language.split("-")[0]]


def store_languages():
    """(code, work, rest) for each language the store screenshot UI tests capture."""
    return STORE_LANGUAGE.findall(STORE_LANGUAGES.read_text())


def translation(catalog, key, language):
    if language == "en":
        return key
    return catalog["strings"][key]["localizations"][language]["stringUnit"]["value"]


def launch_sheet_texts(catalog):
    """Every language's text for each string on the Health launch sheet, keyed by (key, language)."""
    texts = {}
    for key, entry in catalog["strings"].items():
        if entry.get("comment", "").startswith("Launch sheet"):
            texts[(key, "en")] = key
            for language, localization in entry.get("localizations", {}).items():
                texts[(key, language)] = localization["stringUnit"]["value"]
    return texts


class HealthAccessTextTests(unittest.TestCase):
    """The Health launch sheet and the system Health prompt show on iPhone and iPad, so they name no device."""

    def setUp(self):
        self.sheet = launch_sheet_texts(json.loads(CATALOG.read_text()))
        self.usage = json.loads(INFO_PLIST_CATALOG.read_text())["strings"]["NSHealthUpdateUsageDescription"]

    def test_the_launch_sheet_names_no_device(self):
        self.assertTrue(self.sheet)
        for (key, language), text in self.sheet.items():
            with self.subTest(key=key[:40], language=language):
                self.assertNotRegex(text, "iPhone|iPad")

    def test_the_health_prompt_names_no_device(self):
        plist = PHONE_INFO_PLIST.read_text()
        self.assertNotRegex(re.search(r"<key>NSHealthUpdateUsageDescription</key>\s*<string>(.*?)</string>",
                                      plist, re.S).group(1), "iPhone|iPad")
        for language, localization in self.usage["localizations"].items():
            with self.subTest(language=language):
                self.assertNotRegex(localization["stringUnit"]["value"], "iPhone|iPad")

    def test_the_health_prompt_repeats_the_launch_sheet_reason(self):
        body = next(key for key, language in self.sheet if language == "en" and "workout session" in key)
        for language, localization in self.usage["localizations"].items():
            with self.subTest(language=language):
                self.assertEqual(localization["stringUnit"]["value"], self.sheet[(body, language)])


class StringCatalogTests(unittest.TestCase):
    def setUp(self):
        self.catalog = json.loads(CATALOG.read_text())

    def test_english_is_the_source_language(self):
        self.assertEqual(self.catalog["sourceLanguage"], "en")
        self.assertIn("en", known_regions())

    def test_every_supported_language_has_known_plural_rules(self):
        for language in translated_languages():
            with self.subTest(language=language):
                self.assertIn(language.split("-")[0], PLURAL_CATEGORIES)

    def test_every_string_is_translated_or_marked_not_translatable(self):
        for language in translated_languages():
            for key, entry in self.catalog["strings"].items():
                if entry.get("shouldTranslate") is False:
                    continue
                with self.subTest(language=language, key=key):
                    self.assertIn(language, entry.get("localizations", {}))
                    for unit in values(entry["localizations"][language]).values():
                        self.assertEqual(unit["state"], "translated")
                        self.assertTrue(unit["value"].strip())
                        self.assertEqual(specifiers(unit["value"]), specifiers(key))

    def test_no_entry_has_a_language_the_project_does_not_list(self):
        supported = set(known_regions())
        for key, entry in self.catalog["strings"].items():
            with self.subTest(key=key):
                self.assertLessEqual(set(entry.get("localizations", {})), supported)

    def test_counted_strings_use_the_cldr_plural_categories_of_every_language(self):
        for key, entry in self.catalog["strings"].items():
            localizations = entry.get("localizations", {})
            if "variations" not in localizations.get("en", {}):
                continue
            for language in ["en", *translated_languages()]:
                with self.subTest(key=key, language=language):
                    self.assertIn("variations", localizations[language])
                    self.assertEqual(set(values(localizations[language])), plural_categories(language))

    def test_store_languages_use_the_catalog_phase_names(self):
        # The screenshot tests wait for these words, so a changed translation must change them too.
        self.assertEqual(sorted(code for code, _, _ in store_languages()), sorted(translated_languages() + ["en"]))
        for code, work, rest in store_languages():
            with self.subTest(language=code):
                self.assertEqual(work, translation(self.catalog, "Work", code))
                self.assertEqual(rest, translation(self.catalog, "Rest", code))

    def test_region_list_is_read_from_the_project(self):
        # Guards the parser: an empty list would pass every check above for the wrong reason.
        self.assertIn("es", translated_languages())


if __name__ == "__main__":
    unittest.main()
