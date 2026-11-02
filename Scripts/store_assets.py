#!/usr/bin/env python3
"""Compose App Store screenshots from real simulator captures, following the FIT TMR design canvas.

Pure functions (parsing, geometry, HTML) are unit-tested in Scripts/tests. Scripts/store_screenshots.sh
runs `languages` and `compose`; `listing` rewrites the listing copy files; `icons` renders the app icons
from Design/Icons. Set CHROME to use another Chrome binary. Python 3.9, stdlib only.
"""

import argparse
import html as html_text
from dataclasses import dataclass
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
from typing import Dict, List, Optional, Sequence, Set, Tuple

sys.path.insert(0, str(Path(__file__).parent))
from store_captions import CAPTIONS, Caption  # noqa: E402
from store_listings import LISTINGS  # noqa: E402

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
# The watch slot takes the raw captures unframed, so each output file is a plain copy of one capture.
WATCH_FILES = {"01-setup.png": "watch-setup", "02-emom.png": "watch-emom", "03-amrap.png": "watch-amrap",
               "04-intervals.png": "watch-intervals"}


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

# App Store Connect's length limits for the listing fields.
LIMITS = {"subtitle": 30, "promotional_text": 170, "keywords": 100, "description": 4000}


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


@dataclass(frozen=True)
class Layout:
    box: Size
    radius: int


# The box each single-capture device frame fits into, and its corner radius; the watch grid fits each of its cells.
LAYOUTS: Dict[str, Layout] = {
    "phone": Layout(box=(1014, 2210), radius=114),
    "ipad": Layout(box=(2388, 1668), radius=48),
    "duo": Layout(box=(2453, 1640), radius=72),
    "watch": Layout(box=(541, 645), radius=125),
}


def _fill(template: Path, values: Dict[str, str]) -> str:
    """Replace each {{key}} in the template file with its value."""
    html = template.read_text()
    for key, value in values.items():
        html = html.replace("{{" + key + "}}", value)
    return html


def render_html(shot_key: str, images: Dict[str, str], repo: Path, language: str = "en") -> str:
    shot = SHOTS[shot_key]
    theme = THEMES[shot.theme]
    text = caption(shot_key, language)
    copy = (f'<div class="copy{" row" if shot.device in ("ipad", "duo") else ""}">'
            f'<div class="headline">{_headline(text, theme["ink"])}</div>'
            f'<div class="sub">{escape_caption(text.sub)}</div></div>')
    layout = LAYOUTS[shot.device]
    frames = "".join(_frame(images[name], fit(CAPTURE_SIZES[name], layout.box), layout.radius) for name in shot.captures)
    body = f'<div class="grid">{frames}</div>' if shot.device == "watch" else frames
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
    return _fill(repo / "Design" / "Store" / "template.html", values)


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
    return needed | (set(WATCH_FILES.values()) if WATCH_SLOT in selected else set())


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
    return _fill(repo / "Design" / "Store" / "creative.html", values)


def chrome_command(chrome: str, html: Path, png: Path, size: Size, profile: Path) -> List[str]:
    return [
        chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run", "--disable-extensions",
        f"--user-data-dir={profile}", "--force-device-scale-factor=1", "--virtual-time-budget=2000",
        f"--window-size={size[0]},{size[1]}", f"--screenshot={png}", _uri(html),
    ]


