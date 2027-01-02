---
type: item
id: anfs-gmomz
title: "cim's Linux bench has no pip or ensurepip: the tests that need Ansible always skip there"
kind: task
state: dropped
unit_id: mgjj62c0y0
name: limestone
created_at: "2026-12-17T23:00:09+08:00"
closed_at: "2026-12-29T11:17:58+08:00"
generated: {by: claude-code, at: "2026-12-17T22:59:20+08:00"}
---

# cim's Linux bench has no pip or ensurepip: the tests that need Ansible always skip there

Found in anfs-k1ur. cim's bench (`tests/linux/Containerfile`) has python3 but no pip, no
`ensurepip` and no uv, so `cim setup`'s venv cannot be made there and the four tests that need
Ansible (every playbook and role parses, the strict groups, the cluster play runs,
host-verify.yml runs) always skip: `CIM_TEST_VENV` has nothing to point at. For cim 0.7.0 the
syntax checks and an end-to-end run of the truenas playbook and the guests tasks (against fake
`pvesh`/`pvesm` and the fake NAS) were run by hand on macOS with ansible-core 2.22.

Fix: the Containerfile installs uv (pinned) or python3-venv, and the bench's `run` makes the
venv and collections once (cached in a volume) and sets `CIM_TEST_VENV`.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-zu8c (merged) (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
