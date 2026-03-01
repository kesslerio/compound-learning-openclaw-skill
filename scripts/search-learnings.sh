#!/usr/bin/env bash
set -euo pipefail
# Usage: search-learnings.sh [KEYWORD...] [--category CAT] [--type TYPE] [--limit N]
# Searches COMPOUND_LEARNINGS_DIR by keyword/tag/category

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

LEARNINGS_DIR="$(compound_learnings_dir)"
CATEGORY=""
TYPE_FILTER=""
LIMIT=5
KEYWORDS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --category) CATEGORY="$2"; shift 2 ;;
        --type) TYPE_FILTER="$2"; shift 2 ;;
        --limit) LIMIT="$2"; shift 2 ;;
        --*) echo "Unknown option: $1" >&2; exit 1 ;;
        *) KEYWORDS+=("$1"); shift ;;
    esac
done

if ! [[ "$LIMIT" =~ ^[0-9]+$ ]] || [[ "$LIMIT" -lt 1 ]]; then
    echo "Error: --limit must be a positive integer" >&2
    exit 1
fi

has_insight_files() {
    find "$1" -type f -name '*.md' ! -name 'INDEX.md' -print -quit 2>/dev/null | grep -q .
}

if [[ ! -d "$LEARNINGS_DIR" ]] || ! has_insight_files "$LEARNINGS_DIR"; then
    echo "No learnings found. Store your first insight with store-insight.sh"
    exit 0
fi

if [[ -n "$CATEGORY" ]]; then
    SEARCH_DIR="${LEARNINGS_DIR}/${CATEGORY}"
    if [[ ! -d "$SEARCH_DIR" ]] || ! has_insight_files "$SEARCH_DIR"; then
        echo "No learnings found in category: $CATEGORY"
        echo "Store your first insight with store-insight.sh"
        exit 0
    fi
else
    SEARCH_DIR="$LEARNINGS_DIR"
fi

extract_takeaway() {
    local file="$1"
    grep -m1 '^takeaway:' "$file" 2>/dev/null | sed 's/^takeaway: *//' || echo "(no takeaway)"
}

if [[ ${#KEYWORDS[@]} -eq 0 ]] && [[ -z "$TYPE_FILTER" ]]; then
    mapfile -t files < <(
        find "$SEARCH_DIR" -type f -name '*.md' ! -name 'INDEX.md' -printf '%f\t%p\n' \
            | sort -r \
            | cut -f2 \
            | head -n "$LIMIT"
    )

    if [[ ${#files[@]} -eq 0 ]]; then
        echo "No learnings found. Store your first insight with store-insight.sh"
        exit 0
    fi

    echo "=== Recent Learnings (${#files[@]}) ==="
    for file in "${files[@]}"; do
        takeaway="$(extract_takeaway "$file")"
        rel="${file#"$LEARNINGS_DIR"/}"
        echo ""
        echo "📌 $takeaway"
        echo "   File: $rel"
    done
    exit 0
fi

declare -A matched_files=()

if [[ ${#KEYWORDS[@]} -gt 0 ]]; then
    for keyword in "${KEYWORDS[@]}"; do
        while IFS= read -r file; do
            [[ -n "$file" ]] && matched_files["$file"]=1
        done < <(grep -ril -- "$keyword" "$SEARCH_DIR" 2>/dev/null | grep '\.md$' | grep -v 'INDEX.md' || true)
    done
else
    while IFS= read -r file; do
        [[ -n "$file" ]] && matched_files["$file"]=1
    done < <(find "$SEARCH_DIR" -type f -name '*.md' ! -name 'INDEX.md' 2>/dev/null || true)
fi

if [[ -n "$TYPE_FILTER" ]]; then
    declare -A filtered_files=()
    for file in "${!matched_files[@]}"; do
        if grep -q "^type: ${TYPE_FILTER}$" "$file" 2>/dev/null; then
            filtered_files["$file"]=1
        fi
    done
    unset matched_files
    declare -A matched_files=()
    for file in "${!filtered_files[@]}"; do
        matched_files["$file"]=1
    done
fi

if [[ ${#matched_files[@]} -eq 0 ]]; then
    echo "No learnings found matching your query."
    echo "Store your first insight with store-insight.sh"
    exit 0
fi

mapfile -t sorted_files < <(
    for file in "${!matched_files[@]}"; do
        printf '%s\t%s\n' "$(basename "$file")" "$file"
    done | sort -r | cut -f2 | head -n "$LIMIT"
)

query_label="${KEYWORDS[*]:-}"
[[ -n "$TYPE_FILTER" ]] && query_label="${query_label:+$query_label, }type:$TYPE_FILTER"
[[ -n "$CATEGORY" ]] && query_label="${query_label:+$query_label, }category:$CATEGORY"

echo "=== Learnings: ${query_label} (${#sorted_files[@]} of ${#matched_files[@]}) ==="

for file in "${sorted_files[@]}"; do
    takeaway="$(extract_takeaway "$file")"
    rel="${file#"$LEARNINGS_DIR"/}"
    echo ""
    echo "📌 $takeaway"
    echo "   File: $rel"
done
