#!/bin/sh
# rollout-rig.sh — run repo-rig.sh over a list of repositories: sparse clone, decorate, commit, push.
#
#   rollout-rig.sh PLAN_TSV OVERRIDES_TSV LIST_FILE [WORKDIR]
#
# PLAN_TSV columns: name branch lang license accent icon title tagline tags alt
# OVERRIDES_TSV:    name<TAB>lang<TAB>icon<TAB>accent   ("-" keeps the plan value)
# LIST_FILE:        one repository name per line (blank lines and # comments ignored)
#
# Needs: git, gh token in ~/.config/gh/hosts.yml (or GH_TOKEN in the environment), bsvg binary
# (BSVG env or ../target/bsvg). Logs to $WORKDIR/rollout.log, failures to rollout-fail.log.
set -eu

PLAN="${1:?plan tsv}"; OVR="${2:?overrides tsv}"; LIST="${3:?list file}"
WORK="${4:-/tmp/rig-rollout}"
abs() { case "$1" in /*) printf '%s' "$1" ;; *) printf '%s/%s' "$(pwd)" "$1" ;; esac; }
PLAN="$(abs "$PLAN")"; OVR="$(abs "$OVR")"; LIST="$(abs "$LIST")"
HERE="$(cd "$(dirname "$0")" && pwd)"
export BSVG="${BSVG:-$HERE/../target/bsvg}"

export GH_TOKEN="${GH_TOKEN:-$(grep -m1 'oauth_token:' "$HOME/.config/gh/hosts.yml" | sed 's/.*oauth_token: *//')}"
[ -n "$GH_TOKEN" ] || { echo "rollout-rig: no GitHub token" >&2; exit 2; }

mkdir -p "$WORK"
ASK="$WORK/askpass.sh"
printf '#!/bin/sh\ncase "$1" in\n  *Username*) printf "x-access-token\\n" ;;\n  *) printf "%%s\\n" "$GH_TOKEN" ;;\nesac\n' > "$ASK"
chmod +x "$ASK"
export GIT_ASKPASS="$ASK"

LOG="$WORK/rollout.log"; FAIL="$WORK/rollout-fail.log"
: >> "$LOG"; : >> "$FAIL"

while IFS= read -r name; do
  case "$name" in ''|'#'*) continue ;; esac
  plan_line=$(grep -m1 "^$name	" "$PLAN" || true)
  if [ -z "$plan_line" ]; then echo "MISS $name (not in plan)" | tee -a "$FAIL"; continue; fi
  pf() { printf '%s' "$plan_line" | cut -f"$1"; }
  lang=$(pf 3); lic=$(pf 4); accent=$(pf 5); icon=$(pf 6); tagline=$(pf 8); tags=$(pf 9); alt=$(pf 10); br=$(pf 2)
  ovr_line=$(grep -m1 "^$name	" "$OVR" || true)
  if [ -n "$ovr_line" ]; then
    of() { printf '%s' "$ovr_line" | cut -f"$1"; }
    o=$(of 2); [ "$o" = "-" ] || lang="$o"
    o=$(of 3); [ "$o" = "-" ] || icon="$o"
    o=$(of 4); [ "$o" = "-" ] || accent="$o"
  fi
  dir="$WORK/$name"
  rm -rf "$dir"
  if ! git clone -q --depth 1 --filter=blob:none --sparse "https://github.com/kostyk348/$name.git" "$dir" 2>> "$FAIL"; then
    echo "CLONE-FAIL $name" | tee -a "$FAIL"; continue
  fi
  ( cd "$dir" && git sparse-checkout set docs assets >/dev/null 2>&1 || true )
  if [ ! -f "$dir/README.md" ]; then echo "NO-README $name" | tee -a "$FAIL"; continue; fi
  if ! res=$(sh "$HERE/repo-rig.sh" "$dir" "$name" "$br" "$lang" "$lic" "$accent" "$icon" "$tagline" "$tags" "$alt" 2>&1); then
    echo "RIG-FAIL $name :: $res" | tee -a "$FAIL"; continue
  fi
  cd "$dir"
  git add -A README.md docs
  if git diff --cached --quiet; then echo "NOCHANGE $name"; cd "$OLDPWD"; continue; fi
  git -c user.name="forgessa" -c user.email="forgessa@localhost" commit -q -m "docs: RIG editorial README — banner, badges, section strips, footer (bsvg 0.10.0)"
  if git -c credential.helper= push -q origin "HEAD:refs/heads/$br" 2>> "$FAIL"; then
    echo "OK $name :: $res" | tee -a "$LOG"
  else
    echo "PUSH-FAIL $name" | tee -a "$FAIL"
  fi
  cd "$WORK"
done < "$LIST"
echo "rollout done: ok=$(grep -c '^OK ' "$LOG" || true) fail=$(wc -l < "$FAIL" | tr -d ' ')"
