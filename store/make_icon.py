#!/usr/bin/env python3
"""Draws the DeadBolt app icon (white shield with a keyhole on Vault Indigo). Needs Pillow.
Usage: python3 store/make_icon.py   (writes Deadbolt/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png)"""
from pathlib import Path
from PIL import Image, ImageDraw

S = 4096  # draw at 4x, scale down for smooth edges
TOP, BOTTOM, WHITE = (0x3A, 0x5B, 0xC4), (0x24, 0x3C, 0x8A), (255, 255, 255)

img = Image.new("RGB", (S, S))
d = ImageDraw.Draw(img)
for y in range(S):  # vertical gradient around the brand indigo #2E4BA8
    t = y / (S - 1)
    d.line([(0, y), (S, y)], fill=tuple(round(a + (b - a) * t) for a, b in zip(TOP, BOTTOM)))

def shield(cx, top, w, h):
    """Flat-topped shield: straight sides for the upper 38%, then curves to a point."""
    pts, half, straight = [], w / 2, top + h * 0.38
    pts += [(cx - half, top), (cx + half, top), (cx + half, straight)]
    n = 60
    for i in range(1, n + 1):  # right curve down to the tip
        t = i / n
        pts.append((cx + half * (1 - t ** 1.8), straight + (top + h - straight) * t))
    for i in range(n - 1, -1, -1):  # left curve back up
        t = i / n
        pts.append((cx - half * (1 - t ** 1.8), straight + (top + h - straight) * t))
    return pts

mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).polygon(shield(S / 2, S * 0.20, S * 0.50, S * 0.62), fill=255)
# round the top corners of the shield by intersecting with a rounded rectangle
rr = Image.new("L", (S, S), 0)
ImageDraw.Draw(rr).rounded_rectangle([S * 0.25, S * 0.20, S * 0.75, S * 0.95], radius=S * 0.06, fill=255)
mask = Image.composite(mask, Image.new("L", (S, S), 0), rr)
img.paste(WHITE, (0, 0), mask)

d = ImageDraw.Draw(img)
key = (0x2E, 0x4B, 0xA8)
cx, cy, r = S / 2, S * 0.43, S * 0.072  # keyhole: circle with a tapered slot under it
d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=key)
d.polygon([(cx - r * 0.48, cy), (cx + r * 0.48, cy), (cx + r * 0.78, cy + r * 2.9), (cx - r * 0.78, cy + r * 2.9)], fill=key)

out = Path(__file__).resolve().parent.parent / "Deadbolt/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
img.resize((1024, 1024), Image.LANCZOS).save(out)
print(out)
