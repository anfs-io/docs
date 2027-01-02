---
type: item
id: anfs-rre5u
title: "chorus: say store, not project, in check and skip (--project to --store, 'a repo project X governs')"
kind: idea
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T18:05:52+08:00"
closed_at: "2026-12-20T07:59:40+08:00"
generated: {by: claude-code, at: "2026-12-19T18:05:42+08:00"}
---

# chorus: say store, not project, in check and skip (--project to --store, 'a repo project X governs')

Found by anfs-49apq. chorus 0.26 names docs stores (`chorus store`, the brief's first line), but
check's and the hooks' messages still say "of a repo project anfs governs", and `--project NAME`
(skip, report) and `.project` in `check --json` keep the old word. Rename with an alias window
(`--store`, a `store` key beside `project`), and the harness adapters' tests with them.

## Log

### 2026-12-20

- state: draft → done (claude-code)
