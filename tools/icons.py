"""Shared sprite loading for the build and preview tools.

Sprites live in src/icons/*.lua as `name = [[ rows ]],` entries. Rows may skip
trailing dots; every sprite is normalised here to a centred 16x16 grid.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src"
SIZE = 16

ENTRY = re.compile(r"^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\[\[\n(.*?)\]\]", re.S | re.M)
PAL_ENTRY = re.compile(r'^\s*(\w)\s*=\s*"([0-9A-Fa-f]{6})"', re.M)


def load_palette():
    text = (SRC / "Palette.lua").read_text(encoding="utf-8")
    return {k: v.upper() for k, v in PAL_ENTRY.findall(text)}


def add_outline(rows):
    """Pad by one pixel and draw a K outline on transparent cells that touch a filled cell."""
    width = max(len(r) for r in rows) + 2
    grid = [list("." * width)]
    grid += [list("." + r.ljust(width - 2, ".") + ".") for r in rows]
    grid.append(list("." * width))
    out = [row[:] for row in grid]
    for y in range(len(grid)):
        for x in range(width):
            if grid[y][x] != ".":
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= ny < len(grid) and 0 <= nx < width and grid[ny][nx] not in ".K":
                    out[y][x] = "K"
                    break
    return ["".join(r) for r in out]


def normalise(name, body, palette, problems):
    rows = [r.strip() for r in body.split("\n")]
    rows = [r for r in rows if r]
    if rows and rows[0] == "outline":
        rows = add_outline([r.replace("_", ".") for r in rows[1:]])
    rows = [r.replace("_", ".") for r in rows]
    for r in rows:
        for ch in r:
            if ch != "." and ch not in palette:
                problems.append(f"{name}: unknown colour '{ch}'")
    width = max((len(r) for r in rows), default=0)
    rows = [r.ljust(width, ".") for r in rows]
    # trim fully transparent borders, then centre in a 16x16 canvas
    while rows and set(rows[0]) == {"."}:
        rows.pop(0)
    while rows and set(rows[-1]) == {"."}:
        rows.pop()
    if not rows:
        problems.append(f"{name}: empty")
        return ["." * SIZE] * SIZE
    left = min(len(r) - len(r.lstrip(".")) for r in rows)
    right = max(len(r.rstrip(".")) for r in rows)
    rows = [r[left:right] for r in rows]
    h, w = len(rows), right - left
    if w > SIZE or h > SIZE:
        problems.append(f"{name}: {w}x{h} is larger than {SIZE}x{SIZE}")
        rows = [r[:SIZE] for r in rows[:SIZE]]
        h, w = len(rows), min(w, SIZE)
    top = (SIZE - h) // 2
    lpad = (SIZE - w) // 2
    out = ["." * SIZE] * top
    out += ["." * lpad + r + "." * (SIZE - lpad - w) for r in rows]
    out += ["." * SIZE] * (SIZE - len(out))
    return out


def load_sprites():
    palette = load_palette()
    sprites, problems, seen = {}, [], {}
    for path in sorted((SRC / "icons").glob("*.lua")):
        text = path.read_text(encoding="utf-8")
        for name, body in ENTRY.findall(text):
            if name in seen:
                problems.append(f"{name}: defined in {seen[name]} and {path.name}")
            seen[name] = path.name
            sprites[name] = normalise(name, body, palette, problems)
    SOURCE.clear()
    SOURCE.update(seen)
    return palette, sprites, problems


SOURCE = {}  # sprite name -> file it came from


if __name__ == "__main__":
    pal, spr, probs = load_sprites()
    print(f"{len(spr)} sprites, {len(pal)} colours")
    for p in probs:
        print("  !", p)
    sys.exit(1 if probs else 0)
