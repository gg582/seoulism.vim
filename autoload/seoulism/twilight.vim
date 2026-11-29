" autoload/seoulism/twilight.vim
" Twilight mode: blends seoulism (dark) with seoulism-intense (light)
" according to a natural-daylight curve.

" Map seoulism palette keys to their seoulism-intense counterparts.
let s:key_map = {
      \ 'bg':         'bg',
      \ 'bg_sub':     'bg_sub',
      \ 'bg_alt':     'bg_alt',
      \ 'bg_sel':     'bg_sel',
      \ 'fg':         'fg',
      \ 'fg_sub':     'fg_sub',
      \ 'fg_bright':  'fg_bright',
      \ 'vermilion':  'fire_busy',
      \ 'jade':       'wood_jade',
      \ 'emerald':    'emerald',
      \ 'ochre':      'earth_literal',
      \ 'royal_blue': 'wood_link',
      \ 'muted_blue': 'muted_blue',
      \ 'charcoal':   'charcoal',
      \ 'gold':       'earth_gold',
      \ 'sky':        'signal_blue',
      \ 'status_bg':  'bg_alt',
      \ 'status_nc':  'bg_sub',
      \ 'func':       'muted_blue',
      \ 'error':      'fire_busy',
      \ }

" Minimum WCAG contrast against bg for each foreground key. During a blend
" each key aims for its own contrast mixed between seoulism and intense
" (so a near-intense afternoon keeps near-intense contrast), never below
" these floors. Hue and chroma always follow the blend; only lightness is
" nudged, as little as possible and away from bg.
" Keys not listed here (bg, bg_sub, bg_alt, bg_sel, status_*) are surfaces
" and blend without correction.
let s:target = {
      \ 'fg':         7.0,
      \ 'fg_sub':     7.0,
      \ 'fg_bright':  7.0,
      \ 'vermilion':  3.5,
      \ 'jade':       3.5,
      \ 'emerald':    3.5,
      \ 'ochre':      3.5,
      \ 'royal_blue': 3.5,
      \ 'sky':        3.5,
      \ 'gold':       3.5,
      \ 'func':       3.5,
      \ 'error':      3.5,
      \ 'muted_blue': 3.0,
      \ 'charcoal':   1.8,
      \ }

let s:root = expand('<sfile>:p:h:h:h')

" Share of the best possible contrast that colored text may be pushed to
" while the background is mid-grey (Normal text uses 0.85).
let s:accent_reach = get(g:, 'seoulism_twilight_accent_reach', 0.6)

" Locate the seoulism-intense colorscheme file, or return ''.
function! seoulism#twilight#FindIntense() abort
  let l:candidates = [
        \ expand('~/seoulism-intense.vim/colors/seoulism-intense.vim'),
        \ expand('~/seoulism-intense.vim'),
        \ ]
  for l:path in l:candidates
    if filereadable(l:path)
      return l:path
    endif
  endfor
  " Fall back to a runtimepath install (plugin manager, pack/*/start, ...)
  let l:rtp = globpath(&runtimepath, 'colors/seoulism-intense.vim')
  if !empty(l:rtp)
    return split(l:rtp, '\n')[0]
  endif
  return ''
endfunction

" Parse `let s:p.key = '#rrggbb'` assignments from an intense-style
" colorscheme file, resolving `let s:p.a = s:p.b` aliases.
function! seoulism#twilight#ParsePalette(path) abort
  let l:pal = {}
  for l:line in readfile(a:path)
    let l:m = matchlist(l:line, '^\s*let\s\+s:p\.\(\w\+\)\s*=\s*''\(#[0-9a-fA-F]\{6\}\)''')
    if !empty(l:m)
      let l:pal[l:m[1]] = tolower(l:m[2])
      continue
    endif
    let l:a = matchlist(l:line, '^\s*let\s\+s:p\.\(\w\+\)\s*=\s*s:p\.\(\w\+\)')
    if !empty(l:a) && has_key(l:pal, l:a[2])
      let l:pal[l:a[1]] = l:pal[l:a[2]]
    endif
  endfor
  return l:pal
endfunction

" Daylight factor for a given hour (0-24 float): how far the palette sits
" toward seoulism-intense. Daytime is intense (1.0 from 08:30 to 15:30);
" dawn (05:30-08:30) and dusk (15:30-19:00) ease in and out along a
" smoothstep; night is plain seoulism.
function! seoulism#twilight#Daylight(hour) abort
  let l:h = a:hour
  if l:h <= 5.5 || l:h >= 19.0
    return 0.0
  elseif l:h < 8.5
    return s:Smooth((l:h - 5.5) / 3.0)
  elseif l:h <= 15.5
    return 1.0
  endif
  return s:Smooth((19.0 - l:h) / 3.5)
endfunction

" Background blend amount for daylight d: smoothstep, lifted a little in
" the middle (+0.3 * x * (1 - x)) so the mid-transition grey around 07:00 /
" 17:00 is lighter rather than a heavy mid-grey. 0 and 1 are unchanged.
function! s:BgCurve(d) abort
  let l:x = s:Smooth(a:d)
  return l:x + 0.3 * l:x * (1.0 - l:x)
endfunction

function! s:Smooth(x) abort
  return a:x * a:x * (3.0 - 2.0 * a:x)
endfunction

" --- Color math: sRGB <-> OKLab (perceptual) and WCAG luminance ---------

function! s:ToLinear(c) abort
  return a:c <= 0.04045 ? a:c / 12.92 : pow((a:c + 0.055) / 1.055, 2.4)
endfunction

function! s:FromLinear(c) abort
  return a:c <= 0.0031308 ? a:c * 12.92 : 1.055 * pow(a:c, 1 / 2.4) - 0.055
