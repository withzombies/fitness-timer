#!/usr/bin/env python3
"""Compose App Store screenshots from real simulator captures, following the FIT TMR design canvas.

Pure functions (parsing, geometry, HTML) are unit-tested in Scripts/tests; `compose` and `check`
are the two command-line entry points used by Scripts/store_screenshots.sh. Python 3.9, stdlib only.
"""

import argparse
import html as html_text
from dataclasses import dataclass
import json
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
from typing import Dict, List, Optional, Sequence, Set, Tuple

sys.path.insert(0, str(Path(__file__).parent))
from store_captions import CAPTIONS, Caption  # noqa: E402
from store_listings import LOCALIZED_LISTINGS  # noqa: E402

Size = Tuple[int, int]

COLORS = {"orange": "#FF6B1A", "blue": "#4DA3FF", "chalk": "#F4F2EE", "black": "#0B0B0C", "muted": "#A3A09A"}
THEMES = {
    "orange": {"bg": COLORS["orange"], "ink": COLORS["black"], "sub": COLORS["black"], "ring": "rgba(11,11,12,0.9)"},
    "black": {"bg": COLORS["black"], "ink": COLORS["chalk"], "sub": COLORS["muted"], "ring": "#26262A"},
}
# Pixel sizes of the raw captures: iPhone 17 Pro Max, iPad Pro 13-inch landscape, the open iPhone Duo's inner
# display in landscape, and Apple Watch Series 12 46mm.
CAPTURE_SIZES: Dict[str, Size] = {
    "modes": (1320, 2868), "emom": (1320, 2868), "amrap": (1320, 2868), "intervals": (1320, 2868), "rest": (1320, 2868),
    "ipad-emom": (2752, 2064),
    "duo-amrap": (2853, 2007), "duo-emom": (2853, 2007), "duo-intervals": (2853, 2007),
    "watch-setup": (416, 496), "watch-emom": (416, 496), "watch-amrap": (416, 496), "watch-intervals": (416, 496),
}
WATCH_SLOT = "watch-46mm"
WATCH_OUTPUTS = ["watch-setup", "watch-emom", "watch-amrap", "watch-intervals"]


@dataclass(frozen=True)
class Shot:
    slot: str
    output: str
    device: str
    theme: str
    captures: List[str]
    canvas: Size
    pad: str


PHONE = {"device": "phone", "canvas": (1320, 2868), "pad": "140px 100px 80px"}
SHOTS: Dict[str, Shot] = {
    "modes": Shot(slot="iphone-6.9", output="01-modes", theme="orange", captures=["modes"], **PHONE),
    "emom": Shot(slot="iphone-6.9", output="02-emom", theme="black", captures=["emom"], **PHONE),
    "amrap": Shot(slot="iphone-6.9", output="03-amrap", theme="black", captures=["amrap"], **PHONE),
    "intervals": Shot(slot="iphone-6.9", output="04-intervals", theme="black", captures=["intervals"], **PHONE),
    "rest": Shot(slot="iphone-6.9", output="05-rest", theme="black", captures=["rest"], **PHONE),
    "watch": Shot(slot="iphone-6.9", output="06-watch", device="watch", theme="orange",
                  captures=["watch-emom", "watch-amrap", "watch-setup", "watch-intervals"],
                  canvas=(1320, 2868), pad="140px 89px 140px"),
    "ipad": Shot(slot="ipad-13", output="01-emom", device="ipad", theme="black", captures=["ipad-emom"],
                 canvas=(2752, 2064), pad="100px 182px 100px"),
}
# The iPhone Duo slot reuses the phone captions: "duo-amrap" shows the "amrap" caption.
DUO = {"device": "duo", "theme": "black", "canvas": (2853, 2007), "pad": "100px 200px 0"}
SHOTS.update({
    f"duo-{mode}": Shot(slot="iphone-duo", output=f"{index:02d}-{mode}", captures=[f"duo-{mode}"], **DUO)
    for index, mode in enumerate(["amrap", "emom", "intervals"], start=1)
})

# Creative assets for the iOS 27 product page header (21:9, exactly 3840 x 1646) and search results (3:2, at most
# 3840 x 2560). The header carries no text, so one English file serves every language; search results reuse the
# localized "modes" caption above the four running timers.
CREATIVES: Dict[str, Shot] = {
    "header": Shot(slot="header", output="01-header", device="header", theme="black", captures=[],
                   canvas=(3840, 1646), pad="0"),
    "search": Shot(slot="search", output="01-modes", device="search", theme="black",
                   captures=["emom", "amrap", "intervals", "rest"], canvas=(3840, 2560), pad="0"),
}
HEADER_DIGITS = "0:42"
HEADER_ROUND = 4

