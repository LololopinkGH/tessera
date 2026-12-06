"""Cover a one-colour sprite with as few rectangles as possible.

Each rectangle becomes one Frame at runtime, so fewer rectangles means fewer instances.
Rectangles may overlap (they are opaque and the same colour). With scipy the cover is
solved exactly as a small integer program; without it, a greedy cover is used.
"""


def _ink(rows):
    h, w = len(rows), len(rows[0])
    return [[rows[y][x] != "." for x in range(w)] for y in range(h)], w, h


def maximal_rects(rows):
    """Every all-ink rectangle that cannot grow in any direction, as (x, y, w, h)."""
    ink, w, h = _ink(rows)
    # prefix sums of ink cells for O(1) "is this rectangle all ink" checks
    ps = [[0] * (w + 1) for _ in range(h + 1)]
    for y in range(h):
        for x in range(w):
            ps[y + 1][x + 1] = ps[y][x + 1] + ps[y + 1][x] - ps[y][x] + (1 if ink[y][x] else 0)

    def full(x0, y0, x1, y1):
        if x0 < 0 or y0 < 0 or x1 > w or y1 > h:
            return False
        area = (x1 - x0) * (y1 - y0)
        return ps[y1][x1] - ps[y0][x1] - ps[y1][x0] + ps[y0][x0] == area

    out = []
    for y0 in range(h):
        for x0 in range(w):
            if not ink[y0][x0]:
                continue
            for y1 in range(y0 + 1, h + 1):
                if not full(x0, y0, x0 + 1, y1):
                    break
                for x1 in range(x0 + 1, w + 1):
                    if not full(x0, y0, x1, y1):
                        break
                    if (full(x0 - 1, y0, x1, y1) or full(x0, y0 - 1, x1, y1)
                            or full(x0, y0, x1 + 1, y1) or full(x0, y0, x1, y1 + 1)):
                        continue
                    out.append((x0, y0, x1 - x0, y1 - y0))
    return out


def greedy_cover(rows):
    """Scanline greedy: from each uncovered ink cell, take the maximal rectangle covering most new cells."""
    ink, w, h = _ink(rows)
    cands = maximal_rects(rows)
    covered = set()
    out = []
    for y in range(h):
        for x in range(w):
            if ink[y][x] and (x, y) not in covered:
                best, gain = None, -1
                for r in cands:
                    rx, ry, rw, rh = r
                    if rx <= x < rx + rw and ry <= y < ry + rh:
                        g = sum(1 for yy in range(ry, ry + rh) for xx in range(rx, rx + rw) if (xx, yy) not in covered)
                        if g > gain:
                            best, gain = r, g
                out.append(best)
                rx, ry, rw, rh = best
                covered.update((xx, yy) for yy in range(ry, ry + rh) for xx in range(rx, rx + rw))
    return out


def min_cover(rows, time_limit=2.0):
    """Fewest rectangles that cover every ink cell (exact with scipy, greedy otherwise)."""
    greedy = greedy_cover(rows)
    try:
        import numpy as np
        from scipy.optimize import Bounds, LinearConstraint, milp
        from scipy.sparse import lil_matrix
    except ImportError:
        return greedy
    ink, w, h = _ink(rows)
    cells = [(x, y) for y in range(h) for x in range(w) if ink[y][x]]
    if not cells:
        return []
    cands = maximal_rects(rows)
    index = {c: i for i, c in enumerate(cells)}
    a = lil_matrix((len(cells), len(cands)))
    for j, (rx, ry, rw, rh) in enumerate(cands):
        for yy in range(ry, ry + rh):
            for xx in range(rx, rx + rw):
                a[index[(xx, yy)], j] = 1
    res = milp(
        c=np.ones(len(cands)),
        constraints=LinearConstraint(a.tocsr(), lb=1, ub=np.inf),
        integrality=np.ones(len(cands)),
        bounds=Bounds(0, 1),
        options={"time_limit": time_limit},
    )
    if res.x is None:
        return greedy
    chosen = [cands[j] for j in range(len(cands)) if res.x[j] > 0.5]
    return chosen if len(chosen) < len(greedy) else greedy


def encode(rects):
    """'@' then four hex digits per rectangle: x, y, w-1, h-1 (all 0-15)."""
    return "@" + "".join(f"{x:X}{y:X}{rw - 1:X}{rh - 1:X}" for x, y, rw, rh in rects)


def check(rows, rects):
    """True when the rectangles paint exactly the ink cells."""
    ink, w, h = _ink(rows)
    painted = [[False] * w for _ in range(h)]
    for x, y, rw, rh in rects:
        for yy in range(y, y + rh):
            for xx in range(x, x + rw):
                if not ink[yy][xx]:
                    return False
                painted[yy][xx] = True
    return painted == ink
