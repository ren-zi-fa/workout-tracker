#!/usr/bin/env python3
"""Regenerate all platform launcher icons from a single source image.

Usage:
    python3 tool/generate_launcher_icons.py

Source: assets/images/icon/Logo-App.webp (1024x1024).
Outputs are written to the standard Flutter launcher-icon locations for
Android, iOS, web, Windows, and macOS.
"""

import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "assets", "images", "icon", "Logo-App.webp")

# (relative path, width, height)
TARGETS = [
    # Android legacy launcher icons (mipmap densities)
    ("android/app/src/main/res/mipmap-mdpi/ic_launcher.png", 48, 48),
    ("android/app/src/main/res/mipmap-hdpi/ic_launcher.png", 72, 72),
    ("android/app/src/main/res/mipmap-xhdpi/ic_launcher.png", 96, 96),
    ("android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png", 144, 144),
    ("android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png", 192, 192),
    # iOS AppIcon set
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png", 20, 20),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@2x.png", 40, 40),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@3x.png", 60, 60),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@1x.png", 29, 29),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@2x.png", 58, 58),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@3x.png", 87, 87),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@1x.png", 40, 40),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png", 80, 80),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@3x.png", 120, 120),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@2x.png", 120, 120),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png", 180, 180),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@1x.png", 76, 76),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@2x.png", 152, 152),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png", 167, 167),
    ("ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png", 1024, 1024),
    # Web
    ("web/icons/Icon-192.png", 192, 192),
    ("web/icons/Icon-512.png", 512, 512),
    ("web/icons/Icon-maskable-192.png", 192, 192),
    ("web/icons/Icon-maskable-512.png", 512, 512),
    ("web/favicon.png", 32, 32),
    # macOS AppIcon set
    ("macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16.png", 16, 16),
    ("macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_32.png", 32, 32),
    ("macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_64.png", 64, 64),
    ("macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png", 128, 128),
    ("macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_256.png", 256, 256),
    ("macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_512.png", 512, 512),
    ("macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png", 1024, 1024),
]

WINDOWS_ICO = "windows/runner/resources/app_icon.ico"
ICO_SIZES = [16, 24, 32, 48, 64, 128, 256]


def main():
    source = Image.open(SOURCE).convert("RGB")
    if source.size != (1024, 1024):
        source = source.resize((1024, 1024), Image.LANCZOS)

    for rel, w, h in TARGETS:
        out = os.path.join(ROOT, rel)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        resized = source.resize((w, h), Image.LANCZOS)
        resized.save(out, "PNG")
        print(f"  {rel}  ({w}x{h})")

    # Windows multi-resolution .ico (Pillow >=12 needs the full-size image as
    # the base so smaller sizes are not skipped, with resized frames appended).
    ico_path = os.path.join(ROOT, WINDOWS_ICO)
    frames = [source.resize((s, s), Image.LANCZOS) for s in ICO_SIZES]
    source.save(
        ico_path,
        format="ICO",
        sizes=[(s, s) for s in ICO_SIZES],
        append_images=frames,
    )
    print(f"  {WINDOWS_ICO}  {ICO_SIZES}")

    print("\nDone.")


if __name__ == "__main__":
    main()
