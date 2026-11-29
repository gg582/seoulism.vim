"""Twilight mode preview, straight from Vim.

Runs Vim headless, asks autoload/seoulism/twilight.vim for the blended
highlight groups at each hour (seoulism and seoulism-intense mixed group by
group), and draws each role as text on that hour's background with its
WCAG contrast ratio. Nothing is re-implemented here, so the image always
matches what Vim shows.

Requires `vim` on PATH and seoulism-intense installed (~/seoulism-intense.vim,
~/.vim/plugged/seoulism-intense.vim, or set SEOULISM_INTENSE=/path/to/repo).
"""
import json
import os
import subprocess
import tempfile

import matplotlib.pyplot as plt
import matplotlib.patches as patches

# Hanja labels (素問 quarters) need a CJK font; DejaVu stays first for Latin.
plt.rcParams["font.family"] = ["DejaVu Sans", "Noto Serif CJK JP", "sans-serif"]

ROOT = os.path.dirname(os.path.abspath(__file__))

ROWS = [("Normal", "text"), ("Comment", "comment"), ("LineNr", "linenr"),
        ("Statement", "keyword"), ("String", "string"), ("Number", "number"),
        ("Function", "function"), ("Type", "type"), ("PreProc", "preproc"),
        ("Constant", "constant"), ("Special", "special"), ("Error", "error")]
# Apparent solar time (for Seoul add ~0.35 h to get KST in late November).
HOURS = [0.0, 1.75, 2.0, 3.75, 4.0, 6.5, 7.0, 7.5, 8.0, 11.75, 12.0, 16.5, 17.0, 19.75, 20.0]
LOCATION = "37.5665,126.9780"   # Seoul
DOY = 333                       # 29 November


def intense_dirs():
    cands = [os.environ.get("SEOULISM_INTENSE", ""),
             os.path.expanduser("~/.vim/plugged/seoulism-intense.vim"),
             os.path.expanduser("~/.local/share/nvim/plugged/seoulism-intense.vim")]
    return [c for c in cands if c and os.path.isdir(c)]


def blended_rows():
    """{hour: {group: {'fg', 'bg', 'attrs'}}} from Vim (resolved, never empty)."""
    fd, out = tempfile.mkstemp(suffix=".json")
    os.close(fd)
    fd, script = tempfile.mkstemp(suffix=".vim")
    os.close(fd)
    rtp = ",".join([ROOT] + intense_dirs())
    lines = [
        "set nocompatible termguicolors",
        "let &runtimepath = %s . ',' . &runtimepath" % json.dumps(rtp),
        "let g:seoulism_location = %s" % json.dumps(LOCATION),
        "let s:snap = seoulism#twilight#Snapshot()",
        "if empty(s:snap) | cquit | endif",
        "let s:out = {}",
        "for s:h in %s" % json.dumps(HOURS),
        "  let s:g = seoulism#twilight#Groups(s:h, %d)" % DOY,
        "  let s:row = {'_meta': {'phase': seoulism#twilight#Phase(s:h), 'quarter': seoulism#twilight#Quarter(s:h),"
        " 'light': seoulism#twilight#Light(s:h, %d), 'elev': seoulism#twilight#Elevation(s:h, %s, %d),"
        " 'pals': seoulism#twilight#Palettes(s:h)}}"
        % (DOY, LOCATION.split(",")[0], DOY),
        "  for s:name in %s" % json.dumps([g for g, _ in ROWS]),
        "    let s:e = has_key(s:g, s:name) ? s:g[s:name] : get(s:snap.a, s:name, {})",
        "    let s:row[s:name] = {'fg': get(s:e, 'fg', ''), 'bg': get(s:e, 'bg', ''), 'attrs': get(s:e, 'attrs', ''),"
        " 'home': get(s:e, 'home', 'a'), 'home_c': get(s:e, 'home_c', 0.0), 'home_fg': get(s:e, 'home_fg', get(s:e, 'fg', '')),"
        " 'element': seoulism#twilight#ElementOf(s:name)}",
        "  endfor",
        "  let s:out[string(s:h)] = s:row",
        "endfor",
        "call writefile([json_encode(s:out)], %s)" % json.dumps(out),
        "qa!",
    ]
    with open(script, "w") as f:
        f.write("\n".join(lines) + "\n")
    try:
        subprocess.run(["vim", "-Nu", "NONE", "-i", "NONE", "-n", "-es", "-S", script], check=True)
        with open(out) as f:
            data = json.load(f)
    finally:
        for p in (script, out):
            if os.path.exists(p):
                os.remove(p)
    rows = {}
    for h in HOURS:
        row = data[str(h)]
        normal = row["Normal"]
        for name, g in row.items():
            if name == "_meta":
                continue
            g["fg"] = g["fg"] or normal["fg"]
            g["bg"] = g["bg"] or normal["bg"]
        rows[h] = row
    return rows


