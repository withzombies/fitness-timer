"""Check that user-facing string literals in both apps are keys in the String Catalog.

The catalog test only checks entries that already exist. This test catches a view, label or message
added on another branch without a catalog entry, which would show English text in Spanish.
"""

from pathlib import Path
import json
import re
import unittest

ROOT = Path(__file__).parents[2]
CATALOG = ROOT / "FitnessTimer" / "Resources" / "Localizable.xcstrings"
SOURCES = ("FitnessTimer", "FitnessTimerWatch", "FitnessTimerWidgets")
CALLS = (
    r"(?:Text|Button|Label|LabeledContent|TextField|Toggle|Section|navigationTitle|accessibilityLabel"
    r"|accessibilityValue|accessibilityHint|String\(localized:|LocalizedStringResource|ContentUnavailableView"
    r"|alert|confirmationDialog|Picker|Stepper|Link|Menu|help)\(\s*"
)
LITERAL = re.compile(CALLS + r'"((?:[^"\\]|\\.)*)"')
SPECIFIER = re.compile(r"%(?:\d+\$)?(?:lld|ld|d|@)")
INTERPOLATION = re.compile(r"\\\((?:[^()]|\([^()]*\))*\)")


def shape(text):
    """Reduce a catalog key or a Swift literal to its fixed words, so `%lld` and `\\(x)` compare equal."""
    return INTERPOLATION.sub("%@", SPECIFIER.sub("%@", text))


def source_literals():
    for folder in SOURCES:
        for path in sorted((ROOT / folder).rglob("*.swift")):
            if "Previews" in path.name:
                continue
            for number, line in enumerate(path.read_text().splitlines(), 1):
                for match in LITERAL.finditer(line):
                    text = match.group(1)
                    if re.search(r"[A-Za-z]", text):
                        yield f"{path.relative_to(ROOT)}:{number}", text


class SourceStringTests(unittest.TestCase):
    def test_every_user_facing_literal_is_in_the_catalog(self):
        keys = {shape(key) for key in json.loads(CATALOG.read_text())["strings"]}
        missing = [f"{place}: {text}" for place, text in source_literals() if shape(text) not in keys]
        self.assertEqual(missing, [], "Add these strings to Localizable.xcstrings with a Spanish translation")

    def test_scan_finds_the_known_strings(self):
        # Guards the scanner itself: an empty scan would pass the test above for the wrong reason.
        texts = {text for _, text in source_literals()}
        self.assertIn("Save current setup", texts)
        self.assertIn("Increase \\(field.title(for: draft.mode))", texts)


if __name__ == "__main__":
    unittest.main()
