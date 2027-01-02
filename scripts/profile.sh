#!/bin/sh
# profile.sh — generate the RIG editorial GitHub profile assets with bsvg.
#
# Target: the profile repository github.com/kostyk348/kostyk348 (README + assets/).
# Generators used: rig-hero, rig-section, rig-note, rig-card, rig-activity, rig-toolkit,
# rig-link, rig-footer. Brand PNGs (mascot / app icons) are downscaled to 168px and embedded
# into the card emblems as base64 <image> inside the hexagon plate.
#
#   PROFILE=~/…/kostyk348 BIN=./target/bsvg scripts/profile.sh
#
# Needs: bsvg built, gh (logged in — for the contribution calendar), bjq, curl, magick, xmllint.
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
BIN="${BIN:-$HERE/../target/bsvg}"
PROFILE="${PROFILE:-$HOME/.hermes/profiles/forgessa/workspace/repos/kostyk348}"
CACHE="${BSVG_PROFILE_CACHE:-${TMPDIR:-/tmp}/bsvg-profile}"
OUT="$PROFILE/assets"

RED="#c1121f"
AMBER="#ff8a1f"
VIOLET="#9d7bff"
CYAN="#5fd7ff"
GREEN="#46f2a0"

for tool in gh bjq curl magick xmllint; do
  command -v "$tool" >/dev/null 2>&1 || { echo "profile: missing $tool" >&2; exit 2; }
done
[ -x "$BIN" ] || { echo "profile: no bsvg at $BIN (build: blood build bsvg.main -o target/bsvg)" >&2; exit 2; }
mkdir -p "$OUT" "$CACHE/brand"

# ---------------------------------------------------------------- brand PNGs (168px, embedded)
curl -fsSL -o "$CACHE/brand/mascot.png" https://raw.githubusercontent.com/kostyk348/mbscada-rs/master/assets/mascot.png
curl -fsSL -o "$CACHE/brand/capsulecraft.png" https://raw.githubusercontent.com/kostyk348/CapsuleCraft/main/docs/icon.png
curl -fsSL -o "$CACHE/brand/tadd.png" https://raw.githubusercontent.com/kostyk348/tadd/master/assets/icon.png
magick "$CACHE/brand/mascot.png" -resize 168x168 -strip "$CACHE/brand/mascot-168.png"
magick "$CACHE/brand/capsulecraft.png" -resize 168x168 -strip "$CACHE/brand/capsulecraft-168.png"
magick "$CACHE/brand/tadd.png" -resize 168x168 -strip "$CACHE/brand/tadd-168.png"

# ---------------------------------------------------------------- 01 hero
"$BIN" rig-hero \
  --title "Konstantin Parashchuk" \
  --subtitle "Automation engineer · embedded & low-level systems · Rust / C" \
  --label "// GITHUB / KOSTYK348 / RIG-LINK / SECTOR 7" \
  --meta "MSc LETI 2025 · automation engineer since 2023 · open to relocation: EU / Canada / USA" \
  --value "learning by building" \
  --tag "automation,scada,embedded,linux,agents,blood" \
  --labels "RUST,C,MODBUS,OPC UA,SIEMENS TIA,MQTT,MCP" \
  --icon chip --accent "$RED" \
  -o "$OUT/hero.svg"

# ---------------------------------------------------------------- 02 section strips
section() {
  "$BIN" rig-section --value "$1" --label "$2" --title "$3" --accent "$RED" -o "$OUT/sec-$1.svg" > /dev/null
}
section 01 "IDENTITY" "Hello, I'm Konstantin."
section 02 "SELECTED WORK" "Flagship builds."
section 03 "ACTIVITY" "A year of code."
section 04 "TOOLKIT" "Skills & technology."
section 05 "BACKGROUND" "Education & experience."
section 06 "CONNECT" "Let's work together."

# ---------------------------------------------------------------- 03 about note
"$BIN" rig-note --label "ABOUT" --title "Control engineer, then builder." --accent "$RED" \
  --lines "I commission control systems for a living and build the industrial software I wish existed. MSc in Control in Technical Systems (LETI, 2025); automation engineer since 2023 — Siemens TIA Portal / STEP 7 / PCS 7, OWEN, Zentec, IEC 61131-3, and the protocols that tie plants together: Modbus, OPC UA, MQTT, PROFINET, PROFIBUS, EtherNet/IP.|Open to relocation — EU, Canada, USA, India, Singapore, Australia." \
  -o "$OUT/note-intro.svg" > /dev/null

