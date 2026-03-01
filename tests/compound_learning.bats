#!/usr/bin/env bats

setup() {
    SKILL_ROOT="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
    SCRIPTS_DIR="${SKILL_ROOT}/scripts"

    TMP_ROOT="$(mktemp -d)"
    export COMPOUND_LEARNINGS_DIR="${TMP_ROOT}/learnings"
    export COMPOUND_LEARNINGS_SCRIPTS_DIR="${SCRIPTS_DIR}"

    cat > "${TMP_ROOT}/insight-body.md" <<'BODY'
## Context
Test context

## The Learning
Test learning

## When to Apply
Anytime

## Related
None
BODY

    BODY_FILE="${TMP_ROOT}/insight-body.md"
}

teardown() {
    rm -rf "${TMP_ROOT}"
}

@test "store-insight writes insight and index" {
    run bash "${SCRIPTS_DIR}/store-insight.sh" \
        --type pattern \
        --category operations \
        --task "deploy drill" \
        --outcome success \
        --tags "deploy,rollback" \
        --takeaway "Rollback rehearsal reduces risk" \
        --title "Rollback Drill" \
        --content-file "${BODY_FILE}"

    [ "$status" -eq 0 ]
    [[ "$output" == *'"stored": true'* ]]

    run find "${COMPOUND_LEARNINGS_DIR}/operations" -type f -name '*.md'
    [ "$status" -eq 0 ]
    [ "$(echo "$output" | wc -l | tr -d ' ')" -eq 1 ]

    [ -f "${COMPOUND_LEARNINGS_DIR}/INDEX.md" ]
}

@test "store-insight rejects empty tags" {
    run bash "${SCRIPTS_DIR}/store-insight.sh" \
        --type pattern \
        --category operations \
        --task "deploy drill" \
        --outcome success \
        --tags " ,  , " \
        --takeaway "Rollback rehearsal reduces risk" \
        --title "Rollback Drill" \
        --content-file "${BODY_FILE}"

    [ "$status" -ne 0 ]
    [[ "$output" == *"--tags must include at least one non-empty tag"* ]]
}

@test "duplicate takeaway is detected and allowed by default" {
    run bash "${SCRIPTS_DIR}/store-insight.sh" \
        --type pattern \
        --category operations \
        --task "deploy drill" \
        --outcome success \
        --tags "deploy,rollback" \
        --takeaway "Rollback rehearsal reduces risk" \
        --title "Rollback Drill One" \
        --content-file "${BODY_FILE}"
    [ "$status" -eq 0 ]

    run bash "${SCRIPTS_DIR}/store-insight.sh" \
        --type insight \
        --category operations \
        --task "deploy drill two" \
        --outcome success \
        --tags "deploy,rollback" \
        --takeaway "rollback rehearsal reduces risk" \
        --title "Rollback Drill Two" \
        --content-file "${BODY_FILE}"

    [ "$status" -eq 0 ]
    [[ "$output" == *'"duplicate_detected": true'* ]]
    [[ "$output" == *'"duplicate_match_file": "'* ]]
}

@test "duplicate takeaway can be rejected" {
    run bash "${SCRIPTS_DIR}/store-insight.sh" \
        --type pattern \
        --category operations \
        --task "deploy drill" \
        --outcome success \
        --tags "deploy,rollback" \
        --takeaway "Rollback rehearsal reduces risk" \
        --title "Rollback Drill One" \
        --content-file "${BODY_FILE}"
    [ "$status" -eq 0 ]

    run bash "${SCRIPTS_DIR}/store-insight.sh" \
        --type insight \
        --category operations \
        --task "deploy drill two" \
        --outcome success \
        --tags "deploy,rollback" \
        --takeaway "Rollback rehearsal reduces risk" \
        --title "Rollback Drill Two" \
        --content-file "${BODY_FILE}" \
        --reject-duplicates

    [ "$status" -ne 0 ]
    [[ "$output" == *"duplicate takeaway rejected"* ]]
}

@test "search-learnings handles empty store gracefully" {
    rm -rf "${COMPOUND_LEARNINGS_DIR}"

    run bash "${SCRIPTS_DIR}/search-learnings.sh" --limit 5
    [ "$status" -eq 0 ]
    [[ "$output" == *"No learnings found."* ]]
}

@test "extract-learnings prints resolved script path" {
    run bash "${SCRIPTS_DIR}/extract-learnings.sh" --context "test" --outcome success
    [ "$status" -eq 0 ]
    [[ "$output" == *"${SCRIPTS_DIR}/store-insight.sh"* ]]
    [[ "$output" == *"${SCRIPTS_DIR}/search-learnings.sh"* ]]
}

@test "install-compat creates legacy path symlinks" {
    export HOME="${TMP_ROOT}/home"

    run bash "${SCRIPTS_DIR}/install-compat.sh"
    [ "$status" -eq 0 ]

    [ -L "${HOME}/.openclaw/learnings/scripts/store-insight.sh" ]
    [ -L "${HOME}/.openclaw/learnings/scripts/search-learnings.sh" ]
    [ -L "${HOME}/.openclaw/learnings/scripts/extract-learnings.sh" ]

    run bash "${HOME}/.openclaw/learnings/scripts/search-learnings.sh" --limit 1
    [ "$status" -eq 0 ]
    [[ "$output" == *"No learnings found."* ]]
}
