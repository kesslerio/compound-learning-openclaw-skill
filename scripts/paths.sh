#!/usr/bin/env bash
# Shared path resolution helpers for compound-learning scripts.

compound_resolve_script_dir() {
    local source
    source="${BASH_SOURCE[1]}"

    while [[ -L "$source" ]]; do
        local dir
        dir="$(cd -P -- "$(dirname -- "$source")" && pwd)"
        source="$(readlink -- "$source")"
        [[ "$source" != /* ]] && source="${dir}/${source}"
    done

    cd -P -- "$(dirname -- "$source")" && pwd
}

compound_learnings_dir() {
    printf '%s\n' "${COMPOUND_LEARNINGS_DIR:-${HOME}/.openclaw/learnings}"
}

compound_legacy_scripts_dir() {
    printf '%s\n' "${HOME}/.openclaw/learnings/scripts"
}

compound_local_scripts_dir() {
    compound_resolve_script_dir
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