# ---------------------------------------------------------------- 04 project dossiers
"$BIN" rig-card --value "01 // kostyk348/mbscada-rs // v1.31.0" --label "01 / DESKTOP TOOL" \
  --title "mbSCADA" --subtitle "Rust · Tauri 2 · ~6 MB executable" --accent "$AMBER" \
  --icon mbscada --image "$CACHE/brand/mascot-168.png" \
  --lines "A clean-room Modbus Poll reimplementation with a SCADA mode on top: poll Modbus TCP / RTU / ASCII into live value tables, keep real .mbp / .mbw files byte-exact, style rows from a 32-branch rule tree and drive mimic diagrams." \
  --rows "Commissioning;Live tables=01/02/03/04;32-branch rules=first match;Mimic diagrams=rules drive lamps;Computed tags=arithmetic on tags||Local & honest;Byte-exact .mbp / .mbw=round-trip;Slave simulator=TCP / RTU / RS-485;OPC UA + MQTT=experimental;CSV historian=change / interval" \
  -o "$OUT/card-mbscada.svg" > /dev/null

"$BIN" rig-card --value "02 // kostyk348/CapsuleCraft // v2.18.0" --label "02 / LOCAL-FIRST KNOWLEDGE BASE" \
  --title "CapsuleCraft" --subtitle "Rust · egui · React web · RFC 5322 .eml" --accent "$VIOLET" \
  --icon capsulecraft --image "$CACHE/brand/capsulecraft-168.png" \
  --lines "Every note, task and dataset is a plain .eml file on your disk: no database, no cloud, no accounts. Native shell in Rust + egui, web build in React — the files stay readable without the app." \
  --rows "Writing & capture;Block editor=book formatting;Today page=Hobonichi-style;OCR + voice=local Whisper;Encrypted page=.eml.asc||Data & search;Every note = .eml=no database;BM25 search=offline;200k-page graph=graph view;Export to Markdown=one command" \
  -o "$OUT/card-capsulecraft.svg" > /dev/null

"$BIN" rig-card --value "03 // kostyk348/tadd // v0.9.0" --label "03 / TERMINAL WORKSPACE" \
  --title "tadd" --subtitle "Rust · VT500 · JSON-RPC over UDS · MCP" --accent "$CYAN" \
  --icon tadd --image "$CACHE/brand/tadd-168.png" \
  --lines "A terminal daemon with an infinite canvas: panes live on a 2D world, a tmux-style prefix, and an AI-ready JSON-RPC API. 15 MCP tools expose snapshots, command blocks and search to agents." \
  --rows "Terminal core;VT500 emulation=parity corpus;OSC 133 blocks=explain / fix / rerun;Reflow on resize=scrollback kept;Mouse + kitty keys=reported to apps;OSC 8 links=clickable||Agents & automation;JSON-RPC = taddctl=panes, camera, stats;MCP server=15 tools;Broadcast input=cluster typing;Search scrollback=full screen;Cold restore=with scrollback" \
  -o "$OUT/card-tadd.svg" > /dev/null

"$BIN" rig-card --value "04 // kostyk348/bloom // v0.11.0" --label "04 / 2D TOOLKIT · BLOOD" \
  --title "bloom" --subtitle "Blood · SDF rasterizer → PNG · zero deps" --accent "$GREEN" \
  --icon bloom \
  --lines "An immediate-mode 2D toolkit written in Blood with no dependencies beyond std and pkg/image: Scene → shapes → analytic anti-aliased SDF rasterizer → PNG. Headless-first — a frame is proved by a PNG." \
  --rows "Toolkit;Shapes + paths=SDF anti-aliasing;Text + fonts=own renderer;Widgets + layout=immediate mode;Clipping + scroll=text input;PNG proof=one command||File manager;Real filesystem slice=v0.5;State machine=undo, filter, nav;bfm terminal host=ANSI frames;Copy / move=destination prompt;20 tests=in the VM" \
  -o "$OUT/card-bloom.svg" > /dev/null