def lum(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    c = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


def contrast(a, b):
    lo, hi = sorted([lum(a), lum(b)])
    return (hi + 0.05) / (lo + 0.05)


def oklab(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    r, g, b = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s_ = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    return (0.2104542553 * l + 0.7936178280 * m - 0.0040720468 * s_,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s_,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s_)


def delta_e(a, b):
    return sum((x - y) ** 2 for x, y in zip(oklab(a), oklab(b))) ** 0.5


SYNTAX = [g for g, _ in ROWS if g not in ("Normal", "LineNr")]


def metrics(row):
    """Smallest OKLab dE between syntax roles whose source colors differ, and
    whether every role keeps the contrast order of its source (home) theme."""
    pairs = [(x, y) for i, x in enumerate(SYNTAX) for y in SYNTAX[i + 1:]
             if delta_e(row[x]["home_fg"], row[y]["home_fg"]) > 0.02]
    de = min(delta_e(row[x]["fg"], row[y]["fg"]) for x, y in pairs)
    c = {g: contrast(row[g]["fg"], row[g]["bg"]) for g, _ in ROWS}
    ch = {g: row[g]["home_c"] or c[g] for g, _ in ROWS}
    keep = all((c[x] - c[y]) * (ch[x] - ch[y]) >= -0.01 or abs(ch[x] - ch[y]) < 0.3
               for i, (x, _) in enumerate(ROWS) for y, _ in ROWS[i + 1:])
    return de, keep, min(c.values())


def draw_twilight_grid():
    rows = blended_rows()
    fig, ax = plt.subplots(figsize=(22, 12), facecolor="#07070a")
    ax.set_facecolor("#07070a")
    ax.set_xlim(0, len(HOURS) + 1.6)
    ax.set_ylim(-2.2, len(ROWS) + 4.2)
    ax.axis("off")

    ax.text(0.15, len(ROWS) + 2.6, "SEOULISM TWILIGHT", color="#b6b5a8",
            fontsize=20, weight="bold", ha="left")
    ax.text(0.15, len(ROWS) + 1.9,
            "Palette: each element turns at the start of its own quarter (素問 金匱真言論: 肝木 陰中之陽, 心火 陽中之陽, 肺金 陽中之陰, 腎水 陰中之陰), otherwise with heaven · ground: ink (水) to hanji (金) by the real sun (Seoul, 29 Nov) · cell: element, 晝 intense / 夜 Seoulism palette",
            color="#359489", fontsize=11, ha="left", style="italic")

    for k, name in enumerate(["ROLE ΔE (min)", "SALIENCE ORDER", "MIN CONTRAST"]):
        ax.text(0.15, -0.45 - 0.55 * k, name, color="#7f85ac", fontsize=8.5,
                ha="left", va="center", family="monospace", weight="bold")
    for i, (group, label) in enumerate(ROWS):
        y = len(ROWS) - 1 - i + 0.5
        ax.text(0.15, y, label.upper(), color="#7f85ac", fontsize=9.5,
                ha="left", va="center", family="monospace", weight="bold")

    for j, hour in enumerate(HOURS):
        x = 1.6 + j
        label = "{:02d}:{:02d}".format(int(hour), int(round((hour % 1) * 60)))
        meta = rows[hour]["_meta"]
        ax.text(x + 0.5, len(ROWS) + 1.25, label, color="#b6b5a8",
                fontsize=10.5, ha="center", weight="bold", family="monospace")
        ax.text(x + 0.5, len(ROWS) + 0.75, meta["quarter"].split()[1], color="#7f85ac",
                fontsize=8.5, ha="center")
        pals = meta["pals"]
        mark = "".join(el if pals[el] == "day" else "·" for el in "木火土金水")
        ax.text(x + 0.5, len(ROWS) + 0.3, "{}  {:+.0f}°".format(mark, meta["elev"]),
                color="#5f6770", fontsize=7.5, ha="center")
        de, keep, cmin = metrics(rows[hour])
        for k, (txt, ok) in enumerate([("ΔE {:.2f}".format(de), de >= 0.05),
                                        ("order " + ("kept" if keep else "BROKEN"), keep),
                                        ("min {:.1f}:1".format(cmin), cmin >= 3.0)]):
            ax.text(x + 0.5, -0.45 - 0.55 * k, txt, color="#6bc0b6" if ok else "#e05a55",
                    fontsize=8, ha="center", family="monospace")
        for i, (group, label) in enumerate(ROWS):
            e = rows[hour][group]
            y = len(ROWS) - 1 - i
            ax.add_patch(patches.Rectangle((x, y), 1, 1, facecolor=e["bg"],
                                           edgecolor="#07070a", linewidth=1.5))
            attrs = e["attrs"].split(",")
            ax.text(x + 0.5, y + 0.62, label, color=e["fg"], fontsize=9.5,
                    ha="center", va="center", family="monospace",
                    weight="bold" if "bold" in attrs else "normal",
                    style="italic" if "italic" in attrs else "normal")
            tag = (e.get("element") or "") + ("晝" if e.get("home") == "b" else "夜")
            ax.text(x + 0.5, y + 0.28, "{} {:.1f}:1".format(tag, contrast(e["fg"], e["bg"])),
                    color=e["fg"], fontsize=7, ha="center", va="center",
                    family=["DejaVu Sans Mono", "Noto Serif CJK JP"])

    plt.tight_layout()
    plt.savefig(os.path.join(ROOT, "twilight.png"), facecolor="#07070a", dpi=200, bbox_inches="tight")


if __name__ == "__main__":
    draw_twilight_grid()
