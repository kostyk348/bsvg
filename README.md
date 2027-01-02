<p align="center"><img src="docs/icon.svg" width="88" height="88" alt="bsvg icon"></p>

<p align="center"><img src="docs/banner.svg" alt="bsvg" width="100%"></p>

<p align="center"><img src="docs/badge-blood.svg" alt="Blood 0.0.28"> <img src="docs/badge-version.svg" alt="version 0.10.0"> <img src="docs/badge-license.svg" alt="MIT"> <img src="docs/badge-deps.svg" alt="std only"> <img src="docs/badge-tests.svg" alt="tests green"></p>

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

# RIG editorial profile art (v0.10.0): hero with an orbital hub, numbered section strips,
# note plates, project dossiers (emblem = glyph or embedded PNG), real-data activity card,
# toolkit rack, link buttons and a footer plate.
bsvg rig-hero --title NAME [--subtitle ROLE] [--label KICKER] [--meta LINE] [--value TAGLINE] \
    [--tag A,B] [--labels NODE,NODE] [--icon NAME] [--accent #hex] [--static] -o FILE
bsvg rig-section --value 01 --label IDENTITY --title HEADING [--accent #hex] -o FILE
bsvg rig-note [--label KICKER] [--title HEADING] --lines "para|para" [--accent #hex] -o FILE
bsvg rig-card --value SERIAL --label KICKER --title TITLE --subtitle STACK --lines "desc" \
    --rows "Panel;row=tag;row=tag||Panel;row=tag" [--icon NAME] [--image PNG] [--accent #hex] -o FILE
bsvg rig-activity --title TITLE --meta RANGE --data "0,3,1,..." --labels "0:Dec,4:Jan" \
    --stats "CONTRIBUTIONS=3484;ACTIVE DAYS=133" [--label NOTE] [--value PEAK_IDX] [--accent #hex] -o FILE
bsvg rig-toolkit --title TITLE [--subtitle LINE] --lines "Heading::item,item::note||Heading2::item" \
    [--accent #hex] -o FILE
bsvg rig-link --label LABEL --value SUB [--icon NAME] [--color #hex] -o FILE
bsvg rig-footer --title NAME --subtitle ROLE --label SERIAL --value TAGLINE [--accent #hex] -o FILE
```

Icons (31): `agent-sidecar apass bgraph bharness bmail bmuse bscreen bstudio bsup bsvg btadd buring bweb tadd stepcore capsulecraft obeya brev eikon nosi sanguis mbscada bloom graph mail passport shield chip ring bolt radar cube`.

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
| `rig-hero` | 1200×540 RIG hero: kicker, two-line stencil name, role, chamfered chips, signal trace into an orbital hub (dial ticks, rotating arcs, hex emblem plate, skill-node pills wired to the ring), hazard band, meta + tagline |
| `rig-section` | 1200×148 numbered section strip: `01 / IDENTITY`, ghost index, display heading, accent rule |
| `rig-note` | paragraph plate: kicker + heading + wrapped paragraphs (`|`), measure 860px, 18px gap between paragraphs, height grows with text |
| `rig-card` | project dossier: emblem hexagon (glyph, or a PNG embedded as base64 `<image>` via `--image`), title, stack, wrapped description, `SCOPE` panel with bespoke vector art per icon (`mbscada` mimic, `capsulecraft` .eml stack, `tadd` canvas, `bloom` SDF shapes, `bmuse` artifacts, default oscilloscope), two feature panels from `--rows` |
| `rig-activity` | contribution heatmap (7 rows × weeks), 5 intensity levels, month labels with collision skip, MON/WED/FRI, 4 stat tiles, peak-cell ring (`--value`), legend |
| `rig-toolkit` | bento rack in two masonry columns; `--lines "Heading::item,item::note||…"`, items packed two per row and solo when wider than a column |
| `rig-link` | 244×64 chamfered link button: icon tile, label, sub label, chevron — wrap it in `<a>` in a README |
| `rig-footer` | 1200×150 footer plate: name, role, tagline, serial, deterministic barcode, hazard band |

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
- 31 unit tests (`blood test`) + `scripts/smoke.sh` (palette, measure, 31 icons static+animated, animated banner determinism/filters/measure/shrink, multi-series/negative/decimal charts, badge with icon, terminal, wave, ring, sparkline, labeled bars, heatmap, flow, deck, art badge, fonts, social card, rig banner/badge, rig editorial hero/section/note/card/activity/toolkit/link/footer incl. `--image` error path, `xmllint`).

## What's new in 0.10.0 — RIG editorial profile art

`editorial.blood` scales the RIG language (Signalis / Dead Space: steel plates, rivets, hazard stripes, bone stencil type, signal traces) up to an editorial GitHub profile — the whole header of [github.com/kostyk348](https://github.com/kostyk348) is generated by it (`scripts/profile.sh`):

- **`rig-hero`** — name block + orbital hub: 60 dial ticks, two rotating arcs (SMIL `animateTransform`), hex emblem plate, up to 9 stack-node pills on radius 214 with connectors, and a signal trace with one pulse that terminates on the ring. Animated by default (`--static` drops CSS/SMIL).
- **`rig-section`** — numbered strip (`01 / IDENTITY`), ghost index, display heading shrinking to fit, accent rule with tick marks.
- **`rig-note`** — paragraph plate with measured word wrap, 860px measure and real paragraph gaps; height grows with the text.
- **`rig-card`** — project dossier: kicker, emblem (icon glyph *or* a brand PNG embedded as base64 `<image>` inside the hexagon via `--image FILE` — mascots and app icons win over generated glyphs), title, stack line, wrapped description, `SCOPE // …` panel with bespoke vector art per icon, and two feature panels from `--rows "Panel;row=tag;row=tag||Panel;row=tag"`.
- **`rig-activity`** — real contribution heatmap: `--data` week-major counts, `--labels "0:Dec,4:Jan"` month positions (labels that would collide are skipped), five green intensity levels, MON/WED/FRI, four `--stats` tiles, peak-cell ring via `--value IDX`, legend.
- **`rig-toolkit`** — bento rack, two masonry columns, panels `Heading::item,item::note||…`, two items per row, items wider than a column take a full row alone.
- **`rig-link`** — 244×64 chamfered link button (4 fit a README row at GitHub's content width), icon tile + label + sub label + chevron.
- **`rig-footer`** — 1200×150 footer plate: name, role, tagline, serial, deterministic barcode, hazard band.
- New icon: **`bloom`** (SDF rosette — four circles fused around a solid core).
- **Repo README rollout** (`scripts/repo-rig.sh`, `scripts/rig-readme.awk`, `scripts/rollout-rig.sh`): decorates whole repositories — per repo it writes `docs/banner.svg` (`rig-banner`), `docs/badge-lang.svg` + `docs/badge-license.svg` (`rig-badge`), `docs/footer.svg` (`rig-footer`) and one `docs/sec-NN.svg` per `##` heading (`rig-section`), then rewrites README.md through `rig-readme.awk`: drops the old preamble (old banner, shields.io badges, badge rows), prints the `<!-- rig:header -->` block (banner + badges), replaces every `## Heading` with `<a name="sNN"></a>` + strip image and a `<p>` contents line, and appends the `<!-- rig:footer -->` block. READMEs with internal `#anchor` links keep their markdown headings (strips skipped, anchors stay valid). Idempotent; code fences are respected; Cyrillic headings work. `rollout-rig.sh` sparse-clones a list of repos, runs `repo-rig.sh`, commits and pushes.
- `scripts/profile.sh` regenerates every profile asset (hero, 6 sections, note, 5 cards, activity from the GitHub GraphQL contribution calendar via `gh` + `bjq`, toolkit, 4 buttons, footer), XML-validates them with `xmllint` and embeds brand PNGs downscaled to 168px.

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
