---
type: item
id: anfs-ug6j
title: "verify: under load"
kind: bug
state: draft
unit_id: 4oxn1ouk65
tags: [toolkit]
name: rascal
created_at: "2026-10-24T14:00:00+08:00"
generated: {by: claude-code, at: "2026-12-15T19:57:07+08:00"}
---

# verify: under load

**verify: under load** (2026-10-24): fix-r-20261024-3's run failed verify with 6 of 834 failing while another job ran the full suite at the same time; the same tests pass alone. Either verify reruns only the failing files once before failing, or the flaky tests get fixed (claude-hook.bats, `TestRunSpoolRefusals`).
