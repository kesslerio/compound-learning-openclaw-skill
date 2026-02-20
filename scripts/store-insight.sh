#!/usr/bin/env bash
set -euo pipefail
# Usage: store-insight.sh --type TYPE --category CAT --task TASK --outcome OUTCOME --tags TAGS --takeaway TAKEAWAY --title TITLE --content-file FILE
# Stores insight to ~/.openclaw/learnings/CATEGORY/DATE-TYPE-SLUG.md
# Updates ~/.openclaw/learnings/INDEX.md

VALID_TYPES="pattern template preference failure insight"
VALID_CATEGORIES="sales communication decision operations meeting code general"

# ── Argument parsing ──────────────────────────────────────────────────────────
TYPE=""
CATEGORY=""
TASK=""
OUTCOME=""
TAGS=""
TAKEAWAY=""
TITLE=""
CONTENT_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --type)        TYPE="$2";         shift 2 ;;
    --category)    CATEGORY="$2";     shift 2 ;;
    --task)        TASK="$2";         shift 2 ;;
    --outcome)     OUTCOME="$2";      shift 2 ;;
    --tags)        TAGS="$2";         shift 2 ;;
    --takeaway)    TAKEAWAY="$2";     shift 2 ;;
    --title)       TITLE="$2";        shift 2 ;;
    --content-file) CONTENT_FILE="$2"; shift 2 ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

# ── Validation ────────────────────────────────────────────────────────────────
_require() { [[ -n "${!1}" ]] || { echo "Error: --${1//_/-} is required" >&2; exit 1; }; }
_require TYPE
_require CATEGORY
_require TASK
_require OUTCOME
_require TAGS
_require TAKEAWAY
_require TITLE
_require CONTENT_FILE

if ! echo "$VALID_TYPES" | grep -qw "$TYPE"; then
  echo "Error: --type must be one of: $VALID_TYPES" >&2
  exit 1
fi

if ! echo "$VALID_CATEGORIES" | grep -qw "$CATEGORY"; then
  echo "Error: --category must be one of: $VALID_CATEGORIES" >&2
  exit 1
fi

if ! echo "success partial failure" | grep -qw "$OUTCOME"; then
  echo "Error: --outcome must be one of: success, partial, failure" >&2
  exit 1
fi

if [[ ! -f "$CONTENT_FILE" ]]; then
  echo "Error: --content-file '$CONTENT_FILE' does not exist" >&2
  exit 1
fi

# ── Generate filename ─────────────────────────────────────────────────────────
DATE=$(date +%Y-%m-%d)
# Slug: lowercase, spaces/special chars → hyphens, collapse multiple hyphens
SLUG=$(echo "$TITLE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/-\+/-/g' | sed 's/^-\|-$//g')
# Truncate slug to 50 chars
SLUG="${SLUG:0:50}"

LEARNINGS_DIR="${HOME}/.openclaw/learnings"
CATEGORY_DIR="${LEARNINGS_DIR}/${CATEGORY}"
FILENAME="${DATE}-${TYPE}-${SLUG}.md"
FILEPATH="${CATEGORY_DIR}/${FILENAME}"
INDEX="${LEARNINGS_DIR}/INDEX.md"

# ── Create directories ────────────────────────────────────────────────────────
mkdir -p "$CATEGORY_DIR"
mkdir -p "$(dirname "$INDEX")"

# ── Guard against silent overwrite ────────────────────────────────────────────
if [[ -f "$FILEPATH" ]]; then
  # Append a counter suffix to make the filename unique
  COUNTER=2
  while [[ -f "${CATEGORY_DIR}/${DATE}-${TYPE}-${SLUG}-${COUNTER}.md" ]]; do
    (( COUNTER++ ))
  done
  FILENAME="${DATE}-${TYPE}-${SLUG}-${COUNTER}.md"
  FILEPATH="${CATEGORY_DIR}/${FILENAME}"
fi

# ── Quote a value for YAML (wrap in double-quotes, escaping internal quotes) ──
yaml_quote() { printf '"%s"' "$(echo "$1" | sed 's/"/\\"/g')"; }

# ── Write insight file ────────────────────────────────────────────────────────
cat > "$FILEPATH" << FRONTMATTER
---
type: ${TYPE}
date: ${DATE}
category: ${CATEGORY}
task: $(yaml_quote "${TASK}")
outcome: ${OUTCOME}
tags: $(yaml_quote "${TAGS}")
takeaway: $(yaml_quote "${TAKEAWAY}")
---

# ${TITLE}

FRONTMATTER

cat "$CONTENT_FILE" >> "$FILEPATH"

# ── Update INDEX.md ───────────────────────────────────────────────────────────
if [[ ! -f "$INDEX" ]]; then
  cat > "$INDEX" << 'HEADER'
# Learnings Index

This index is auto-updated by store-insight.sh.
Search with: bash ~/.openclaw/learnings/scripts/search-learnings.sh [keywords]

---

HEADER
fi

cat >> "$INDEX" << ENTRY

## ${DATE} | ${TYPE} | ${CATEGORY} | ${TITLE}
Tags: ${TAGS}
Takeaway: ${TAKEAWAY}
File: ${CATEGORY}/${FILENAME}
---
ENTRY

# ── Output result ─────────────────────────────────────────────────────────────
printf '{"stored": true, "file": "%s", "takeaway": "%s"}\n' \
  "$FILEPATH" \
  "$(echo "$TAKEAWAY" | sed 's/"/\\"/g')"
