"""Bundle src/lib/*.lua and the sprite set into dist/Tessera.lua, then syntax-check it with luac5.1.

usage: python tools/build.py [--no-check]
"""
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys

from icons import ROOT, load_sprites
from rects import check, encode as rect_encode, min_cover

PARTS = ["core.lua", "window.lua", "elements.lua", "extras.lua"]
OUT = ROOT / "dist" / "Tessera.lua"


def find_luac():
    """Lua 5.1 luac: $LUAC, then luac5.1 on PATH, then any Desktop project with tools/lua51/luac5.1.exe."""
    if os.environ.get("LUAC"):
        return pathlib.Path(os.environ["LUAC"])
    found = shutil.which("luac5.1")
    if found:
        return pathlib.Path(found)
    for desktop in (pathlib.Path.home() / "OneDrive" / "Desktop", pathlib.Path.home() / "Desktop"):
        for exe in sorted(desktop.glob("*/tools/lua51/luac5.1.exe")):
            return exe
    return None


def main():
    palette, sprites, problems = load_sprites()
    if problems:
        for p in problems:
            print("!", p)
        sys.exit(1)

    # covers are slow to solve, so they are cached by sprite content between builds
    cache_path = ROOT / "tools" / ".rects_cache.json"
    cache = json.loads(cache_path.read_text()) if cache_path.exists() else {}
    fresh = {}

    def encode(rows):
        flat = "".join(rows)
        if set(flat) <= {".", "W"}:
            # single colour: the fewest rectangles that paint it, as "@xywh..."
            key = flat
            if key not in cache:
                cover = min_cover(rows)
                if not check(rows, cover):
                    print("! bad rectangle cover")
                    sys.exit(1)
                cache[key] = rect_encode(cover)
            fresh[key] = cache[key]
            return cache[key]
        return flat

    sprite_lines = "".join(f'\n\t{name} = "{encode(rows)}",' for name, rows in sorted(sprites.items()))
    cache_path.write_text(json.dumps(fresh, sort_keys=True))
    frames = sum(len(v) // 4 for v in fresh.values())
    palette_lines = "".join(f'\n\t{k} = "{v}",' for k, v in palette.items())

    # every word alias must point at a sprite that exists
    core = (ROOT / "src" / "lib" / "core.lua").read_text(encoding="utf-8")
    block = core[core.index("Icons.Aliases = {"):core.index("function Icons.Exists")]
    aliases = dict(re.findall(r'([a-z_]+)\s*=\s*"([a-z_]+)"', block))
    dangling = sorted({f"{k} -> {v}" for k, v in aliases.items() if v not in sprites})
    if dangling:
        print("! aliases pointing at missing sprites:", ", ".join(dangling))
        sys.exit(1)

    chunks = []
    for part in PARTS:
        path = ROOT / "src" / "lib" / part
        if path.exists():
            chunks.append(f"-- {part}\n" + path.read_text(encoding="utf-8").rstrip() + "\n")
    source = "\n".join(chunks)
    source = source.replace("{--@@SPRITES@@\n}", "{" + sprite_lines + "\n}")
    source = source.replace("{--@@PALETTE@@\n}", "{" + palette_lines + "\n}")
    if "@@SPRITES@@" in source or "@@PALETTE@@" in source:
        print("! sprite markers were not replaced")
        sys.exit(1)

    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(source, encoding="utf-8", newline="\n")
    print(f"wrote {OUT.relative_to(ROOT)}: {len(sprites)} sprites ({frames} frames in all), {len(aliases)} word aliases, {source.count(chr(10))} lines, {len(source) // 1024} KB")

    if "--no-check" not in sys.argv:
        luac = find_luac()
        if not luac or not luac.exists():
            print("! luac5.1 not found: put it on PATH or set LUAC (or pass --no-check)")
            sys.exit(1)
        result = subprocess.run([str(luac), "-p", str(OUT)], capture_output=True, text=True)
        if result.returncode != 0:
            print("! luac5.1:", (result.stderr or result.stdout).strip())
            sys.exit(1)
        print("luac5.1 -p: ok (Lua 5.1 syntax)")


if __name__ == "__main__":
    main()
