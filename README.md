# Seoulism

**A Vim and Neovim colorscheme that treats the East Asian five-color system as working UI logic, and lets it turn with the day.**

![Vim](https://img.shields.io/badge/Vim-8.2%2B-019733?logo=vim&logoColor=white)
![Neovim](https://img.shields.io/badge/Neovim-0.5%2B-57A143?logo=neovim&logoColor=white)
![truecolor](https://img.shields.io/badge/truecolor-required-e05a55)
![License: Unlicense](https://img.shields.io/badge/license-Unlicense-359489)

![Normal](./normal.png)

![Preview](./preview.png)

Pine-ink black, five colors with a job each, and comments that step back so code can lead.
Quiet enough for deep work, sharp enough for structure.

```vim
set termguicolors
colorscheme seoulism
```

---

## Beyond the "Zen" cliché

This theme is not about "oriental minimalism." It treats color as
functional UI logic: accents are not decoration, but tools for
categorizing structure.

Everything else in Seoulism follows from that:

- **Five colors, five tools.** The five directional colors (五方色) come
  from East Asian cosmology and are shared across the region; in Korea,
  where this theme was made, they are called obangsaek (오방색). Seoulism
  reads them structurally rather than as an exotic mood: Wood, Fire, Earth,
  Metal and Water each sort one family of syntax roles, so a color tells
  you what kind of thing you are reading.
- **Tools that sort must also rank: scene first, emotion later (先景後情).**
  Code is the scene, the functional reality, and gets full clarity.
  Comments, the human annotation, recede so that sentiment never competes
  with structure.
- **The ground is a tool too: pine ink, not a black void.** The background
  takes its tone from pine-soot ink, a matte black with a faint blue cast,
  which softens the canvas while keeping edges crisp.
- **Twilight changes the light, not the tools.** It is a transition meant
  to reduce visual fatigue across the day and keep attention on what the
  code is. By day every role may wear a different color, but roles that are sorted together turn together, and
  the ranking between them holds at every moment
  ([below](#twilight-mode-the-day-as-a-color-system)).

![Pentagon](./pentagon_cycle.png)

*The traditional five colors (left) and Seoulism's colors for them (right),
on the generating rim and the overcoming star.*

## Features

- **Twilight mode:** a transition to reduce visual fatigue and keep the
  focus on the code itself, moving between Seoulism and its daylight counterpart
  [seoulism-intense](https://github.com/gg582/seoulism-intense.vim) over the
  day, by rules taken from the classics and by the real sun at your
  location.
- **Statusline themes** for lightline, vim-airline and lualine, all
  following twilight.
- **Rigorous mode** and an optional **code tendency checker**.
- **Documented in Vim:** `:help seoulism`.

---

## Install

### vim-plug (Vim / Neovim)

```vim
call plug#begin()
Plug 'gg582/seoulism.vim'
Plug 'gg582/seoulism-intense.vim'   " only needed for twilight mode
call plug#end()

set termguicolors
colorscheme seoulism
```

### Native package (Vim 8+)

```sh
git clone https://github.com/gg582/seoulism.vim.git ~/.vim/pack/seoulism/start/seoulism
```

### Configuration (optional)

```vim
let g:seoulism_italic = 0           " italics for comments and types (default 1)
let g:seoulism_rigorous = 1         " force Type / function colors via matchadd()
let g:seoulism_enable_checker = 1   " structural tendency checker
```

![Rigorous](./rigorous.png)

*Rigorous mode.*

---

## Twilight mode: the day as a color system

```vim
let g:seoulism_twilight = 1
let g:seoulism_location = '37.5665,126.9780'   " latitude,longitude (Seoul)
let g:seoulism_solar_time = 1                  " follow the real sun
```

Twilight is a transition meant to reduce visual fatigue and keep the focus
on the essence of the code: the screen follows the light around you
instead of fighting it, while the structure you read stays where it was.

Seoulism is the night. seoulism-intense is the day. They are not two
brightnesses of one palette but two color systems, and twilight moves
between them by a chain of reasons, each link taken from a text or from
the sky. Every link is visible in the code, the help file and the pictures.

What twilight may not change is the idea [above](#beyond-the-zen-cliché):
accents are tools for sorting structure. So it changes which color a role
wears, never which roles belong together (roles of one element always turn
together) or how they rank (each keeps its own contrast, and the previews
check the order at every moment).

![Twilight pentagon](./twilight_pentagon.png)

*正色 at the vertices (traditional ring, Seoulism's color inside), 間色 on the
overcoming edges, each role's real colors through the day rendered from
Vim, every turn marked, and the sources quoted. Regenerate with
`./venv/bin/python twilight_pentagon.py`.*

### The chain

1. **Night gives each role its own element.** Seoulism colors every role by
   its element: Fire for keywords, Wood for functions and constants, Earth
   for literals, Metal for types, Water for the ink ground and comments.
2. **Day gives each role the element that overcomes it (相剋).**
   seoulism-intense paints every role with its overcomer: 水剋火 (keywords in
   graphite), 木剋土 (literals in indigo and green), 火剋金 (types in red),
   金剋木 (functions and constants in metal alloys), 土剋水 (comments in
   ochre).
3. **So every change between night and day walks one overcoming edge, and
   each edge is where a 間色 forms.** 《五行大義》 (*The Great Meaning of the
   Five Phases*), on the five colors, citing 《春秋釋例》: the color of the
   overcome element enters the color of its overcomer.

   | Edge | Formed | 間色 | Role on that edge |
   |---|---|---|---|
   | 木剋土 | 黃入青 | 綠, east | string (土 → 木) |
   | 火剋金 | 白入赤 | 紅, south | type (金 → 火) |
   | 金剋木 | 青入白 | 縹, west | function, constant (木 → 金) |
   | 水剋火 | 赤入黑 | 紫, north | keyword (火 → 水) |
   | 土剋水 | 黑入黃 | 驪黃, centre | comment (水 → 土) |

   The 間色 names the edge. Twilight does not paint the 間色 hue (the text
   tells how each forms, not its pigment); it switches the role's palette
   and keeps each palette's own hue.
4. **When a role turns is set by 《黃帝內經·素問》** (*The Yellow Emperor's
   Inner Classic: Basic Questions*), chapter 金匱真言論. The day has four
   quarters:
   「平旦至日中，天之陽，陽中之陽也；日中至黃昏，天之陽，陽中之陰也；合夜至雞鳴，天之陰，陰中之陰也；雞鳴至平旦，天之陰，陰中之陽也」.
   The same chapter gives each element its own quarter through the five
   organs (「東方青色，入通於肝 … 北方黑色，入通於腎」):
   「故背為陽，陽中之陽，心也；背為陽，陽中之陰，肺也；腹為陰，陰中之陰，腎也；腹為陰，陰中之陽，肝也；腹為陰，陰中之至陰，脾也。…故以應天之陰陽也」.

   **Rule: when an element's own quarter begins, its roles turn by that
   quarter's nature (…之陽 to day, …之陰 to night); otherwise they turn
   with heaven (平旦 to day, 黃昏 to night).**

   | Element | Organ, own quarter | Turns to day | Turns to night |
   |---|---|---|---|
   | 木 Wood | 肝, 陰中之陽 | 02:00 雞鳴 (own) | 20:00 黃昏 |
   | 火 Fire | 心, 陽中之陽 | 04:00 平旦 (own) | 20:00 黃昏 |
   | 土 Earth | 脾, 陰中之至陰 (none) | 04:00 平旦 | 20:00 黃昏 |
   | 金 Metal | 肺, 陽中之陰 | 04:00 平旦 | 12:00 日中 (own) |
   | 水 Water | 腎, 陰中之陰 | 04:00 平旦 | 20:00 合夜 (own) |

   Time names are taken at the middle (正) of their double hours, as 日中 is
   noon: 雞鳴 02:00, 平旦 04:00, 黃昏 20:00, in apparent solar time.
5. **The ground is never a yang element.** Pine ink (水) at night, hanji
   paper (金) by day; Wood and Fire only ever appear in the accents. How far
   the ink has thinned follows the real sun: its elevation for the date at
   your location, from civil twilight (-6°) to 10° up, mixed as an ink wash
   (transmittance multiplied, as ink thins on paper), so mid tones keep the
   ink's blue cast instead of turning neutral grey.
6. **Readability is kept per role.** Each role keeps the contrast it has in
   its home theme, with that theme's hue and chroma; only its lightness
   moves to the side the ground calls for. When a mid-tone ground cannot
   give that much, all roles are compressed along one curve that keeps
   their order.

So the day's palette arrives before the light: Wood from 02:00 and
everything from 04:00 while the screen is still dark, the day's dark ink
turned light. In winter this lasts about three hours, in summer barely
one; dusk mirrors it.

### Which role is which element

A role's element is the element of its Seoulism color, following
`pentagon.py` here and `visualizer.py` in seoulism-intense.

| Element | Seoulism color | seoulism-intense color | Roles |
|---|---|---|---|
| 火 Fire | vermilion | graphite (水) | Statement, keywords, Title |
| 木 Wood | jade, emerald, sky | steel, pewter, silver (金) | Function, Special, Constant, PreProc |
| 土 Earth | ochre, gold | indigo, green, jade (木) | String, Number, Boolean, Character |
| 金 Metal | white | fire red (火) | Type |
| 水 Water | muted blue, charcoal | ochre (土) | Comment, LineNr, Delimiter |
| none | text and UI | text and UI | Normal, Identifier, Operator, UI groups |

Two readings are interpretations: Constant and PreProc (sky blue) as 木,
after the 靑 of the five directional colors; Comment and LineNr as 水,
after seoulism-intense's "Water commentary".

### Errors: severe and minor are not the same

Error is the one role that does not follow the overcoming chain: it stays
Fire in both themes, and by day it is pushed further into a saturated
crimson (`#cc0c3c`) so it is never mistaken for Type's fire red. The
classics separate what cannot be undone from what quietly accumulates:

- 《周易·繫辭下》: 「善不積，不足以成名；惡不積，不足以滅身。…故惡積而不可掩，罪大而不可解。」
  *Great faults cannot be undone:* an error gets the strongest, least
  ambiguous red.
- 《韓非子·喻老》: 「千丈之隄以螻蟻之穴潰，百尺之室以突隙之煙焚。」
  *A thousand-foot dike falls through an ant hole:* warnings stay plainly
  visible rather than fading into the text.
- 《尚書·旅獒》: 「不矜細行，終累大德。為山九仞，功虧一簣。」
  *Neglect small conduct and great virtue suffers:* small things are
  marked, just less loudly.

### What to expect

- **Functions and constants change alone at 02:00**, into steel, pewter and
  silver. Everything else follows at 平旦.
- **Keywords are light grey from 04:00 to sunrise.** The day puts graphite
  (水) on keywords; on the dark ground that graphite turns light, so
  keywords are told apart by bold weight for those hours.
- **Types turn at noon and are darker than body text all afternoon.** At
  日中 Type is back on Seoulism's palette, where it is the brightest color;
  on paper that is near-black ink at about 16:1, above body text at 13.8:1.
  Comments stay on the day's palette until 20:00.

![Twilight](./twilight.png)

*Rendered from Vim for Seoul on 29 November (apparent solar time). Columns:
the 金匱真言論 quarter, which elements are on the day palette (· = night)
and the sun's elevation. Cells: each role on that moment's ground with its
element, palette (晝 seoulism-intense / 夜 Seoulism) and contrast ratio.
Bottom rows: smallest color difference between roles, whether every role
keeps its home theme's contrast order, lowest contrast. Regenerate with
`./venv/bin/python twilight_preview.py`.*

### Clock and location

The clock is your system's local time. With a location and
`g:seoulism_solar_time = 1` it is true (apparent) solar time instead:
UTC + longitude / 15 + the equation of time, independent of the system
timezone. For Seoul that is the KST clock minus 0.5348 h (126.978 / 15 - 9)
plus up to about +16 / -14 minutes by season. Check it with
`:echo seoulism#twilight#EffectiveHour()`.

Without a location, the ground follows fixed windows (dawn 05:30-08:30,
dusk 15:30-19:00). If the system clock is in the wrong timezone and you do
not use solar time, correct it in hours (decimals allowed):

```vim
let g:seoulism_hour_offset = 9
```

Twilight applies at startup even if `colorscheme seoulism` comes before
`let g:seoulism_twilight = 1` in your vimrc, and re-checks every 15
minutes. Force it with `:call seoulism#twilight#Refresh()` or
`:colorscheme seoulism`. seoulism-intense must be installed, at
`~/seoulism-intense.vim` or anywhere on `runtimepath`.

---

## All options

Full reference: `:help seoulism` (`doc/seoulism.txt`).

| Option | Default | Meaning |
|---|---|---|
| `g:seoulism_italic` | `1` | Italics for comments, folds and parameters |
| `g:seoulism_rigorous` | `0` | Force type / function highlighting in C-family, Go, Rust, Python, Java, TS |
| `g:seoulism_twilight` | `0` | Move between Seoulism and seoulism-intense over the day |
| `g:seoulism_location` | unset | `'latitude,longitude'` in decimal degrees, e.g. `'37.5665,126.9780'` |
| `g:seoulism_solar_time` | `0` | Use true solar time at `g:seoulism_location` |
| `g:seoulism_hour_offset` | `0` | Hours added to the system clock; decimals OK. Ignored with solar time |
| `g:seoulism_enable_checker` | `0` | Load the tendency checker |
| `g:seoulism_warn_opp` | `0` | Start checking on load |
| `g:seoulism_opp_threshold` | `25.0` | Dominance gap that places a sign |
| `g:seoulism_risk_gap` | `40.0` | Gap that triggers the risk notice and checkpoints |
| `g:seoulism_checkpoint_span` | `24` | Lines per checkpoint window |
| `g:seoulism_checkpoint_sign` | `'s'` | Checkpoint sign text |
| `g:seoulism_sign_text` | `'◆'` | Dominance sign text |
| `g:seoulism_context_lines` | `80` | Lines scanned above/below the cursor |
| `g:seoulism_sample_step` | `2` | Column sampling step |
| `g:seoulism_scope` | `'context'` | Label in the checker report |

Commands: `:Opp` / `:wopp`, `:NoOpp` / `:noopp`. Functions:
`seoulism#twilight#Refresh()`, `seoulism#twilight#EffectiveHour()`,
`seoulism#twilight#Palettes()`, `seoulism#twilight#Groups()`.

## Statusline

Seoulism colors Vim's own `StatusLine`, `StatusLineNC`, `StatusLineTerm`,
`TabLine`, `WinBar` and `User1`-`User9`, and ships `seoulism` themes for
lightline, vim-airline and lualine, plus groups for smaller statusline and
Git indicator plugins. With twilight on, lightline's palette is blended by
the same rules; airline and lualine follow the colors in effect.

---

## Code tendency checker (optional)

```vim
let g:seoulism_enable_checker = 1
```

An optional checker inspired by the five-color system. It reads your code as a structural mix and reports a dominant tendency profile.

```vim
:Opp      " turn on real-time tendency checking (alias: :wopp)
:NoOpp    " turn it off (alias: :noopp)
```

When the difference between the dominant and the suppressed element exceeds `g:seoulism_risk_gap` (40% by default), the checker marks the problematic line range with an `s` sign in the gutter.

```vim
let g:seoulism_warn_opp = 1             " auto-start checking on load
let g:seoulism_risk_gap = 40.0          " when the notice appears
let g:seoulism_checkpoint_span = 24     " lines per checkpoint window
```

---

## Notes

- A truecolor terminal is strongly recommended (`set termguicolors`); without it the palette may flatten.
- The previews are rendered from Vim itself: `twilight_preview.py` and `twilight_pentagon.py` need `vim` on `PATH`, seoulism-intense installed and `matplotlib` (`pip install -r requirements.txt`).

## License

Public domain ([Unlicense](./LICENSE)).
