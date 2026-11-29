"""Twilight pentagon: 正色 (five correct colors) and 間色 (five intermediate
colors) as Seoulism's twilight mode walks them.

《五行大義》 論配五色, citing 《春秋釋例》: each 間色 forms on an overcoming
(相剋) edge, where the color of the overcome element enters the color of the
element that overcomes it:

    木剋土  黃入青  綠   east
    火剋金  白入赤  紅   south
    金剋木  青入白  縹   west
    水剋火  赤入黑  紫   north
    土剋水  黑入黃  驪黃  centre

seoulism-intense colors every role with the element that overcomes the
role's Seoulism element, so in twilight each role travels exactly one of
these edges between night and day. The strips next to each edge are that
role's real colors through the day, rendered from Vim (Seoul, 29 November,
apparent solar time).

The 間色 badges are drawn as the two 正色 that form them, half and half: the
text gives how each is formed, not a pigment value.
"""
import math
import os

import matplotlib.pyplot as plt
import matplotlib.patches as patches

import twilight_preview as tp

plt.rcParams["font.family"] = ["DejaVu Sans", "Noto Serif CJK JP", "sans-serif"]

ROOT = os.path.dirname(os.path.abspath(__file__))

INK = "#07070a"
FIELD = "#111116"
LABEL = "#b6b5a8"
MUTED = "#7f85ac"
FAINT = "#5f6770"

# Element: (正色 name, traditional pure color, direction, role shown).
ELEMENTS = {
    "木": ("青", "#0000ff", "東", "Function"),
    "火": ("赤", "#ff0000", "南", "Statement"),
    "土": ("黃", "#ffff00", "中", "String"),
    "金": ("白", "#ffffff", "西", "Type"),
    "水": ("黑", "#000000", "北", "Comment"),
}
ROLE_LABEL = {"Function": "function", "Statement": "keyword", "String": "string",
              "Type": "type", "Comment": "comment"}

# Generating order around the rim (木火土金水); overcoming edges form the star.
ORDER = ["木", "火", "土", "金", "水"]

# 相剋 edges: (overcomer, overcome, 間色, its direction).
EDGES = [
    ("木", "土", "綠", "東方間色"),
    ("火", "金", "紅", "南方間色"),
    ("金", "木", "縹", "西方間色"),
    ("水", "火", "紫", "北方間色"),
    ("土", "水", "驪黃", "中央間色"),
]

# Moments along the day, one inside each stretch between turns: night, after
# 雞鳴 (木 turned), after 平旦 in the dark, dawn ink-wash, morning, after 日中
# (金 back), dusk, after 黃昏.
HOURS = [1.0, 3.0, 5.0, 7.5, 11.0, 13.0, 17.0, 21.0]


def vertex(i, r=1.0):
    a = math.pi / 2 - 2 * math.pi * i / 5
    return r * math.cos(a), r * math.sin(a)


def light(h):
    r, g, b = (int(h[i:i + 2], 16) for i in (1, 3, 5))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b > 140


def twilight_rows():
    tp.HOURS = HOURS
    tp.ROWS = [("Normal", "text")] + [(ELEMENTS[e][3], ROLE_LABEL[ELEMENTS[e][3]]) for e in ORDER]
    return tp.blended_rows()


