#!/bin/sh
# beautify-legacy.sh — bring the non-Blood repositories into the same visual system:
#   kit <dir>: icon + banner + 5 art badges + README header rewrite (brev, eikon, sanguis, obeya-studio)
#   badges <dir>: regenerate art badges and swap shields.io badge URLs for local docs/badge-*.svg
#                 (tadd, stepcore, CapsuleCraft, nosi-news)
set -eu
B="$HOME/.local/bin/bsvg"
REPOS="$HOME/.hermes/profiles/forgessa/workspace/repos"
LIB="$HOME/.hermes/profiles/libraressa/workspace/repos"

badge() { # dir label value color icon
  "$B" badge --label "$2" --value "$3" --color "$4" --icon "$5" -o "$1/docs/badge-$2.svg" > /dev/null
}

kit() { # dir name title subtitle tags icon accent lang langver version license tests stack
  d="$1"; name="$2"; title="$3"; subtitle="$4"; tags="$5"; icon="$6"; accent="$7"
  lang="$8"; langver="$9"; version="${10}"; license="${11}"; tests="${12}"; stack="${13}"
  mkdir -p "$d/docs"
  "$B" icon "$icon" -o "$d/docs/icon.svg" --size 96 --animate > /dev/null
  "$B" banner --title "$title" --subtitle "$subtitle" --tag "$tags" --icon "$icon" --accent "$accent" -o "$d/docs/banner.svg" > /dev/null
  badge "$d" "$lang" "$langver" "#ff5f6d" chip
  badge "$d" version "$version" "#46f2a0" bsvg
  badge "$d" license "$license" "#ffb347" shield
  badge "$d" tests "$tests" "#46f2a0" radar
  badge "$d" stack "$stack" "#5fd7ff" cube
  "$B" icon "$icon" -o "$d/docs/icon.svg" --size 96 --animate > /dev/null
  [ -f "$d/README.md" ] || return 0
  grep -q '^# ' "$d/README.md" || return 0
  awk 'BEGIN{f=0} /^# /{f=1} f{print}' "$d/README.md" > "$d/.body.tmp"
  {
    printf '<p align="center"><img src="docs/icon.svg" width="88" height="88" alt="%s icon"></p>\n\n' "$name"
    printf '<p align="center"><img src="docs/banner.svg" alt="%s" width="100%%"></p>\n\n' "$name"
    printf '<p align="center"><img src="docs/badge-%s.svg" alt="%s %s"> <img src="docs/badge-version.svg" alt="version %s"> <img src="docs/badge-license.svg" alt="%s"> <img src="docs/badge-tests.svg" alt="tests %s"> <img src="docs/badge-stack.svg" alt="%s"></p>\n\n' \
      "$lang" "$lang" "$langver" "$version" "$license" "$tests" "$stack"
  } > "$d/.hdr.tmp"
  cat "$d/.hdr.tmp" "$d/.body.tmp" > "$d/README.md"
  rm -f "$d/.hdr.tmp" "$d/.body.tmp"
  echo "kit $name"
}

badges() { # dir lang langver version license tests stack icon
  d="$1"; lang="$2"; langver="$3"; version="$4"; license="$5"; tests="$6"; stack="$7"; icon="$8"
  mkdir -p "$d/docs"
  badge "$d" "$lang" "$langver" "#ff5f6d" chip
  badge "$d" version "$version" "#46f2a0" bsvg
  badge "$d" license "$license" "#ffb347" shield
  badge "$d" tests "$tests" "#46f2a0" radar
  badge "$d" stack "$stack" "#5fd7ff" cube
  "$B" icon "$icon" -o "$d/docs/icon.svg" --size 96 --animate > /dev/null
  echo "badges $d"
}

# ---- kit: repos without any visual header ---------------------------------
kit "$LIB/brev" "brev" "BREV" "a clause-syntax language built for agents" "language,agents,rust,zero-deps" "brev" "#ffb347" "rust" "0.27.0" "0.27.0" "MITPA-1.3" "254 passing" "zero deps"
kit "$LIB/eikon" "eikon" "eikon" "homoiconic kernel under RISC-V · Sv39 · bare metal" "riscv,bare-metal,kernel,rust" "eikon" "#46f2a0" "rust" "0.1.0" "0.1.0" "MIT" "65 checks" "riscv64 · qemu"
kit "$HOME/.hermes/profiles/forgessa/cache/scratch/sanguis" "sanguis" "sanguis" "BREV 0.27 implemented in Blood · no Rust at runtime" "blood,brev,compiler,selfhost" "sanguis" "#9d7bff" "blood" "0.0.28" "0.1.0" "MIT" "see README" "brev 0.27"
kit "$REPOS/obeya-studio" "obeya-studio" "obeya-studio" "開発部 大部屋 · a pixel office for an agent department" "brev,canvas,pixel,agents" "obeya" "#ff2bd6" "brev" "0.27" "0.1.0" "MIT" "see README" "canvas · pixel office"

# ---- badges only: repos with their own banner/screenshots -----------------
badges "$REPOS/tadd" "rust" "stable" "0.9.0" "MITPA-1.3" "317 passing" "linux · x11 · wayland" "tadd"
badges "$REPOS/stepcore" "rust" "stable" "0.6.0" "MIT" "132+25+72" "linux / wasm32" "stepcore"
badges "$REPOS/CapsuleCraft" "c" "c/c++" "2.17.1" "MIT" "686 passing" "eml · no db" "capsulecraft"
badges "$LIB/nosi-news" "rust" "stable" "0.7.1" "MITPA-1.3" "148 passing" "wayland · x11" "nosi"

echo "done"
