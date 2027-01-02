---
type: item
id: anfs-6zwvq
title: "pmm network install refuses a project's own network: a dns change needs a machine started"
kind: bug
state: draft
unit_id: vyc5p2ov6a
name: fog
created_at: "2026-12-18T10:40:48+08:00"
generated: {by: claude-code, at: "2026-12-18T10:40:30+08:00"}
---

# pmm network install refuses a project's own network: a dns change needs a machine started

Found on node2 (2026-12-18, anfs-dh36x). `pmm network install pve_mgmt` says "not in
~/.config/pmm/networks.yml: nothing to install it from" (rc 1): a network a project's pmm.yml
declares can only be applied by `pmm up` of a machine on it. After `pmm down` of everything on it,
the change can't be applied without starting a VM; starting the NAS (which uses it as external)
doesn't apply it and then blocks the restart.

**Fix:** `pmm network install <name>` finds project networks too (in the current project, or
`-p <project>`); validate's "applies at the next up" warning names the command, or "up the owning
project's machines first, nothing else on it".
