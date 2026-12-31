#!/bin/sh
# decorate-legacy.sh — replace shields.io badges with bsvg-generated badges in the older
# repositories (tadd, stepcore, CapsuleCraft): docs/badge-*.svg + README img swap.
# Licenses stay as they are (tadd MITPA-1.3, stepcore MIT, CapsuleCraft MIT).
set -eu
REPOS="$HOME/.hermes/profiles/forgessa/workspace/repos"
BSVG="$REPOS/bsvg/target/bsvg"

badge() { # dir label value color icon
  "$BSVG" badge --label "$2" --value "$3" --color "$4" --icon "$5" -o "$1/docs/badge-$2.svg" > /dev/null
}

swap() { # dir pattern replacement-file
  f="$1/README.md"
  sed -i "s|$2|docs/$3|g" "$f"
}

# ---- tadd (Rust, MITPA-1.3)
D="$REPOS/tadd"; mkdir -p "$D/docs"
badge "$D" tests "317 passing" "#46f2a0" radar
badge "$D" version "0.9.0" "#ffb347" bsvg
badge "$D" license "MITPA-1.3" "#ffb347" shield
badge "$D" rust "stable" "#ff5f6d" chip
badge "$D" platform "Linux · X11 · Wayland" "#5fd7ff" cube
badge "$D" mcp "15 tools" "#ffb347" bolt
swap "$D" 'https://img.shields.io/badge/tests-317%20passing-brightgreen' badge-tests.svg
swap "$D" 'https://img.shields.io/badge/version-0.9.0-orange' badge-version.svg
swap "$D" 'https://img.shields.io/badge/license-MITPA--1.3-red.svg' badge-license.svg
swap "$D" 'https://img.shields.io/badge/rust-stable-orange' badge-rust.svg
swap "$D" 'https://img.shields.io/badge/platform-Linux%20%C2%B7%20X11%20%C2%B7%20Wayland-lightgrey' badge-platform.svg
swap "$D" 'https://img.shields.io/badge/MCP-stdio%20%C2%B7%2015%20tools-ffb000' badge-mcp.svg
echo "decorated tadd (legacy badges)"

# ---- stepcore (Rust, MIT)
D="$REPOS/stepcore"; mkdir -p "$D/docs"
badge "$D" tests "132 rust · 25 demo · 72 conf" "#46f2a0" radar
badge "$D" version "0.6.0" "#ffb347" bsvg
badge "$D" license "MIT" "#46f2a0" shield
badge "$D" platform "headless linux / wasm32" "#5fd7ff" cube
swap "$D" 'https://img.shields.io/badge/tests-132%20rust%20%2B%2025%20demo%20%2B%2072%20conformance-brightgreen' badge-tests.svg
swap "$D" 'https://img.shields.io/badge/version-0.6.0-blue' badge-version.svg
swap "$D" 'https://img.shields.io/badge/license-MIT-green' badge-license.svg
swap "$D" 'https://img.shields.io/badge/platform-headless%20linux%20%2F%20wasm32-lightgrey' badge-platform.svg
echo "decorated stepcore (legacy badges)"

# ---- CapsuleCraft (C/C++, MIT)
D="$REPOS/CapsuleCraft"; mkdir -p "$D/docs"
badge "$D" tests "429 native passing" "#46f2a0" radar
badge "$D" license "MIT" "#46f2a0" shield
badge "$D" database "none" "#ffb347" cube
badge "$D" offline "first" "#5fd7ff" bolt
swap "$D" 'https://img.shields.io/badge/native%20tests-429%20passing-22c55e' badge-tests.svg
swap "$D" 'https://img.shields.io/badge/license-MIT-green' badge-license.svg
swap "$D" 'https://img.shields.io/badge/database-none-orange' badge-database.svg
swap "$D" 'https://img.shields.io/badge/offline--first-success' badge-offline.svg
echo "decorated CapsuleCraft (legacy badges)"

# ---- report remaining shields.io references
for r in tadd stepcore CapsuleCraft; do
  n=$(grep -c 'img.shields.io' "$REPOS/$r/README.md" || true)
  echo "$r: $n shields.io badge(s) left"
done
