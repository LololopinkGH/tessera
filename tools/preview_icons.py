"""Render sprites to a PNG sheet: each sprite at 1x (true UI size) and at 3x, tinted on the UI background.

usage: python tools/preview_icons.py [out.png] [file-or-name-filter]
"""
import sys
from PIL import Image, ImageDraw

from icons import load_sprites, SIZE, SOURCE

BIG = 3
CELL_W, CELL_H = 16 + 8 + SIZE * BIG + 16, SIZE * BIG + 20
COLS = 8
BG = (20, 20, 23)
TINT = (220, 220, 228)
LABEL = (120, 120, 130)


def hex_rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "icons_preview.png"
    filt = sys.argv[2] if len(sys.argv) > 2 else None
    pal, sprites, problems = load_sprites()
    for p in problems:
        print("!", p)
    names = [n for n in sorted(sprites) if not filt or filt in n or SOURCE.get(n, "").startswith(filt)]
    rows = (len(names) + COLS - 1) // COLS
    img = Image.new("RGB", (COLS * CELL_W + 8, rows * CELL_H + 8), BG)
    d = ImageDraw.Draw(img)
    for i, name in enumerate(names):
        cx = 8 + (i % COLS) * CELL_W
        cy = 8 + (i // COLS) * CELL_H
        for y, row in enumerate(sprites[name]):
            for x, ch in enumerate(row):
                if ch == ".":
                    continue
                rgb = TINT if ch == "W" else hex_rgb(pal[ch])
                d.point((cx + x, cy + 16 + y), fill=rgb)
                bx = cx + 24 + x * BIG
                by = cy + y * BIG
                d.rectangle([bx, by, bx + BIG - 1, by + BIG - 1], fill=rgb)
        d.text((cx, cy + SIZE * BIG + 4), name, fill=LABEL)
    img = img.resize((img.width * 2, img.height * 2), Image.NEAREST)
    img.save(out)
    print(f"wrote {out} ({len(names)} sprites)")


if __name__ == "__main__":
    main()
