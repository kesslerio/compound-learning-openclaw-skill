# compound-learning-openclaw-skill

A lightweight skill to capture reusable lessons from completed work.

The core idea: every significant task should make future tasks faster, safer, and easier.

## Why This Skill Is Useful

Most teams repeat mistakes because lessons stay in chat history and vanish from working memory.
This skill creates a searchable learning loop with almost no overhead.

### Benefits

- Reduces repeated mistakes by storing explicit "what to do next time" guidance
- Speeds up execution by making prior patterns retrievable in seconds
- Improves consistency across sessions and agents
- Turns failures into durable guardrails
- Keeps learnings vendor-neutral and portable across projects

## Common Use Cases

### Engineering
- Flaky test fixed, store the root pattern and preferred fix method
- Production incident resolved, store prevention checklist
- Refactor completed, store what architectural pattern worked

### Operations
- Cron or workflow routing issue fixed, store exact validation steps
- Deployment rollback succeeded, store reusable release guardrails
- Tooling outage handled, store fallback workflow

### Sales / Communication
- Messaging pattern that improved response rates
- Follow-up sequence that reliably converts
- Objection-handling line that repeatedly works

### Research / Analysis
- Better analysis framework discovered
- Faster source-validation workflow defined
- Reliable decision rubric established

### Postmortems
- Capture failure mode + early warning signals
- Store corrective action that actually prevented recurrence

## How It Works

1. Search prior learnings before significant work.
2. Execute task.
3. Extract 2-5 concrete insights.
4. Store each insight with tags and apply-conditions.
5. Reuse on next similar task.

## Contents

- `SKILL.md` - skill behavior and operator guidance
- `scripts/store-insight.sh` - store one insight
- `scripts/search-learnings.sh` - search prior insights
- `scripts/extract-learnings.sh` - guided extraction prompt scaffold
- `scripts/install-compat.sh` - install legacy compatibility wrappers
- `references/insight-format.md` - schema and examples
- `tests/compound_learning.bats` - behavior tests

## Path Contracts

### Canonical (preferred)

```bash
SKILL_DIR="$HOME/.openclaw/skills/compound-learning-openclaw-skill"
bash "$SKILL_DIR/scripts/store-insight.sh" --help
```

### Compatibility (legacy callers)

Install wrappers at `~/.openclaw/learnings/scripts`:

```bash
SKILL_DIR="$HOME/.openclaw/skills/compound-learning-openclaw-skill"
bash "$SKILL_DIR/scripts/install-compat.sh"
```

## Environment

- `COMPOUND_LEARNINGS_DIR`
  - default: `~/.openclaw/learnings`
  - controls storage location for insights and `INDEX.md`
- `COMPOUND_LEARNINGS_SCRIPTS_DIR`
  - optional override for script path hints in prompts/output

## Storage Layout

- `${COMPOUND_LEARNINGS_DIR:-~/.openclaw/learnings}/<category>/YYYY-MM-DD-type-slug.md`
- `${COMPOUND_LEARNINGS_DIR:-~/.openclaw/learnings}/INDEX.md`

## Quick Start

```bash
SKILL_DIR="$HOME/.openclaw/skills/compound-learning-openclaw-skill"

# 1) Search before similar work
bash "$SKILL_DIR/scripts/search-learnings.sh" --limit 10

# 2) Extract learnings after task completion
bash "$SKILL_DIR/scripts/extract-learnings.sh" --context "release rollback drill" --outcome success

# 3) Store one concrete insight
cat > /tmp/insight-body.md << 'BODY'
## Context
Production deploy included migration and rollback rehearsal.

## The Learning
Rehearsed rollback found missing env var before prod.

## When to Apply
Any release with irreversible migrations.

## Related
None
BODY

bash "$SKILL_DIR/scripts/store-insight.sh" \
  --type pattern \
  --category operations \
  --task "release rollback drill" \
  --outcome success \
  --tags "release,rollback,reliability" \
  --takeaway "Rehearsing rollback before deploy prevents avoidable incidents." \
  --title "Rehearse Rollback Before Risky Releases" \
  --content-file /tmp/insight-body.md
```

## Quality Controls

- Use `--reject-duplicates` when you want strict duplicate takeaway blocking
- Keep insights specific and actionable
- Prefer one insight per file
- Avoid vague statements like "communication matters"

## CI / Validation

- `shellcheck` for script linting
- `bats` for behavior tests

Run locally:

```bash
nix run nixpkgs#shellcheck -- scripts/*.sh
nix run nixpkgs#bats -- tests/compound_learning.bats
```
