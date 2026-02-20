# Insight Format Reference

Complete specification for compound-learning insight files.

## YAML Frontmatter Spec

```yaml
---
type: [pattern|template|preference|failure|insight]  # REQUIRED
date: YYYY-MM-DD                                      # REQUIRED — auto-set by store-insight.sh
category: [sales|communication|decision|operations|meeting|code|general]  # REQUIRED
task: "Brief description of the original task"        # REQUIRED — what work produced this insight
outcome: [success|partial|failure]                    # REQUIRED — how the task went
tags: "tag1, tag2, tag3"                              # REQUIRED — comma-separated (see tagging guide)
takeaway: "One sentence — the key thing to remember"  # REQUIRED — this is what gets searched
---
```

### Field: `type`

| Value | Use When |
|-------|----------|
| `pattern` | An approach that worked or failed; repeatable behavior |
| `template` | A reusable structure, email, or document skeleton |
| `preference` | User style, tone, or detail preferences discovered |
| `failure` | What went wrong and how to prevent it next time |
| `insight` | Non-obvious learning, surprising connection, or disproven assumption |

### Field: `category`

| Value | Use For |
|-------|---------|
| `sales` | Demo prep, follow-ups, objections, pricing conversations |
| `communication` | Email style, messaging, stakeholder communication |
| `decision` | Decision frameworks, tradeoffs, criteria |
| `operations` | Process, workflow, tooling, logistics |
| `meeting` | Meeting structure, facilitation, prep |
| `code` | Code quality, architecture, debugging patterns |
| `general` | Cross-cutting learnings that don't fit elsewhere |

### Field: `tags`

Tag deliberately. Tags are the primary retrieval mechanism alongside keywords.

Include:
- **Audience/stakeholder**: `glp1-clinic`, `med-spa`, `gym`, `prospect`, `enterprise`
- **Topic area**: `pricing`, `demo`, `objection`, `roi`, `api`, `competitor`
- **Outcome type**: `closed-won`, `closed-lost`, `no-response`
- **Framework/approach**: `roi-first`, `social-proof`, `urgency`, `discovery`
- **Anything you'd search** when facing a similar task

### Field: `takeaway`

The single most important field. Rules:
- **One sentence only**
- **Actionable** — tells you what to do differently
- **Specific** — names the situation, not just the lesson
- Bad: "ROI messaging works well"
- Good: "GLP-1 clinics respond 3x better to ROI-per-patient framing than feature lists"

## File Body Structure

```markdown
# [Descriptive Title]

## Context
[2-3 sentences: What task this came from, what the situation was.
Include who was involved, what the goal was, what stage we were at.]

## The Learning
[The actual insight, pattern, template, preference, or failure analysis.
Self-contained — a reader must understand this without seeing anything else.
For templates: include the full template text with placeholders like {{CLINIC_NAME}}.]

## When to Apply
[Specific situations where this insight is relevant. Be concrete.
"Use this when..." or "Apply when facing..." — not "Use when relevant".]

## Related
[References to related insights by filename, if any.
Example: sales/2026-02-19-pattern-roi-first-glp1.md]
```

---

## Example 1: Pattern Insight (ShapeScale Sales)

**File**: `sales/2026-02-19-pattern-roi-first-glp1.md`

```markdown
---
type: pattern
date: 2026-02-19
category: sales
task: Demo follow-up email sequence for GLP-1 weight loss clinic
outcome: success
tags: demo-followup, glp1, roi, pricing, weight-loss-clinic
takeaway: GLP-1 clinics respond 3x better to ROI-per-patient framing than ShapeScale feature lists
---

# ROI-First Messaging for GLP-1 Clinics

## Context
After sending two follow-up emails leading with ShapeScale features (3D scanning, body composition
tracking), the prospect went cold. Switched to ROI framing — "$X revenue per scan, Y% patient
retention improvement" — and got a response within 2 hours.

## The Learning
GLP-1 clinics are financially focused right now. Their patients are paying $800-1200/month for
medication; everything else competes for attention against that anchor. Lead with the revenue and
retention math, not the technology. Specific numbers matter more than categories — "3 additional
scans per patient per year at $150" beats "increase scan frequency".

Feature-led pitches feel like vendor noise. ROI-led pitches feel like a business case they can
bring to their office manager.

## When to Apply
- Any follow-up email to a GLP-1 clinic prospect who has gone cold
- First outreach to a GLP-1 clinic you haven't demoed yet
- Responding to "we're interested but need to think about it" from a GLP-1 prospect
- Any pricing conversation with a weight-loss-focused clinic

## Related
sales/2026-02-19-template-glp1-followup-email.md
```

---

## Example 2: Template Insight (ShapeScale Sales)

**File**: `sales/2026-02-19-template-glp1-followup-email.md`

