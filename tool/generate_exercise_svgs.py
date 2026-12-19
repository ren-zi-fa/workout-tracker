#!/usr/bin/env python3
"""Regenerate exercise SVG assets from the workout.png sprite sheet.

Source:
    assets/images/exercises/workout.png  (864x1152, 3x4 grid of 12 icons,
    each cell ~256x260 px, black line-art on a white card, with a text
    label at the bottom of every cell).

Pipeline per cell:
    1. crop the icon region (strip the bottom text label),
    2. threshold to black-on-white,
    3. trace to vector paths with vtracer,
    4. fit into a 100x100 viewBox (bottom-anchored, or top-anchored for
       "bar" exercises), recolor to #18181B, transparent background,
    5. add the grey floor line (except "bar" exercises).

Requires: pillow, vtracer  (python3 -m pip install --user pillow vtracer)

Usage:
    python3 tool/generate_exercise_svgs.py
"""

import os
import re

from PIL import Image

import vtracer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "assets", "images", "exercises", "workout.png")
OUT_DIR = os.path.join(ROOT, "assets", "images", "exercises")

INK = "#18181B"
FLOOR = "#A1A1AA"
# Binarize fairly high so the anti-aliased edges of the thin line-art are kept
# (128 would strip them, leaving broken 1px lines).
THRESHOLD = 230

# Row-major order (left->right, top->bottom), matching exercise_library.dart.
# (name, cell bbox, anchor, has_movement)
# anchor: "floor" = stands on a floor line; "bar" = hangs from a top bar.
EXERCISES = [
    ("push_up", (34, 34, 288, 292), "floor", True),
    ("pull_up", (304, 34, 559, 292), "floor", True),
    ("squat", (574, 34, 831, 292), "floor", True),
    ("sit_up", (34, 308, 288, 567), "floor", True),
    ("plank", (304, 308, 559, 567), "floor", False),
    ("running", (574, 308, 831, 567), "floor", True),
    ("cycling", (34, 584, 288, 843), "floor", True),
    ("brisk_walking", (304, 584, 559, 843), "floor", True),
    ("lunges", (574, 584, 831, 843), "floor", True),
    ("deadhang", (34, 860, 288, 1118), "bar", False),
    ("bulgarian_squat", (304, 860, 559, 1118), "floor", True),
    ("dips", (574, 860, 831, 1118), "floor", True),
]

# The icon sits above a text label; every label starts >=224px into the cell,
# while every icon ends by 213px, so cropping the top 216px is safe everywhere.
ICON_CROP_HEIGHT = 216

# Each icon is drawn on a white rounded card (~255) with a light-grey
# anti-aliased border, on a ~243 cream background. We first crop inside the
# white card so the border is out of the picture (this also keeps wide poses
# from bridging to the border), then threshold high to keep full line weight.
CARD_THRESHOLD = 250
CARD_INSET = 6


def crop_icon(cell):
    """Crop to the white card interior, just inside its anti-aliased border."""
    card = cell.point(lambda v: 255 if v >= CARD_THRESHOLD else 0)
    bbox = card.getbbox()
    if bbox is None:
        return cell
    wx0, wy0, wx1, wy1 = bbox
    left = min(wx0 + CARD_INSET, cell.width - 1)
    top = min(wy0 + CARD_INSET, cell.height - 1)
    right = max(wx1 - CARD_INSET, 0)
    bottom = cell.height  # card bottom edge sits below the icon (text area)
    return cell.crop((left, top, right, bottom))


def remove_border_components(bw):
    """Set to white any black pixels connected to the top/left/right border.

    After cropping inside the white card, only the rounded corners may still
    carry a little anti-aliased border (top-left / top-right). Flood-filling
    from the top, left and right edges removes those. The bottom edge is left
    alone: it cuts through the card mid-way, and a dynamic pose's feet can
    legitimately reach it.
    """
    w, h = bw.size
    px = bw.load()
    black = 0
    white = 255
    stack = []
    for x in range(w):
        if px[x, 0] == black:
            stack.append((x, 0))
    for y in range(h):
        if px[0, y] == black:
            stack.append((0, y))
        if px[w - 1, y] == black:
            stack.append((w - 1, y))

    seen = set()
    while stack:
        x, y = stack.pop()
        if (x, y) in seen:
            continue
        seen.add((x, y))
        px[x, y] = white
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen:
                if px[nx, ny] == black:
                    stack.append((nx, ny))
    return bw


def build_svg(paths, bbox, anchor):
    """Compose the final 100x100 SVG."""
    min_x, min_y, max_x, max_y = bbox
    bw = max_x - min_x + 1
    bh = max_y - min_y + 1
    if bw <= 0 or bh <= 0:
        raise ValueError("empty content bbox")

    # Fit into a 72x74 box (matches the old icons' figure extent).
    s = min(72.0 / bw, 74.0 / bh)
    tx = 50.0 - s * (min_x + bw / 2.0)
    if anchor == "bar":
        ty = 14.0 - s * min_y
        guide = ""
    else:
        ty = 88.0 - s * max_y
        guide = (
            f'  <line x1="10" y1="90" x2="90" y2="90" '
            f'stroke="{FLOOR}" stroke-width="3" stroke-linecap="round"/>\n'
        )

    d = "\n".join(f'    <path d="{p}"/>' for p in paths)
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">\n'
        + guide
        + f'  <g fill="{INK}" transform="translate({tx:.4f} {ty:.4f}) scale({s:.4f})">\n'
        + d
        + "\n  </g>\n</svg>\n"
    )


def main():
    im = Image.open(SOURCE).convert("L")
    trace_cfg = vtracer.Config.bw()
    trace_cfg.filter_speckle = 4

    for name, (x0, y0, x1, _y1), anchor, has_movement in EXERCISES:
        cell = im.crop((x0, y0, x1, y0 + ICON_CROP_HEIGHT))
        icon = crop_icon(cell)
        bw = icon.point(lambda v: 0 if v < THRESHOLD else 255)
        bw = remove_border_components(bw)

        # vtracer.convert_pixels expects an RGBA8 buffer.
        rgba = Image.merge("RGBA", (bw, bw, bw, Image.new("L", bw.size, 255)))
        svg = trace_cfg.convert_pixels(rgba.tobytes(), rgba.width, rgba.height)
        paths = re.findall(r'<path\s+d="([^"]+)"[^>]*/?>', svg)

        bbox = bw.point(lambda v: 255 if v == 0 else 0).getbbox()
        if bbox is None or not paths:
            print(f"  !! {name}: no content, skipped")
            continue

        out = build_svg(paths, bbox, anchor)

        targets = [f"{name}.svg"]
        if has_movement:
            targets.append(f"{name}_2.svg")
        for t in targets:
            with open(os.path.join(OUT_DIR, t), "w") as f:
                f.write(out)
        print(
            f"  {name:16s} bbox={bbox} paths={len(paths):3d} "
            f"-> {', '.join(targets)}"
        )

    print("\nDone.")


if __name__ == "__main__":
    main()
