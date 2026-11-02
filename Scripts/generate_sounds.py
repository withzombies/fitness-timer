#!/usr/bin/env python3
"""Generate the original, deterministic PCM cue assets (no external recordings)."""

import math
from pathlib import Path
import struct
import wave

SAMPLE_RATE = 44100
OUTPUT = Path(__file__).resolve().parents[1] / "FitnessTimer/Resources/Sounds"


# Each cue is a list of (frequency in Hz, duration in seconds) notes; a frequency of 0 is a gap.
TONES = {
    "beep": [(880, 0.09)],
    "transition": [(1320, 0.18)],
    "completion": [(1046.5, 0.14), (0, 0.08), (1568, 0.2)],
}


def write_tone(output: Path, name: str, notes: list[tuple[float, float]]) -> None:
    samples = []
    for frequency, duration in notes:
        count = round(SAMPLE_RATE * duration)
        for index in range(count):
            fade = min(1, index / 220, (count - 1 - index) / 220)
            value = 0.35 * fade * math.sin(2 * math.pi * frequency * index / SAMPLE_RATE)
            samples.append(round(32767 * value))
    with wave.open(str(output / f"{name}.wav"), "wb") as sound:
        sound.setnchannels(1)
        sound.setsampwidth(2)
        sound.setframerate(SAMPLE_RATE)
        sound.writeframes(struct.pack(f"<{len(samples)}h", *samples))


def main(output: Path = OUTPUT) -> None:
    output.mkdir(parents=True, exist_ok=True)
    for name, notes in TONES.items():
        write_tone(output, name, notes)


if __name__ == "__main__":
    main()
