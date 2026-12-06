"""Generate the round, geometric sprites (balls, faces, status circles, planet...) from math,
so circles stay symmetric. Writes src/icons/generated.lua.

usage: python tools/gen_icons.py
"""
import math

from icons import ROOT

OUT = ROOT / "src" / "icons" / "generated.lua"


class Grid:
    def __init__(self, n):
        self.n = n
        self.c = (n - 1) / 2
        self.px = [[False] * n for _ in range(n)]

    def cells(self):
        for y in range(self.n):
            for x in range(self.n):
                yield x, y

    def dist(self, x, y, cx=None, cy=None):
        cx = self.c if cx is None else cx
        cy = self.c if cy is None else cy
        return math.hypot(x - cx, y - cy)

    def disc(self, r, cx=None, cy=None, ink=True):
        for x, y in self.cells():
            if self.dist(x, y, cx, cy) <= r:
                self.px[y][x] = ink
        return self

    def ring(self, r0, r1, cx=None, cy=None, ink=True, where=None):
        for x, y in self.cells():
            d = self.dist(x, y, cx, cy)
            if r0 <= d <= r1 and (where is None or where(x, y)):
                self.px[y][x] = ink
        return self

    def put(self, x, y, ink):
        if 0 <= x < self.n and 0 <= y < self.n:
            self.px[y][x] = ink

    def stamp(self, art, ox, oy, ink):
        """Overlay a small pattern: X marks the cells to set to `ink`."""
        for dy, row in enumerate(art.strip("\n").split("\n")):
            for dx, ch in enumerate(row):
                if ch == "X":
                    self.put(ox + dx, oy + dy, ink)
        return self

    def line(self, x0, y0, x1, y1, ink, inside=None):
        steps = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 1
        for i in range(steps + 1):
            t = i / steps
            x = round(x0 + (x1 - x0) * t)
            y = round(y0 + (y1 - y0) * t)
            if inside is None or inside(x, y):
                self.put(x, y, ink)
        return self

    def rows(self):
        out = ["".join("W" if v else "." for v in row) for row in self.px]
        while out and "W" not in out[0]:
            out.pop(0)
        while out and "W" not in out[-1]:
            out.pop()
        return [r.rstrip(".") or "." for r in out]


def circle13():
    return Grid(13).disc(6.4)


def ball():
    g = circle13()
    g.ring(4.0, 4.9, where=lambda x, y: x < 5 and y < 5, ink=False)
    return g


def soccer():
    g = circle13()
    g.ring(2.5, 3.3, ink=False)
    for k in range(5):
        a = -math.pi / 2 + k * 2 * math.pi / 5
        g.line(6 + 3.4 * math.cos(a), 6 + 3.4 * math.sin(a), 6 + 6.5 * math.cos(a), 6 + 6.5 * math.sin(a), False)
    return g


def basketball():
    g = circle13()
    for x, y in g.cells():
        if g.px[y][x] and (x == 6 or y == 6):
            g.px[y][x] = False
    g.ring(6.2, 6.9, cx=-3.2, cy=6, ink=False)
    g.ring(6.2, 6.9, cx=15.2, cy=6, ink=False)
    return g


def baseball():
    g = circle13()
    g.ring(5.6, 6.3, cx=-2.6, cy=6, ink=False)
    g.ring(5.6, 6.3, cx=14.6, cy=6, ink=False)
    for y in (3, 6, 9):
        g.put(4, y, False)
        g.put(8, y, False)
    return g


def tennis():
    g = circle13()
    g.ring(8.6, 9.4, cx=-3.5, cy=-3.5, ink=False)
    g.ring(8.6, 9.4, cx=15.5, cy=15.5, ink=False)
    return g


def volleyball():
    # three seams that each pass through the centre and curve out to the rim
    g = circle13()
    for k in range(3):
        a = math.radians(90 + k * 120)
        cx, cy = 6 + 7 * math.cos(a), 6 + 7 * math.sin(a)
        g.ring(6.6, 7.4, cx=cx, cy=cy, ink=False,
               where=lambda x, y, a=a: math.cos(a + math.pi / 2) * (x - 6) + math.sin(a + math.pi / 2) * (y - 6) >= -0.5)
    return g


def bowling():
    g = circle13()
    g.stamp("""
XX.XX
XX.XX
.....
..XX.
..XX.
""", 4, 2, False)
    return g


def eightball():
    g = circle13()
    g.disc(3.4, cy=5, ink=False)
    g.stamp("""
.X.
X.X
.X.
X.X
.X.
""", 5, 3, True)
    return g


