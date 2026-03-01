#!/usr/bin/env bash
set -euo pipefail
# Usage: store-insight.sh --type TYPE --category CAT --task TASK --outcome OUTCOME --tags TAGS --takeaway TAKEAWAY --title TITLE --content-file FILE [--reject-duplicates]
# Stores insight to COMPOUND_LEARNINGS_DIR/CATEGORY/DATE-TYPE-SLUG.md
# Updates COMPOUND_LEARNINGS_DIR/INDEX.md

resolve_script_dir() {
    local source dir
    source="${BASH_SOURCE[0]}"
    while [[ -L "$source" ]]; do
        dir="$(cd -P -- "$(dirname -- "$source")" && pwd)"
        source="$(readlink -- "$source")"
        [[ "$source" != /* ]] && source="${dir}/${source}"
    done
    cd -P -- "$(dirname -- "$source")" && pwd
}

SCRIPT_DIR="$(resolve_script_dir)"
# shellcheck source=./paths.sh
source "${SCRIPT_DIR}/paths.sh"

VALID_TYPES="pattern template preference failure insight"
VALID_CATEGORIES="sales communication decision operations meeting code general"

TYPE=""
CATEGORY=""
TASK=""
OUTCOME=""
TAGS=""
TAKEAWAY=""
TITLE=""
CONTENT_FILE=""
REJECT_DUPLICATES=0

trim() {
    local value="$1"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s' "$value"
}

normalize_text() {
    local value
    value="$(trim "$1")"
    if [[ -z "$value" ]]; then
        printf '%s' ""
        return 0
    fi
    printf '%s' "$value" | awk '{gsub(/[[:space:]]+/, " "); print tolower($0)}'
}

yaml_quote() {
    printf '"%s"' "$(printf '%s' "$1" | sed 's/"/\\"/g')"
}

json_escape() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

require_arg() {
    local name="$1"
    local value="$2"
    if [[ -z "$(trim "$value")" ]]; then
        echo "Error: --${name} is required" >&2
        exit 1
    fi
}

valid_token() {
    local list="$1"
    local token="$2"
    for item in $list; do
        if [[ "$item" == "$token" ]]; then
            return 0
        fi
    done
    return 1
}

validate_tags() {
    local tags="$1"
    local has_tag=0
    IFS=',' read -r -a parts <<< "$tags"
    for tag in "${parts[@]}"; do
        if [[ -n "$(trim "$tag")" ]]; then
            has_tag=1
            break
        fi
    done

    if [[ "$has_tag" -eq 0 ]]; then
        echo "Error: --tags must include at least one non-empty tag" >&2
        exit 1
    fi
}

extract_takeaway_value() {
    local file="$1"
    local line
    line="$(grep -m1 '^takeaway:[[:space:]]*' "$file" 2>/dev/null || true)"
    line="${line#takeaway:}"
    line="$(trim "$line")"

    if [[ "$line" == \"*\" && "$line" == *\" ]]; then
        line="${line:1:${#line}-2}"
    fi

    line="${line//\\\"/\"}"
    printf '%s' "$line"
}

find_duplicate_takeaway() {
    local normalized_target="$1"
    local category_dir="$2"

    [[ -d "$category_dir" ]] || return 1

    while IFS= read -r file; do
        local existing_takeaway normalized_existing
        existing_takeaway="$(extract_takeaway_value "$file")"
        normalized_existing="$(normalize_text "$existing_takeaway")"
        if [[ -n "$normalized_existing" && "$normalized_existing" == "$normalized_target" ]]; then
            printf '%s' "$file"
            return 0
        fi
    done < <(find "$category_dir" -maxdepth 1 -type f -name '*.md' ! -name 'INDEX.md' | sort)

    return 1
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --type) TYPE="$2"; shift 2 ;;
        --category) CATEGORY="$2"; shift 2 ;;
        --task) TASK="$2"; shift 2 ;;
        --outcome) OUTCOME="$2"; shift 2 ;;
        --tags) TAGS="$2"; shift 2 ;;
        --takeaway) TAKEAWAY="$2"; shift 2 ;;
        --title) TITLE="$2"; shift 2 ;;
        --content-file) CONTENT_FILE="$2"; shift 2 ;;
        --reject-duplicates) REJECT_DUPLICATES=1; shift ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

require_arg "type" "$TYPE"
require_arg "category" "$CATEGORY"
require_arg "task" "$TASK"
require_arg "outcome" "$OUTCOME"
require_arg "tags" "$TAGS"
require_arg "takeaway" "$TAKEAWAY"
require_arg "title" "$TITLE"
require_arg "content-file" "$CONTENT_FILE"

TYPE="$(trim "$TYPE")"
CATEGORY="$(trim "$CATEGORY")"
OUTCOME="$(trim "$OUTCOME")"
TASK="$(trim "$TASK")"
TAGS="$(trim "$TAGS")"
TAKEAWAY="$(trim "$TAKEAWAY")"
TITLE="$(trim "$TITLE")"

if ! valid_token "$VALID_TYPES" "$TYPE"; then
    echo "Error: --type must be one of: $VALID_TYPES" >&2
    exit 1
fi

if ! valid_token "$VALID_CATEGORIES" "$CATEGORY"; then
    echo "Error: --category must be one of: $VALID_CATEGORIES" >&2
    exit 1
fi

if ! valid_token "success partial failure" "$OUTCOME"; then
    echo "Error: --outcome must be one of: success, partial, failure" >&2
    exit 1
fi

if [[ ! -f "$CONTENT_FILE" ]]; then
    echo "Error: --content-file '$CONTENT_FILE' does not exist" >&2
    exit 1
fi

validate_tags "$TAGS"

DATE="$(date +%Y-%m-%d)"
SLUG="$(printf '%s' "$TITLE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g; s/-\+/-/g; s/^-\|-$//g')"
SLUG="${SLUG:0:50}"

if [[ -z "$SLUG" ]]; then
    echo "Error: --title must include at least one alphanumeric character" >&2
    exit 1
fi

LEARNINGS_DIR="$(compound_learnings_dir)"
CATEGORY_DIR="${LEARNINGS_DIR}/${CATEGORY}"
INDEX="${LEARNINGS_DIR}/INDEX.md"
FILENAME="${DATE}-${TYPE}-${SLUG}.md"
FILEPATH="${CATEGORY_DIR}/${FILENAME}"

DUPLICATE_DETECTED=false
DUPLICATE_MATCH_FILE=""
NORMALIZED_TAKEAWAY="$(normalize_text "$TAKEAWAY")"
if [[ -n "$NORMALIZED_TAKEAWAY" ]]; then
    DUPLICATE_MATCH_FILE="$(find_duplicate_takeaway "$NORMALIZED_TAKEAWAY" "$CATEGORY_DIR" || true)"
fi

if [[ -n "$DUPLICATE_MATCH_FILE" ]]; then
    DUPLICATE_DETECTED=true
    echo "Warning: duplicate takeaway detected in ${DUPLICATE_MATCH_FILE}" >&2
    if [[ "$REJECT_DUPLICATES" -eq 1 ]]; then
        echo "Error: duplicate takeaway rejected (--reject-duplicates)" >&2
        exit 1
    fi
fi

mkdir -p "$CATEGORY_DIR"
mkdir -p "$(dirname "$INDEX")"

if [[ -f "$FILEPATH" ]]; then
    COUNTER=2
    while [[ -f "${CATEGORY_DIR}/${DATE}-${TYPE}-${SLUG}-${COUNTER}.md" ]]; do
        ((COUNTER++))
    done
    FILENAME="${DATE}-${TYPE}-${SLUG}-${COUNTER}.md"
    FILEPATH="${CATEGORY_DIR}/${FILENAME}"
fi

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

if [[ ! -f "$INDEX" ]]; then
    cat > "$INDEX" << HEADER
# Learnings Index

This index is auto-updated by store-insight.sh.
Search with: bash $(compound_scripts_dir)/search-learnings.sh [keywords]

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

printf '{"stored": true, "file": "%s", "takeaway": "%s", "duplicate_detected": %s, "duplicate_match_file": "%s"}\n' \
    "$(json_escape "$FILEPATH")" \
    "$(json_escape "$TAKEAWAY")" \
    "$DUPLICATE_DETECTED" \
    "$(json_escape "$DUPLICATE_MATCH_FILE")"
