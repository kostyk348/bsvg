#!/bin/sh
# smoke.sh — end-to-end check of bsvg: every generator writes a valid, deterministic SVG.
#   BIN=./target/bsvg scripts/smoke.sh
set -eu

BIN="${BIN:-./target/bsvg}"
TMP="${TMPDIR:-/tmp}/bsvg-smoke.$$"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

fail() { echo "SMOKE FAIL: $*" >&2; exit 1; }
check_svg() {
  [ -s "$1" ] || fail "empty output $1"
  head -c 4 "$1" | grep -q '<svg' || fail "$1 does not start with <svg"
  tail -c 8 "$1" | grep -q '</svg>' || fail "$1 does not end with </svg>"
  if command -v xmllint >/dev/null 2>&1; then
    xmllint --noout "$1" 2> "$TMP/xml.err" || fail "xmllint rejected $1: $(cat "$TMP/xml.err")"
  fi
}

[ -x "$BIN" ] || fail "no binary at $BIN (build: blood build bsvg.main -o target/bsvg)"

echo "[1] palette, icon list, measure"
"$BIN" palette | grep -q '#46f2a0' || fail "palette"
"$BIN" icons | grep -q 'agent-sidecar' || fail "icons list"
[ "$("$BIN" measure --text abc --size 10)" = "18" ] || fail "measure ascii"
[ "$("$BIN" measure --text привет --size 10)" = "41" ] || fail "measure cyrillic"
[ "$("$BIN" measure --text 中文 --size 10)" = "20" ] || fail "measure wide"

echo "[2] every icon renders a standalone 64x64 SVG (static and animated)"
for name in $("$BIN" icons); do
  "$BIN" icon "$name" -o "$TMP/$name.svg" --size 128 --static > /dev/null || fail "icon $name"
  check_svg "$TMP/$name.svg"
  grep -q 'viewBox="0 0 64 64" width="128" height="128"' "$TMP/$name.svg" || fail "icon $name size"
  grep -q 'animation:breathe' "$TMP/$name.svg" && fail "static icon $name must not animate"
done
"$BIN" icon bsvg -o "$TMP/animated.svg" --animate > /dev/null || fail "animated icon"
grep -q 'animation:breathe' "$TMP/animated.svg" || fail "animated icon lacks pulse"
check_svg "$TMP/animated.svg"

echo "[3] banner: animation, filters, measured chips, title shrink, determinism"
"$BIN" banner --title "agent-sidecar" --subtitle "one binary, three backends" --tag "mcp,cdp,blood" --icon agent-sidecar -o "$TMP/banner.svg" > /dev/null || fail "banner"
check_svg "$TMP/banner.svg"
grep -q '@keyframes blink' "$TMP/banner.svg" || fail "banner animation"
grep -q 'linearGradient' "$TMP/banner.svg" || fail "banner gradient"
grep -q 'feTurbulence' "$TMP/banner.svg" && fail "banner must have no noise filter"
grep -q 'animation:blink' "$TMP/banner.svg" || fail "banner cursor"
grep -q '>agent-sidecar</text>' "$TMP/banner.svg" || fail "banner title"
grep -q 'width="53" height="30"' "$TMP/banner.svg" || fail "banner chip width is not measured"
"$BIN" banner --title "agent-sidecar" --subtitle "one binary, three backends" --tag "mcp,cdp,blood" --icon agent-sidecar -o "$TMP/banner2.svg" > /dev/null
cmp -s "$TMP/banner.svg" "$TMP/banner2.svg" || fail "banner is not deterministic"
"$BIN" banner --title "a-very-long-repository-name-that-would-overflow-the-banner-band-without-shrinking-at-all" --subtitle s --icon bsvg -o "$TMP/long.svg" > /dev/null
grep -q 'font-size="24"' "$TMP/long.svg" || fail "long title was not shrunk"
"$BIN" banner --title "static" --subtitle s --static -o "$TMP/static.svg" > /dev/null
grep -q '@keyframes' "$TMP/static.svg" && fail "--static banner still animates"

echo "[4] charts: multi-series, negatives, decimals, bar and line"
"$BIN" chart --type bar --data "-2.5,1,3.5,8; 4,2,-1,3" --title "mixed series" -o "$TMP/bar.svg" > /dev/null || fail "bar chart"
check_svg "$TMP/bar.svg"
grep -q '>mixed series</text>' "$TMP/bar.svg" || fail "bar title"
grep -q '>-2.5</text>' "$TMP/bar.svg" || fail "negative decimal label"
grep -q 'animation:grow' "$TMP/bar.svg" || fail "bar grow animation"
grep -q '>s2</text>' "$TMP/bar.svg" || fail "second series legend"
"$BIN" chart --type line --data "3,7.5,5,12" --title "trend" -o "$TMP/line.svg" > /dev/null || fail "line chart"
check_svg "$TMP/line.svg"
grep -q '<polyline points=' "$TMP/line.svg" || fail "line polyline"
grep -q 'animation:draw' "$TMP/line.svg" || fail "line draw animation"

