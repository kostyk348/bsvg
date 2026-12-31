#!/bin/sh
# decorate.sh — generate docs/icon.svg, docs/banner.svg and badges with bsvg and
# prepend a README header to every toolbox repository.
set -eu
REPOS="$HOME/.hermes/profiles/forgessa/workspace/repos"
BSVG="$REPOS/bsvg/target/bsvg"

decorate() {
  name="$1"; title="$2"; subtitle="$3"; tags="$4"; icon="$5"; accent="$6"; deps="$7"
  dir="$REPOS/$name"
  [ -d "$dir" ] || { echo "skip $name (no dir)"; return 0; }
  mkdir -p "$dir/docs"
  "$BSVG" icon "$icon" -o "$dir/docs/icon.svg" --size 96 > /dev/null
  "$BSVG" banner --title "$title" --subtitle "$subtitle" --tag "$tags" --icon "$icon" --accent "$accent" -o "$dir/docs/banner.svg" > /dev/null
  "$BSVG" badge --label blood --value "0.0.28" --color "#46f2a0" -o "$dir/docs/badge-blood.svg" > /dev/null
  "$BSVG" badge --label license --value "MITPA-1.3" --color "#ffb347" -o "$dir/docs/badge-license.svg" > /dev/null
  "$BSVG" badge --label deps --value "$deps" --color "#5fd7ff" -o "$dir/docs/badge-deps.svg" > /dev/null
  if ! grep -q 'docs/banner.svg' "$dir/README.md"; then
    hdr="$dir/.readme-header.tmp"
    {
      printf '<p align="center"><img src="docs/icon.svg" width="88" height="88" alt="%s icon"></p>\n\n' "$name"
      printf '<p align="center"><img src="docs/banner.svg" alt="%s" width="100%%"></p>\n\n' "$name"
      printf '<p align="center"><img src="docs/badge-blood.svg" alt="Blood 0.0.28"> <img src="docs/badge-license.svg" alt="MITPA-1.3"> <img src="docs/badge-deps.svg" alt="%s"></p>\n\n' "$deps"
    } > "$hdr"
    cat "$hdr" "$dir/README.md" > "$dir/.readme-new.tmp"
    mv "$dir/.readme-new.tmp" "$dir/README.md"
    rm -f "$hdr"
  fi
  echo "decorated $name"
}

decorate agent-sidecar "agent-sidecar" "one binary, three backends · 27 MCP tools" "mcp,cdp,browser,tadd,museum" "agent-sidecar" "#46f2a0" "std + pkg"
decorate bmuse "bmuse" "museum static site generator · data → HTML + search" "museum,static-site,search" "bmuse" "#ffb347" "std only"
decorate bharness "bharness" "TOML scenario runner for tadd sessions" "tadd,toml,testing" "bharness" "#5fd7ff" "pkg/toml"
decorate bscreen "bscreen" "visual regression · screenshots + pixel diff" "visual,regression,image" "bscreen" "#9d7bff" "pkg/image"
decorate bweb "bweb" "CLI + MCP client for blood-browser" "browser,mcp,cli" "bweb" "#46f2a0" "std + pkg"
decorate btadd "btadd" "CLI client for the tadd terminal daemon" "tadd,terminal,cli" "btadd" "#ffb347" "std only"
decorate bsvg "bsvg" "SVG generator · banners, icons, charts, badges" "svg,icons,charts" "bsvg" "#ff5f6d" "std only"