endfunction

function! s:HexToLin(hex) abort
  return map([a:hex[1:2], a:hex[3:4], a:hex[5:6]], 's:ToLinear(str2nr(v:val, 16) / 255.0)')
endfunction

function! s:LinToHex(c) abort
  return printf('#%02x%02x%02x',
        \ float2nr(round(s:FromLinear(s:Unit(a:c[0])) * 255)),
        \ float2nr(round(s:FromLinear(s:Unit(a:c[1])) * 255)),
        \ float2nr(round(s:FromLinear(s:Unit(a:c[2])) * 255)))
endfunction

function! s:Unit(v) abort
  return a:v < 0.0 ? 0.0 : a:v > 1.0 ? 1.0 : a:v
endfunction

function! s:Cbrt(v) abort
  return a:v <= 0.0 ? 0.0 : pow(a:v, 1 / 3.0)
endfunction

function! s:LinToLab(c) abort
  let [l:r, l:g, l:b] = a:c
  let l:l = s:Cbrt(0.4122214708 * l:r + 0.5363325363 * l:g + 0.0514459929 * l:b)
  let l:m = s:Cbrt(0.2119034982 * l:r + 0.6806995451 * l:g + 0.1073969566 * l:b)
  let l:s = s:Cbrt(0.0883024619 * l:r + 0.2817188376 * l:g + 0.6299787005 * l:b)
  return [0.2104542553 * l:l + 0.7936178280 * l:m - 0.0040720468 * l:s,
        \ 1.9779984951 * l:l - 2.4285922050 * l:m + 0.4505937099 * l:s,
        \ 0.0259040371 * l:l + 0.7827717662 * l:m - 0.8086757660 * l:s]
endfunction

function! s:LabToLin(lab) abort
  let [l:L, l:a, l:b] = a:lab
  let l:l = l:L + 0.3963377774 * l:a + 0.2158037573 * l:b
  let l:m = l:L - 0.1055613458 * l:a - 0.0638541728 * l:b
  let l:s = l:L - 0.0894841775 * l:a - 1.2914855480 * l:b
  let [l:l, l:m, l:s] = [l:l * l:l * l:l, l:m * l:m * l:m, l:s * l:s * l:s]
  return [ 4.0767416621 * l:l - 3.3077115913 * l:m + 0.2309699292 * l:s,
        \ -1.2684380046 * l:l + 2.6097574011 * l:m - 0.3413193965 * l:s,
        \ -0.0041960863 * l:l - 0.7034186147 * l:m + 1.7076147010 * l:s]
endfunction

function! s:InGamut(c) abort
  return a:c[0] >= -0.0001 && a:c[0] <= 1.0001 && a:c[1] >= -0.0001
        \ && a:c[1] <= 1.0001 && a:c[2] >= -0.0001 && a:c[2] <= 1.0001
endfunction

" OKLab color -> hex, pulling chroma in (hue and lightness kept) until it
" fits the sRGB gamut.
function! s:LabToHex(lab) abort
  let l:c = s:LabToLin(a:lab)
  if s:InGamut(l:c)
    return s:LinToHex(l:c)
  endif
  let [l:lo, l:hi] = [0.0, 1.0]
  for l:_ in range(16)
    let l:k = (l:lo + l:hi) / 2
    if s:InGamut(s:LabToLin([a:lab[0], a:lab[1] * l:k, a:lab[2] * l:k]))
      let l:lo = l:k
    else
      let l:hi = l:k
    endif
  endfor
  return s:LinToHex(s:LabToLin([a:lab[0], a:lab[1] * l:lo, a:lab[2] * l:lo]))
endfunction

function! s:Lum(hex) abort
  let l:c = s:HexToLin(a:hex)
  return 0.2126 * l:c[0] + 0.7152 * l:c[1] + 0.0722 * l:c[2]
endfunction

" WCAG contrast ratio between two hex colors.
function! seoulism#twilight#Contrast(a, b) abort
  let [l:x, l:y] = [s:Lum(a:a), s:Lum(a:b)]
  return l:x > l:y ? (l:x + 0.05) / (l:y + 0.05) : (l:y + 0.05) / (l:x + 0.05)
endfunction

" Perceptual (OKLab) blend: t = 0.5 looks halfway between a and b.
function! seoulism#twilight#Mix(a, b, t) abort
  let l:p = s:LinToLab(s:HexToLin(a:a))
  let l:q = s:LinToLab(s:HexToLin(a:b))
  return s:LabToHex([l:p[0] + (l:q[0] - l:p[0]) * a:t,
        \ l:p[1] + (l:q[1] - l:p[1]) * a:t,
        \ l:p[2] + (l:q[2] - l:p[2]) * a:t])
endfunction

" Blend for text colors: lightness and chroma are interpolated in OKLCh,
" but the hue is not. It stays that of whichever side dominates (t < 0.5:
" `a`, otherwise `b`) and switches once at the midpoint, so no hue appears
" that neither theme uses (yellow + blue would otherwise go green or grey).
function! seoulism#twilight#MixHue(a, b, t) abort
  let l:p = s:LinToLab(s:HexToLin(a:a))
  let l:q = s:LinToLab(s:HexToLin(a:b))
  let l:cp = sqrt(l:p[1] * l:p[1] + l:p[2] * l:p[2])
  let l:cq = sqrt(l:q[1] * l:q[1] + l:q[2] * l:q[2])
  let l:L = l:p[0] + (l:q[0] - l:p[0]) * a:t
  let l:C = l:cp + (l:cq - l:cp) * a:t
  " Hue of the dominant side; a near-grey side has none, so use the other.
  let [l:src, l:cs] = a:t < 0.5 ? [l:p, l:cp] : [l:q, l:cq]
  if l:cs < 0.02
    let [l:src, l:cs] = a:t < 0.5 ? [l:q, l:cq] : [l:p, l:cp]
  endif
  if l:cs < 0.000001
    return s:LabToHex([l:L, 0.0, 0.0])
  endif
  return s:LabToHex([l:L, l:src[1] * l:C / l:cs, l:src[2] * l:C / l:cs])
