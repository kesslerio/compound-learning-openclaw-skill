#!/usr/bin/env bash
# Shared path resolution helpers for compound-learning scripts.

compound_learnings_dir() {
    printf '%s\n' "${COMPOUND_LEARNINGS_DIR:-${HOME}/.openclaw/learnings}"
}

compound_legacy_scripts_dir() {
    printf '%s\n' "${HOME}/.openclaw/learnings/scripts"
}

compound_local_scripts_dir() {
    local source
    source="${BASH_SOURCE[0]}"
    while [[ -L "$source" ]]; do
        source="$(readlink "$source")"
    done
    (cd -P -- "$(dirname -- "$source")" && pwd)
}

compound_scripts_dir() {
    if [[ -n "${COMPOUND_LEARNINGS_SCRIPTS_DIR:-}" ]]; then
        printf '%s\n' "${COMPOUND_LEARNINGS_SCRIPTS_DIR}"
        return 0
    fi

    local local_dir
    local_dir="$(compound_local_scripts_dir)"
    if [[ -f "${local_dir}/store-insight.sh" ]]; then
        printf '%s\n' "$local_dir"
        return 0
    fi

    compound_legacy_scripts_dir
}
