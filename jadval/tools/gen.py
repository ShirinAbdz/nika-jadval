import json, random, sys, os

random.seed(1405)
HERE = os.path.dirname(os.path.abspath(__file__))
ALLOWED = set("آابپتثجچحخدذرزژسشصضطظعغفقکگلمنوهی")


def norm(s):
    return s.replace("ي", "ی").replace("ك", "ک")


words, seen = [], set()
for line in open(os.path.join(HERE, "words.txt"), encoding="utf8"):
    line = line.strip()
    if "|" not in line:
        continue
    w, c = line.split("|", 1)
    w, c = norm(w.strip()), c.strip()
    if w in seen or len(w) < 2:
        continue
    if [ch for ch in w if ch not in ALLOWED]:
        print("skip (bad chars)", w)
        continue
    seen.add(w)
    words.append((w, c))
print("words:", len(words))
clue_of = dict(words)
usage = {w: 0 for w, _ in words}


def try_place(grid, dirs, w, r, c, d):
    dr, dc = (0, 1) if d == "a" else (1, 0)
    if (r - dr, c - dc) in grid or (r + dr * len(w), c + dc * len(w)) in grid:
        return None
    cross = 0
    for i, ch in enumerate(w):
        p = (r + dr * i, c + dc * i)
        if p in grid:
            if grid[p] != ch or d in dirs[p]:
                return None
            cross += 1
        else:
            if (p[0] + dc, p[1] + dr) in grid or (p[0] - dc, p[1] - dr) in grid:
                return None
    if cross == 0 or cross == len(w):
        return None
    return cross


def bbox(grid):
    rs = [p[0] for p in grid]
    cs = [p[1] for p in grid]
    return min(rs), max(rs), min(cs), max(cs)


def build(level):
    k = 3 + level * 7 // 100                 # words per level: 3..10
    cap = min(12, 6 + level // 14)           # max grid side
    maxlen = min(cap, 3 + level // 12)       # max word length
    minlen = 2 if level < 8 else 3
    pool = [w for w, _ in words if minlen <= len(w) <= maxlen]
    for _ in range(400):
        cand = pool[:]
        random.shuffle(cand)
        first = min(cand[:10], key=lambda x: usage[x])
        grid, dirs, placed = {}, {}, []
        d0 = random.choice("ad")
        for i, ch in enumerate(first):
            p = (0, i) if d0 == "a" else (i, 0)
            grid[p] = ch
            dirs[p] = {d0}
        placed.append((first, 0, 0, d0))
        used = {first}
        while len(placed) < k:
            best, best_score = None, -1e9
            for w in random.sample(cand, min(len(cand), 120)):
                if w in used:
                    continue
                for i, ch in enumerate(w):
                    for p, g in list(grid.items()):
                        if g != ch:
                            continue
                        for d in "ad":
                            dr, dc = (0, 1) if d == "a" else (1, 0)
                            r, c = p[0] - dr * i, p[1] - dc * i
                            cr = try_place(grid, dirs, w, r, c, d)
                            if cr is None:
                                continue
                            pts = list(grid.keys()) + [(r + dr * j, c + dc * j) for j in range(len(w))]
                            a, b, cc, dd = bbox(dict.fromkeys(pts))
                            if b - a + 1 > cap or dd - cc + 1 > cap:
                                continue
                            area = (b - a + 1) * (dd - cc + 1)
                            score = cr * 10 - area * 0.3 - usage[w] * 1.5 + random.random() * 2
                            if score > best_score:
                                best_score, best = score, (w, r, c, d)
            if best is None:
                break
            w, r, c, d = best
            dr, dc = (0, 1) if d == "a" else (1, 0)
            for j, ch in enumerate(w):
                p = (r + dr * j, c + dc * j)
                grid[p] = ch
                dirs.setdefault(p, set()).add(d)
            placed.append(best)
            used.add(w)
        if len(placed) == k:
            return grid, placed
    raise RuntimeError("failed level %d" % level)


def finalize(level, grid, placed):
    r0, r1, c0, c1 = bbox(grid)
    rows, cols = r1 - r0 + 1, c1 - c0 + 1
    g = {(r - r0, c - c0): ch for (r, c), ch in grid.items()}
    items = [(w, r - r0, c - c0, d) for (w, r, c, d) in placed]
    # solvability check: every run of >=2 letters must be an intended word
    runs = set()
    for r in range(rows):
        s = None
        for c in range(cols + 1):
            if (r, c) in g and s is None:
                s = c
            if ((r, c) not in g) and s is not None:
                if c - s >= 2:
                    runs.add(("".join(g[(r, x)] for x in range(s, c)), r, s, "a"))
                s = None
    for c in range(cols):
        s = None
        for r in range(rows + 1):
            if (r, c) in g and s is None:
                s = r
            if ((r, c) not in g) and s is not None:
                if r - s >= 2:
                    runs.add(("".join(g[(x, c)] for x in range(s, r)), s, c, "d"))
                s = None
    assert runs == set(items), (level, runs ^ set(items))
    starts = sorted({(r, c) for _, r, c, _ in items})
    num = {p: i + 1 for i, p in enumerate(starts)}
    out = []
    for w, r, c, d in sorted(items, key=lambda x: (num[(x[1], x[2])], x[3])):
        usage[w] += 1
        out.append({"n": num[(r, c)], "d": d, "r": r, "c": c, "w": w, "k": clue_of[w]})
    return {"id": level, "rows": rows, "cols": cols, "words": out}


levels = []
for lv in range(1, 101):
    grid, placed = build(lv)
    levels.append(finalize(lv, grid, placed))

dest = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "levels.json")
with open(dest, "w", encoding="utf8") as f:
    json.dump(levels, f, ensure_ascii=False, separators=(",", ":"))
print("levels:", len(levels), "->", dest)
for lv in (1, 25, 50, 75, 100):
    L = levels[lv - 1]
    print(lv, "size %dx%d" % (L["rows"], L["cols"]), "words", len(L["words"]))