```markdown
---
type: template
date: 2026-02-19
category: sales
task: Demo follow-up email sequence for GLP-1 weight loss clinic
outcome: success
tags: demo-followup, glp1, email-template, roi
takeaway: ROI-framed demo follow-up template for GLP-1 clinics — swap in numbers, hit send
---

# GLP-1 Clinic Demo Follow-Up Email Template

## Context
Template extracted from the follow-up sequence that reopened a cold GLP-1 clinic prospect.
Converted from feature-led to ROI-led framing based on pattern insight.

## The Learning

**Subject**: {{CLINIC_NAME}} + ShapeScale: the math

Hi {{FIRST_NAME}},

Quick follow-up on our demo. I ran the numbers for a clinic like yours:

- {{PATIENT_COUNT}} active GLP-1 patients
- 3 scans per patient per year at ${{SCAN_PRICE}} → ${{ANNUAL_REVENUE}} in scan revenue
- Patients who track progress with body composition stay on GLP-1 {{RETENTION_LIFT}}% longer
- At ${{MONTHLY_RATE}}/month per patient, that's ${{RETENTION_REVENUE}} in additional retention revenue

ShapeScale pays for itself with {{BREAKEVEN_PATIENTS}} patients. You have {{PATIENT_COUNT}}.

Worth 15 minutes to walk through the full ROI model?

{{SIGNATURE}}

**Placeholders to fill:**
- CLINIC_NAME, FIRST_NAME, SIGNATURE — from CRM
- PATIENT_COUNT — ask during discovery or estimate from clinic size
- SCAN_PRICE — standard $150 or their stated rate
- ANNUAL_REVENUE = PATIENT_COUNT × 3 × SCAN_PRICE
- RETENTION_LIFT — use 23% (our benchmark) until you have clinic-specific data
- MONTHLY_RATE — their GLP-1 program pricing
- RETENTION_REVENUE = PATIENT_COUNT × RETENTION_LIFT% × MONTHLY_RATE × 3
- BREAKEVEN_PATIENTS — ShapeScale monthly cost ÷ (SCAN_PRICE × 3)

## When to Apply
- 3-5 days after a demo with a GLP-1 clinic when no response to initial follow-up
- First outreach to a GLP-1 clinic (adapt as cold email)
- When a prospect says "interesting but we need to see the ROI"

## Related
sales/2026-02-19-pattern-roi-first-glp1.md
```

---

## Example 3: Failure Insight (ShapeScale Sales)

**File**: `sales/2026-02-20-failure-pricing-before-qualification.md`

```markdown
---
type: failure
date: 2026-02-20
category: sales
task: Inbound inquiry response to med-spa prospect
outcome: failure
tags: pricing, qualification, med-spa, inbound, sticker-shock
takeaway: Sending ShapeScale pricing before qualification causes sticker-shock drop-off — qualify ROI fit first
---

# Pricing Before Qualification Kills Inbound Leads

## Context
A med-spa submitted an inbound inquiry. Responded within 10 minutes with full pricing sheet.
No response after that — prospect went completely cold despite initial enthusiasm.
Same pattern has happened 3 times in 6 weeks with inbound leads.

## The Learning
ShapeScale pricing ($2,500-4,000/month depending on tier) requires context to land well.
Without qualification, prospects compare it to their existing costs as a raw line item.
With qualification, they compare it to the revenue it generates.

The sequence that works:
1. Respond fast (within 1 hour) — this is right
2. Ask 2-3 qualification questions: patient volume, current body comp measurement method, GLP-1/weight-loss focus?
3. Schedule a 15-minute call to walk through ROI model
4. Share pricing on the call after anchoring to revenue impact

Never send the pricing PDF as a standalone email — it strips all context.

Early warning sign: prospect asks "how much is it?" in first inquiry → don't answer directly,
pivot to "depends on your setup, let me show you the ROI model first."

## When to Apply
- Any inbound inquiry where prospect asks for pricing before a call
- Any outbound sequence where pricing is requested early
- When a prospect asks "can you just send me the pricing?" via email

## Related
sales/2026-02-19-pattern-roi-first-glp1.md
```

---

## Anti-Patterns to Avoid

**Vague takeaways** (unfindable, unactionable):
- ❌ "Communication is important"
- ❌ "ROI messaging works"
- ✅ "GLP-1 clinics respond 3x better to ROI-per-patient framing than feature lists"

**Multiple insights in one file** (breaks retrieval):
- ❌ One file with "what worked, what didn't, and 3 preferences"
- ✅ Separate files for the pattern, the failure, and each preference

**Over-extraction** (dilutes quality):
- ❌ 15 insights from one email conversation
- ✅ 2-3 sharp insights that are truly reusable

**No "When to Apply"** (makes insight theoretical):
- ❌ Leaving the section blank
- ✅ "Use when a GLP-1 prospect goes cold after demo" — specific trigger

**Generic tags** (kills searchability):
- ❌ tags: "sales, email, communication"
- ✅ tags: "demo-followup, glp1, roi, cold-prospect, weight-loss-clinic"

## Tagging Conventions

Prefer compound tags with hyphens for specificity:
- `glp1-clinic` not `glp1` and `clinic` separately (when they always go together)
- `closed-won`, `closed-lost` for outcome-specific insights
- `demo-followup`, `cold-outreach`, `inbound-inquiry` for workflow stage
- Proper nouns for specific clinics or prospects when the learning is stakeholder-specific
