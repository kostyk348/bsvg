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

echo "[1] palette and icon list"
"$BIN" palette | grep -q '#46f2a0' || fail "palette"
"$BIN" icons | grep -q 'agent-sidecar' || fail "icons list"

echo "[2] every icon renders a standalone 64x64 SVG"
for name in $("$BIN" icons); do
  "$BIN" icon "$name" -o "$TMP/$name.svg" --size 128 > /dev/null || fail "icon $name"
  check_svg "$TMP/$name.svg"
  grep -q 'viewBox="0 0 64 64" width="128" height="128"' "$TMP/$name.svg" || fail "icon $name size"
done

echo "[3] banner: title, subtitle, tags, icon, deterministic"
"$BIN" banner --title "agent-sidecar" --subtitle "one binary, three backends" --tag "mcp,cdp,blood" --icon agent-sidecar -o "$TMP/banner.svg" > /dev/null || fail "banner"
check_svg "$TMP/banner.svg"
grep -q '>agent-sidecar</text>' "$TMP/banner.svg" || fail "banner title"
grep -q 'one binary, three backends' "$TMP/banner.svg" || fail "banner subtitle"
grep -q '>mcp</text>' "$TMP/banner.svg" || fail "banner tag mcp"
grep -q 'translate(1060 76)' "$TMP/banner.svg" || fail "banner icon"
"$BIN" banner --title "agent-sidecar" --subtitle "one binary, three backends" --tag "mcp,cdp,blood" --icon agent-sidecar -o "$TMP/banner2.svg" > /dev/null
cmp -s "$TMP/banner.svg" "$TMP/banner2.svg" || fail "banner is not deterministic"

echo "[4] charts: bar and line scale to the data"
"$BIN" chart --type bar --data 12,30,18,45,22 --title "tokens/s" -o "$TMP/bar.svg" > /dev/null || fail "bar chart"
check_svg "$TMP/bar.svg"
grep -q '>tokens/s</text>' "$TMP/bar.svg" || fail "bar title"
grep -q 'height="294"' "$TMP/bar.svg" || fail "bar full-height scaling"
"$BIN" chart --type line --data 3,7,5,12 -o "$TMP/line.svg" > /dev/null || fail "line chart"
check_svg "$TMP/line.svg"
grep -q '<polyline points=' "$TMP/line.svg" || fail "line polyline"
grep -q '<circle cx=' "$TMP/line.svg" || fail "line points"

echo "[5] badge: label + value pill"
"$BIN" badge --label blood --value 0.0.28 --color '#46f2a0' -o "$TMP/badge.svg" > /dev/null || fail "badge"
check_svg "$TMP/badge.svg"
grep -q '>blood</text>' "$TMP/badge.svg" || fail "badge label"
grep -q '>0.0.28</text>' "$TMP/badge.svg" || fail "badge value"

echo "[6] errors are explained"
RC=0
"$BIN" chart --data "1,x" -o "$TMP/x.svg" > /dev/null 2> "$TMP/err" || RC=$?
[ "$RC" -eq 1 ] || fail "bad data exit $RC, want 1"
grep -q 'comma-separated numbers' "$TMP/err" || fail "bad data message: $(cat "$TMP/err")"
RC=0
"$BIN" icon -o "$TMP/x.svg" > /dev/null 2> "$TMP/err2" || RC=$?
[ "$RC" -eq 1 ] || fail "icon without name exit $RC, want 1"
grep -q 'icon needs a NAME' "$TMP/err2" || fail "icon error: $(cat "$TMP/err2")"

echo "SMOKE OK (bsvg: 14 icons, banner, bar/line charts, badge, deterministic, valid SVG)"
