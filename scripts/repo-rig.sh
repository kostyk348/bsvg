#!/bin/sh
# repo-rig.sh — RIG editorial decoration for one repository working copy (bsvg 0.10.x).
#
#   repo-rig.sh DIR NAME BRANCH LANG LICENSE ACCENT ICON TAGLINE TAGS ALT
#
# Writes docs/{banner.svg,badge-lang.svg[,badge-license.svg],footer.svg,sec-NN.svg}
# and rewrites README.md through rig-readme.awk (header block, section strips when the README
# has no internal #anchor links, contents line, footer block). Idempotent.
set -eu

DIR="${1:?dir}"; NAME="${2:?name}"; BR="${3:?branch}"; LANG="${4:-}"; LIC="${5:--}"
ACCENT="${6:?accent}"; ICON="${7:?icon}"; TAGLINE="${8:-}"; TAGS="${9:--}"; ALT="${10:-$NAME}"
HERE="$(cd "$(dirname "$0")" && pwd)"
BIN="${BSVG:-$HERE/../target/bsvg}"

[ -x "$BIN" ] || { echo "repo-rig: no bsvg at $BIN" >&2; exit 2; }
[ -f "$DIR/README.md" ] || { echo "repo-rig: $DIR/README.md missing" >&2; exit 2; }
cd "$DIR"
mkdir -p docs

TMP="${TMPDIR:-/tmp}/repo-rig.$$"
mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

NAMEUP=$(printf '%s' "$NAME" | tr 'a-z' 'A-Z')

# ---- banner: RIG 1280x320
"$BIN" rig-banner --title "$NAME" --subtitle "$TAGLINE" --tag "$TAGS" --icon "$ICON" \
  --accent "$ACCENT" --label "RIG // $NAME" -o docs/banner.svg > /dev/null

# ---- badges (honest facts only: language when GitHub detects one, licence when the repo has one)
BADGES=""
if [ -n "$LANG" ] && [ "$LANG" != "-" ]; then
  "$BIN" rig-badge --label language --value "$LANG" --color "$ACCENT" --icon chip \
    -o docs/badge-lang.svg > /dev/null
  BADGES="docs/badge-lang.svg|Language: $LANG"
else
  rm -f docs/badge-lang.svg
fi
if [ "$LIC" != "-" ]; then
  "$BIN" rig-badge --label license --value "$LIC" --color "#ff8a1f" --icon shield \
    -o docs/badge-license.svg > /dev/null
  BADGES="${BADGES:+$BADGES;}docs/badge-license.svg|License: $LIC"
else
  rm -f docs/badge-license.svg
fi

# ---- footer plate
"$BIN" rig-footer --title "$NAME" --subtitle "$TAGLINE" --label "RIG-LINK // $NAME // $BR" \
  --value "the tree is the source of truth" --accent "$ACCENT" -o docs/footer.svg > /dev/null

# ---- section strips: only when the README has no internal #anchor links (they would break)
if grep -q '](#[^)]*)' README.md 2>/dev/null; then
  STRIPS=0
else
  STRIPS=1
fi

# strip old generated strips so a rerun does not leave orphans behind
rm -f docs/sec-[0-9][0-9].svg
: > "$TMP/sections.tsv"

awk -v repo="$NAME" -v repo_u="$NAMEUP" -v alt="$ALT" -v footer_alt="$NAME — RIG-LINK" \
    -v badges="$BADGES" -v strips="$STRIPS" -v sections="$TMP/sections.tsv" \
    -f "$HERE/rig-readme.awk" README.md > "$TMP/README.md"
mv "$TMP/README.md" README.md

if [ "$STRIPS" = "1" ] && [ -s "$TMP/sections.tsv" ]; then
  while IFS="$(printf '\t')" read -r nn title; do
    [ -n "$nn" ] || continue
    clean=$(printf '%s' "$title" | LC_ALL=C sed -e 's/[\xF0-\xF4][\x80-\xBF][\x80-\xBF][\x80-\xBF]//g' -e 's/[[:space:]][[:space:]]*/ /g')
    clean=$(printf '%s' "$clean" | awk '{ if (length($0) > 70) { s = substr($0, 1, 70); sub(/[^ ]*$/, "", s); s = s "…"; print s } else print }')
    "$BIN" rig-section --value "$nn" --label "$NAMEUP" --title "$clean" --accent "$ACCENT" \
      -o "docs/sec-$nn.svg" > /dev/null
  done < "$TMP/sections.tsv"
fi

# ---- validate every generated SVG
for f in docs/banner.svg docs/badge-lang.svg docs/footer.svg docs/sec-*.svg docs/badge-license.svg docs/badge.svg; do
  [ -f "$f" ] || continue
  xmllint --noout "$f" || { echo "repo-rig: xmllint rejected $f" >&2; exit 1; }
done
echo "repo-rig: $NAME strips=$STRIPS sections=$(wc -l < "$TMP/sections.tsv" | tr -d ' ')"
