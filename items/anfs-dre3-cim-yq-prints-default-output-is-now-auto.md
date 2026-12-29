---
type: item
id: anfs-dre3
title: "cim: yq prints 'default output is now auto' 4x per run; pass -oy"
kind: task
state: done
unit_id: machine-images
created_at: "2026-12-17T22:08:23+08:00"
closed_at: "2026-12-24T18:02:31+08:00"
generated: {by: claude-code, at: "2026-12-17T22:08:22+08:00"}
---

# cim: yq prints 'default output is now auto' 4x per run; pass -oy

Seen on node2 (cim 0.6.0, anfs-xd44's log): newer yq warns that its default output format is
`auto`; cim's yq calls should say `-oy` (or `-oj`) explicitly. Check core's tools for the same.

## Log

### 2026-12-24

- state: ready → done (claude-code)
- Done: extensions c7ade82 (cim 0.14.7): the warning fires on yq -p with a file and no -o; the 16 such calls (cluster.sh, play.sh, telemetry.sh, tofu.sh, cmd/layered.sh) say -oy, as router's verify.sh did. Test: cim.bats "every yq call cim makes with -p names its output", Linux bench. Core's own yq calls are left to anfs-gptfs's core job.
