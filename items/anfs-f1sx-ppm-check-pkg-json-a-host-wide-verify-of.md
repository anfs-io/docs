---
type: item
id: anfs-f1sx
title: "ppm check [pkg...] [--json]: a host-wide verify of every link"
kind: task
state: done
unit: ppm
created: 2026-12-16
closed: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T16:48:38+08:00"}
---

# ppm check [pkg...] [--json]: a host-wide verify of every link

From anfs-5s1n (idea 2; chezmoi's `verify`). `ppm check [pkg...] [--json]` over every installed
package's links via `anfs_link_check`: each path `ok`, `missing`, `wrong` or `in the way`; exit 1
when any is not ok. For agents and anfs-ui: a host-wide drift answer.

## Log

### 2026-12-16

- state: ready → done (claude-code)
