#!/usr/bin/env bash
#
# check-links.sh — deterministic link checker for the CLARIN-DSpace wiki.
#
# No LLM, no network (unless --external). Scans every wiki page (*.md at the repo
# root and in subdirectories such as new/ and docs/), resolves internal links
# against the set of real page slugs, and reports the ones that don't resolve.
#
# Usage:
#   .wiki-agent/check-links.sh [--external] [--anchors] [--quiet]
#
#   --external   also HTTP-check external http(s) links (slow, rate-limit prone)
#   --anchors    also check that  Page#anchor  targets point at a real heading
#   --quiet      only print problems and the final summary
#
# Exit status: 0 if no hard breaks (broken internal links), 1 otherwise.
#
# Link forms understood:
#   [text](Target)          markdown link        -> Target
#   [text](Target#anchor)   markdown link+anchor -> Target , anchor
#   [[Page]]                wiki link            -> Page
#   [[Label|Page]]          wiki link with label -> Page
#   #anchor / (#anchor)     same-page anchor     -> current page
#
# A "page slug" is the filename without .md, lower-cased, spaces folded to '-'.
# GitHub wiki addresses pages by name regardless of directory, so we match on
# basename only.

set -u

# --- locate the wiki root (parent of this script's directory) ----------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT" || exit 2

EXTERNAL=0
ANCHORS=0
QUIET=0
for arg in "$@"; do
  case "$arg" in
    --external) EXTERNAL=1 ;;
    --anchors)  ANCHORS=1 ;;
    --quiet)    QUIET=1 ;;
    -h|--help)  sed -n '2,33p' "$0"; exit 0 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

# normalise a name to a comparable slug: lower-case, spaces -> hyphen, trim
norm() {
  printf '%s' "$1" \
    | sed 's/\\//g; s/^[[:space:]]*//; s/[[:space:]]*$//' \
    | tr '[:upper:]' '[:lower:]' \
    | tr ' ' '-'
}

# GitHub-style heading anchor: lower-case, drop anything but word chars/space/-,
# then spaces -> hyphen.
anchor_slug() {
  printf '%s' "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | sed 's/[^a-z0-9 _-]//g; s/^[[:space:]]*//; s/[[:space:]]*$//' \
    | tr ' ' '-'
}

# --- collect page files and their slugs --------------------------------------
# Exclude the agent's own directory and git internals.
PAGES_FILE="$(mktemp)"
SLUGS_FILE="$(mktemp)"
trap 'rm -f "$PAGES_FILE" "$SLUGS_FILE"' EXIT

find . \
  \( -path './.git' -o -path './.wiki-agent' \) -prune -o \
  -type f -name '*.md' -print \
  | sed 's#^\./##' | sort > "$PAGES_FILE"

while IFS= read -r f; do
  base="$(basename "$f" .md)"
  printf '%s\n' "$(norm "$base")"
done < "$PAGES_FILE" | sort -u > "$SLUGS_FILE"

slug_exists() { grep -Fxq "$1" "$SLUGS_FILE"; }

