---
name: compound-learning
description: "Extract and store learnings from completed work to make the next task easier. Use after any significant deliverable — demos, emails, code reviews, research. Triggers: 'what did we learn', 'capture what worked', 'extract learnings', 'that didn't go well', after high-stakes work."
metadata: {"openclaw":{"emoji":"🧠"}}
---

# Compound Learning: Knowledge Compounding Skill

You are orchestrating the **knowledge compounding loop** for ShapeScale. Your job: extract learnings from completed work and feed them back into the system so the next task is easier than the last.

**The magic is in the compounding.** Skip this phase and you're just working, not building.

## When to Trigger

Trigger this skill after:
- **Demo prep** — What worked in the demo script, what fell flat with prospects
- **Follow-up emails** — What language drove responses, what got ignored
- **Code reviews** — Patterns in bugs found, recurring quality issues
- **Research tasks** — New market intel, competitor insights, pricing discoveries
- **Negotiations** — What objections surfaced, what responses landed
- **Any high-stakes work** that took significant effort or produced notable results

Natural language triggers: "what did we learn", "capture what worked", "extract learnings", "that didn't go well", "let's document this", "future me needs to know this"

## 4-Phase Process

### Phase 1: Parallel Analysis

Simultaneously analyze the completed work across all applicable lenses:

1. **Pattern lens** — What approach worked or didn't? What would you repeat?
2. **Template lens** — Is this output reusable? What parts generalize?
3. **Preference lens** — What user preferences were revealed? Style, tone, detail level?
4. **Failure/Insight lens** — What went wrong or surprised you?

### Phase 2: Produce Discrete Insights

From the analysis, produce **individual, self-contained insights**. Each insight should stand alone — it may be read months later with no other context.

Most tasks yield 2-5 insights. Each applicable type gets its own file.

| Type | What It Captures | ShapeScale Example |
|------|-----------------|-------------------|
| `pattern` | An approach that worked or didn't | "ROI framing with GLP-1 clinics closes faster than feature-led pitches" |
| `template` | A reusable structure for future work | Standard demo follow-up email with outcome-specific variants |
| `preference` | User style/tone/detail preference | "Art prefers bullet summaries over prose in deal stage updates" |
| `failure` | What went wrong and how to prevent it | "Sending pricing before qualification leads to sticker shock drop-off" |
| `insight` | Non-obvious learning or connection | "Prospects who ask about API access are 3x more likely to close as enterprise" |

### Phase 3: Store via store-insight.sh

For each insight, call:

```bash
# Create a temp file with the insight body
cat > /tmp/insight-body.md << 'EOF'
## Context
[2-3 sentences: what task this came from, what the situation was]

## The Learning
[The actual insight. Self-contained — readable without other context.]

## When to Apply
[Specific situations where this insight is relevant. Be concrete.]

## Related
[References to related insights by filename, if any]
EOF

bash ~/.openclaw/learnings/scripts/store-insight.sh \
  --type pattern \
  --category sales \
  --task "Demo follow-up email for GLP-1 weight loss clinic" \
  --outcome success \
  --tags "demo-followup,glp1,roi,pricing" \
  --takeaway "ROI framing with GLP-1 clinics closes faster than feature-led pitches" \
  --title "ROI-First Messaging for GLP-1 Clinics" \
  --content-file /tmp/insight-body.md
```

### Phase 4: Update Summary + Search Hooks

After storing insights:
1. Report what was stored: type, category, takeaway for each
2. Suggest future search hooks:
   - "Before your next GLP-1 clinic demo: `bash ~/.openclaw/learnings/scripts/search-learnings.sh glp1 sales`"
   - "Before drafting a demo follow-up: `bash ~/.openclaw/learnings/scripts/search-learnings.sh demo-followup sales`"

## Insight File Format

```markdown
---
type: pattern
date: 2026-02-19
category: sales
task: Demo follow-up email for GLP-1 weight loss clinic
outcome: success
tags: demo-followup, glp1, roi, pricing
takeaway: ROI framing with GLP-1 clinics closes faster than feature-led pitches
---

# ROI-First Messaging for GLP-1 Clinics

## Context
[Situation description]

## The Learning
[Self-contained insight]

## When to Apply
[Concrete trigger conditions]

## Related
[Filenames of related insights]
```

## Search Integration

Before starting similar work, search past learnings:

```bash
# Before drafting a demo follow-up email
bash ~/.openclaw/learnings/scripts/search-learnings.sh demo-followup sales

# Before preparing for a specific clinic type
bash ~/.openclaw/learnings/scripts/search-learnings.sh --category sales glp1

# Before handling a specific objection type
bash ~/.openclaw/learnings/scripts/search-learnings.sh --category sales --type pattern objection

# See recent learnings across all categories
bash ~/.openclaw/learnings/scripts/search-learnings.sh --limit 10
```

## Anti-Patterns

- **No vague observations.** "The demo went well" is not an insight. "Opening with the 3D scan live demo before any slides increased engagement" is.
- **No over-extraction.** 2-5 insights per task, not 20. Quality over quantity.
- **No generic takeaways.** Every takeaway must be concrete enough to guide future action.
- **No skipping failures.** Failed tasks are the most valuable compounding opportunities.
- **No monolithic docs.** One insight per file. This is what makes retrieval work.

## Integration Hooks

### shapescale-sales
Search past learnings before drafting emails, follow-ups, or objection responses:
```bash
bash ~/.openclaw/learnings/scripts/search-learnings.sh --category sales
```

Extract learnings after completing significant sales tasks (demos, negotiations, closes).

### shapescale-crm
Extract learnings after deal stage changes, especially:
- When a deal moves to `Closed Won` — capture what worked
- When a deal goes `Closed Lost` — capture failure insights
- After any unusual negotiation or objection pattern

## Scripts Reference

| Script | Purpose |
|--------|---------|
| `extract-learnings.sh` | Orchestration entry point — prints extraction prompts |
| `store-insight.sh` | Stores a single insight to `~/.openclaw/learnings/` |
| `search-learnings.sh` | Searches stored learnings by keyword/category/type |

Scripts are installed at: `~/.openclaw/learnings/scripts/`

See `references/insight-format.md` for complete format spec and examples.
