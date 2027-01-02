---
type: item
id: anfs-avjd
title: "psm install without -y says only failed when it cannot prompt (r-20261025-1)"
kind: bug
state: done
unit_id: 88snwjneq8
created_at: "2026-12-16T18:08:00+08:00"
closed_at: "2026-12-22T06:00:28+08:00"
generated: {by: claude-code, at: "2026-12-16T18:07:21+08:00"}
---

# psm install without -y says only failed when it cannot prompt (r-20261025-1)

## Spec

Split from anfs-hsj3 (2026-12-16), which tracked it: report r-20261025-1 (core/psm). `psm install`
without `-y`, where it cannot prompt (no terminal), says only "failed". Expected, by the toolkit
API's needs-a-terminal rule (records/88snwjneq8-cli.md, records/cwhv6gnfe2-toolkit-api.md): exit 77 with the command to run
in a terminal (or with `-y`). Close r-20261025-1 with the fix (`anfs report close r-20261025-1
--commit <sha>` on Sapphire, where the record is: anfs-hsj3 makes it reachable).

## Log

### 2026-12-22

- state: ready → done (claude-code): core b629e7b: already fixed (psm install asks only for source/, exit 77 with 'pass -y'); skills.bats 33/33 pins it. r-20261025-1 closes on Sapphire
