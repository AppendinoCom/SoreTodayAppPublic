"""Renders every brand raster and the launch animation's shapes from mark.svg.

mark.svg (next to this script) is the one source of the Sore Today mark: two
paths, `flame` and `kettlebell`, in absolute M/L/C/Z commands. This script
writes the app icons (iOS light, dark and tinted; Android light, dark and
themed), assets/brand/mark.png and
lib/features/launch/brand_mark_shapes.dart.

Needs Python 3 with Pillow and NumPy:

    python3 -m venv /tmp/brand && /tmp/brand/bin/pip install pillow numpy
    /tmp/brand/bin/python app/tool/brand/render_brand.py
"""

import json
import re
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

APP = Path(__file__).resolve().parents[2]
SVG = Path(__file__).with_name("mark.svg")
WHITE = (255, 255, 255)
TEAL = (0x3B, 0x8C, 0x8C)  # AppPalette.light.ac.
TEAL_DARK = (0x5B, 0xB5, 0xB5)  # AppPalette.dark.ac.
PAGE_DARK = (0x12, 0x13, 0x15)  # AppPalette.dark.bg.
ICON_HEIGHT = 0.637  # The mark's height as a share of a full icon.
FOREGROUND_HEIGHT = 0.523  # Inside Android's adaptive-icon safe zone.
SUPERSAMPLE = 4


def read_mark():
    svg = SVG.read_text()
    w, h = (float(v) for v in re.search(r'viewBox="0 0 ([\d.]+) ([\d.]+)"', svg).groups())
    paths = dict(re.findall(r'<path id="(\w+)"[^>]* d="([^"]+)"', svg))
    return w, h, paths


def contours(d):
    """Splits path data into closed contours of points, curves flattened."""
    tokens = re.findall(r"[MLCZ]|-?[\d.]+", d)
    result, points, i, cur = [], [], 0, (0.0, 0.0)
    while i < len(tokens):
        cmd = tokens[i]
        i += 1
        if cmd == "Z":
            result.append(points)
            points = []
            continue
        n = 6 if cmd == "C" else 2
        v = [float(t) for t in tokens[i : i + n]]
        i += n
        if cmd == "C":
            p1, p2, p3 = v[0:2], v[2:4], v[4:6]
            for k in range(1, 17):
                t = k / 16
                m = 1 - t
                points.append(tuple(
                    m**3 * cur[j] + 3 * m * m * t * p1[j] + 3 * m * t * t * p2[j] + t**3 * p3[j]
                    for j in range(2)
                ))
            cur = tuple(p3)
        else:
            cur = (v[0], v[1])
            points.append(cur)
    return result


def render(size, height_share, fill, background=None):
    w, h, paths = read_mark()
    big = size * SUPERSAMPLE
    scale = big * height_share / h
    ox, oy = (big - w * scale) / 2, (big - h * scale) / 2
    mask = np.zeros((big, big), dtype=bool)
    for d in paths.values():
        for contour in contours(d):
            layer = Image.new("1", (big, big), 0)
            ImageDraw.Draw(layer).polygon([(ox + x * scale, oy + y * scale) for x, y in contour], fill=1)
            mask ^= np.asarray(layer)  # Even-odd: the handle and the gap stay open.
    alpha = Image.fromarray(mask.astype(np.uint8) * 255).resize((size, size), Image.LANCZOS)
    if background is None:
        image = Image.new("RGBA", (size, size), fill + (0,))
        image.putalpha(alpha)
        return image
    image = Image.new("RGB", (size, size), background)
    image.paste(Image.new("RGB", (size, size), fill), (0, 0), alpha)
    return image


def ios_icons():
    """One 1024 icon per look; Xcode makes the smaller sizes. Dark and tinted
    leave the background clear, as Apple asks: the system draws its own."""
    folder = APP / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for old in folder.glob("*.png"):
        old.unlink()
    looks = {
        None: ("Icon-App-1024x1024@1x.png", render(1024, ICON_HEIGHT, TEAL, WHITE)),
        "dark": ("Icon-App-Dark-1024x1024@1x.png", render(1024, ICON_HEIGHT, TEAL_DARK)),
        "tinted": ("Icon-App-Tinted-1024x1024@1x.png", render(1024, ICON_HEIGHT, WHITE)),
    }
    images = []
    for look, (name, image) in looks.items():
        image.save(folder / name)
        entry = {"filename": name, "idiom": "universal", "platform": "ios", "size": "1024x1024"}
        if look:
            entry = {"appearances": [{"appearance": "luminosity", "value": look}], **entry}
        images.append(entry)
    contents = {"images": images, "info": {"author": "xcode", "version": 1}}
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def android_icons():
    res = APP / "android/app/src/main/res"
    for density, factor in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
        folder = res / f"mipmap-{density}"
        render(round(48 * factor), ICON_HEIGHT, TEAL, WHITE).save(folder / "ic_launcher.png")
        layer = round(108 * factor)
        render(layer, FOREGROUND_HEIGHT, TEAL).save(folder / "ic_launcher_foreground.png")
        render(layer, FOREGROUND_HEIGHT, WHITE).save(folder / "ic_launcher_monochrome.png")
        # Dark mode: the lighter green on the dark page (values-night colours).
        night = res / f"mipmap-night-{density}"
        night.mkdir(exist_ok=True)
        render(round(48 * factor), ICON_HEIGHT, TEAL_DARK, PAGE_DARK).save(night / "ic_launcher.png")
        render(layer, FOREGROUND_HEIGHT, TEAL_DARK).save(night / "ic_launcher_foreground.png")


def dart_shapes():
    w, h, paths = read_mark()
    def literal(d):
        chunks = re.findall(r".{1,70}(?=[A-Z]|$)", d)  # Break before a command.
        return "\n".join(f"    '{c}'" for c in chunks)

    body = "\n".join(
        f"const {name}PathData =\n{literal(d)};\n" for name, d in sorted(paths.items())
    )
    (APP / "lib/features/launch/brand_mark_shapes.dart").write_text(
        "// GENERATED by app/tool/brand/render_brand.py from mark.svg. Do not edit.\n"
        "// The Sore Today mark in its own units: absolute M/L/C/Z path data.\n\n"
        f"const brandMarkWidth = {w:g};\nconst brandMarkHeight = {h:g};\n\n{body}"
    )


if __name__ == "__main__":
    render(512, ICON_HEIGHT, TEAL).save(APP / "assets/brand/mark.png")
    ios_icons()
    android_icons()
    dart_shapes()