# ---------------------------------------------------------------- 05 contribution activity (real data)
GHQ='query{user(login:"kostyk348"){contributionsCollection{contributionCalendar{totalContributions weeks{contributionDays{date contributionCount}}}}}}'
gh api graphql -f query="$GHQ" > "$CACHE/contrib.json"

bjq -r '.data.user.contributionsCollection.contributionCalendar as $c
  | [$c.weeks[].contributionDays[]] as $days
  | ($days | map(.contributionCount)) as $d
  | "# bsvg-profile-stats",
    "total=\($c.totalContributions)",
    "active=\([$d[] | select(. > 0)] | length)",
    "streak=\(reduce $d[] as $x ({cur:0, max:0}; if $x > 0 then {cur:(.cur+1), max:([.max, .cur+1]|max)} else {cur:0, max:.max} end).max)",
    "busiest=\(($days | max_by(.contributionCount)).contributionCount)",
    "busydate=\(($days | max_by(.contributionCount)).date)",
    "peak=\($d | to_entries | max_by(.value) | .key)",
    "first=\($days[0].date)",
    "last=\($days[-1].date)"' "$CACHE/contrib.json" > "$CACHE/activity.txt"

meta() { sed -n "s/^$1=//p" "$CACHE/activity.txt"; }
TOTAL="$(meta total)"
ACTIVE="$(meta active)"
STREAK="$(meta streak)"
BUSIEST="$(meta busiest)"
BUSYDATE="$(meta busydate)"
PEAK="$(meta peak)"
FIRST="$(meta first)"
LAST="$(meta last)"

bjq -r '.data.user.contributionsCollection.contributionCalendar.weeks
  | [.[] | .contributionDays[].contributionCount] | join(",")' "$CACHE/contrib.json" > "$CACHE/act-data.txt"

bjq -r '.data.user.contributionsCollection.contributionCalendar as $c
  | [range(0; ($c.weeks | length)) | {i: ., m: $c.weeks[.].contributionDays[0].date[5:7]}]
  | reduce .[] as $x ({prev:"", out:[]};
      if $x.m == .prev then .
      else .prev = $x.m
        | .out += ["\($x.i):\({"01":"Jan","02":"Feb","03":"Mar","04":"Apr","05":"May","06":"Jun","07":"Jul","08":"Aug","09":"Sep","10":"Oct","11":"Nov","12":"Dec"}[$x.m])"]
      end)
  | .out | join(",")' "$CACHE/contrib.json" > "$CACHE/act-months.txt"

# 3484 -> 3,484
thousands() {
  printf '%s\n' "$1" | sed 's/^\([0-9]\{1,\}\)\([0-9]\{3\}\)$/\1,\2/'
}
# 2026-12-31 -> Dec 31, 2026
pretty_date() {
  y=$(printf '%s' "$1" | cut -c1-4)
  m=$(printf '%s' "$1" | cut -c6-7)
  d=$(printf '%s' "$1" | cut -c9-10)
  case "$m" in
    01) mn=Jan ;; 02) mn=Feb ;; 03) mn=Mar ;; 04) mn=Apr ;;
    05) mn=May ;; 06) mn=Jun ;; 07) mn=Jul ;; 08) mn=Aug ;;
    09) mn=Sep ;; 10) mn=Oct ;; 11) mn=Nov ;; 12) mn=Dec ;;
  esac
  printf '%s %s, %s' "$mn" "$((10#$d))" "$y"
}

"$BIN" rig-activity \
  --title "Public contributions" \
  --meta "$FIRST – $LAST · UTC · GitHub GraphQL" \
  --data "$(cat "$CACHE/act-data.txt")" \
  --labels "$(cat "$CACHE/act-months.txt")" \
  --stats "CONTRIBUTIONS=$(thousands "$TOTAL");ACTIVE DAYS=$ACTIVE;LONGEST STREAK=$STREAK;BUSIEST DAY=$BUSIEST" \
  --label "Longest streak · $STREAK days · busiest day: $BUSIEST contributions on $(pretty_date "$BUSYDATE")" \
  --value "$PEAK" --accent "$GREEN" \
  -o "$OUT/activity.svg" > /dev/null