LISTING = {
    "name": "FIT TMR",
    "subtitle": "EMOM, AMRAP & Interval Timer",
    "promotional_text": "Big, clear timers for EMOM, AMRAP, rest and intervals. "
                        "Set it in seconds, start in one tap, and read it from across the gym.",
    "keywords": "tabata,hiit,wod,rest,barbell,lifting,weightlifting,powerlifting,gym,stopwatch,countdown,workout",
    "description": """FIT TMR is the workout timer for people who lift. No accounts, no feeds, no clutter. Just the timers you actually use, with numbers big enough to read from across the gym.

EMOM: Pick an interval and a number of rounds. Defaults to 60 seconds × 10.
AMRAP: Set a time cap and tap one giant button to count each round. No keeping score in your head.
REST: A recovery countdown between heavy sets. Defaults to 90 seconds.
INTERVALS: Work and rest phases that repeat, with the whole screen changing color so you always know where you are.

Every workout starts with a 3-second get-ready count. Beeps on 3, 2, 1 land inside each interval, so your workout is exactly as long as you set it. Pause and resume instantly, or reset back to your settings.

Cues play over your music. On iPhone and Apple Watch, each cue also taps your wrist or pocket with a haptic. Sound and haptics have separate switches, so you can mute the beeps and still feel the count. Your screen stays awake while a workout is running.

Save the workouts you repeat as named presets on iPhone and iPad, then start one in a single tap. FIT TMR remembers your last setup for each timer and your sound and haptic choices, on each device.

Works fully offline on iPhone, iPad and Apple Watch, in 11 languages. Settings stay on your device. Nothing to sign up for, and no data collected.""",
    "category": "Health & Fitness",
    "age_rating": "4+",
    "privacy": "Data Not Collected",
}

# Generated listing files in Marketing/AppStore/, one per App Store language.
LISTING_FILES = {
    "listing.md": LISTING,
    **{f"listing-{language}.md": listing for language, listing in LOCALIZED_LISTINGS.items()},
}

def languages() -> List[str]:
    """English first, then the other app languages in a fixed order."""
    return list(CAPTIONS)


def caption(shot_key: str, language: str = "en") -> Caption:
    return CAPTIONS[language][shot_key.removeprefix("duo-")]


def escape_caption(text: str) -> str:
    return html_text.escape(text, quote=False)


_SHOT_FILE = re.compile(r"^store-([a-z0-9-]+?)(?:_\d+_[0-9A-Za-z-]+)?\.png$")


def shot_id(file_name: str) -> Optional[str]:
    match = _SHOT_FILE.match(Path(file_name).name)
    return match.group(1) if match else None


def select_captures(manifest: Sequence[dict]) -> Dict[str, str]:
    """Map capture ids to exported file names; the newest attachment wins when a test ran twice.

    xcresulttool exports files under opaque names and keeps the attachment's own name in
    `suggestedHumanReadableName`, so the id is read from that first.
    """
    chosen: Dict[str, Tuple[float, str]] = {}
    for entry in manifest:
        for attachment in entry.get("attachments", []):
            name = attachment.get("exportedFileName", "")
            capture = shot_id(attachment.get("suggestedHumanReadableName") or name) or shot_id(name)
            if capture is None:
                continue
            stamp = float(attachment.get("timestamp", 0))
            if capture not in chosen or stamp >= chosen[capture][0]:
                chosen[capture] = (stamp, name)
    return {capture: name for capture, (_, name) in chosen.items()}


def fit(size: Size, box: Size) -> Size:
    """Scale `size` to fill `box` on one axis while preserving its aspect ratio."""
    scale = min(box[0] / size[0], box[1] / size[1])
    return (round(size[0] * scale), round(size[1] * scale))


def png_size(data: bytes) -> Size:
    if data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR":
        raise ValueError("not a PNG file")
    return struct.unpack(">II", data[16:24])


def png_color_type(data: bytes) -> int:
    png_size(data)
    return data[25]


def _uri(path) -> str:
    return "file://" + str(path)


def _headline(copy: Caption, ink: str) -> str:
    lines = []
    for line in copy.headline:
        spans = "".join(
            f'<span style="color: {COLORS[key] if key else ink}">{escape_caption(text)}</span>' for text, key in line)
        lines.append(f"<div>{spans}</div>")
    return "".join(lines)


