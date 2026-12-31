#!/bin/sh
# decorate.sh — generate docs/{icon,banner,deck,badge-*,demo,flow}.svg with bsvg and rewrite the
# README header (icon, banner, badge row) of every toolbox repository.
# Idempotent: SVG files are rewritten every run; the README header block (everything above the
# first "# " heading) is replaced, so badge changes propagate.
set -eu
REPOS="$HOME/.hermes/profiles/forgessa/workspace/repos"
BSVG="$REPOS/bsvg/target/bsvg"
BLOOD_VER="0.0.28"

decorate() {
  name="$1"; title="$2"; subtitle="$3"; tags="$4"; icon="$5"; accent="$6"; deps="$7"; version="$8"; demo="$9"; steps="${10}"; license="${11}"; tests="${12}"
  dir="$REPOS/$name"
  [ -d "$dir" ] || { echo "skip $name (no dir)"; return 0; }
  mkdir -p "$dir/docs"
  "$BSVG" icon "$icon" -o "$dir/docs/icon.svg" --size 96 --animate > /dev/null
  "$BSVG" banner --title "$title" --subtitle "$subtitle" --tag "$tags" --icon "$icon" --accent "$accent" -o "$dir/docs/banner.svg" > /dev/null
  rm -f "$dir/docs/deck.svg"
  "$BSVG" badge --label blood --value "$BLOOD_VER" --color "#46f2a0" --icon chip -o "$dir/docs/badge-blood.svg" > /dev/null
  "$BSVG" badge --label version --value "$version" --color "#46f2a0" --icon bsvg -o "$dir/docs/badge-version.svg" > /dev/null
  "$BSVG" badge --label license --value "$license" --color "#ffb347" --icon shield -o "$dir/docs/badge-license.svg" > /dev/null
  "$BSVG" badge --label deps --value "$deps" --color "#5fd7ff" --icon cube -o "$dir/docs/badge-deps.svg" > /dev/null
  "$BSVG" badge --label tests --value "${tests} passing" --color "#46f2a0" --icon radar -o "$dir/docs/badge-tests.svg" > /dev/null
  "$BSVG" terminal --title "$name" --accent "$accent" --lines "$demo" -o "$dir/docs/demo.svg" > /dev/null
  "$BSVG" flow --labels "$steps" --accent "$accent" -o "$dir/docs/flow.svg" > /dev/null

  if ! grep -q '^# ' "$dir/README.md"; then
    echo "skip header for $name (no H1 in README.md)"
    return 0
  fi
  body="$dir/.readme-body.tmp"
  awk 'BEGIN{f=0} /^# /{f=1} f{print}' "$dir/README.md" > "$body"
  hdr="$dir/.readme-header.tmp"
  {
    printf '<p align="center"><img src="docs/icon.svg" width="88" height="88" alt="%s icon"></p>\n\n' "$name"
    printf '<p align="center"><img src="docs/banner.svg" alt="%s" width="100%%"></p>\n\n' "$name"
    printf '<p align="center"><img src="docs/badge-blood.svg" alt="Blood %s"> <img src="docs/badge-version.svg" alt="version %s"> <img src="docs/badge-license.svg" alt="%s"> <img src="docs/badge-deps.svg" alt="%s"> <img src="docs/badge-tests.svg" alt="tests green"></p>\n\n' "$BLOOD_VER" "$version" "$license" "$deps"
  } > "$hdr"
  cat "$hdr" "$body" > "$dir/.readme-new.tmp"
  mv "$dir/.readme-new.tmp" "$dir/README.md"
  rm -f "$hdr" "$body"
  # insert a Demo section (terminal card + pipeline) before the first "## " heading, once
  if ! grep -q 'docs/demo.svg' "$dir/README.md"; then
    awk -v n="$name" '
      !done && /^## / {
        print "## Demo\n"
        print "<p align=\"center\"><img src=\"docs/demo.svg\" alt=\"" n " terminal demo\" width=\"100%\"></p>\n"
        print "<p align=\"center\"><img src=\"docs/flow.svg\" alt=\"" n " pipeline\" width=\"100%\"></p>\n"
        done=1
      }
      { print }
    ' "$dir/README.md" > "$dir/.readme-demo.tmp"
    mv "$dir/.readme-demo.tmp" "$dir/README.md"
  fi
  echo "decorated $name"
}

