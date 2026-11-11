"""Puts a caption above each raw simulator screenshot. Usage: frame.py <raw dir> <out dir>"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

CAPTIONS = {
    "01-level": "Pick how strict\nyou want to be",
    "02-step": "Every step shows\nthe Settings path",
    "03-home": "Keep track of\nwhat you've done",
    "04-guide": "A guide for\ncrossing a border",
    "05-private": "Nothing leaves\nyour phone",
}
W, H = 1320, 2868          # iPhone 6.9"
INDIGO = (0x2E, 0x4B, 0xA8)  # Vault Indigo, Deadbolt/Design/Theme.swift
SHOT_W, TOP = 1080, 490

raw, out = Path(sys.argv[1]), Path(sys.argv[2])
font = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", 104)
font.set_variation_by_axes([800 if a["name"] == b"Weight" else a["default"] for a in font.get_variation_axes()])

for name, caption in CAPTIONS.items():
    shot = Image.open(raw / f"{name}.png").convert("RGB")
    assert shot.size == (W, H), f"{name}: {shot.size}, expected an iPhone 17 Pro Max screenshot"
    shot = shot.resize((SHOT_W, round(H * SHOT_W / W)), Image.LANCZOS)
    canvas = Image.new("RGB", (W, H), INDIGO)   # RGB: App Store Connect rejects an alpha channel
    draw = ImageDraw.Draw(canvas)
    draw.multiline_text((W / 2, TOP / 2 + 10), caption, font=font, fill="white", anchor="mm", align="center", spacing=20)
    mask = Image.new("L", shot.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, shot.width, shot.height), radius=90, fill=255)
    canvas.paste(shot, ((W - SHOT_W) // 2, TOP), mask)
    assert TOP + shot.height <= H, "screenshot runs off the canvas"
    canvas.save(out / f"{name}.png")
    print(out / f"{name}.png")