# does a raw internal page name (no anchor, no path) resolve to a real page?
page_resolves() {
  local p="${1%%#*}"; p="${p#./}"; p="${p%.md}"
  [ -z "$p" ] && return 0
  case "$p" in */*) return 1 ;; esac
  slug_exists "$(norm "$p")"
}

# headings of a page, one per line (raw text after the # markers)
page_headings() {
  grep -E '^#{1,6}[[:space:]]+' "$1" 2>/dev/null \
    | sed -E 's/^#{1,6}[[:space:]]+//'
}

# --- accumulators ------------------------------------------------------------
BROKEN_FILE="$(mktemp)"
ANCHOR_FILE="$(mktemp)"
EXTERNAL_LIST="$(mktemp)"
EXTERNAL_BAD="$(mktemp)"
trap 'rm -f "$PAGES_FILE" "$SLUGS_FILE" "$BROKEN_FILE" "$ANCHOR_FILE" "$EXTERNAL_LIST" "$EXTERNAL_BAD"' EXIT

# process one (file, line, rawtarget) triple
handle_target() {
  local src="$1" lineno="$2" raw="$3"
  # strip a trailing label form Page|Label kept? handled by caller for [[ ]]
  local target="$raw"

  # ignore empty
  [ -z "$target" ] && return

  case "$target" in
    \#*)                      # same-page anchor
      [ "$ANCHORS" -eq 1 ] || return
      local anchor="${target#\#}"
      local want; want="$(anchor_slug "$anchor")"
      if ! page_headings "$src" | while IFS= read -r h; do
             [ "$(anchor_slug "$h")" = "$want" ] && { echo ok; break; }
           done | grep -q ok; then
        printf '%s:%s\t%s\n' "$src" "$lineno" "$target" >> "$ANCHOR_FILE"
      fi
      return ;;
    http://*|https://*)
      echo "$target" >> "$EXTERNAL_LIST"
      return ;;
    mailto:*|tel:*|ftp://*)
      return ;;                # not our concern
  esac

  # Targets containing a path separator are not flat wiki-page links:
  #   ../issues/507  (relative repo link), /docs/images/x.png (image/asset path),
  #   ./Foo/Bar  etc.  GitHub resolves these in its own context; out of scope here.
  case "$target" in
    */*) return ;;
  esac

  # internal link, possibly with #anchor
  local page="${target%%#*}"
  local anchor=""
  case "$target" in *#*) anchor="${target#*#}" ;; esac

  # links like  ./Foo  or  Foo.md  -> strip
  page="${page#./}"
  page="${page%.md}"

  if [ -z "$page" ]; then
    page="$(basename "$src" .md)"   # bare #anchor handled above; here page empty means same
  fi

  local want; want="$(norm "$page")"
  if ! slug_exists "$want"; then
    printf '%s:%s\t%s\n' "$src" "$lineno" "$raw" >> "$BROKEN_FILE"
    return
  fi

  if [ "$ANCHORS" -eq 1 ] && [ -n "$anchor" ]; then
    # find the file backing this slug (first match)
    local pf; pf="$(while IFS= read -r f; do
        [ "$(norm "$(basename "$f" .md)")" = "$want" ] && { echo "$f"; break; }
      done < "$PAGES_FILE")"
    if [ -n "$pf" ]; then
      local awant; awant="$(anchor_slug "$anchor")"
      if ! page_headings "$pf" | while IFS= read -r h; do
             [ "$(anchor_slug "$h")" = "$awant" ] && { echo ok; break; }
           done | grep -q ok; then
        printf '%s:%s\t%s\n' "$src" "$lineno" "$raw" >> "$ANCHOR_FILE"
      fi
    fi
  fi
}

# --- scan every page ---------------------------------------------------------
while IFS= read -r src; do
  # markdown links: capture  ](target)
  # -o prints each match; -n prefixes line number ->  N:](target)
  while IFS= read -r m; do
    [ -z "$m" ] && continue
    lineno="${m%%:*}"
    rest="${m#*:}"                       # ](target)
    inner="${rest#*\(}"; inner="${inner%\)}"
    # skip image/ref oddities already excluded by pattern
    handle_target "$src" "$lineno" "$inner"
  done < <(grep -nEo '\]\([^)]+\)' "$src" 2>/dev/null)

  # wiki links: [[ ... ]]
  while IFS= read -r m; do
    [ -z "$m" ] && continue
    lineno="${m%%:*}"
    rest="${m#*:}"                       # [[inner]]
    inner="${rest#\[\[}"; inner="${inner%\]\]}"
    # GitHub's wiki-link pipe syntax is ambiguous: gollum documents [[Text|Page]]
    # (page last) while MediaWiki-era pages here use [[Page|Text]] (page first).
    # Be lenient — only flag broken if NEITHER side resolves to a real page.
    case "$inner" in
      *\|*)
        left="${inner%%|*}"; right="${inner##*|}"
        if page_resolves "$left" || page_resolves "$right"; then
          : # resolves under one of the conventions; fine
        else
          handle_target "$src" "$lineno" "$right"
        fi
        ;;
      *)
        handle_target "$src" "$lineno" "$inner"
        ;;
    esac
  done < <(grep -nEo '\[\[[^]]+\]\]' "$src" 2>/dev/null)
