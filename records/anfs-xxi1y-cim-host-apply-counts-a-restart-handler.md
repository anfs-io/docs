---
type: item
id: anfs-xxi1y
title: "cim host apply counts a restart handler and a retrying journal-upload as changes"
kind: bug
state: dropped
unit_id: mgjj62c0y0
name: willow
created_at: "2026-12-18T02:35:55+08:00"
closed_at: "2026-12-29T11:31:48+08:00"
generated: {by: claude-code, at: "2026-12-18T02:09:52+08:00"}
---

# cim host apply counts a restart handler and a retrying journal-upload as changes

Found on node2 (2026-12-18): every host's apply said changed=3 when only 2 things changed. The
extra 1 came from journal-upload's restart handler (`changed_when: true`) or from journal-upload
being started again while it retried, before the telemetry service listened. A rerun with nothing
different should say changed=0.

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-4hqs (the person, 2026-12-29: rws/technical owns cim); closed here as moved.

### 2026-12-18

- stack@a15dcf8 (cim 0.11.0, on main, not pushed): the restart handlers (node_exporter,
  journal-upload) no longer count as changes of their own; journal-upload that is activating
  (retrying) is not started again. Tests: telemetry agents and the Ansible parse test. (claude-code)
- node2 proves it: `cim host apply` twice; the second says changed=0.
