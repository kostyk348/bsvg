#!/bin/sh
# set-social.sh — audit and set GitHub social previews for the toolbox repositories.
# GitHub has no API to WRITE the social preview image (only GraphQL reads
# usesCustomOpenGraphImage / openGraphImageUrl), so this script:
#   set-social.sh check            -> list repos with/without a custom social preview
#   set-social.sh open <repo>      -> open the repo's Settings page (Social preview is there)
#   set-social.sh list             -> print repo + local docs/social-preview.png path
set -eu
REPOS="$HOME/.hermes/profiles/forgessa/workspace/repos"
OWNER="kostyk348"
NAMES="agent-sidecar bweb btadd bmuse bharness bscreen bsvg bgraph apass buring bsup tadd stepcore CapsuleCraft"

cmd="${1:-check}"

case "$cmd" in
  check)
    for n in $NAMES; do
      r=$(gh api graphql -f query="query{repository(owner:\"$OWNER\",name:\"$n\"){usesCustomOpenGraphImage openGraphImageUrl}}" 2>/dev/null || true)
      custom=$(printf '%s' "$r" | grep -o '"usesCustomOpenGraphImage":[a-z]*' | cut -d: -f2)
      [ -n "$custom" ] || custom="?"
      printf '%-14s custom_preview=%s\n' "$n" "$custom"
    done
    ;;
  open)
    n="${2:?usage: set-social.sh open <repo>}"
    url="https://github.com/$OWNER/$n/settings#social-preview"
    echo "open: $url"
    echo "upload: $REPOS/$n/docs/social-preview.png"
    command -v xdg-open > /dev/null 2>&1 && xdg-open "$url" > /dev/null 2>&1 &
    ;;
  list)
    for n in $NAMES; do
      printf '%-14s %s\n' "$n" "$REPOS/$n/docs/social-preview.png"
    done
    ;;
  *)
    echo "usage: set-social.sh [check|open <repo>|list]" >&2
    exit 2
    ;;
esac