def draw():
    rows = twilight_rows()
    fig = plt.figure(figsize=(26, 14), facecolor=INK)
    ax = fig.add_axes([0.0, 0.19, 0.40, 0.68])
    tb = fig.add_axes([0.40, 0.19, 0.60, 0.68])
    for a in (ax, tb):
        a.set_facecolor(INK)
        a.axis("off")
    ax.set_xlim(-1.75, 1.75)
    ax.set_ylim(-1.6, 1.6)
    ax.set_aspect("equal")

    fig.text(0.015, 0.965, "SEOULISM TWILIGHT  ·  正色 and 間色", color=LABEL,
             fontsize=22, weight="bold", ha="left", va="top")
    fig.text(0.015, 0.915,
             "《五行大義》論配五色, citing 《春秋釋例》: on each overcoming (相剋) edge the color of the overcome element enters "
             "the color of the one that overcomes it, forming a 間色.\n"
             "seoulism-intense paints every role with the element that overcomes its own, so in twilight each role travels exactly "
             "one of these edges between night (夜) and day (晝); when it turns is set by 金匱真言論 (sources below).",
             color="#359489", fontsize=11, ha="left", va="top", style="italic")

    pos = {e: vertex(i) for i, e in enumerate(ORDER)}

    # Rim: generating (相生) order.
    for i, e in enumerate(ORDER):
        x0, y0 = pos[e]
        x1, y1 = pos[ORDER[(i + 1) % 5]]
        ax.annotate("", xy=(x1, y1), xytext=(x0, y0),
                    arrowprops=dict(arrowstyle="-|>", color="#2b2e36", lw=1.2, shrinkA=40, shrinkB=40))
    ax.text(0, -1.5, "rim: 相生    star: 相剋, arrow = overcome color entering the overcomer",
            color=FAINT, fontsize=9.5, ha="center")

    # Star: overcoming edges, from the overcome element to the overcomer.
    for over, under, name, _ in EDGES:
        x0, y0 = pos[under]
        x1, y1 = pos[over]
        ax.annotate("", xy=(x1, y1), xytext=(x0, y0),
                    arrowprops=dict(arrowstyle="-|>", color="#6b7280", lw=1.6, shrinkA=40, shrinkB=40))
        t = 0.26
        mx, my = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        dx, dy = x1 - x0, y1 - y0
        n = math.hypot(dx, dy)
        px, py = -dy / n * 0.1, dx / n * 0.1
        ax.text(mx + px, my + py, name, color=LABEL, fontsize=13, ha="center", va="center", weight="bold",
                bbox=dict(boxstyle="round,pad=0.15", facecolor=INK, edgecolor="none"))

    # Vertices: 正色 ring, Seoulism's night color inside.
    for e in ORDER:
        x, y = pos[e]
        zname, pure, direction, role = ELEMENTS[e]
        night = rows[HOURS[0]][role]["fg"]
        ax.add_patch(plt.Circle((x, y), 0.17, facecolor=pure, edgecolor=FAINT, lw=1.0, zorder=5))
        ax.add_patch(plt.Circle((x, y), 0.12, facecolor=night, edgecolor=INK, lw=1.0, zorder=6))
        ax.text(x, y, e, color=INK if light(night) else LABEL, fontsize=14, ha="center",
                va="center", weight="bold", zorder=7)
        ox, oy = vertex(ORDER.index(e), 1.33)
        ax.text(ox, oy + 0.06, "{} {} {}".format(e, zname, direction), color=LABEL,
                fontsize=12, ha="center", va="center", weight="bold")
        ax.text(ox, oy - 0.09, ROLE_LABEL[role], color=MUTED, fontsize=9.5, ha="center", va="center")

    # Table: one 間色 per row, with the role that walks its edge.
    ncol = len(HOURS)
    X0 = 5.75
    tb.set_xlim(0, X0 + ncol * 0.92)
    tb.set_ylim(-0.4, len(EDGES) + 1.2)
    heads = [(0.35, "間色"), (1.15, "formed"), (2.25, "role"), (3.35, "turns (金匱真言論)")]
    for x, h in heads:
        tb.text(x, len(EDGES) + 0.55, h, color=MUTED, fontsize=10, ha="left", va="center", weight="bold")
    # Boundaries between the sampled moments, named and drawn as rules.
    for j in range(1, ncol):
        for b, bname in BOUNDS:
            if HOURS[j - 1] < b <= HOURS[j]:
                bx = X0 + j * 0.92 - 0.02
                tb.plot([bx, bx], [0.05, len(EDGES) + 0.2], color="#359489", lw=1.0, ls=(0, (2, 2)))
                tb.text(bx, len(EDGES) + 0.22, "{} {:02d}:00".format(bname, int(b)), color="#359489",
                        fontsize=8, ha="center", va="bottom",
                        bbox=dict(boxstyle="round,pad=0.1", facecolor=INK, edgecolor="none"))
    for j, h in enumerate(HOURS):
        tb.text(X0 + j * 0.92 + 0.45, len(EDGES) + 0.75,
                "{:02d}:{:02d}".format(int(h), int(round((h % 1) * 60))) + "\n" + tp_quarter(h),
                color=FAINT, fontsize=8.5, ha="center", va="center")
    for i, (over, under, name, direction) in enumerate(EDGES):
        y = len(EDGES) - 1 - i
        cy = y + 0.45
        tb.add_patch(patches.Wedge((0.2, cy), 0.17, 90, 270, facecolor=ELEMENTS[under][1], edgecolor=FAINT, lw=0.8))
        tb.add_patch(patches.Wedge((0.2, cy), 0.17, 270, 90, facecolor=ELEMENTS[over][1], edgecolor=FAINT, lw=0.8))
        tb.text(0.45, cy + 0.12, name, color=LABEL, fontsize=15, ha="left", va="center", weight="bold")
        tb.text(0.45, cy - 0.2, direction, color=FAINT, fontsize=8.5, ha="left", va="center")
        tb.text(1.15, cy + 0.1, "{}入{}".format(ELEMENTS[under][0], ELEMENTS[over][0]),
                color=LABEL, fontsize=12, ha="left", va="center")
        tb.text(1.15, cy - 0.2, "{}剋{}".format(over, under), color=MUTED, fontsize=9.5, ha="left", va="center")
        role = ELEMENTS[under][3]
        tb.text(2.25, cy + 0.1, ROLE_LABEL[role], color=LABEL, fontsize=12, ha="left", va="center",
                family="monospace")
        tb.text(2.25, cy - 0.2, "{} → {}".format(under, over), color=MUTED, fontsize=9.5,
                ha="left", va="center")
        organ, quarter = ZANG[under]
        on, on_name, off, off_name, own = TURNS[under]
        tb.text(3.35, cy + 0.14, "{}{}  {}".format(organ, under, quarter), color=LABEL, fontsize=11,
                ha="left", va="center")
        tb.text(3.35, cy - 0.13, "晝 {:02d}:00 {}{}".format(int(on), on_name, " ◆" if own == "on" else ""),
                color=MUTED, fontsize=9, ha="left", va="center")
        tb.text(3.35, cy - 0.35, "夜 {:02d}:00 {}{}".format(int(off), off_name, " ◆" if own == "off" else ""),
                color=MUTED, fontsize=9, ha="left", va="center")
        for j, h in enumerate(HOURS):
            cell = rows[h][role]
            x = X0 + j * 0.92
            tb.add_patch(patches.Rectangle((x, y + 0.1), 0.88, 0.7, facecolor=rows[h]["Normal"]["bg"],
                                           edgecolor=INK, lw=1.0))
            tb.text(x + 0.44, y + 0.53, ROLE_LABEL[role], color=cell["fg"], fontsize=10.5,
                    ha="center", va="center", family="monospace",
                    weight="bold" if "bold" in cell["attrs"] else "normal",
                    style="italic" if "italic" in cell["attrs"] else "normal")
            tb.text(x + 0.44, y + 0.24, "晝" if cell.get("home") == "b" else "夜", color=cell["fg"],
                    fontsize=8.5, ha="center", va="center")
    tb.text(X0, -0.25, "Rendered from Vim · Seoul, 29 November · apparent solar time · "
            "晝 = seoulism-intense's palette, 夜 = Seoulism's · ◆ = turn at the element's own quarter",
            color=FAINT, fontsize=9, ha="left", va="center")

    # Sources for every turn.
    cites = [
        ("When heaven turns", "《黃帝內經·素問》金匱真言論",
         "「平旦至日中，天之陽，陽中之陽也；日中至黃昏，天之陽，陽中之陰也；合夜至雞鳴，天之陰，陰中之陰也；雞鳴至平旦，天之陰，陰中之陽也。」"),
        ("Each element's own quarter", "same chapter",
         "「故背為陽，陽中之陽，心也；背為陽，陽中之陰，肺也；腹為陰，陰中之陰，腎也；腹為陰，陰中之陽，肝也；腹為陰，陰中之至陰，脾也。…故以應天之陰陽也。」"),
        ("Organ to element", "same chapter",
         "「東方青色，入通於肝 … 南方赤色，入通於心 … 中央黃色，入通於脾 … 西方白色，入通於肺 … 北方黑色，入通於腎」"),
        ("How each 間色 forms", "《五行大義》論配五色, citing 《春秋釋例》",
         "「土戊畏於木 … 以黃入於青。故東方閒色綠也」 and likewise 紅 (白入赤), 縹 (青入白), 紫 (赤入黑), 驪黃 (黑入黃)"),
    ]
    rule = ("Rule: when an element's own quarter begins, its roles turn by that quarter's nature (…之陽 to 晝, …之陰 to 夜); "
            "otherwise they turn with heaven (平旦 to 晝, 黃昏 to 夜). 脾土 is 至陰 with no quarter of its own, so 土 turns with heaven.")
    fig.text(0.015, 0.035 + 0.026 * len(cites), rule, color=LABEL, fontsize=10, ha="left", va="bottom")
    for k, (what, src, quote) in enumerate(cites):
        yy = 0.035 + 0.026 * (len(cites) - 1 - k)
        fig.text(0.015, yy, what, color=MUTED, fontsize=9.5, ha="left", va="bottom", weight="bold")
        fig.text(0.13, yy, src, color="#359489", fontsize=9.5, ha="left", va="bottom")
        fig.text(0.29, yy, quote, color=FAINT, fontsize=9.5, ha="left", va="bottom")

    plt.savefig(os.path.join(ROOT, "twilight_pentagon.png"), facecolor=INK, dpi=200, bbox_inches="tight")


ZANG = {"木": ("肝", "陰中之陽"), "火": ("心", "陽中之陽"), "土": ("脾", "陰中之至陰"),
        "金": ("肺", "陽中之陰"), "水": ("腎", "陰中之陰")}

# Element: (turns 晝, name, turns 夜, name, which turn is at its own quarter).
TURNS = {"木": (2, "雞鳴", 20, "黃昏", "on"), "火": (4, "平旦", 20, "黃昏", "on"),
         "土": (4, "平旦", 20, "黃昏", ""), "金": (4, "平旦", 12, "日中", "off"),
         "水": (4, "平旦", 20, "合夜", "off")}

BOUNDS = [(2, "雞鳴"), (4, "平旦"), (12, "日中"), (20, "黃昏")]

QUARTERS = [(2.0, "陰中之陰"), (4.0, "陰中之陽"), (12.0, "陽中之陽"), (20.0, "陽中之陰"), (24.0, "陰中之陰")]


def tp_quarter(h):
    for end, name in QUARTERS:
        if h < end:
            return name
    return QUARTERS[-1][1]


if __name__ == "__main__":
    draw()