def _frame(image: str, size: Size, radius: int) -> str:
    return (f'<div class="frame" style="width: {size[0]}px; height: {size[1]}px; border-radius: {radius}px">'
            f'<img src="{_uri(image)}" alt=""></div>')


def render_html(shot_key: str, images: Dict[str, str], repo: Path, language: str = "en") -> str:
    shot = SHOTS[shot_key]
    theme = THEMES[shot.theme]
    text = caption(shot_key, language)
    copy = (f'<div class="copy{" row" if shot.device in ("ipad", "duo") else ""}">'
            f'<div class="headline">{_headline(text, theme["ink"])}</div>'
            f'<div class="sub">{escape_caption(text.sub)}</div></div>')
    if shot.device == "phone":
        capture = shot.captures[0]
        body = _frame(images[capture], fit(CAPTURE_SIZES[capture], (1014, 2210)), 114)
    elif shot.device == "ipad":
        capture = shot.captures[0]
        body = _frame(images[capture], fit(CAPTURE_SIZES[capture], (2388, 1668)), 48)
    elif shot.device == "duo":
        capture = shot.captures[0]
        body = _frame(images[capture], fit(CAPTURE_SIZES[capture], (2453, 1640)), 72)
    else:
        cells = "".join(_frame(images[name], fit(CAPTURE_SIZES[name], (541, 645)), 125) for name in shot.captures)
        body = f'<div class="grid">{cells}</div>'
    footer = ""
    if text.footer:
        icon = repo / "FitnessTimer" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon-1024.png"
        footer = (f'<div class="footer"><img src="{_uri(icon)}" alt="FIT TMR app icon">'
                  f'<div><div class="brand">FIT TMR</div><div class="tagline">{escape_caption(text.footer)}</div></div></div>')
    values = {
        "title": f"FIT TMR App Store screenshot: {shot_key} ({language})",
        "lang": language,
        "fonts": _uri(repo / "Design" / "Fonts"),
        "bundled_fonts": _uri(repo / "FitnessTimer" / "Resources" / "Fonts"),
        "width": str(shot.canvas[0]), "height": str(shot.canvas[1]),
        "bg": theme["bg"], "ink": theme["ink"], "sub_color": theme["sub"], "ring": theme["ring"],
        "ring_width": "12" if shot.device == "watch" else "14",
        "pad": shot.pad, "device": shot.device,
        "content": copy + body + footer,
    }
    html = (repo / "Design" / "Store" / "template.html").read_text()
    for key, value in values.items():
        html = html.replace("{{" + key + "}}", value)
    return html


def fills_to(actual: Size, expected: Size) -> bool:
    """True when a capture is at most one pixel short on each axis, as a display with fractional points saves it."""
    return all(0 <= want - have <= 1 for have, want in zip(actual, expected))


def slots() -> List[str]:
    return sorted({shot.slot for shot in [*SHOTS.values(), *CREATIVES.values()]} | {WATCH_SLOT})


def required_captures(selected: Optional[Set[str]]) -> Set[str]:
    """The captures that the shots in the selected slots (every slot for None) need."""
    if selected is None:
        return set(CAPTURE_SIZES)
    needed = {name for shot in [*SHOTS.values(), *CREATIVES.values()] if shot.slot in selected for name in shot.captures}
    return needed | (set(WATCH_OUTPUTS) if WATCH_SLOT in selected else set())


def creatives(language: str) -> Dict[str, Shot]:
    """The creative assets to render in `language`: the text-free header only once, in English."""
    return {key: shot for key, shot in CREATIVES.items() if language == "en" or key != "header"}


def render_creative_html(key: str, images: Dict[str, str], repo: Path, language: str = "en") -> str:
    shot = CREATIVES[key]
    if key == "header":
        states = {index: " done" if index < HEADER_ROUND else " now" if index == HEADER_ROUND else "" for index in range(1, 11)}
        rounds = "".join(f'<div class="round{state}"></div>' for state in states.values())
        content = (f'<div class="digits">{HEADER_DIGITS}</div><div class="track"><div></div></div>'
                   f'<div class="rounds">{rounds}</div>')
    else:
        text = caption("modes", language)
        last = len(text.headline) - 1
        # The caption's two lines become one; Japanese and Chinese do not put a space between sentences.
        gap = "" if language.split("-")[0] in ("ja", "zh") else " "
        spans = "".join(
            f'<span style="color: {COLORS[color or ("orange" if index == last else "chalk")]}">'
            f'{escape_caption(part + (gap if index < last else ""))}</span>'
            for index, line in enumerate(text.headline) for part, color in line)
        frames = "".join(_frame(images[name], fit(CAPTURE_SIZES[name], (760, 1660)), 86) for name in shot.captures)
        content = (f'<div class="headline">{spans}</div><div class="sub">{escape_caption(text.sub)}</div>'
                   f'<div class="phones">{frames}</div>')
    values = {
        "title": f"FIT TMR App Store {key} ({language})",
        "lang": language,
        "fonts": _uri(repo / "Design" / "Fonts"),
        "bundled_fonts": _uri(repo / "FitnessTimer" / "Resources" / "Fonts"),
        "width": str(shot.canvas[0]), "height": str(shot.canvas[1]),
        "kind": key, "content": content,
    }
    html = (repo / "Design" / "Store" / "creative.html").read_text()
    for name, value in values.items():
        html = html.replace("{{" + name + "}}", value)
    return html