decorate agent-sidecar "agent-sidecar" "one binary, three backends · 27 MCP tools" "mcp,cdp,browser,tadd,museum" "agent-sidecar" "#46f2a0" "std + pkg" "0.2.0" "agent-sidecar doctor;browser :9223 OK · CDP :9222 OK;tadd daemon OK · museum 83 entries;agent-sidecar mcp — 27 tools" "browser,tadd,museum,mcp,agent" "MIT" 24
decorate bweb "bweb" "CLI + MCP client for blood-browser" "browser,mcp,cli" "bweb" "#46f2a0" "std + pkg" "0.1.0" "bweb md https://example.com;# Example Domain;bweb doctor — page API OK" "open,fetch,md,links,mcp" "MIT" 11
decorate btadd "btadd" "CLI client for the tadd terminal daemon" "tadd,terminal,cli" "btadd" "#ffb347" "std only" "0.1.0" "btadd run 'echo hello';hello;btadd blocks --limit 3;p0-b5 0 0 0ms echo hello" "spawn,send,capture,blocks,search" "MIT" 17
decorate bmuse "bmuse" "museum static site generator · data → HTML + search" "museum,static-site,search" "bmuse" "#ffb347" "std only" "0.1.0" "bmuse check;ok: 3 digests, 83 entries, 0 problems;bmuse build --out site;built 6 files, 83 entries -> site" "data,check,search,render,site" "MIT" 10
decorate bharness "bharness" "TOML scenario runner for tadd sessions" "tadd,toml,testing" "bharness" "#5fd7ff" "pkg/toml" "0.1.0" "bharness run examples/basic.toml;ok   echo prints (2 ms);4/4 steps passed" "toml,spawn,send,assert,report" "MIT" 7
decorate bscreen "bscreen" "visual regression · screenshots + pixel diff" "visual,regression,image" "bscreen" "#9d7bff" "pkg/image" "0.1.0" "bscreen snap https://example.com -o a.png;saved a.png (78809 bytes PNG);bscreen diff a.png b.png;0/480000 pixels differ (0.00%)" "snap,fetch,png,diff,suite" "MIT" 8
decorate bsvg "bsvg" "SVG generator · banners, icons, charts, badges, decks" "svg,icons,charts,animation" "bsvg" "#ff5f6d" "std only" "0.5.0" "bsvg banner --title demo --icon bsvg -o demo.svg;wrote demo.svg (4420 bytes SVG);bsvg deck --title demo -o deck.svg;wrote deck.svg (4305 bytes SVG)" "icon,banner,chart,badge,deck" "MIT" 21
decorate bgraph "bgraph" "call graph of Blood sources · mermaid, dot, json, html" "blood,graph,visualization,cli" "graph" "#9d7bff" "std only" "0.1.0" "bgraph ../agent-sidecar --format json;wrote graph.json (108 nodes, 218 edges);bgraph ../agent-sidecar --format html -o graph.html;wrote graph.html (61234 bytes)" "walk,parse,defs,calls,render" "MIT" 4
decorate apass "apass" "agent passport · vCard 4.0 identity cards for agents" "vcard,agents,identity,cli" "passport" "#46f2a0" "std only" "0.1.0" "apass new --name Forgessa --id forgessa -o forgessa.vcf;wrote forgessa.vcf (441 bytes, checksum 0f4c2a9b7e1d3a55);apass verify forgessa.vcf;ok: Forgessa (urn:agent:forgessa), checksum valid" "new,fold,checksum,verify,show" "MIT" 4
decorate buring "buring" "agent mail with an io_uring-shaped ring" "blood,mail,agents,io-uring" "buring" "#ffb347" "std only" "0.1.0" "buring submit --from a --to b --subject hi;submitted sqe 1: a -> b (hi);buring reap;delivered 1 -> b;buring recv --agent b;(1 messages, cursor 0 -> 1)" "submit,sq,reap,cq,recv" "MIT" 4
decorate bsup "bsup" "systemd-shaped supervisor for agent units" "blood,supervisor,systemd,agents" "bsup" "#5fd7ff" "pkg/toml" "0.1.0" "bsup install tick --restart always --cmd 'sleep 30';installed unit tick (restart always);bsup start tick;started tick pid 24311;bsup status;tick running 24311 0 always" "install,start,status,monitor,logs" "MIT" 5
decorate bstudio "bstudio" "Neuromancer-style agent deck · HTML dashboard from tadd, museum, ring, bsup" "dashboard,html,tadd,agents" "bstudio" "#ff2bd6" "std only" "0.1.0" "bstudio build --out studio.html;wrote studio.html (6985 bytes HTML);sessions: 2 · blocks: 7 · museum: 83 · ring sq/cq: 0/0 · units: 0" "tadd,museum,ring,bsup,render" "MIT" 4
decorate bmail "bmail" "Gmail API client in Blood · OAuth2, list, MIME send, attachments" "gmail,oauth,mail,cli" "mail" "#ff8a1f" "std + pkg" "0.1.0" "bmail auth-url;https://accounts.google.com/o/oauth2/v2/auth?client_id=...;bmail check;ok: parachuk2001@gmail.com;messages: 1184 · threads: 902" "auth,refresh,list,send,mime" "MIT" 5
