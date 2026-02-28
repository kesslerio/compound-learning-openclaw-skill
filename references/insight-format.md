# Insight Format Reference

Specification for `compound-learning` insight files.

## Frontmatter Schema

```yaml
---
type: [pattern|template|preference|failure|insight]
date: YYYY-MM-DD
category: [sales|communication|decision|operations|meeting|code|general]
task: "What work produced this insight"
outcome: [success|partial|failure]
tags: "comma,separated,tags"
takeaway: "One actionable sentence"
---
```

Rules:
- `takeaway` is the primary retrieval field.
- Keep tags concrete and searchable.
- Store one insight per file.

## Body Structure

```markdown
# [Title]

## Context
[2-3 sentences on task and situation]

## The Learning
[Self-contained lesson]

## When to Apply
[Specific trigger conditions]

## Related
[Optional related files]
```

## Example: Pattern

```markdown
---
type: pattern
date: 2026-02-28
category: operations
task: Production deploy with database migration
outcome: success
tags: deploy,migration,runbook,rollback
takeaway: Rehearsing rollback steps before deploy reduces incident resolution time.
---

# Rehearse Rollback Before Risky Deploys

## Context
A production release included a schema migration and API changes.
The team ran a rollback rehearsal in staging just before deployment.

## The Learning
Rollback rehearsal exposed a missing environment variable and an outdated migration order.
Fixing both before production prevented what would have been a prolonged outage.

## When to Apply
- Deploys with irreversible migrations
- Releases spanning multiple services

## Related
operations/2026-02-20-failure-missing-migration-order.md
```

## Example: Failure

```markdown
---
type: failure
date: 2026-02-28
category: code
task: Flaky integration test triage
outcome: failure
tags: tests,flaky,ci,async
takeaway: Time-based sleeps in async tests create false confidence and unstable CI.
---

# Remove Sleep-Based Async Assertions

## Context
CI failed intermittently on async integration tests.
The tests relied on fixed `sleep` delays before assertions.

## The Learning
Fixed delays are not deterministic under variable CI load.
Use event-driven waits or bounded polling with explicit failure messages instead.

## When to Apply
- Any async test suite with intermittent CI failures
- Any test that uses arbitrary delay values

## Related
code/2026-02-22-template-bounded-polling-helper.md
```
