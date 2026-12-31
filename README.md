<p align="center"><img src="docs/icon.svg" width="88" height="88" alt="bsvg icon"></p>

<p align="center"><img src="docs/banner.svg" alt="bsvg" width="100%"></p>

<p align="center"><img src="docs/badge-blood.svg" alt="Blood 0.0.28"> <img src="docs/badge-version.svg" alt="version 0.5.0"> <img src="docs/badge-license.svg" alt="MIT"> <img src="docs/badge-deps.svg" alt="std only"> <img src="docs/badge-tests.svg" alt="tests green"></p>

# bsvg

**SVG generator in Blood: animated neon banners, geometric icons, multi-series charts, badges, typing terminal cards, waveforms and progress rings — zero dependencies, deterministic output.**

`bsvg` is a single native binary (Blood 0.0.28, `std` only). Palette: deep graphite `#070b10`, panel `#0d141c`, line `#1c2a38`, ink `#e8f1f2`, muted `#7d92a3`, phosphor green `#46f2a0`, amber `#ffb347`, ice cyan `#5fd7ff`, coral `#ff5f6d`, violet `#9d7bff` — monospace type, grid, glow and scanlines, no filler gradients.

## Build and run

```sh
blood check .
blood test
blood build bsvg.main -o target/bsvg

bsvg icon NAME -o FILE [--size N] [--animate]
bsvg icons
bsvg banner --title T [--subtitle S] [--tag A,B] [--icon NAME] [--accent #hex] [--static] -o FILE
bsvg chart --data "1,2,3" | "1,2;3,4" [--type bar|line] [--title T] [--static] -o FILE
bsvg badge --label TEXT --value TEXT [--color #hex] [--icon NAME] -o FILE
bsvg terminal --title T [--lines "cmd;out;cmd;out"] [--accent #hex] [--static] -o FILE
bsvg wave --bars 48 [--color #hex] [--static] -o FILE
bsvg ring --value 73 [--label TEXT] [--color #hex] [--static] -o FILE
bsvg measure --text TEXT [--size N]
bsvg palette
bsvg help | --version
```

Icons: `agent-sidecar bmuse bharness bscreen bweb btadd bsvg tadd graph mail passport shield chip ring`.

### What each generator does

| Generator | Output |
| --- | --- |
| `icon` | 64×64 viewBox glyph on a rounded graphite tile; `--animate` adds a pulse (`@keyframes`) |
| `banner` | 1280×320: gradient + 32px grid + radial glow + `feGaussianBlur`/`feTurbulence` filters, **animated scanline and blinking cursor**, accent bar, title auto-shrunk to fit the 900px band, subtitle, tag chips measured from text, icon 2.6×, version stamp. `--static` drops all animation |
| `chart` | 760×440: **multi-series** (`--data "1,2;3,4"`), **negative and decimal values** (`-2.5, 0.07`), grouped bars or lines with legend, 4 y-grid lines, zero line, `grow`/`draw` animations |
| `badge` | pill sized from measured text, optional icon (`--icon chip`), dark label cell + colored value cell |
| `terminal` | 760×360 terminal window with title bar and traffic dots; prompt/output lines **type out** via SMIL `<animate attributeName="width">` inside `clipPath`, blinking block cursor |
| `wave` | 760×200 deterministic waveform bars with glow filter and a drifting scan column |
| `ring` | 260×260 progress ring, percentage and label, animated `stroke-dasharray` sweep, glow |
| `measure` | prints the estimated advance width of a string at a font size (ASCII 0.60em, Cyrillic 0.68em, CJK 1.00em, bold +4%) |

### Real output

```sh
$ bsvg measure --text "привет, world" --size 16
132

$ bsvg banner --title "agent-sidecar" --subtitle "one binary, three backends · 27 MCP tools" \
    --tag "mcp,cdp,blood" --icon agent-sidecar -o docs/banner.svg
wrote docs/banner.svg (4420 bytes SVG)

$ bsvg chart --data "-2.5,1,3.5,8; 4,2,-1,3" --title "mixed series" -o chart.svg
wrote chart.svg (3996 bytes SVG)

$ bsvg terminal --title "agent-sidecar demo" \
    --lines "bsvg --version;bsvg 0.2.0;bsvg banner --title demo -o demo.svg;wrote demo.svg (3043 bytes SVG)" \
    -o docs/demo.svg
wrote docs/demo.svg (3251 bytes SVG)

$ bsvg ring --value 73 --label "context used" --color '#5fd7ff' -o ring.svg
wrote ring.svg (1744 bytes SVG)

$ bsvg wave --bars 64 -o wave.svg
wrote wave.svg (6666 bytes SVG)
```

Every file validates with `xmllint --noout` (checked in `scripts/smoke.sh`) and two runs produce byte-identical output (no clock, no random).

The same `bsvg` generated `docs/icon.svg`, `docs/banner.svg`, `docs/badge-*.svg` and `docs/demo.svg` for all toolbox repositories (agent-sidecar, bmuse, bharness, bscreen, bweb, btadd, bsvg) — see `scripts/decorate.sh`.

## How it works

```
bsvg (one binary, std only)
  ├─ measure()      byte-level width estimate (ASCII / Cyrillic / CJK, bold factor)
  ├─ parse_scaled() fixed-point x100 parser + fmt_scaled(): signed decimals, no floats
  ├─ icon_body()    14 hand-written geometric glyphs on a 64x64 viewBox
  ├─ banner_svg()   gradient, grid pattern, glow + noise filters, animated scan/cursor, measured chips
  ├─ chart_svg()    multi-series geometry: min/max incl. 0, y_px(), legend, bars or polylines
  ├─ badge_svg()    measured pill with optional icon
  ├─ terminal_svg() clipPath + SMIL width animation per line, staggered begin, blinking cursor
  ├─ wave_svg()     deterministic bars (modular harmonics), glow filter, drifting column
  └─ ring_svg()     circumference 603.2 -> tenths, animated stroke-dasharray, glow
```

