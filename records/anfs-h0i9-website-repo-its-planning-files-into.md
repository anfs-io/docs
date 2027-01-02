---
type: item
id: anfs-h0i9
title: "website repo: its planning files into chorus"
kind: plan
state: done
unit_id: iqcl717dw4
created_at: "2026-12-16T08:21:50+08:00"
closed_at: "2026-12-16T08:25:01+08:00"
generated: {by: claude-code, at: "2026-12-16T08:21:50+08:00"}
---

# website repo: its planning files into chorus

## Spec

anfs-io/website keeps its own plans (`docs/foundation/plan-01..04`, `docs/state.yml`, `docs/log.yml`, `docs/backlog.md`, all "pending" though the scaffold, landing and architecture pages exist). Now that the repo is governed here (chorus.yml `repos:`), move them: what is still open becomes items in unit `website` (the backlog's blog, analytics, dark mode: ideas, `deferred` where it says so), the plans and log become an attachment of the website unit (named as CONVERTING.md says), and the repo's `docs/` and its CLAUDE.md pointers go, replaced by the chorus brief. Commits carry `Chorus-Item:`.

Done when website has no planning files and `chorus list --unit website` is the whole picture.

## Log

### 2026-12-16

- state: ready → done (claude-code)

- 2026-12-16: the foundation plans, state, log and backlog moved to records/iqcl717dw4-website.foundation-log.md; the backlog's live entries are ideas in unit website.
- 2026-12-16: website@ce86cfa removes docs/ and points AGENTS.md (CLAUDE.md: @AGENTS.md) at unit website. Done.