CHROME = os.environ.get("CHROME", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")
# Chrome renders the icon marks because they rely on SVG textLength, which librsvg does not honor.
ICONS = {
    "Design/Icons/FitTmrMark-app.svg": "FitnessTimer/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png",
    "Design/Icons/FitTmrMark-watch.svg": "FitnessTimerWatch/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png",
}
ICON_SIZE: Size = (1024, 1024)


def listing_file(language: str) -> str:
    """The listing file name in Marketing/AppStore/: English keeps the plain name."""
    return "listing.md" if language == "en" else f"listing-{language}.md"


def listing_markdown(listing: Dict[str, str]) -> str:
    language = f" ({listing['language']})" if "language" in listing else ""
    return f"""# FIT TMR App Store listing copy{language}

Category {listing["category"]} · Age rating {listing["age_rating"]} · App privacy: {listing["privacy"]}

## Subtitle ({len(listing["subtitle"])} / {LIMITS["subtitle"]})

{listing["subtitle"]}

## Promotional text ({len(listing["promotional_text"])} / {LIMITS["promotional_text"]})

{listing["promotional_text"]}

## Keywords ({len(listing["keywords"])} / {LIMITS["keywords"]})

```
{listing["keywords"]}
```

## Description ({len(listing["description"])} / {LIMITS["description"]})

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
    for name, capture in WATCH_FILES.items():
        outputs[folder / WATCH_SLOT / name] = CAPTURE_SIZES[capture]
    return {path: size for path, size in outputs.items()
            if selected is None or path.relative_to(folder).parts[0] in selected}


def check_all(root: Path) -> List[str]:
    return [problem for language in languages() for problem in check_outputs(root, language)]


def check_outputs(root: Path, language: str = "en", selected: Optional[Set[str]] = None) -> List[str]:
    return [problem for relative, size in expected_outputs(language, selected).items()
            for problem in _check_png(root, relative, size)]


def check_icons(repo: Path) -> List[str]:
    return [problem for icon in ICONS.values() for problem in _check_png(repo, Path(icon), ICON_SIZE)]


def _check_png(root: Path, relative: Path, size: Size) -> List[str]:
    """The problems with one opaque PNG that must be exactly `size`, or an empty list."""
    path = root / relative
    if not path.exists():
        return [f"missing {relative}"]
    data = path.read_bytes()
    try:
        actual = png_size(data)
    except ValueError as error:
        return [f"{relative}: {error}"]
    problems = []
    if actual != size:
        problems.append(f"{relative}: {actual[0]}x{actual[1]}, expected {size[0]}x{size[1]}")
    if png_color_type(data) != 2:
        problems.append(f"{relative}: has an alpha channel")
    return problems


def _strip_alpha(source: Path, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    # Without the date/time text chunks, the same pixels give the same bytes, so a re-render shows no git diff.
    subprocess.run(["magick", str(source), "-alpha", "off", "-define", "png:exclude-chunks=date,time",
                    f"PNG24:{destination}"], check=True)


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
        for name, capture in WATCH_FILES.items():
            _strip_alpha(images[capture], out / language_folder(language) / WATCH_SLOT / name)
    problems = check_outputs(out, language, selected)
    if problems:
        raise SystemExit("\n".join(problems))
    print(f"Wrote {len(expected_outputs(language, selected))} {language} store assets to {out}")


def render_icons(repo: Path, chrome: str) -> None:
    """Render each icon mark into the opaque 1024x1024 PNG that its AppIcon set expects."""
    if not os.access(chrome, os.X_OK):
        raise SystemExit(f"Chrome not found at {chrome}; set CHROME.")
    work = repo / ".build" / "icons"
    shutil.rmtree(work, ignore_errors=True)
    (work / "profile").mkdir(parents=True)
    for svg, icon in ICONS.items():
        rendered = work / f"{Path(svg).stem}.png"
        subprocess.run(chrome_command(chrome, repo / svg, rendered, ICON_SIZE, work / "profile"), check=True,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        _strip_alpha(rendered, repo / icon)
        print(f"Wrote {icon}")
    problems = check_icons(repo)
    if problems:
        raise SystemExit("\n".join(problems))


def write_listings(out: Path) -> None:
    for language, listing in LISTINGS.items():
        (out / listing_file(language)).write_text(listing_markdown(listing))


def main(argv: Optional[Sequence[str]] = None) -> None:
    repo = Path(__file__).resolve().parents[1]
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    build = commands.add_parser("compose", help="render store screenshots from exported captures")
    build.add_argument("--raw", type=Path, required=True, help="folder holding one xcresulttool export per device")
    build.add_argument("--language", choices=languages(), default="en")
    build.add_argument("--out", type=Path, default=repo / "Marketing" / "AppStore")
    build.add_argument("--chrome", default=CHROME)
    build.add_argument("--slot", action="append", choices=slots(),
                       help="render only this App Store slot; repeat for more (default: every slot)")
    copy = commands.add_parser("listing", help="write the listing copy files")
    copy.add_argument("--out", type=Path, default=repo / "Marketing" / "AppStore")
    commands.add_parser("languages", help="print the screenshot languages, English first")
    icons = commands.add_parser("icons", help="render the app icons from Design/Icons")
    icons.add_argument("--chrome", default=CHROME)
    args = parser.parse_args(argv)
    if args.command == "compose":
        compose(args.raw, args.out, args.chrome, repo, args.language, set(args.slot) if args.slot else None)
    elif args.command == "listing":
        write_listings(args.out)
    elif args.command == "icons":
        render_icons(repo, args.chrome)
    else:
        print(" ".join(languages()))


if __name__ == "__main__":
    main(sys.argv[1:])
