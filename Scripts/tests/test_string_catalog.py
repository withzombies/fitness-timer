"""Check that every string in the shared String Catalog has a reviewed Spanish translation."""

import json
from pathlib import Path
import re
import unittest

CATALOG = Path(__file__).parents[2] / "FitnessTimer" / "Resources" / "Localizable.xcstrings"
SPECIFIER = re.compile(r"%(?:\d+\$)?(lld|@)")


def specifiers(text):
    return sorted(SPECIFIER.findall(text))


def values(localization):
    if "stringUnit" in localization:
        return {"": localization["stringUnit"]}
    return {form: entry["stringUnit"] for form, entry in localization["variations"]["plural"].items()}


class StringCatalogTests(unittest.TestCase):
    def setUp(self):
        self.catalog = json.loads(CATALOG.read_text())

    def test_english_is_the_source_language(self):
        self.assertEqual(self.catalog["sourceLanguage"], "en")

    def test_every_string_is_translated_to_spanish_or_marked_not_translatable(self):
        for key, entry in self.catalog["strings"].items():
            with self.subTest(key=key):
                if entry.get("shouldTranslate") is False:
                    continue
                spanish = values(entry["localizations"]["es"])
                for unit in spanish.values():
                    self.assertEqual(unit["state"], "translated")
                    self.assertEqual(specifiers(unit["value"]), specifiers(key))

    def test_counted_strings_have_plural_forms_in_both_languages(self):
        for key, entry in self.catalog["strings"].items():
            if "variations" not in entry.get("localizations", {}).get("es", {}):
                continue
            with self.subTest(key=key):
                for language in ("en", "es"):
                    self.assertEqual(set(values(entry["localizations"][language])), {"one", "other"})


if __name__ == "__main__":
    unittest.main()
