# rig-readme.awk — rewrite a repository README in the RIG editorial style (bsvg 0.10.x).
#
# What it does
#   * drops the old decoration preamble (old banner, shields.io badges, local badge svgs,
#     centered div wrappers) before the first H1; keeps the H1 and all human text;
#   * prints the RIG header block (banner + badges row) wrapped in <!-- rig:header --> markers;
#   * when strips=1 (README has no internal #anchor links): replaces every "## Heading"
#     with an anchor + section strip image, and prints a compact contents line;
#   * appends the RIG footer block wrapped in <!-- rig:footer --> markers;
#   * idempotent: a second run over its own output produces the same file.
#
# Variables (-v)
#   repo=NAME  alt="TITLE — TAGLINE"  footer_alt="NAME — RIG-LINK"
#   badges="docs/badge-lang.svg|Language: Rust;docs/badge-license.svg|License: MIT"
#   strips=0|1  sections=/path/to/manifest.tsv  (NN<TAB>heading, one line per strip)
#
# awk (POSIX) — no python.

function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }

function clean_head(h,    s) {
  s = trim(h)
  gsub(/\[([^]]*)\]\([^)]*\)/, "\\1", s)
  gsub(/[`*]/, "", s)
  gsub(/[ \t]+/, " ", s)
  return trim(s)
}

function pad2(k) { return (k < 10 ? "0" k : "" k) }

function decor_line(s,    t) {
  if (s ~ /shields\.io/) return 1
  if (s ~ /actions\/workflows\// || s ~ /actions\/workflow\/status/) return 1
  if (s ~ /docs\/badge-[a-z0-9-]+\.svg/) return 1
  if (s ~ /assets\/badges\//) return 1
  if (s ~ /docs\/banner\.svg/ || s ~ /assets\/banner\.svg/) return 1
  t = trim(s)
  if (t == "<div align=\"center\">" || t == "</div>" || t == "<p align=\"center\">" || t == "</p>" || t == "<p>" || t == "---") return 1
  if (t ~ /^\[!\[/) return 1
  if (t ~ /^<a name="s[0-9][0-9]"><\/a>$/) return 1
  if (t ~ /^!\[[0-9][0-9] \/ .*\]\(docs\/sec-[0-9][0-9]\.svg\)$/) return 1
  return 0
}

function print_toc(    j, line, x) {
  line = "<p>"
  for (j = 1; j <= nh; j++) {
    x = clean_head(substr(L[HH[j]], 4))
    line = line (j > 1 ? " · " : "") "<a href=\"#s" pad2(j) "\">" pad2(j) " / " x "</a>"
  }
  print line "</p>"
}

BEGIN {
  repo_u = toupper(repo)
  nb = split(badges, B, ";")
  bhs = ""
  for (i = 1; i <= nb; i++) {
    k = index(B[i], "|")
    if (k == 0) continue
    bf = substr(B[i], 1, k - 1)
    bc = substr(B[i], k + 1)
    bhs = bhs (bhs == "" ? "" : " ") "<img src=\"" bf "\" alt=\"" bc "\">"
  }
  n = 0
}

{ L[++n] = $0 }

END {
  infence = 0; skipb = 0; h1 = 0; firsth2 = 0; nh = 0
  for (i = 1; i <= n; i++) {
    s = L[i]
    if (s ~ /^[ \t]*(```|~~~)/) { infence = !infence; continue }
    if (infence) continue
    if (s ~ /^<!-- rig:/) { skipb = 1; continue }
    if (s ~ /^<!-- \/rig:/) { skipb = 0; continue }
    if (skipb) continue
    if (h1 == 0 && i <= 80 && s ~ /^# [^#]/) h1 = i
    if (s ~ /^## [^#]/) {
      if (firsth2 == 0) firsth2 = i
      nh++; HH[nh] = i
    }
  }
  if (h1 > 0 && firsth2 > 0 && h1 > firsth2) { h1 = 0 }

  print "<!-- rig:header -->"
  print "<p align=\"center\"><img src=\"docs/banner.svg\" alt=\"" alt "\" width=\"100%\"></p>"
  if (bhs != "") {
    print ""
    print "<p align=\"center\">" bhs "</p>"
  }
  print "<!-- /rig:header -->"
  print ""

  start = (h1 > 0 ? h1 : 1)
  infence = 0; skipb = 0; blank = 0; hidx = 0
  for (i = start; i <= n; i++) {
    s = L[i]
    if (s ~ /^[ \t]*(```|~~~)/) {
      infence = !infence
      print s; blank = 0; continue
    }
    if (infence) { print s; continue }
    if (s ~ /^<!-- rig:header -->/) { skipb = 1; continue }
    if (s ~ /^<!-- \/rig:header -->/) { skipb = 0; continue }
    if (s ~ /^<!-- rig:footer -->/) { skipb = 1; continue }
    if (s ~ /^<!-- \/rig:footer -->/) { skipb = 0; continue }
    if (skipb) continue

    if (i == firsth2 && strips == 1 && nh > 0) {
      print_toc()
      print ""
      blank = 1
    }

    if (firsth2 == 0 || i < firsth2) {
      t = trim(s)
      if (decor_line(s)) continue
      if (t ~ /^<img / || t ~ /^!\[/) continue
      if (t == "") { if (blank) continue; blank = 1; print ""; continue }
      blank = 0
      print s
      continue
    }

    if (decor_line(s)) continue

    if (strips == 1 && s ~ /^## [^#]/) {
      hd = clean_head(substr(s, 4))
      hidx++; nn = pad2(hidx)
      print "<a name=\"s" nn "\"></a>"
      print "![" nn " / " repo_u " — " hd "](docs/sec-" nn ".svg)"
      print ""
      if (sections != "") print nn "\t" hd >> sections
      blank = 1
      continue
    }

    t = trim(s)
    if (t == "") { if (blank) continue; blank = 1; print ""; continue }
    blank = 0
    print s
  }

  print ""
  print "<!-- rig:footer -->"
  print "<p align=\"center\"><img src=\"docs/footer.svg\" alt=\"" footer_alt "\" width=\"100%\"></p>"
  print "<!-- /rig:footer -->"
}