## Limits and boundaries

- Animations are CSS `@keyframes` and SMIL `<animate>` inside the SVG. They run in browsers (including `<img src="*.svg">`), but some renderers and SVG sanitizers strip them — use `--static` for guaranteed static output. A static renderer that ignores `<animate>` still shows the final state because the base attributes hold the end values (terminal lines have full clip width).
- Text width is still an estimate (`bsvg measure`), not glyph metrics: monospace fonts render close to it, proportional fallbacks can overflow. Chips, badges and banner titles use the estimate; the banner shrinks its title down to 24px to fit.
- Charts: one y-axis, up to five series colors cycling, up to two decimal places (fixed-point hundredths — no floats), no x-axis labels, no tooltips; `--data` values per series must be equal length.
- Filters are limited to `feGaussianBlur`, `feTurbulence`/`feColorMatrix` noise and `feMerge`; no SVG masks other than `clipPath`.
- Fonts are declared as `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace`.
- 17 unit tests (`blood test`) + `scripts/smoke.sh` (palette, measure, 20 icons static+animated, animated banner determinism/filters/measure/shrink, multi-series/negative/decimal charts, badge with icon, terminal, wave, ring, sparkline, labeled bars, heatmap, flow, deck, error paths, `xmllint`).

## What's new in 0.6.0 – 0.7.0

- **Art badges** (`badge`): 32px pill with a gradient edge, halftone dot pattern, animated shimmer, glow filter on the value, four-point sparkle and an icon medallion; label is uppercase stencil, width measured from text.
- **Fonts**: 12 presets (`bsvg fonts`): `mono sans serif display cyber pixel condensed hand techno gothic rounded slab`; `--font "Family, fallback"` accepts any stack, `--font-preset NAME` picks a preset. Every drawing command honours it (the stack replaces `ui-monospace,…` in every `<text>`).
- **Social preview** (`social`): 1280×640 card (2:1) for GitHub's social preview. GitHub has **no API** to upload it — `scripts/social.sh` renders `docs/social-preview.png` with `rsvg-convert` (all cards < 100 KB, 1280×640), and `scripts/set-social.sh check|open <repo>|list` audits `usesCustomOpenGraphImage` via GraphQL and opens the Settings page for the manual upload.
- **RIG style** (`rig-banner`, `rig-badge`): Signalis / Dead Space industrial look — steel plate gradient, hazard stripes, rivets, bone stencil label, signal-trace polyline, hex icon plate. Used for the GitHub profile banner and badges.

## What's new in 0.5.0

Redesigned icons and banner — no slop:

- **Icons**: flat panel tile with a hairline border and a clean geometric glyph: uniform 2.6px stroke, round caps, one accent colour, a single solid focal dot, geometry on the 64px grid. The halo, grid, sheen, corner ticks, glow filter and blinking dots are gone; `--animate` adds a slow `breathe` (opacity 0.82↔1.0) instead of a pulsing glow. All 20 glyphs were redrawn (`agent-sidecar bmuse bharness bscreen bweb btadd bsvg tadd graph mail passport shield chip ring buring bsup bstudio bolt radar cube`).
- **Banner**: flat graphite with a fine 40px grid, accent rail and hairline fade, title with blinking cursor, subtitle, measured chips, and the glyph in a bordered 112px tile. The noise filter (`feTurbulence`), blur blob and scanline are gone; the output is smaller and renders identically everywhere.

## What was new in 0.4.0

- **Icons, cooler**: every icon now gets a radial halo, faint grid, diagonal sheen, corner ticks, a glow filter on the glyph and two blinking status dots (animated); glyphs for `bsvg`, `graph`, `mail`, `passport`, `buring` and `bsup` were redrawn with more detail.
- **One banner per repo**: `decorate.sh` now emits a single `docs/banner.svg` per repository (the separate deck is no longer embedded in README headers).
- **Licenses**: the Blood toolbox repositories are MIT (see LICENSE); `decorate.sh` takes the license as a parameter and `decorate-legacy.sh` swaps shields.io badges in tadd, stepcore and CapsuleCraft for bsvg-generated ones.

## What was new in 0.3.0

Five more generators and six more icons, same palette and zero dependencies:

```sh
bsvg sparkline --data "1,3,2,5,4" [--color #hex] -o FILE
bsvg bars --labels "a,b,c" --data "3,7,5" [--color #hex] [--static] -o FILE
bsvg heatmap --data "0,3,1,5,2" [--cols 12] [--title T] [--static] -o FILE
bsvg flow --labels "parse,build,test,ship" [--accent #hex] [--static] -o FILE
bsvg deck --title T [--subtitle S] [--tag A,B] [--icon NAME] [--accent #hex] [--static] -o FILE
```

- **sparkline** — 240×60 inline polyline + area + end dot, any signed decimals.
- **bars** — horizontal labeled bars (labels measured, values formatted via `fmt_scaled`, grow animation optional).
- **heatmap** — contribution-style grid of five intensity levels, configurable `--cols`, staggered fade-in.
- **flow** — pipeline of measured boxes joined by arrows with animated dashes.
- **deck** — 1200×630 social card: grid, glow, scanline, auto-shrunk title, chips, big icon, repo footer.
- **icons** — `buring bsup bstudio bolt radar cube` (20 total).

## Provenance

Built for the Blood toolbox of this workspace: every repository banner, icon, badge and terminal demo is generated by `bsvg` itself — one Blood binary instead of hand-drawn SVGs or an external generator.

## License

MIT — see [LICENSE](LICENSE).