def chrome_command(chrome: str, html: Path, png: Path, size: Size, profile: Path) -> List[str]:
    return [
        chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run", "--disable-extensions",
        f"--user-data-dir={profile}", "--force-device-scale-factor=1", "--virtual-time-budget=2000",
        f"--window-size={size[0]},{size[1]}", f"--screenshot={png}", _uri(html),
    ]


def listing_markdown(listing: Dict[str, str] = LISTING) -> str:
    language = f" ({listing['language']})" if "language" in listing else ""
    return f"""# FIT TMR App Store listing copy{language}

Category {listing["category"]} · Age rating {listing["age_rating"]} · App privacy: {listing["privacy"]}

## Subtitle ({len(listing["subtitle"])} / 30)

{listing["subtitle"]}

## Promotional text ({len(listing["promotional_text"])} / 170)

{listing["promotional_text"]}

## Keywords ({len(listing["keywords"])} / 100)

```
{listing["keywords"]}
```

## Description ({len(listing["description"])} / 4000)

{listing["description"]}
"""


def language_folder(language: str) -> Path:
    """English, the primary App Store language, keeps the slot folders; other languages get their own folder."""
    return Path() if language == "en" else Path(language)


def expected_outputs(language: str = "en", selected: Optional[Set[str]] = None) -> Dict[Path, Size]:
    """The files one language's run writes, limited to the selected slots (every slot for None)."""
    folder = language_folder(language)
    outputs = {folder / shot.slot / f"{shot.output}.png": shot.canvas
               for shot in [*SHOTS.values(), *creatives(language).values()]}
    for index, capture in enumerate(WATCH_OUTPUTS, start=1):
        outputs[folder / WATCH_SLOT / f"{index:02d}-{capture[len('watch-'):]}.png"] = CAPTURE_SIZES[capture]
    return {path: size for path, size in outputs.items()
            if selected is None or path.relative_to(folder).parts[0] in selected}


def check_all(root: Path) -> List[str]:
    return [problem for language in languages() for problem in check_outputs(root, language)]


def check_outputs(root: Path, language: str = "en", selected: Optional[Set[str]] = None) -> List[str]:
    problems = []
    for relative, size in expected_outputs(language, selected).items():
        path = root / relative
        if not path.exists():
            problems.append(f"missing {relative}")
            continue
        data = path.read_bytes()
        try:
            actual = png_size(data)
        except ValueError as error:
            problems.append(f"{relative}: {error}")
            continue
        if actual != size:
            problems.append(f"{relative}: {actual[0]}x{actual[1]}, expected {size[0]}x{size[1]}")
        if png_color_type(data) != 2:
            problems.append(f"{relative}: has an alpha channel")
    return problems


def _strip_alpha(source: Path, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["magick", str(source), "-alpha", "off", f"PNG24:{destination}"], check=True)


def _upright_captures(raw: Path, work: Path, needed: Set[str]) -> Dict[str, Path]:
    images: Dict[str, Path] = {}
    for manifest in raw.glob("*/manifest.json"):
        for capture, name in select_captures(json.loads(manifest.read_text())).items():
            if capture in needed:
                images[capture] = manifest.parent / name
    missing = sorted(needed - set(images))
    if missing:
        raise SystemExit(f"captures missing from {raw}: {', '.join(missing)}")
    captures_dir = work / "captures"
    shutil.rmtree(captures_dir, ignore_errors=True)
    captures_dir.mkdir(parents=True)
    for capture, path in list(images.items()):
        # Landscape iPad captures store portrait pixels plus an orientation tag; bake it into the pixels.
        upright = captures_dir / f"{capture}.png"
        subprocess.run(["magick", str(path), "-auto-orient", "-strip", str(upright)], check=True)
        images[capture] = upright
        actual, expected = png_size(upright.read_bytes()), CAPTURE_SIZES[capture]
        if actual != expected and fills_to(actual, expected):
            # Repeat the right and bottom edge pixels into the missing row and column.
            subprocess.run(["magick", str(upright), "-define", f"distort:viewport={expected[0]}x{expected[1]}+0+0",
                            "-virtual-pixel", "edge", "-distort", "SRT", "0", "+repage", str(upright)], check=True)
            actual = png_size(upright.read_bytes())
        if actual != expected:
            raise SystemExit(f"{path.name} is {actual[0]}x{actual[1]}; expected {CAPTURE_SIZES[capture]} for {capture}")
    return images


