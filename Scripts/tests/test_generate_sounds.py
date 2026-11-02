"""Guard the committed cue sounds: the generator must still produce exactly the WAVs the app bundles."""

from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).parents[1]))
import generate_sounds  # noqa: E402

SOUNDS = Path(__file__).parents[2] / "FitnessTimer" / "Resources" / "Sounds"


class GeneratedSoundTests(unittest.TestCase):
    def test_every_bundled_sound_has_a_tone(self):
        self.assertEqual({f"{name}.wav" for name in generate_sounds.TONES}, {path.name for path in SOUNDS.glob("*.wav")})

    def test_generator_reproduces_the_committed_sounds(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "Sounds"
            generate_sounds.main(output)
            for name in generate_sounds.TONES:
                with self.subTest(name=name):
                    self.assertEqual((output / f"{name}.wav").read_bytes(), (SOUNDS / f"{name}.wav").read_bytes())


if __name__ == "__main__":
    unittest.main()
