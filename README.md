# compound-learning-openclaw-skill

Vendor-neutral skill for capturing reusable learnings from completed work.

## Contents

- `SKILL.md` - skill instructions and workflow
- `scripts/store-insight.sh` - store one insight entry
- `scripts/search-learnings.sh` - search prior insights
- `scripts/extract-learnings.sh` - extraction prompt scaffold
- `references/insight-format.md` - schema and examples

## Storage Layout

Insights are stored in:

- `~/.openclaw/learnings/<category>/YYYY-MM-DD-type-slug.md`
- `~/.openclaw/learnings/INDEX.md`

## Quick Usage

```bash
# Store one insight
bash ~/.openclaw/learnings/scripts/store-insight.sh \
  --type pattern \
  --category operations \
  --task "Release rollback rehearsal" \
  --outcome success \
  --tags "release,rollback" \
  --takeaway "Rollback rehearsal reduces production risk." \
  --title "Rehearse Rollback Before Deploy" \
  --content-file /tmp/insight-body.md

# Search previous insights
bash ~/.openclaw/learnings/scripts/search-learnings.sh rollback operations
```
