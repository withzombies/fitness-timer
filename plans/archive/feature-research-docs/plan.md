# Feature research documents: rewrite for readers who are not engineers

## Goal

Every document in `docs/research/features/` describes one feature. Each one starts with a strong executive summary and design guidance. Then it gives background: what the feature enables, how other apps do it, and why we would or would not do it. The technical plan and the research notes come last. The README index and this plan track status.

## Scope

- Rewrite all feature documents to the format below.
- Split every document that covers more than one feature. The earlier split (branch `worktree-agent-af7e6753aa169dbcc`, not merged) is the starting point. `not-recommended.md` is split into eight documents and then deleted.
- Update `docs/research/features/README.md` (the summary and the tracking table).
- No code change.

## Document format

Every feature document uses these headings, in this order. Do not add other level-2 headings.

```markdown
# <Feature name>

| Status | Recommendation | Platforms | Effort | Depends on | Product constraint |
| --- | --- | --- | --- | --- | --- |
| Not started | Do | iPhone | Medium | [App Intents](app-intents-siri.md) | Changes "foreground only" |

## Executive summary

## Design guidance

## Background

### What this feature enables
### How other apps do it
### Why we would do it
### Why we might not
### How it fits FIT TMR today

## Technical plan

## Research

### Platform availability
### Entitlements, capabilities and Info.plist keys
### App Review and policy notes
### Open questions
### Sources
```

### Status table values

- Status: `Done YYYY-MM-DD`, `Built on branch <name>, not merged`, `Not started`, or `Set aside`.
- Recommendation: `Do`, `Do later`, `Needs product decision`, `Not now`, or `Do not do`.
- Effort: `Small` (one or two days), `Medium` (about a week), `Large` (more than a week, or a new target). Write `—` for done work.
- Product constraint: name the README/AGENTS.md constraint the feature changes ("foreground only", "no background alerts", "no history", "no phone/watch sync", "no HealthKit session or extended runtime"), or `None`.

### Executive summary (for a product owner, not an engineer)

Three to five short paragraphs. No code identifiers, no file paths, no API names unless the product name is the API name (for example "Live Activities", "AlarmKit"). Answer in this order:

1. What a person gets, in one or two sentences, in the athlete's words.
2. The gym problem it solves, and who has that problem.
3. The recommendation, the reason, the effort and the open decision.
4. The largest risk or cost.

### Design guidance (for a designer)

Bullet points that a designer can act on:

- Where the feature appears and how a person starts it.
- Every state: before start, running, paused, finished, and denied or unavailable.
- Copy: short, verb first, in the athlete's words. All text goes through the String Catalog in all 11 languages.
- FIT TMR visual language: near-black background (`#0B0B0C`), chalk text (`#F4F2EE`), orange for work (`#FF6B1A`), blue for rest (`#4DA3FF`), Barlow for text and Barlow Condensed for digits, large controls that a sweaty hand can hit.
- Accessibility: VoiceOver labels, Dynamic Type, Reduce Motion, and no information in colour alone.
- Differences between iPhone, iPad and Apple Watch.
- What not to do.
- A link to the matching Human Interface Guidelines page.

### Background

- **What this feature enables:** two or three concrete scenarios (who, where, when). Then explain the Apple technology in plain words.
- **How other apps do it:** at least three comparable implementations from public sources (App Store pages, vendor help pages, Apple sample code, open-source repositories, reviews). For each one: what it does, what works, and what to copy or avoid. Do not claim to have read proprietary source code. End with a short "Lessons for FIT TMR" list.
- **Why we would do it:** the benefits, as short bullets.
- **Why we might not:** the costs and risks, as short bullets. Set-aside documents use this section for the reasons they were set aside.
- **How it fits FIT TMR today:** what exists in the repository now. Use only file paths that exist on `main`.

### Technical plan

Keep the engineering content from the earlier document: the changes to the repository, the RED–GREEN–REFACTOR steps and the verification. For done work, describe what was built, the follow-up work and what is still not verified. For set-aside work, describe what it would take and the condition that would reopen it ("When to revisit").

### Research

Keep the earlier research notes. Put comparable implementations in "How other apps do it", not here. Sources list only pages that were read.

## Writing rules

- ASD-STE100 style: short sentences, active voice, one idea per sentence, common words.
- Keep every correct fact from the earlier document. Check file paths and type names on `main` before you keep them. Fix or remove facts that are no longer true.
- Do not invent facts, apps, quotes or numbers. Mark what is not verified.
- Link to other feature documents by their file names in the README table.