echo "[5] badge (measured, with icon), terminal, wave, ring"
"$BIN" badge --label blood --value 0.0.28 --color '#46f2a0' --icon chip -o "$TMP/badge.svg" > /dev/null || fail "badge"
check_svg "$TMP/badge.svg"
grep -q '>BLOOD</text>' "$TMP/badge.svg" || fail "badge label"
grep -q 'translate(7.5 7.5) scale(0.27)' "$TMP/badge.svg" || fail "badge icon"
"$BIN" terminal --title "demo" --lines "bsvg --version;bsvg 0.2.0" -o "$TMP/term.svg" > /dev/null || fail "terminal"
check_svg "$TMP/term.svg"
grep -q 'clipPath id="clip0"' "$TMP/term.svg" || fail "terminal typing clip"
grep -q 'animation:blink' "$TMP/term.svg" || fail "terminal cursor"
"$BIN" wave --bars 48 -o "$TMP/wave.svg" > /dev/null || fail "wave"
check_svg "$TMP/wave.svg"
"$BIN" ring --value 73 --label "load" -o "$TMP/ring.svg" > /dev/null || fail "ring"
check_svg "$TMP/ring.svg"
grep -q '>73%</text>' "$TMP/ring.svg" || fail "ring percent"
grep -q '<animate attributeName="stroke-dasharray"' "$TMP/ring.svg" || fail "ring sweep animation"

echo "[6] errors are explained"
RC=0
"$BIN" chart --data "1,x" -o "$TMP/x.svg" > /dev/null 2> "$TMP/err" || RC=$?
[ "$RC" -eq 1 ] || fail "bad data exit $RC, want 1"
grep -q 'not a decimal' "$TMP/err" || fail "bad data message: $(cat "$TMP/err")"
RC=0
"$BIN" icon -o "$TMP/x.svg" > /dev/null 2> "$TMP/err2" || RC=$?
[ "$RC" -eq 1 ] || fail "icon without name exit $RC, want 1"
grep -q 'icon needs a NAME' "$TMP/err2" || fail "icon error: $(cat "$TMP/err2")"

echo "[7] v0.3.0 generators: sparkline, bars, heatmap, flow, deck"
"$BIN" icons | wc -w | grep -qx 31 || fail "icons count: $("$BIN" icons | wc -w)"
"$BIN" sparkline --data "1,4,2,5,3" --color "#ffb347" -o "$TMP/spark.svg" | grep -q 'wrote' || fail "sparkline"
grep -q '<polyline points=' "$TMP/spark.svg" || fail "sparkline polyline"
grep -q 'stroke="#ffb347"' "$TMP/spark.svg" || fail "sparkline color"
"$BIN" bars --labels "bmuse,bsvg,bgraph" --data "3,7,5" --static -o "$TMP/bars.svg" > /dev/null || fail "bars"
grep -q '>bsvg</text>' "$TMP/bars.svg" || fail "bars label"
grep -q '>7</text>' "$TMP/bars.svg" || fail "bars value"
grep -q '@keyframes' "$TMP/bars.svg" && fail "bars --static must not animate"
"$BIN" heatmap --data "0,1,2,3,4,5,2,1,0,4,3,2,1,5,4,3" --cols 8 --title activity -o "$TMP/heat.svg" > /dev/null || fail "heatmap"
grep -q '>ACTIVITY</text>' "$TMP/heat.svg" || fail "heatmap title"
grep -q 'fill="#46f2a0"' "$TMP/heat.svg" || fail "heatmap hot cell"
grep -q 'fill="#0d141c"' "$TMP/heat.svg" || fail "heatmap zero cell"
"$BIN" flow --labels "scan,parse,build,test,ship" --accent "#46f2a0" -o "$TMP/flow.svg" > /dev/null || fail "flow"
grep -q '>parse</text>' "$TMP/flow.svg" || fail "flow step"
grep -q 'animation:dash' "$TMP/flow.svg" || fail "flow dash animation"
"$BIN" deck --title bsvg --subtitle "SVG generator in Blood" --tag svg,blood,cli --icon bsvg -o "$TMP/deck.svg" > /dev/null || fail "deck"
grep -q 'viewBox="0 0 1200 630"' "$TMP/deck.svg" || fail "deck size"
grep -q 'github.com/kostyk348/bsvg' "$TMP/deck.svg" || fail "deck footer"
for newicon in buring bsup bstudio bolt radar cube; do
  "$BIN" icon "$newicon" --size 64 --animate -o "$TMP/i-$newicon.svg" > /dev/null || fail "icon $newicon"