def beachball():
    g = circle13()
    for k in range(3):
        a = k * math.pi / 3
        g.line(6 - 7 * math.cos(a), 6 - 7 * math.sin(a), 6 + 7 * math.cos(a), 6 + 7 * math.sin(a), False)
    g.disc(1.0, ink=True)
    return g


def golf():
    g = Grid(13)
    g.disc(4.6, cy=4.6)
    for x, y in [(4, 2), (7, 2), (3, 4), (6, 4), (9, 4), (4, 6), (7, 6)]:
        g.put(x, y, False)
    g.stamp("""
XXXXXXX
..XXX..
...X...
...X...
...X...
""", 3, 9, True)
    return g


def planet():
    g = Grid(15)
    g.disc(4.3)
    tilt = math.radians(-25)
    a, b = 7.4, 2.6
    for x, y in g.cells():
        u = (x - 7) * math.cos(tilt) + (y - 7) * math.sin(tilt)
        v = -(x - 7) * math.sin(tilt) + (y - 7) * math.cos(tilt)
        val = math.hypot(u / a, v / b)
        inside = g.dist(x, y) <= 4.3
        if 0.84 <= val <= 1.06 and (v > 0 or not inside):
            g.px[y][x] = True
        elif (0.62 <= val < 0.84 or 1.06 < val <= 1.28) and v > 0 and inside:
            g.px[y][x] = False
    return g


def globe():
    # solid disc; inside a 2px rim, an equator and one elliptical meridian are cut out
    g = circle13()
    for x, y in g.cells():
        if g.dist(x, y) >= 4.8:
            continue
        if y == 6:
            g.px[y][x] = False
        e = math.hypot((x - 6) / 2.4, (y - 6) / 4.8)
        if 0.72 <= e <= 1.12:
            g.px[y][x] = False
    return g


def compass():
    # 2px ring; diamond needle on the diagonal, north half solid, south half hollow
    g = Grid(14)
    g.ring(4.9, 6.9)
    rot = math.radians(45)
    for x, y in g.cells():
        u = (x - 6.5) * math.cos(rot) + (y - 6.5) * math.sin(rot)
        v = -(x - 6.5) * math.sin(rot) + (y - 6.5) * math.cos(rot)
        val = abs(v) / 4.6 + abs(u) / 2.5
        if val <= 1 and (v < 0 or val > 0.55):
            g.px[y][x] = True
    return g


def radiation():
    g = Grid(15)
    g.disc(1.3)
    for x, y in g.cells():
        d = g.dist(x, y)
        if 2.6 <= d <= 7.2:
            a = math.degrees(math.atan2(y - 7, x - 7)) % 360
            for centre in (90, 210, 330):
                if abs((a - centre + 180) % 360 - 180) <= 30:
                    g.px[y][x] = True
    return g


def cookie():
    g = circle13()
    g.disc(3.2, cx=11.5, cy=1.5, ink=False)
    for x, y in [(3, 3), (4, 3), (7, 5), (3, 7), (4, 7), (8, 9), (9, 9), (5, 10)]:
        g.put(x, y, False)
    return g


def donut():
    g = circle13()
    g.disc(2.2, ink=False)
    for x, y in [(3, 2), (8, 2), (2, 7), (10, 6), (5, 10), (9, 9)]:
        g.put(x, y, False)
    return g


def face(mouth):
    g = circle13()
    g.stamp("""
XX..XX
XX..XX
""", 3, 3, False)
    if mouth == "smile":
        g.ring(3.4, 4.1, cx=6, cy=5.2, ink=False, where=lambda x, y: y >= 7)
    else:
        g.ring(3.4, 4.1, cx=6, cy=12.4, ink=False, where=lambda x, y: y <= 10)
    return g


def status(glyph):
    g = Grid(14).disc(6.9)
    g.stamp(glyph, 0, 0, False)
    return g


INFO = """
..............
......XX......
......XX......
..............
.....XXX......
......XX......
......XX......
......XX......
......XX......
.....XXXX.....
"""

QUESTION = """
..............
.....XXXX.....
....XX..XX....
........XX....
.......XX.....
......XX......
......XX......
..............
......XX......
......XX......
"""

SUCCESS = """
..............
..............
..............
..........XX..
.........XX...
........XX....
..XX...XX.....
...XX.XX......
....XXX.......
.....X........
"""

ERROR = """
..............
..............
...XX....XX...
....XX..XX....
.....XXXX.....
......XX......
.....XXXX.....
....XX..XX....
...XX....XX...
"""


def moon():
    g = Grid(14).disc(6.6)
    g.disc(5.3, cx=9.3, cy=3.7, ink=False)
    return g