# ---------------------------------------------------------------- 06 toolkit rack
"$BIN" rig-toolkit --title "Skills & technology" \
  --subtitle "What I actually use: field instruments, compilers and software rasterizers" --accent "$RED" \
  --lines "Industrial automation::Siemens TIA Portal,STEP 7,PCS 7,OWEN,Zentec,IEC 61131-3::commissioning live plants since 2023||Field protocols::Modbus RTU / TCP / ASCII,OPC UA,MQTT,PROFINET,PROFIBUS,EtherNet/IP::OPC UA and MQTT bridges in mbSCADA are experimental||Languages::Rust,C,C++,C#,AutoLISP,Blood,BREV,Shell::C# is the AutoCAD .NET plugin; Blood and BREV are ours||Embedded & low-level::Fixed-point DSP,Lock-free primitives,Xtensa LX6,bare-metal RISC-V,Sv39 MMU,ELF loaders||Systems & tooling::Linux,Git,GitHub Actions,CMake,Meson,QEMU,cross-compilation||Graphics & UI::Rust + egui,immediate mode,software rasterizer,SDF anti-aliasing,bloom 2D toolkit||Agents & AI::Hermes agents,MCP servers,tadd terminals,local LLMs,Bonsai 27B,repo-audit subagents||Web & data::React,TypeScript,HTML / CSS,SQLite,MariaDB,.eml / MIME as storage" \
  -o "$OUT/toolkit.svg" > /dev/null

# ---------------------------------------------------------------- 07 background dossier
"$BIN" rig-card --value "05 // kostyk348 // RIG-LINK" --label "05 / BACKGROUND" \
  --title "Control engineer, then builder." --subtitle "MSc LETI 2025 · automation engineer since 2023" --accent "$RED" \
  --icon chip \
  --lines "I commission control systems for a living and build the industrial software I wish existed — Siemens TIA Portal / STEP 7 / PCS 7, OWEN, Zentec, IEC 61131-3, and the protocols that tie plants together. Open to relocation: EU, Canada, USA, India, Singapore, Australia." \
  --rows "Field;MSc Control in Technical Systems=LETI · 2025;Automation engineer=since 2023;Siemens TIA Portal, STEP 7, PCS 7=commissioning;OWEN · Zentec=field instruments;Modbus · OPC UA · MQTT=protocols||Open source & licence;150 public repos=forks excluded;MITPA licence=source-available;Lost-Tech Museum=primary sources;dso-layout=Colemak-DH + RU;AI-assisted=decisions are mine" \
  -o "$OUT/card-background.svg" > /dev/null

# ---------------------------------------------------------------- 08 link buttons + footer
"$BIN" rig-link --label "Website" --value "kostyk348.github.io" --icon bweb --color "$AMBER" -o "$OUT/btn-website.svg" > /dev/null
"$BIN" rig-link --label "Lost-Tech Museum" --value "archive of lost ideas" --icon bmuse --color "$AMBER" -o "$OUT/btn-museum.svg" > /dev/null
"$BIN" rig-link --label "Email" --value "parachuk2001@gmail.com" --icon bmail --color "$AMBER" -o "$OUT/btn-mail.svg" > /dev/null
"$BIN" rig-link --label "GitHub" --value "github.com/kostyk348" --icon bgraph --color "$AMBER" -o "$OUT/btn-github.svg" > /dev/null

"$BIN" rig-footer --title "Konstantin Parashchuk" \
  --subtitle "Automation engineer · embedded & low-level systems · Rust / C" \
  --label "KOSTYA.P // RIG-LINK // SECTOR 7" --value "learning by building" --accent "$RED" \
  -o "$OUT/footer.svg" > /dev/null

# ---------------------------------------------------------------- validate
fail=0
for f in "$OUT"/*.svg; do
  if ! xmllint --noout "$f" 2> "$CACHE/xml.err"; then
    echo "profile: xmllint rejected $f: $(cat "$CACHE/xml.err")" >&2
    fail=1
  fi
done
[ "$fail" = 0 ] || exit 1
echo "profile: $(ls "$OUT"/*.svg | wc -l | tr -d ' ') SVGs written to $OUT (activity: $TOTAL contributions, $ACTIVE active days, streak $STREAK, busiest $BUSIEST on $BUSYDATE)"
