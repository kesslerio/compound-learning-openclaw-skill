#!/usr/bin/env bash
set -euo pipefail
# Install compatibility symlinks at ~/.openclaw/learnings/scripts -> canonical skill scripts.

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

DRY_RUN=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) DRY_RUN=1; shift ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

COMPAT_DIR="$(compound_legacy_scripts_dir)"
mkdir -p "$COMPAT_DIR"

link_script() {
    local name="$1"
    local src="${SCRIPT_DIR}/${name}.sh"
    local dst="${COMPAT_DIR}/${name}.sh"

    if [[ ! -f "$src" ]]; then
        echo "Error: missing source script $src" >&2
        exit 1
    fi

    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "[dry-run] ln -sfn ${src} ${dst}"
        return 0
    fi

    ln -sfn "$src" "$dst"
    echo "linked ${dst} -> ${src}"
}

link_script "store-insight"
link_script "search-learnings"
link_script "extract-learnings"

echo "Compatibility install complete: ${COMPAT_DIR}"
