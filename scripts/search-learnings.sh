#!/usr/bin/env bash
set -euo pipefail
# Usage: search-learnings.sh [KEYWORD...] [--category CAT] [--type TYPE] [--limit N]
# Searches ~/.openclaw/learnings/ by keyword/tag/category
# Output: matching insight summaries (takeaway + file path)

LEARNINGS_DIR="${HOME}/.openclaw/learnings"
CATEGORY=""
TYPE_FILTER=""
LIMIT=5
KEYWORDS=()

# ── Argument parsing ──────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --category) CATEGORY="$2"; shift 2 ;;
    --type)     TYPE_FILTER="$2"; shift 2 ;;
    --limit)    LIMIT="$2"; shift 2 ;;
    --*)        echo "Unknown option: $1" >&2; exit 1 ;;
    *)          KEYWORDS+=("$1"); shift ;;
  esac
done

# ── Check learnings dir ───────────────────────────────────────────────────────
if [[ ! -d "$LEARNINGS_DIR" ]] || [[ -z "$(ls -A "$LEARNINGS_DIR" 2>/dev/null)" ]]; then
  echo "No learnings found. Store your first insight with store-insight.sh"
  exit 0
fi

# ── Determine search scope ────────────────────────────────────────────────────
if [[ -n "$CATEGORY" ]]; then
  SEARCH_DIR="${LEARNINGS_DIR}/${CATEGORY}"
  if [[ ! -d "$SEARCH_DIR" ]]; then
    echo "No learnings found in category: $CATEGORY"
    echo "Store your first insight with store-insight.sh"
    exit 0
  fi
else
  SEARCH_DIR="$LEARNINGS_DIR"
fi

# ── Helper: extract takeaway from a file ─────────────────────────────────────
extract_takeaway() {
  local file="$1"
  grep -m1 '^takeaway:' "$file" 2>/dev/null | sed 's/^takeaway: *//' || echo "(no takeaway)"
}

# ── No keywords: list most recent by filename ─────────────────────────────────
if [[ ${#KEYWORDS[@]} -eq 0 ]] && [[ -z "$TYPE_FILTER" ]]; then
  RECENT_LIMIT="${LIMIT:-10}"
  # Find .md files (excluding INDEX.md), sort by name (date prefix sorts correctly)
  mapfile -t FILES < <(
    find "$SEARCH_DIR" -name "*.md" ! -name "INDEX.md" -type f -printf '%f\t%p\n' \
      | sort -r \
      | cut -f2 \
      | head -n "$RECENT_LIMIT"
  )

  if [[ ${#FILES[@]} -eq 0 ]]; then
    echo "No learnings found. Store your first insight with store-insight.sh"
    exit 0
  fi

  echo "=== Recent Learnings (${#FILES[@]}) ==="
  for f in "${FILES[@]}"; do
    TAKEAWAY=$(extract_takeaway "$f")
    REL="${f#"$LEARNINGS_DIR"/}"
    echo ""
    echo "📌 $TAKEAWAY"
    echo "   File: $REL"
  done
  exit 0
fi

# ── Keyword + type search ────────────────────────────────────────────────────
# Collect matching files
declare -A MATCHED_FILES  # use associative array to deduplicate

# Keyword search
if [[ ${#KEYWORDS[@]} -gt 0 ]]; then
  for KW in "${KEYWORDS[@]}"; do
    while IFS= read -r file; do
      [[ -n "$file" ]] && MATCHED_FILES["$file"]=1
    done < <(grep -rl "$KW" "$SEARCH_DIR" 2>/dev/null | grep '\.md$' | grep -v 'INDEX.md' || true)
  done
else
  # No keywords but type filter — find all files in scope
  while IFS= read -r file; do
    [[ -n "$file" ]] && MATCHED_FILES["$file"]=1
  done < <(find "$SEARCH_DIR" -name "*.md" ! -name "INDEX.md" -type f 2>/dev/null || true)
fi

# Type filter: grep frontmatter for "type: $TYPE_FILTER"
if [[ -n "$TYPE_FILTER" ]]; then
  declare -A FILTERED_FILES
  for f in "${!MATCHED_FILES[@]}"; do
    if grep -q "^type: ${TYPE_FILTER}$" "$f" 2>/dev/null; then
      FILTERED_FILES["$f"]=1
    fi
  done
  # Rebuild MATCHED_FILES from filtered
  unset MATCHED_FILES
  declare -A MATCHED_FILES
  for f in "${!FILTERED_FILES[@]}"; do
    MATCHED_FILES["$f"]=1
  done
fi

if [[ ${#MATCHED_FILES[@]} -eq 0 ]]; then
  echo "No learnings found matching your query."
  echo "Store your first insight with store-insight.sh"
  exit 0
fi

# Sort by basename (date prefix) to ensure cross-category recency order, then apply limit
mapfile -t SORTED_FILES < <(
  for f in "${!MATCHED_FILES[@]}"; do printf '%s\t%s\n' "$(basename "$f")" "$f"; done \
    | sort -r | cut -f2 | head -n "$LIMIT"
)

QUERY_LABEL="${KEYWORDS[*]:-}"
[[ -n "$TYPE_FILTER" ]] && QUERY_LABEL="${QUERY_LABEL:+$QUERY_LABEL, }type:$TYPE_FILTER"
[[ -n "$CATEGORY" ]] && QUERY_LABEL="${QUERY_LABEL:+$QUERY_LABEL, }category:$CATEGORY"

echo "=== Learnings: ${QUERY_LABEL} (${#SORTED_FILES[@]} of ${#MATCHED_FILES[@]}) ==="

for f in "${SORTED_FILES[@]}"; do
  TAKEAWAY=$(extract_takeaway "$f")
  REL="${f#"$LEARNINGS_DIR"/}"
  echo ""
  echo "📌 $TAKEAWAY"
  echo "   File: $REL"
done
