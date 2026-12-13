#!/usr/bin/env python3
"""Check the bundled wallpapers: size limit and text contrast.

For every PNG in Backgrounds/, reads the central rectangle (20% of the
width by 50% of the height), mixes each pixel with #0B0B0C at DIM_OPACITY
in encoded sRGB (0 now, because the theme no longer draws a dim layer over
the wallpaper), takes the highest luminance and checks the WCAG contrast ratio against #F4F4F5. Prints
``contrast ok: 9 of 9`` and exits 0 when every wallpaper passes with a
ratio of 4.5 or more. Prints the offending file and exits 1 otherwise.
Also fails when any PNG is over 1 MiB.
"""

import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
BACKGROUNDS = os.path.join(HERE, "..", "Backgrounds")

DIM_COLOR = (0x0B, 0x0B, 0x0C)
DIM_OPACITY = 0.0
FOREGROUND = (0xF4, 0xF4, 0xF5)
MIN_RATIO = 4.5
SIZE_LIMIT = 1048576


def channel_luminance(value):
    channel = value / 255.0
    if channel <= 0.03928:
        return channel / 12.92
    return ((channel + 0.055) / 1.055) ** 2.4


def luminance(red, green, blue):
    return (
        0.2126 * channel_luminance(red)
        + 0.7152 * channel_luminance(green)
        + 0.0722 * channel_luminance(blue)
    )


def ratio(first, second):
    lighter = max(first, second)
    darker = min(first, second)
    return (lighter + 0.05) / (darker + 0.05)


def oversize(paths, limit):
    return [path for path in paths if os.path.getsize(path) > limit]


def mix_with_dim(red, green, blue):
    mixed = []
    for channel, dim in zip((red, green, blue), DIM_COLOR):
        mixed.append(round(dim * DIM_OPACITY + channel * (1 - DIM_OPACITY)))
    return mixed[0], mixed[1], mixed[2]


def image_size(path):
    out = subprocess.run(
        ["magick", "identify", "-format", "%w %h", path],
        capture_output=True,
        text=True,
        check=True,
    )
    width, height = out.stdout.strip().split()
    return int(width), int(height)


def center_pixels(path):
    width, height = image_size(path)
    crop_w = max(1, int(width * 0.2))
    crop_h = max(1, int(height * 0.5))
    offset_x = int(width * 0.4)
    offset_y = int(height * 0.25)
    geometry = f"{crop_w}x{crop_h}+{offset_x}+{offset_y}"
    out = subprocess.run(
        ["magick", path, "-crop", geometry, "+repage", "-depth", "8", "rgb:-"],
        capture_output=True,
        check=True,
    )
    raw = out.stdout
    pixels = []
    for i in range(0, len(raw) - 2, 3):
        pixels.append((raw[i], raw[i + 1], raw[i + 2]))
    return pixels


def worst_ratio(path):
    peak = 0.0
    for red, green, blue in center_pixels(path):
        mixed = mix_with_dim(red, green, blue)
        peak = max(peak, luminance(*mixed))
    return ratio(peak, luminance(*FOREGROUND))


def main():
    pngs = sorted(
        os.path.join(BACKGROUNDS, name)
        for name in os.listdir(BACKGROUNDS)
        if name.endswith(".png")
    )
    big = oversize(pngs, SIZE_LIMIT)
    if big:
        for path in big:
            print(f"oversize: {os.path.basename(path)}")
        return 1
    failed = 0
    for path in pngs:
        value = worst_ratio(path)
        if value < MIN_RATIO:
            print(f"{os.path.basename(path)}: {value:.2f}")
            failed += 1
    if failed:
        return 1
    print(f"contrast ok: {len(pngs)} of {len(pngs)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
