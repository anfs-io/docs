---
type: item
id: anfs-t7toz
title: "anfsd's report sink commits with Chorus-Item:, which dsm does not read: Dsm-Item:"
kind: bug
state: done
unit_id: 4oxn1ouk65
refs: [anfs-dcp1f]
created_at: "2026-12-20T10:43:54+08:00"
closed_at: "2026-12-20T21:42:30+08:00"
generated: {by: claude-code, at: "2026-12-20T10:42:29+08:00"}
---

# anfsd's report sink commits with Chorus-Item:, which dsm does not read: Dsm-Item:

runtime's report sink (`go/internal/sink/commit.go`, `ChorusTrailer`) commits a filed report to its
docs store with the trailer `Chorus-Item: <id>`. dsm reads `Dsm-Item:` (and the commits map), so
the sink's commits no longer count toward the item's progress, and the name is stack's
(layering: runtime names no stack tool). Found by the 0.50.0 docs review (anfs-dcp1f); runtime's
README says `Chorus-Item:` because the code does.

Fix: the sink writes `Dsm-Item:`; runtime's README and CHANGELOG say so; the layering allowlist
entry for it (if any) goes.

## Log

### 2026-12-20

- state: draft → done (claude-code)