endfunction

" Keep hue and chroma of `hex`; move its lightness away from `bg` just far
" enough to reach `target` contrast. Text goes lighter on a dark-ish bg and
" darker on a light-ish bg (the switch is where white and black text would
" read equally well, bg luminance 0.179).
function! seoulism#twilight#Readable(hex, bg, target) abort
  if seoulism#twilight#Contrast(a:hex, a:bg) >= a:target
    return a:hex
  endif
  let l:lab = s:LinToLab(s:HexToLin(a:hex))
  let l:up = s:Lum(a:bg) < 0.179
  let [l:near, l:far] = [l:lab[0], l:up ? 1.0 : 0.0]
  if seoulism#twilight#Contrast(s:LabToHex([l:far, l:lab[1], l:lab[2]]), a:bg) < a:target
    return s:LabToHex([l:far, l:lab[1], l:lab[2]])
  endif
  for l:_ in range(18)
    let l:mid = (l:near + l:far) / 2
    if seoulism#twilight#Contrast(s:LabToHex([l:mid, l:lab[1], l:lab[2]]), a:bg) >= a:target
      let l:far = l:mid
    else
      let l:near = l:mid
    endif
  endfor
  return s:LabToHex([l:far, l:lab[1], l:lab[2]])
endfunction

" Warm/cool cast of low sun: morning light leans cool, evening warm.
" Applied to surfaces only while the sun is low (daylight < 0.6); it shifts
" hue in OKLab and leaves lightness untouched.
function! seoulism#twilight#SunTint(hex, daylight, hour) abort
  if a:daylight >= 0.6 || a:daylight <= 0.0
    return a:hex
  endif
  let l:amount = (0.6 - a:daylight) * 0.12
  let l:tint = s:LinToLab(s:HexToLin(a:hour < 12.0 ? '#c9d4e8' : '#e8cf9f'))
  let l:lab = s:LinToLab(s:HexToLin(a:hex))
  return s:LabToHex([l:lab[0],
        \ l:lab[1] + (l:tint[1] - l:lab[1]) * l:amount,
        \ l:lab[2] + (l:tint[2] - l:lab[2]) * l:amount])
endfunction

" Parse a number that may be given as a Number, Float or String ('5.5').
function! s:ToFloat(v) abort
  if type(a:v) == v:t_float
    return a:v
  elseif type(a:v) == v:t_number
    return a:v + 0.0
  endif
  return str2float(trim(a:v))
endfunction

" g:seoulism_location = 'lat,lon' in decimal degrees (east/north positive),
" e.g. '37.5665,126.9780'. Returns [lat, lon], or [] when unset/invalid.
function! seoulism#twilight#Location() abort
  let l:raw = get(g:, 'seoulism_location', '')
  if type(l:raw) != v:t_string || l:raw !~# '^\s*[-+]\=\d\+\%(\.\d*\)\=\s*,\s*[-+]\=\d\+\%(\.\d*\)\=\s*$'
    return []
  endif
  let [l:lat, l:lon] = map(split(l:raw, ','), 's:ToFloat(v:val)')
  if abs(l:lat) > 90.0 || abs(l:lon) > 180.0
    return []
  endif
  return [l:lat, l:lon]
endfunction

" Apparent (true) solar time at longitude `lon` for Unix time `epoch`:
" UTC + lon/15 h + equation of time. Returns a fractional hour 0-24.
function! seoulism#twilight#SolarHour(epoch, lon) abort
  let l:utc = (a:epoch % 86400) / 3600.0
  let l:day = str2nr(strftime('%j', a:epoch))
  let l:b = 2 * 3.14159265358979 * (l:day - 81) / 364.0
  let l:eot = 9.87 * sin(2 * l:b) - 7.53 * cos(l:b) - 1.5 * sin(l:b)
  let l:h = l:utc + a:lon / 15.0 + l:eot / 60.0
  return fmod(fmod(l:h, 24.0) + 24.0, 24.0)
endfunction

" The hour that drives the blend.
"   g:seoulism_solar_time = 1 with g:seoulism_location set: true solar time
"   at that longitude (independent of the system timezone).
"   Otherwise: the system's local clock plus g:seoulism_hour_offset
"   (default 0; decimals allowed, e.g. 5.5 or '-0.5'), which is only a
"   correction for a wrong system timezone.
function! seoulism#twilight#EffectiveHour() abort
  if get(g:, 'seoulism_solar_time', 0)
    let l:loc = seoulism#twilight#Location()
    if !empty(l:loc)
      return seoulism#twilight#SolarHour(localtime(), l:loc[1])
    endif
    if !get(s:, 'warned_location', 0)
      let s:warned_location = 1
      echohl WarningMsg
      echomsg "seoulism: g:seoulism_solar_time needs g:seoulism_location = 'lat,lon' (e.g. '37.5665,126.9780'); using the system clock"
      echohl None
    endif
  endif
  let l:offset = s:ToFloat(get(g:, 'seoulism_hour_offset', 0))
  let l:h = str2nr(strftime('%H')) + str2nr(strftime('%M')) / 60.0 + l:offset
  return fmod(fmod(l:h, 24.0) + 24.0, 24.0)
endfunction

