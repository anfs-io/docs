---
type: item
id: anfs-2bqah
title: "cim's local-storage plan line is in hash-seed order (Ansible's difference): its test flakes"
kind: bug
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-18T03:19:07+08:00"
closed_at: "2026-12-22T06:00:32+08:00"
generated: {by: claude-code, at: "2026-12-18T03:18:41+08:00"}
---

# cim's local-storage plan line is in hash-seed order (Ansible's difference): its test flakes

Found doing anfs-3n6zd (2026-12-18). `roles/cluster/tasks/storage.yml` (anfs-gdchr, cim 0.11.0)
computes `cluster_s_missing` with Ansible's `difference`, a set operation: its order follows the
process's string hash seed, so the plan line and the `pvesh set --content` value are sometimes
`snippets, import`, sometimes `import, snippets`. The test "the cluster's local storage tasks
run" in cim's Linux bench fails about one run in three, on main (d14dbf8) as on dda8160.

Fix: keep `cluster_local_content`'s order, e.g. `cluster_local_content | reject('in', have) | list`.

## Log

### 2026-12-22

- state: ready → done (claude-code): stack 48bbe28 (cim 0.14.4): reject('in') keeps order; bench storage test passes on PYTHONHASHSEED 0-9
