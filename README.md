# compound-learning-openclaw-skill

Vendor-neutral skill for capturing reusable learnings from completed work.

## Contents

- `SKILL.md` - skill instructions and workflow
- `scripts/store-insight.sh` - store one insight entry
- `scripts/search-learnings.sh` - search prior insights
- `scripts/extract-learnings.sh` - extraction prompt scaffold
- `scripts/install-compat.sh` - install legacy compatibility wrappers
- `references/insight-format.md` - schema and examples

## Path Contracts

### Canonical (preferred)

Run scripts from the skill directory:

```bash
SKILL_DIR="$HOME/.openclaw/skills/compound-learning-openclaw-skill"
bash "$SKILL_DIR/scripts/store-insight.sh" --help
```

### Compatibility (legacy callers)

Install wrappers/symlinks at `~/.openclaw/learnings/scripts`:

```bash
SKILL_DIR="$HOME/.openclaw/skills/compound-learning-openclaw-skill"
bash "$SKILL_DIR/scripts/install-compat.sh"
```

## Environment

- `COMPOUND_LEARNINGS_DIR`
  - default: `~/.openclaw/learnings`
  - controls where insight files and `INDEX.md` are stored
- `COMPOUND_LEARNINGS_SCRIPTS_DIR`
  - optional override for script path hints in prompts/output

## Storage Layout

Insights are stored in:

- `${COMPOUND_LEARNINGS_DIR:-~/.openclaw/learnings}/<category>/YYYY-MM-DD-type-slug.md`
- `${COMPOUND_LEARNINGS_DIR:-~/.openclaw/learnings}/INDEX.md`

## Quick Usage

```bash
SKILL_DIR="$HOME/.openclaw/skills/compound-learning-openclaw-skill"

# Store one insight
bash "$SKILL_DIR/scripts/store-insight.sh" \
  --type pattern \
  --category operations \
  --task "Release rollback rehearsal" \
  --outcome success \
  --tags "release,rollback" \
  --takeaway "Rollback rehearsal reduces production risk." \
  --title "Rehearse Rollback Before Deploy" \
  --content-file /tmp/insight-body.md

# Search previous insights
bash "$SKILL_DIR/scripts/search-learnings.sh" rollback operations
```