def _render_pages(pages: Dict[str, Tuple[str, Shot]], work: Path, chrome: str, out: Path, language: str) -> None:
    html_dir, render_dir, profile = work / "html", work / "render", work / "chrome-profile"
    for folder in (html_dir, render_dir, profile):
        shutil.rmtree(folder, ignore_errors=True)
        folder.mkdir(parents=True)
    for key, (page, shot) in pages.items():
        html = html_dir / f"{key}.html"
        html.write_text(page)
        rendered = render_dir / f"{key}.png"
        subprocess.run(chrome_command(chrome, html, rendered, shot.canvas, profile), check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        _strip_alpha(rendered, out / language_folder(language) / shot.slot / f"{shot.output}.png")


def compose(raw: Path, out: Path, chrome: str, repo: Path, language: str, selected: Optional[Set[str]] = None) -> None:
    """Render one language's store assets, or only those in the selected slots, from exported captures."""
    work = repo / ".build" / "store" / "compose" / language
    images = _upright_captures(raw, work, required_captures(selected))
    wanted = {key: shot for key, shot in SHOTS.items() if selected is None or shot.slot in selected}
    pages = {key: (render_html(key, {name: str(images[name]) for name in shot.captures}, repo, language), shot)
             for key, shot in wanted.items()}
    creative = {key: shot for key, shot in creatives(language).items() if selected is None or shot.slot in selected}
    pages.update({key: (render_creative_html(key, {name: str(images[name]) for name in shot.captures}, repo, language),
                        shot) for key, shot in creative.items()})
    _render_pages(pages, work, chrome, out, language)
    if selected is None or WATCH_SLOT in selected:
        for index, capture in enumerate(WATCH_OUTPUTS, start=1):
            name = f"{index:02d}-{capture[len('watch-'):]}.png"
            _strip_alpha(images[capture], out / language_folder(language) / WATCH_SLOT / name)
    write_listings(out)
    problems = check_outputs(out, language, selected)
    if problems:
        raise SystemExit("\n".join(problems))
    print(f"Wrote {len(expected_outputs(language, selected))} {language} store assets and the listing copy to {out}")


def write_listings(out: Path) -> None:
    for name, listing in LISTING_FILES.items():
        (out / name).write_text(listing_markdown(listing))


def main(argv: Optional[Sequence[str]] = None) -> None:
    repo = Path(__file__).resolve().parents[1]
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    build = commands.add_parser("compose", help="render store screenshots from exported captures")
    build.add_argument("--raw", type=Path, required=True, help="folder holding one xcresulttool export per device")
    build.add_argument("--language", choices=languages(), default="en")
    build.add_argument("--out", type=Path, default=repo / "Marketing" / "AppStore")
    build.add_argument("--chrome", default="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
    build.add_argument("--slot", action="append", choices=slots(),
                       help="render only this App Store slot; repeat for more (default: every slot)")
    copy = commands.add_parser("listing", help="write the listing copy files only")
    copy.add_argument("--out", type=Path, default=repo / "Marketing" / "AppStore")
    commands.add_parser("languages", help="print the screenshot languages, English first")
    verify = commands.add_parser("check", help="validate sizes and alpha of the committed screenshots")
    verify.add_argument("root", type=Path, nargs="?", default=repo / "Marketing" / "AppStore")
    args = parser.parse_args(argv)
    if args.command == "compose":
        compose(args.raw, args.out, args.chrome, repo, args.language, set(args.slot) if args.slot else None)
    elif args.command == "listing":
        write_listings(args.out)
    elif args.command == "languages":
        print(" ".join(languages()))
    else:
        problems = check_all(args.root)
        if problems:
            raise SystemExit("\n".join(problems))
        count = sum(len(expected_outputs(language)) for language in languages())
        print(f"{count} store assets in {len(languages())} languages match their App Store slots")


if __name__ == "__main__":
    main(sys.argv[1:])