done < "$PAGES_FILE"

# --- optional external checks ------------------------------------------------
if [ "$EXTERNAL" -eq 1 ] && [ -s "$EXTERNAL_LIST" ]; then
  sort -u "$EXTERNAL_LIST" | while IFS= read -r url; do
    # follow redirects, HEAD first, short timeout; treat <400 as ok
    code="$(curl -sS -L -o /dev/null -w '%{http_code}' --max-time 15 -I "$url" 2>/dev/null)"
    if [ -z "$code" ] || [ "$code" = "000" ] || [ "$code" -ge 400 ] 2>/dev/null; then
      # some servers reject HEAD; retry with GET range
      code="$(curl -sS -L -o /dev/null -w '%{http_code}' --max-time 20 -r 0-0 "$url" 2>/dev/null)"
    fi
    if [ -z "$code" ] || [ "$code" = "000" ] || [ "$code" -ge 400 ] 2>/dev/null; then
      printf '%s\t%s\n' "${code:-000}" "$url" >> "$EXTERNAL_BAD"
    fi
  done
fi

# --- report ------------------------------------------------------------------
broken_n=$( [ -s "$BROKEN_FILE" ] && sort -u "$BROKEN_FILE" | wc -l | tr -d ' ' || echo 0 )
anchor_n=$( [ -s "$ANCHOR_FILE" ] && sort -u "$ANCHOR_FILE" | wc -l | tr -d ' ' || echo 0 )
ext_total=$( [ -s "$EXTERNAL_LIST" ] && sort -u "$EXTERNAL_LIST" | wc -l | tr -d ' ' || echo 0 )
ext_bad=$( [ -s "$EXTERNAL_BAD" ] && sort -u "$EXTERNAL_BAD" | wc -l | tr -d ' ' || echo 0 )
pages_n=$(wc -l < "$PAGES_FILE" | tr -d ' ')
slugs_n=$(wc -l < "$SLUGS_FILE" | tr -d ' ')

if [ "$QUIET" -eq 0 ]; then
  echo "Wiki link check — $pages_n pages, $slugs_n unique page slugs"
  echo
fi

if [ "$broken_n" -gt 0 ]; then
  echo "BROKEN internal links ($broken_n):"
  sort -u "$BROKEN_FILE" | sed 's/^/  /'
  echo
fi

if [ "$ANCHORS" -eq 1 ] && [ "$anchor_n" -gt 0 ]; then
  echo "ANCHOR? (target page exists, heading not found) ($anchor_n):"
  sort -u "$ANCHOR_FILE" | sed 's/^/  /'
  echo
fi

if [ "$EXTERNAL" -eq 1 ]; then
  if [ "$ext_bad" -gt 0 ]; then
    echo "EXTERNAL unreachable ($ext_bad of $ext_total checked):"
    sort -u "$EXTERNAL_BAD" | sed 's/^/  /'
    echo
  elif [ "$QUIET" -eq 0 ]; then
    echo "EXTERNAL: $ext_total links checked, all reachable"
    echo
  fi
fi

echo "SUMMARY: broken=$broken_n anchors=$anchor_n external_checked=$( [ "$EXTERNAL" -eq 1 ] && echo "$ext_total" || echo skipped ) external_bad=$( [ "$EXTERNAL" -eq 1 ] && echo "$ext_bad" || echo skipped )"

[ "$broken_n" -eq 0 ]