def sun():
    # round core with eight 2x2 rays
    g = Grid(14)
    g.disc(3.2)
    for x0, y0 in [(6, 0), (6, 12), (0, 6), (12, 6), (2, 2), (10, 2), (2, 10), (10, 10)]:
        g.stamp("XX\nXX", x0, y0, True)
    return g


def slash(g, last=13):
    """A 2px diagonal (top-left to bottom-right) with a 1px gap on each side.
    Slivers the gap leaves behind (pixels with at most one orthogonal neighbour) are removed."""
    for x, y in g.cells():
        k = x - y
        if k in (-1, 2):
            g.px[y][x] = False
        elif k in (0, 1) and y <= last:
            g.px[y][x] = True
    changed = True
    while changed:
        changed = False
        for x, y in g.cells():
            if g.px[y][x] and x - y not in (0, 1):
                n = sum(1 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                        if 0 <= x + dx < g.n and 0 <= y + dy < g.n and g.px[y + dy][x + dx])
                if n <= 1:
                    g.px[y][x] = False
                    changed = True


def eye(off=False):
    g = Grid(15)
    for x, y in g.cells():
        if g.dist(x, y, 7, 11.1) <= 8.6 and g.dist(x, y, 7, 2.9) <= 8.6:
            g.px[y][x] = True
    g.ring(1.9, 2.9, ink=False)
    if off:
        slash(g)
    return g


def gear():
    g = Grid(15)
    g.disc(4.9)
    for x, y in g.cells():
        d = g.dist(x, y)
        if 4.9 < d <= 7.1:
            a = math.degrees(math.atan2(y - 7, x - 7)) % 45
            if min(a, 45 - a) <= 11:
                g.px[y][x] = True
    g.disc(2.0, ink=False)
    return g


def radar():
    # 2px ring, a quarter sweep, the centre and one blip
    g = Grid(14)
    g.ring(5.0, 6.9)
    for x, y in g.cells():
        d = g.dist(x, y)
        a = math.degrees(math.atan2(y - 6.5, x - 6.5))
        if d <= 3.9 and -90 <= a <= 0:
            g.px[y][x] = True
    g.stamp("XX\nXX", 6, 6, True)
    g.stamp("XX\nXX", 3, 8, True)
    return g


def share():
    g = Grid(14)
    nodes = [(11, 2), (2, 6.5), (11, 11)]
    for (x0, y0) in nodes[1:2]:
        for (x1, y1) in (nodes[0], nodes[2]):
            g.line(x0, y0, x1, y1, True)
            g.line(x0, y0 + 1, x1, y1 + 1, True)
    for cx, cy in nodes:
        g.disc(2.2, cx=cx, cy=cy)
    return g


# same shape as `bell` in src/icons/social.lua
BELL = """
......XX......
....XXXXXX....
...XXXXXXXX...
..XXXXXXXXXX..
..XXXXXXXXXX..
..XXXXXXXXXX..
..XXXXXXXXXX..
.XXXXXXXXXXXX.
XXXXXXXXXXXXXX
XXXXXXXXXXXXXX
..............
.....XXXX.....
......XX......
"""


def belloff():
    g = Grid(14)
    g.stamp(BELL, 0, 1, True)
    slash(g, last=12)
    return g


ICONS = {
    "gear": gear, "radar": radar, "share": share, "belloff": belloff,
    "ball": ball, "soccer": soccer, "basketball": basketball, "baseball": baseball,
    "tennis": tennis, "volleyball": volleyball, "bowling": bowling, "eightball": eightball,
    "beachball": beachball, "golf": golf, "globe": globe, "compass": compass,
    "radiation": radiation, "cookie": cookie, "donut": donut,
    "smile": lambda: face("smile"), "sad": lambda: face("sad"),
    "info": lambda: status(INFO), "question": lambda: status(QUESTION),
    "success": lambda: status(SUCCESS), "error": lambda: status(ERROR),
    "moon": moon, "sun": sun, "eye": eye, "eyeoff": lambda: eye(True),
}


def main():
    parts = ["-- Generated by tools/gen_icons.py. Edit the generator, not this file.\nreturn {\n"]
    for name, make in ICONS.items():
        rows = make().rows()
        parts.append(f"{name} = [[\n" + "\n".join(rows) + "\n]],\n\n")
    OUT.write_text("".join(parts).rstrip() + "\n}\n", encoding="utf-8", newline="\n")
    print(f"wrote {OUT.relative_to(ROOT)} ({len(ICONS)} sprites)")


if __name__ == "__main__":
    main()