done
if command -v xmllint > /dev/null 2>&1; then
  for f in spark bars heat flow deck; do xmllint --noout "$TMP/$f.svg" || fail "xmllint $f"; done
  for newicon in buring bsup bstudio bolt radar cube; do xmllint --noout "$TMP/i-$newicon.svg" || fail "xmllint icon $newicon"; done
fi
RC=0
"$BIN" bars --labels "a" -o "$TMP/x.svg" > /dev/null 2> "$TMP/err3" || RC=$?
[ "$RC" -eq 1 ] || fail "bars without data exit $RC, want 1"
grep -q 'bars needs --labels' "$TMP/err3" || fail "bars error: $(cat "$TMP/err3")"

echo "SMOKE OK (bsvg: 20 icons, animated banner, multi-series charts, badge, terminal, wave, ring, measure, sparkline, bars, heatmap, flow, deck)"

echo "[8] v0.6/0.7: art badge, fonts, social card, rig style"
"$BIN" fonts | grep -q 'pixel' || fail "fonts list"
"$BIN" fonts | grep -q 'slab' || fail "fonts slab"
"$BIN" badge --label version --value 0.7.0 --color "#46f2a0" --icon bsvg -o "$TMP/art.svg" > /dev/null || fail "art badge"
grep -q 'animation:shimmer' "$TMP/art.svg" || fail "badge shimmer"
grep -q 'url(#bdots)' "$TMP/art.svg" || fail "badge dots"
"$BIN" banner --title demo --subtitle "font" --icon bsvg --font-preset display -o "$TMP/font.svg" > /dev/null || fail "font preset"
grep -q 'font-family="Orbitron' "$TMP/font.svg" || fail "display font applied"
"$BIN" banner --title demo --subtitle "font" --icon bsvg --font "Comic Neue, sans-serif" -o "$TMP/font2.svg" > /dev/null || fail "--font"
grep -q 'font-family="Comic Neue, sans-serif"' "$TMP/font2.svg" || fail "--font stack applied"
"$BIN" social --title bsvg --subtitle "SVG generator" --tag svg,blood --icon bsvg --static -o "$TMP/social.svg" > /dev/null || fail "social"
grep -q 'viewBox="0 0 1280 640"' "$TMP/social.svg" || fail "social size"
"$BIN" rig-badge --label license --value MIT --color "#ff8a1f" --icon shield -o "$TMP/rigb.svg" > /dev/null || fail "rig-badge"
grep -q 'url(#haz)' "$TMP/rigb.svg" || fail "rig badge hazard"
"$BIN" rig-banner --title "Konstantin Parashchuk" --subtitle "Automation engineer" --tag rust,c --icon chip --accent "#c1121f" --label "// RIG" -o "$TMP/rig.svg" > /dev/null || fail "rig-banner"
grep -q 'animation:blink' "$TMP/rig.svg" || fail "rig banner blink"
grep -q 'url(#haz)' "$TMP/rig.svg" || fail "rig banner hazard"
if command -v xmllint > /dev/null 2>&1; then
  for f in art font font2 social rigb rig; do xmllint --noout "$TMP/$f.svg" || fail "xmllint $f"; done
fi
RC=0
"$BIN" banner --title x --font-preset nope -o "$TMP/x.svg" > /dev/null 2> "$TMP/err4" || RC=$?
[ "$RC" -eq 2 ] || fail "bad font preset exit $RC, want 2"
grep -q 'unknown font preset' "$TMP/err4" || fail "font preset error: $(cat "$TMP/err4")"