" Re-source the colorscheme when the blended palette has drifted.
" Used by the 15-minute twilight timer; also safe to call manually.
function! seoulism#twilight#Refresh(...) abort
  if get(g:, 'colors_name', '') !=# 'seoulism' || !get(g:, 'seoulism_twilight', 0)
    return
  endif
  if get(g:, 'seoulism_twilight_state', '') ==# s:State(seoulism#twilight#EffectiveHour())
    return
  endif
  colorscheme seoulism
endfunction

" What the current blend depends on: palette phase and how lit the bg is.
function! s:State(hour) abort
  return string(seoulism#twilight#Palettes(a:hour)) . printf(':%.3f', seoulism#twilight#Light(a:hour))
endfunction

" Reload the seoulism statusline themes so they pick up the current
" palette. Called on every `:colorscheme seoulism` (plugin/seoulism.vim).
function! seoulism#twilight#SyncStatusline() abort
  " lightline caches its palette: re-source the theme, then reload it.
  if exists('g:loaded_lightline') && get(get(g:, 'lightline', {}), 'colorscheme', '') ==# 'seoulism'
    execute 'source' fnameescape(s:root . '/autoload/lightline/colorscheme/seoulism.vim')
    silent! call lightline#colorscheme()
    silent! call lightline#update()
  endif
  if exists('g:loaded_airline') && get(g:, 'airline_theme', '') ==# 'seoulism'
    execute 'source' fnameescape(s:root . '/autoload/airline/themes/seoulism.vim')
    silent! call airline#switch_theme('seoulism')
  endif
  if has('nvim')
    silent! call luaeval("(function() package.loaded['lualine.themes.seoulism'] = nil; local ok, l = pcall(require, 'lualine'); if ok and l.get_config then l.setup(l.get_config()) end end)()")
  endif
endfunction

" Return a copy of palette dict `base` blended toward intense at the
" current (or given) hour. Returns base unchanged when intense is missing.
function! seoulism#twilight#Blend(base, ...) abort
  let l:hour = a:0 ? a:1 + 0.0 : seoulism#twilight#EffectiveHour()
  let l:path = seoulism#twilight#FindIntense()
  if empty(l:path)
    return copy(a:base)
  endif
  let l:intense = seoulism#twilight#ParsePalette(l:path)
  let l:d = seoulism#twilight#Daylight(l:hour)

  let l:out = copy(a:base)
  " Surfaces first: everything else is checked against the blended bg.
  " The bg lightness follows a steeper S-curve so it does not linger in
  " muddy mid-grey; hues follow l:d directly.
  let l:ds = s:BgCurve(l:d)
  for [l:key, l:ikey] in items(s:key_map)
    if !has_key(s:target, l:key) && has_key(a:base, l:key) && has_key(l:intense, l:ikey)
      let l:hex = seoulism#twilight#Mix(a:base[l:key], l:intense[l:ikey], l:ds)
      let l:out[l:key] = seoulism#twilight#SunTint(l:hex, l:d, l:hour)
    endif
  endfor
  let l:ybg = s:Lum(l:out.bg)
  let l:reach = 0.85 * max([float2nr(1000 * 1.05 / (l:ybg + 0.05)), float2nr(1000 * (l:ybg + 0.05) / 0.05)]) / 1000.0
  for [l:key, l:ikey] in items(s:key_map)
    if has_key(s:target, l:key) && has_key(a:base, l:key) && has_key(l:intense, l:ikey)
      let l:c0 = seoulism#twilight#Contrast(a:base[l:key], a:base.bg)
      let l:c1 = seoulism#twilight#Contrast(l:intense[l:ikey], l:intense.bg)
      let l:goal = l:c0 + (l:c1 - l:c0) * l:d
      let l:goal = l:goal < s:target[l:key] ? s:target[l:key] : l:goal
      " Near mid-grey bg the goal may be out of reach; stop at 85% of the
      " best possible contrast so the color keeps some of its hue.
      let l:goal = l:goal > l:reach ? l:reach : l:goal
      let l:hex = seoulism#twilight#Mix(a:base[l:key], l:intense[l:ikey], l:d)
      let l:out[l:key] = seoulism#twilight#Readable(l:hex, l:out.bg, l:goal)
    endif
  endfor
  return l:out
endfunction

" --- Group-level blending -------------------------------------------------
" seoulism-intense is not a recolored seoulism: it assigns colors to
" highlight groups differently (comments, keywords, strings, types...). So
" the two colorschemes are blended group by group, from their real final
" highlight state.

" Final highlight state of every group under the current colorscheme:
" {group: {'link': target or '', 'fg', 'bg', 'sp', 'attrs'}}, gui values.
function! seoulism#twilight#Dump() abort
  let l:out = {}
  for l:g in getcompletion('', 'highlight')
    let l:id = hlID(l:g)
    let l:t = synIDtrans(l:id)
    let l:attrs = filter(['bold', 'italic', 'underline', 'undercurl', 'reverse', 'strikethrough'],
          \ {_, a -> synIDattr(l:t, a, 'gui') ==# '1'})
    let l:e = {'link': l:t != l:id ? synIDattr(l:t, 'name') : '',
          \ 'fg': synIDattr(l:t, 'fg#', 'gui'), 'bg': synIDattr(l:t, 'bg#', 'gui'),
          \ 'sp': synIDattr(l:t, 'sp#', 'gui'), 'attrs': join(l:attrs, ',')}
    if !empty(l:e.link) || !empty(l:e.fg) || !empty(l:e.bg) || !empty(l:e.sp) || !empty(l:e.attrs)
      let l:out[l:g] = l:e
    endif
  endfor
  return l:out
endfunction

" Snapshot both colorschemes in a separate, clean Vim (sourcing
" seoulism-intense here would change 'background', autocmds and cursor
" colors). Cached until either colorscheme file or the options change.
function! s:Snapshot() abort
  let l:intense = seoulism#twilight#FindIntense()
  if empty(l:intense)
    return {}
  endif
  let l:ll = globpath(&runtimepath, 'autoload/lightline/colorscheme.vim', 0, 1)
  let l:llroot = empty(l:ll) ? '' : fnamemodify(l:ll[0], ':h:h:h')
  let l:key = join([l:intense, getftime(l:intense), getftime(s:root . '/colors/seoulism.vim'),
        \ getftime(s:root . '/autoload/seoulism/twilight.vim'),
        \ get(g:, 'seoulism_italic', 1), get(g:, 'seoulism_rigorous', 0), l:llroot], '|')
  if get(s:, 'snap_key', '') ==# l:key
    return s:snap
  endif
  let l:iroot = fnamemodify(l:intense, ':h:h')
  let l:outfile = tempname()
  let l:script = tempname() . '.vim'
  call writefile([
        \ 'set nocompatible termguicolors',
        \ 'let &runtimepath = ' . string(join(filter([s:root, l:iroot, l:llroot, $VIMRUNTIME], '!empty(v:val)'), ',')),
        \ 'let g:seoulism_italic = ' . get(g:, 'seoulism_italic', 1),
        \ 'let g:seoulism_rigorous = ' . get(g:, 'seoulism_rigorous', 0),
        \ 'let g:seoulism_twilight = 0',
        \ 'let s:o = {}',
        \ 'silent! colorscheme seoulism',
        \ 'let s:o.a = seoulism#twilight#Dump()',
        \ 'execute "silent! source " . fnameescape(' . string(l:intense) . ')',
        \ 'let s:o.b = seoulism#twilight#Dump()',
        \ 'let s:ll = ' . string(l:iroot . '/autoload/lightline/colorscheme/seoulism_intense.vim'),
        \ 'if ' . string(l:llroot) . ' !=# "" && filereadable(s:ll)',
        \ '  execute "silent! source " . fnameescape(s:ll)',
        \ '  let s:o.lb = get(g:, "lightline#colorscheme#seoulism_intense#palette", {})',
        \ 'endif',
        \ 'call writefile([json_encode(s:o)], ' . string(l:outfile) . ')',
        \ 'qa!'], l:script)
  let l:flags = has('nvim') ? ' -u NONE -i NONE -n -es -S ' : ' -Nu NONE -i NONE -n -es -S '
  call system(shellescape(v:progpath) . l:flags . shellescape(l:script))
  let l:snap = filereadable(l:outfile) ? json_decode(join(readfile(l:outfile), '')) : {}
  call delete(l:script)
  call delete(l:outfile)
  if empty(l:snap) || !has_key(l:snap, 'a') || !has_key(l:snap, 'b')
    return {}
  endif
  let s:snap = l:snap
  let s:snap_key = l:key
  return s:snap
endfunction

" --- Classical grounding ----------------------------------------------------
" 《黃帝內經·素問》金匱真言論:
"   平旦至日中，天之陽，陽中之陽也；日中至黃昏，天之陽，陽中之陰也；
"   合夜至雞鳴，天之陰，陰中之陰也；雞鳴至平旦，天之陰，陰中之陽也。
" Twelve-hour names: 雞鳴 = 丑, 平旦 = 寅, 日中 = 午, 黃昏 = 戌. Each name is
" taken at the middle (正) of its double-hour, because 日中 must be noon
" (午正 12:00): 平旦 04:00, 黃昏 20:00 (apparent solar time).
"
" Each element has its own quarter, in the same chapter (五臟 -> 五行 by
" 「東方青色，入通於肝」 etc.):
"   「故背為陽，陽中之陽，心也；背為陽，陽中之陰，肺也；腹為陰，陰中之陰，腎也；
"     腹為陰，陰中之陽，肝也；腹為陰，陰中之至陰，脾也。…故以應天之陰陽也。」
"   木 肝 陰中之陽 -> 雞鳴至平旦     火 心 陽中之陽 -> 平旦至日中
"   金 肺 陽中之陰 -> 日中至黃昏     水 腎 陰中之陰 -> 合夜至雞鳴
"   土 脾 陰中之至陰 -> no quarter of its own
" Rule: when an element's own quarter begins, its roles turn by the nature
" of that quarter (…之陽: to the day's palette, …之陰: to the night's);
" otherwise they turn with heaven (天之陽 from 平旦, 天之陰 from 黃昏).
"   木  day 02:00 (雞鳴, its 陰中之陽)   night 20:00 (黃昏)
"   火  day 04:00 (平旦, its 陽中之陽)   night 20:00 (黃昏)
"   金  day 04:00 (平旦)                 night 12:00 (日中, its 陽中之陰)
"   水  day 04:00 (平旦)                 night 20:00 (合夜, its 陰中之陰)
"   土  day 04:00 (平旦)                 night 20:00 (黃昏)
" A role's element is that of its Seoulism color; roles without one (text,
" UI) turn with heaven like 土.
"
" Ground (background): always a yin element. Pine ink (水) at night, hanji
" paper (金) by day; the real sun only sets how far the ink has thinned
" (its elevation for the date and g:seoulism_location).

let s:COCKCROW = 2.0   " 雞鳴
let s:DAYBREAK = 4.0   " 平旦
let s:NOON = 12.0      " 日中
let s:DUSK = 20.0      " 黃昏

" Element -> [hour it takes the day's palette, hour it returns to night's].
let s:TURNS = {
      \ '木': [s:COCKCROW, s:DUSK],
      \ '火': [s:DAYBREAK, s:DUSK],
      \ '土': [s:DAYBREAK, s:DUSK],
      \ '金': [s:DAYBREAK, s:NOON],
      \ '水': [s:DAYBREAK, s:DUSK],
      \ '':   [s:DAYBREAK, s:DUSK],
      \ }

" Seoulism palette key -> element.
let s:ELEMENT = {
      \ 'vermilion': '火', 'error': '火',
      \ 'jade': '木', 'func': '木', 'emerald': '木', 'sky': '木', 'royal_blue': '木',
      \ 'ochre': '土', 'gold': '土',
      \ 'fg_bright': '金',
      \ 'muted_blue': '水', 'charcoal': '水',
      \ }

" Whether roles of element `el` ('' = none) are on the day's palette.
function! s:DayFor(el, hour) abort
  let [l:on, l:off] = get(s:TURNS, a:el, s:TURNS[''])
  return a:hour >= l:on && a:hour < l:off
endfunction

" 'day' or 'night' for roles without an element (text, UI): heaven's.
function! seoulism#twilight#Phase(hour) abort
  return s:DayFor('', a:hour) ? 'day' : 'night'
endfunction

" Palette of each element at `hour`: {'木': 'day', '火': 'night', ...}.
function! seoulism#twilight#Palettes(hour) abort
  let l:out = {}
  for l:el in ['木', '火', '土', '金', '水']
    let l:out[l:el] = s:DayFor(l:el, a:hour) ? 'day' : 'night'
  endfor
  return l:out
endfunction

" Seoulism hex -> element, read from colors/seoulism.vim once.
function! s:HexElements() abort
  if !exists('s:hex_el')
    let s:hex_el = {}
    let l:pal = seoulism#twilight#ParsePalette(s:root . '/colors/seoulism.vim')
    for [l:k, l:el] in items(s:ELEMENT)
      if has_key(l:pal, l:k)
        let s:hex_el[tolower(l:pal[l:k])] = l:el
      endif
    endfor
  endif
  return s:hex_el
endfunction

" Element of a highlight group, from its Seoulism foreground ('' if none).
function! seoulism#twilight#ElementOf(group) abort
  let l:a = get(get(s:Snapshot(), 'a', {}), a:group, {})
  return get(s:HexElements(), tolower(get(l:a, 'fg', '')), '')
endfunction

" Name of the 金匱真言論 quarter for an hour, for previews and :echo.
function! seoulism#twilight#Quarter(hour) abort
  let l:h = a:hour
  if l:h >= 2.0 && l:h < 4.0
    return '雞鳴至平旦 陰中之陽'
  elseif l:h >= 4.0 && l:h < 12.0
    return '平旦至日中 陽中之陽'
  elseif l:h >= 12.0 && l:h < 20.0
    return '日中至黃昏 陽中之陰'
  endif
  return '合夜至雞鳴 陰中之陰'
endfunction

" Sun elevation in degrees at apparent solar `hour`, latitude `lat`, day of
" year `doy` (declination after Cooper).
function! seoulism#twilight#Elevation(hour, lat, doy) abort
  let l:r = 3.14159265358979 / 180.0
  let l:decl = 23.44 * sin(2 * 3.14159265358979 * (284 + a:doy) / 365.0)
  let l:ha = 15.0 * (a:hour - 12.0)
  let l:se = sin(a:lat * l:r) * sin(l:decl * l:r)
        \ + cos(a:lat * l:r) * cos(l:decl * l:r) * cos(l:ha * l:r)
  return asin(l:se > 1.0 ? 1.0 : l:se < -1.0 ? -1.0 : l:se) / l:r
endfunction

" How far the background has been lit, 0 (ink) .. 1 (paper). With a
" location: from civil twilight (sun -6 deg) to the sun 10 deg up, along a
" smoothstep. Without one: the fixed dawn/dusk windows of Daylight().
function! seoulism#twilight#Light(hour, ...) abort
  let l:loc = seoulism#twilight#Location()
  if empty(l:loc)
    return seoulism#twilight#Daylight(a:hour)
  endif
  let l:doy = a:0 ? a:1 : str2nr(strftime('%j'))
  let l:e = seoulism#twilight#Elevation(a:hour, l:loc[0], l:doy)
  let l:x = (l:e + 6.0) / 16.0
  return s:Smooth(l:x < 0.0 ? 0.0 : l:x > 1.0 ? 1.0 : l:x)
endfunction

" Ink wash: ink `a` diluted toward paper `b` by `w` (0 = ink, 1 = paper).
" Transmittance multiplies (Beer-Lambert), i.e. geometric interpolation in
" linear light, so a half wash keeps the ink's own cast (pine-soot blue)
" instead of averaging into neutral grey.
function! seoulism#twilight#Wash(a, b, w) abort
  let l:p = s:HexToLin(a:a)
  let l:q = s:HexToLin(a:b)
  let l:out = []
  for l:i in range(3)
    let l:x = l:p[l:i] < 0.0001 ? 0.0001 : l:p[l:i]
    let l:y = l:q[l:i] < 0.0001 ? 0.0001 : l:q[l:i]
    call add(l:out, exp(log(l:x) * (1.0 - a:w) + log(l:y) * a:w))
  endfor
  return s:LinToHex(l:out)
endfunction

" Best WCAG contrast any color can reach against `bg`.
function! s:Best(bg) abort
  let l:y = s:Lum(a:bg)
  let l:hi = 1.05 / (l:y + 0.05)
  let l:lo = (l:y + 0.05) / 0.05
  return l:hi > l:lo ? l:hi : l:lo
endfunction

" Keep hue and chroma of `hex`, choose its lightness on the side of `bg`
" that the bg's polarity calls for (lighter ink on a dark-ish bg, darker on
" a light-ish one) so that its contrast against `bg` is exactly `goal`.
function! seoulism#twilight#AtContrast(hex, bg, goal) abort
  let l:lab = s:LinToLab(s:HexToLin(a:hex))
  let l:bl = s:LinToLab(s:HexToLin(a:bg))[0]
  let l:up = s:Lum(a:bg) < 0.179
  let [l:near, l:far] = [l:bl, l:up ? 1.0 : 0.0]
  if seoulism#twilight#Contrast(s:LabToHex([l:far, l:lab[1], l:lab[2]]), a:bg) <= a:goal
    return s:LabToHex([l:far, l:lab[1], l:lab[2]])
  endif
  for l:_ in range(20)
    let l:mid = (l:near + l:far) / 2
    if seoulism#twilight#Contrast(s:LabToHex([l:mid, l:lab[1], l:lab[2]]), a:bg) >= a:goal
      let l:far = l:mid
    else
      let l:near = l:mid
    endif
  endfor
  return s:LabToHex([l:far, l:lab[1], l:lab[2]])
endfunction

" Contrast a role should get against a bg that allows at most `reach`,
" given its contrast `c` in its home theme, whose strongest role has
" `cmax`. Unconstrained (reach >= cmax): unchanged. Constrained: all roles
" are compressed by one power curve, which keeps their order (先景後情:
" code ahead, comments receding) and lifts the weakest ones the most.
function! s:Goal(c, cmax, reach) abort
  if a:reach >= a:cmax || a:cmax <= 1.0
    return a:c
  endif
  let l:g = (a:reach - 1.0) / (a:cmax - 1.0)
  let l:x = (a:c - 1.0) / (a:cmax - 1.0)
  return 1.0 + (a:reach - 1.0) * pow(l:x < 0.0 ? 0.0 : l:x, l:g)
endfunction

let s:EMPTY = {'link': '', 'fg': '', 'bg': '', 'sp': '', 'attrs': ''}

" Colors for every highlight group at `hour` (apparent solar), optionally on
" day of year `doy`: {group: {'fg', 'bg', 'sp', 'attrs'}} ('' = NONE).
function! seoulism#twilight#Groups(hour, ...) abort
  let l:snap = s:Snapshot()
  if empty(l:snap)
    return {}
  endif
  let [l:A, l:B] = [l:snap.a, l:snap.b]
  let l:w = a:0 ? seoulism#twilight#Light(a:hour, a:1) : seoulism#twilight#Light(a:hour)
  let l:na = get(l:A, 'Normal', {'fg': '#b6b5a8', 'bg': '#111116'})
  let l:nb = get(l:B, 'Normal', {'fg': '#25231f', 'bg': '#f2f0ed'})
  let l:nbg = seoulism#twilight#Wash(l:na.bg, l:nb.bg, l:w)
  let l:hexel = s:HexElements()

  " Strongest role of each theme, against its own background.
  let l:cmax = {}
  for [l:k, l:T, l:n] in [['a', l:A, l:na], ['b', l:B, l:nb]]
    let l:cmax[l:k] = 1.0
    for l:e in values(l:T)
      if !empty(l:e.fg) && empty(l:e.link)
        let l:c = seoulism#twilight#Contrast(l:e.fg, empty(l:e.bg) ? l:n.bg : l:e.bg)
        let l:cmax[l:k] = l:c > l:cmax[l:k] ? l:c : l:cmax[l:k]
      endif
    endfor
  endfor

  let l:out = {}
  for l:g in uniq(sort(keys(l:A) + keys(l:B)))
    let l:a = get(l:A, l:g, s:EMPTY)
    let l:b = get(l:B, l:g, s:EMPTY)
    if !empty(l:a.link) && l:a.link ==# l:b.link
      continue
    endif
    " The role's element decides which palette it is on right now.
    let l:el = get(l:hexel, tolower(l:a.fg), '')
    let l:day = s:DayFor(l:el, a:hour)
    let l:k = l:day ? (has_key(l:B, l:g) ? 'b' : 'a') : (has_key(l:A, l:g) ? 'a' : 'b')
    let l:e = l:k ==# 'b' ? l:b : l:a
    let l:home = l:k ==# 'b' ? l:nb : l:na
    let l:bg = empty(l:a.bg) && empty(l:b.bg) ? '' : seoulism#twilight#Wash(
          \ empty(l:a.bg) ? l:na.bg : l:a.bg, empty(l:b.bg) ? l:nb.bg : l:b.bg, l:w)
    if l:g ==# 'Normal'
      let l:bg = l:nbg
    endif
    let l:fg = ''
    if !empty(l:e.fg) || l:g ==# 'Normal'
      let l:hfg = empty(l:e.fg) ? l:home.fg : l:e.fg
      let l:hbg = empty(l:e.bg) ? l:home.bg : l:e.bg
      let l:back = empty(l:bg) ? l:nbg : l:bg
      if l:back ==? l:hbg
        let l:fg = l:hfg
      else
        let l:c = seoulism#twilight#Contrast(l:hfg, l:hbg)
        let l:fg = seoulism#twilight#AtContrast(l:hfg, l:back,
              \ s:Goal(l:c, l:cmax[l:k], 0.95 * s:Best(l:back)))
      endif
    endif
    let l:out[l:g] = {'fg': l:fg, 'bg': l:bg, 'sp': l:e.sp, 'attrs': l:e.attrs,
          \ 'element': l:el, 'home': l:k, 'home_fg': empty(l:e.fg) ? l:home.fg : l:e.fg,
          \ 'home_c': seoulism#twilight#Contrast(empty(l:e.fg) ? l:home.fg : l:e.fg, empty(l:e.bg) ? l:home.bg : l:e.bg)}
  endfor
  return l:out
endfunction

" Apply Groups() for now. Called at the end of colors/seoulism.vim, after
" Seoulism's own highlights are defined (night palette in full dark needs
" nothing).
function! seoulism#twilight#Apply() abort
  let l:hour = seoulism#twilight#EffectiveHour()
  let g:seoulism_twilight_state = s:State(l:hour)
  if string(seoulism#twilight#Palettes(l:hour)) !~# 'day' && seoulism#twilight#Light(l:hour) <= 0.0
    call s:Export()
    return
  endif
  let l:groups = seoulism#twilight#Groups(l:hour)
  for [l:g, l:e] in items(l:groups)
    let l:id = hlID(l:g)
    if l:id && synIDtrans(l:id) != l:id
      execute 'hi! link' l:g 'NONE'
    endif
    execute 'hi' l:g
          \ 'gui=' . (empty(l:e.attrs) ? 'NONE' : l:e.attrs)
          \ 'guifg=' . (empty(l:e.fg) ? 'NONE' : l:e.fg)
          \ 'guibg=' . (empty(l:e.bg) ? 'NONE' : l:e.bg)
          \ 'guisp=' . (empty(l:e.sp) ? 'NONE' : l:e.sp)
  endfor
  if has_key(l:groups, 'Normal')
    let &background = s:Lum(l:groups.Normal.bg) >= 0.179 ? 'light' : 'dark'
  endif
  call s:Export()
endfunction

" Export the colors now in effect as g:seoulism_current_palette, in the keys
" the airline / lualine themes read (lightline blends its own palette).
function! s:Export() abort
  let l:F = {g, k -> synIDattr(synIDtrans(hlID(g)), k . '#', 'gui')}
  let l:Pick = {list -> get(filter(copy(list), '!empty(v:val)'), 0, '')}
  let g:seoulism_current_palette = {
        \ 'bg': l:F('Normal', 'bg'), 'fg_bright': l:F('Normal', 'fg'),
        \ 'fg_sub': l:Pick([l:F('StatusLineNC', 'fg'), l:F('Normal', 'fg')]),
        \ 'status_bg': l:Pick([l:F('StatusLine', 'bg'), l:F('Normal', 'bg')]),
        \ 'status_nc': l:Pick([l:F('StatusLineNC', 'bg'), l:F('Normal', 'bg')]),
        \ 'bg_sub': l:Pick([l:F('StatusLineNC', 'bg'), l:F('Normal', 'bg')]),
        \ 'bg_alt': l:Pick([l:F('CursorLine', 'bg'), l:F('Normal', 'bg')]),
        \ 'vermilion': l:Pick([l:F('Error', 'fg'), l:F('ErrorMsg', 'fg')]),
        \ 'emerald': l:Pick([l:F('DiffAdd', 'bg'), l:F('String', 'fg')]),
        \ 'ochre': l:Pick([l:F('DiffText', 'bg'), l:F('Number', 'fg')]),
        \ 'royal_blue': l:Pick([l:F('Visual', 'bg'), l:F('Constant', 'fg')]),
        \ 'jade': l:Pick([l:F('Special', 'fg'), l:F('Function', 'fg')]),
        \ 'charcoal': l:Pick([l:F('LineNr', 'fg'), l:F('Comment', 'fg')]),
        \ }
endfunction

" Same rules for a lightline palette: segment backgrounds are washed
" between Seoulism's and seoulism-intense's palettes, text keeps the home
" palette's hue and contrast.
function! seoulism#twilight#BlendLightline(pal) abort
  let l:lb = get(s:Snapshot(), 'lb', {})
  let l:hour = seoulism#twilight#EffectiveHour()
  let l:w = seoulism#twilight#Light(l:hour)
  let l:day = seoulism#twilight#Phase(l:hour) ==# 'day'
  if empty(l:lb) || (!l:day && l:w <= 0.0)
    return a:pal
  endif
  " Build fresh lists: lightline palettes share segment lists between modes
  " (insert.middle is normal.middle), so blending in place would wash the
  " same segment several times.
  let l:out = {}
  for [l:mode, l:parts] in items(a:pal)
    let l:out[l:mode] = {}
    for [l:part, l:segs] in items(l:parts)
      let l:other = get(get(l:lb, l:mode, {}), l:part, [])
      let l:new = []
      for l:i in range(len(l:segs))
        let l:sa = l:segs[l:i]
        if l:i >= len(l:other)
          call add(l:new, copy(l:sa))
          continue
        endif
        let l:sb = l:other[l:i]
        let l:sh = l:day ? l:sb : l:sa
        let l:bg = seoulism#twilight#Wash(l:sa[1], l:sb[1], l:w)
        let l:fg = l:bg ==? l:sh[1] ? l:sh[0] : seoulism#twilight#AtContrast(l:sh[0], l:bg,
              \ s:Goal(seoulism#twilight#Contrast(l:sh[0], l:sh[1]), 16.0, 0.95 * s:Best(l:bg)))
        call add(l:new, [l:fg, l:bg] + l:sa[2:3] + [get(l:sh, 4, '')])
      endfor
      let l:out[l:mode][l:part] = l:new
    endfor
  endfor
  return l:out
endfunction

" Raw snapshot of both colorschemes ({'a': seoulism, 'b': intense, 'lb':
" intense lightline palette}), for previews and debugging.
function! seoulism#twilight#Snapshot() abort
  return s:Snapshot()
endfunction
