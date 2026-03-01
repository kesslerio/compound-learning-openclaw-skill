#!/usr/bin/env bash
set -euo pipefail
# Usage: extract-learnings.sh [--context "description of completed work"] [--outcome success|partial|failure]
# Prints extraction prompts for the agent to fill in, then calls store-insight.sh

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

CONTEXT=""
OUTCOME="success"
SCRIPTS_DIR="$(compound_scripts_dir)"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --context) CONTEXT="$2"; shift 2 ;;
        --outcome) OUTCOME="$2"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

case "$OUTCOME" in
    success|partial|failure) ;;
    *) echo "Error: --outcome must be one of: success, partial, failure" >&2; exit 1 ;;
esac

CONTEXT="${CONTEXT:-[no context provided — describe the completed work]}"

cat << PROMPT
=== COMPOUND LEARNING EXTRACTION ===
Context: ${CONTEXT}
Outcome: ${OUTCOME}

For each applicable insight type below, draft an insight.
Aim for 2-5 insights — quality over quantity.

────────────────────────────────────────
1. PATTERN: What approach worked or didn't work?
   (Skip if no clear pattern emerged)

   - What did you do?
   - Why did it work / fail?
   - What's the transferable principle?
   - In what situations would you apply this again?

────────────────────────────────────────
2. TEMPLATE: Is there a reusable structure here?
   (Skip if this was entirely one-off)

   - What parts of the output are generalizable?
   - What placeholders would parameterize it?
   - When would you use this template again?

────────────────────────────────────────
3. PREFERENCE: What user preferences were revealed?
   (Skip if no new preferences discovered)

   - Formatting, tone, or detail level preferences?
   - Communication style preferences?
   - What to do more / less of?

────────────────────────────────────────
PROMPT

if [[ "$OUTCOME" == "failure" || "$OUTCOME" == "partial" ]]; then
cat << FAILURE_PROMPT
4. FAILURE: What went wrong and how to prevent it?
   (Always fill in for failure/partial outcomes)

   - What broke down? (execution, planning, or assumptions?)
   - What were the early warning signs that were missed?
   - What would prevent this next time?

────────────────────────────────────────
FAILURE_PROMPT
else
cat << OPTIONAL_FAILURE
4. FAILURE: (optional — skip if outcome was fully successful)

────────────────────────────────────────
OPTIONAL_FAILURE
fi

cat << INSIGHT_PROMPT
5. INSIGHT: What non-obvious learning emerged?
   (The surprising, counter-intuitive, or connecting observation)

   - What did you learn that wasn't obvious going in?
   - What connection did you notice?
   - What assumption was proven wrong?

────────────────────────────────────────

NEXT STEP: For each applicable type above, store the insight:

  # 1. Write insight body to a temp file
  cat > /tmp/insight-body.md << 'EOF'
  ## Context
  [2-3 sentences: task origin and situation]

  ## The Learning
  [Self-contained insight — readable without other context]

  ## When to Apply
  [Concrete trigger conditions]

  ## Related
  [Filenames of related insights, if any]
  EOF

  # 2. Store it
  bash ${SCRIPTS_DIR}/store-insight.sh \\
    --type [pattern|template|preference|failure|insight] \\
    --category [sales|communication|decision|operations|meeting|code|general] \\
    --task "[brief task description]" \\
    --outcome ${OUTCOME} \\
    --tags "[comma-separated tags]" \\
    --takeaway "[one sentence — the key thing to remember]" \\
    --title "[Descriptive Title]" \\
    --content-file /tmp/insight-body.md

After storing all insights, search for related past learnings:
  bash ${SCRIPTS_DIR}/search-learnings.sh --limit 5

INSIGHT_PROMPT
