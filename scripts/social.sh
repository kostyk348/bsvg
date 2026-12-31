#!/bin/sh
# social.sh — render docs/social-preview.png (1280x640, GitHub social preview) for every toolbox
# repository from a bsvg `social` card, using rsvg-convert. GitHub has no API for the social
# preview image, so the PNG is committed in docs/ and uploaded once per repo via
# Settings → Social preview (see scripts/set-social.sh for the browser helper).
set -eu
REPOS="$HOME/.hermes/profiles/forgessa/workspace/repos"
BSVG="$REPOS/bsvg/target/bsvg"

make_card() {
  name="$1"; title="$2"; subtitle="$3"; tags="$4"; icon="$5"; accent="$6"
  dir="$REPOS/$name"
  [ -d "$dir" ] || { echo "skip $name (no dir)"; return 0; }
  mkdir -p "$dir/docs"
  "$BSVG" social --title "$title" --subtitle "$subtitle" --tag "$tags" --icon "$icon" --accent "$accent" --static -o "$dir/docs/social-preview.svg" > /dev/null
  rsvg-convert -w 1280 -h 640 "$dir/docs/social-preview.svg" -o "$dir/docs/social-preview.png"
  size=$(wc -c < "$dir/docs/social-preview.png")
  if [ "$size" -ge 1048576 ]; then
    echo "FAIL $name: social-preview.png is $size bytes (limit 1 MiB)"; return 1
  fi
  echo "card $name: $size bytes, 1280x640"
}

make_card agent-sidecar "agent-sidecar" "one binary, three backends · 27 MCP tools" "mcp,cdp,browser,tadd,museum" "agent-sidecar" "#46f2a0"
make_card bweb "bweb" "CLI + MCP client for blood-browser" "browser,mcp,cli" "bweb" "#46f2a0"
make_card btadd "btadd" "CLI client for the tadd terminal daemon" "tadd,terminal,cli" "btadd" "#ffb347"
make_card bmuse "bmuse" "museum static site generator · data → HTML + search" "museum,static-site,search" "bmuse" "#ffb347"
make_card bharness "bharness" "TOML scenario runner for tadd sessions" "tadd,toml,testing" "bharness" "#5fd7ff"
make_card bscreen "bscreen" "visual regression · screenshots + pixel diff" "visual,regression,image" "bscreen" "#9d7bff"
make_card bsvg "bsvg" "SVG generator · banners, icons, charts, badges, fonts" "svg,icons,charts,fonts" "bsvg" "#ff5f6d"
make_card bgraph "bgraph" "call graph of Blood sources · mermaid, dot, json, html" "blood,graph,visualization,cli" "graph" "#9d7bff"
make_card apass "apass" "agent passport · vCard 4.0 identity cards for agents" "vcard,agents,identity,cli" "passport" "#46f2a0"
make_card buring "buring" "agent mail with an io_uring-shaped ring" "blood,mail,agents,io-uring" "buring" "#ffb347"
make_card bsup "bsup" "systemd-shaped supervisor for agent units" "blood,supervisor,systemd,agents" "bsup" "#5fd7ff"
make_card tadd "tadd" "terminal as an infinite canvas of sessions" "rust,terminal,tmux,mcp,canvas" "tadd" "#5fd7ff"
make_card stepcore "stepcore" "deterministic platform · step + effects · wasm" "rust,wasm,deterministic,runtime" "chip" "#46f2a0"
make_card CapsuleCraft "CapsuleCraft" "EML mail · native C/C++ · no database" "c,cpp,email,offline" "mail" "#ffb347"