echo "[9] v0.10.0 editorial: hero, section, note, card (+ image), activity, toolkit, link, footer"
"$BIN" rig-hero --title "Konstantin Parashchuk" --subtitle "Automation engineer" --label "// GITHUB" --meta "MSc LETI 2025" --value "learning by building" --tag automation,scada --labels "RUST,C,MODBUS" --icon chip --accent "#c1121f" --static -o "$TMP/hero.svg" > /dev/null || fail "rig-hero"
check_svg "$TMP/hero.svg"
grep -q 'viewBox="0 0 1200 540"' "$TMP/hero.svg" || fail "hero size"
grep -q '>PARASHCHUK</text>' "$TMP/hero.svg" || fail "hero name"
grep -q '>MODBUS</text>' "$TMP/hero.svg" || fail "hero node"
grep -q 'animateTransform' "$TMP/hero.svg" && fail "hero --static must not animate"
"$BIN" rig-hero --title "A B" --subtitle r --label k --meta m --value t --labels X --icon chip --accent "#c1121f" -o "$TMP/hero2.svg" > /dev/null || fail "hero animated"
grep -q 'animateTransform' "$TMP/hero2.svg" || fail "hero animation missing"
"$BIN" rig-section --value 01 --label IDENTITY --title "Hello, I'm Konstantin." --accent "#c1121f" -o "$TMP/sec.svg" > /dev/null || fail "rig-section"
check_svg "$TMP/sec.svg"
grep -q 'viewBox="0 0 1200 148"' "$TMP/sec.svg" || fail "section size"
grep -q '>/ IDENTITY</text>' "$TMP/sec.svg" || fail "section kicker"
"$BIN" rig-note --label ABOUT --title "Control engineer, then builder." --lines "one two|three four" --accent "#c1121f" -o "$TMP/note.svg" > /dev/null || fail "rig-note"
check_svg "$TMP/note.svg"
grep -q '>Control engineer, then builder.</text>' "$TMP/note.svg" || fail "note title"
"$BIN" rig-card --value "01 // repo" --label "01 / DESKTOP TOOL" --title mbSCADA --subtitle "Rust" --lines "desc" --rows "Panel;row=tag;row2=tag2||Panel B;row3=tag3" --icon mbscada --accent "#ff8a1f" -o "$TMP/card.svg" > /dev/null || fail "rig-card"
check_svg "$TMP/card.svg"
grep -q '>Panel B</text>' "$TMP/card.svg" || fail "card panel"
grep -q '<image ' "$TMP/card.svg" && fail "card without --image must not embed an image"
RC=0
"$BIN" rig-card --value x --label l --title t --subtitle s --lines d --rows "P;r=t" --image /nonexistent/bsvg.png -o "$TMP/card2.svg" > /dev/null 2> "$TMP/err5" || RC=$?
[ "$RC" -eq 1 ] || fail "card missing image exit $RC, want 1"
grep -q 'cannot read image' "$TMP/err5" || fail "card missing image message: $(cat "$TMP/err5")"
"$BIN" rig-activity --title "Public contributions" --meta "range · UTC" --data "0,1,4,18,0,0,0,3,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0" --labels "0:Jan,2:Mar" --stats "CONTRIBUTIONS=42;ACTIVE DAYS=4" --label "streak 3" --value 3 --accent "#46f2a0" -o "$TMP/act.svg" > /dev/null || fail "rig-activity"
check_svg "$TMP/act.svg"
grep -q '>CONTRIBUTIONS</text>' "$TMP/act.svg" || fail "activity tile"
grep -q '>MON</text>' "$TMP/act.svg" || fail "activity weekday"
"$BIN" rig-toolkit --title "Skills" --subtitle s --lines "Languages::Rust,C,C++,Blood||Protocols::Modbus,OPC UA" --accent "#c1121f" -o "$TMP/tk.svg" > /dev/null || fail "rig-toolkit"
check_svg "$TMP/tk.svg"
grep -q '>Protocols</text>' "$TMP/tk.svg" || fail "toolkit panel"
"$BIN" rig-link --label Website --value "kostyk348.github.io" --icon bweb --color "#ff8a1f" -o "$TMP/link.svg" > /dev/null || fail "rig-link"
check_svg "$TMP/link.svg"
grep -q 'viewBox="0 0 244 64"' "$TMP/link.svg" || fail "link size"
"$BIN" rig-footer --title "Konstantin Parashchuk" --subtitle "Automation engineer" --label "KOSTYA.P // RIG-LINK" --value "learning by building" --accent "#c1121f" -o "$TMP/foot.svg" > /dev/null || fail "rig-footer"
check_svg "$TMP/foot.svg"
grep -q '>LEARNING BY BUILDING</text>' "$TMP/foot.svg" || fail "footer tagline"
"$BIN" icon bloom --size 64 --static -o "$TMP/i-bloom.svg" > /dev/null || fail "bloom icon"
check_svg "$TMP/i-bloom.svg"
if command -v xmllint > /dev/null 2>&1; then
  for f in hero sec note card act tk link foot; do xmllint --noout "$TMP/$f.svg" || fail "xmllint $f"; done
fi

echo "SMOKE OK v0.10.0 (31 icons, art badges, fonts, social card, rig banner/badge, rig editorial hero/section/note/card/activity/toolkit/link/footer)"
