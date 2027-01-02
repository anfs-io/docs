---
type: item
id: anfs-l8k3
title: "pcm ls fails silently when a service's definition is in an inactive source"
kind: bug
state: done
unit_id: v2w88ouq21
created_at: "2026-12-16T16:22:58+08:00"
closed_at: "2026-12-16T16:29:02+08:00"
generated: {by: claude-code, at: "2026-12-16T16:22:58+08:00"}
---

# pcm ls fails silently when a service's definition is in an inactive source

Found 2026-12-16 converting mbp2 to YAML source lists (anfs-xe2c, core 0dd745a): lgat is inactive;
`twenty` (lgat/containers/twenty) has a volume in ~/.local/share/pcm/volumes. `pcm ls` prints
nothing and exits 1 (`pcm ls -a` works): the bare name `twenty` resolves only through active
sources, and one failed lookup aborts the listing. Expected: a service whose definition is only
in an inactive source is still listed (found by its source's full name, `lgat/twenty`), and a
service with no definition anywhere is listed as such; never a silent exit 1. Check pcm's other
commands (show, up, down, rm by a bare name of such a service) and the same pattern in psm and
pmm (a skill or machine installed from a source that became inactive).

## Log

### 2026-12-16

- state: ready → done (claude-code)
- core@e15ad74 (pcm 0.16.0, anfs 0.36.1): cause: list's per-row bare-name lookup (canon) failed under errexit for lgat/twenty. list takes each name's winner from effective_ids once; a definition no bare name reaches is `inactive`; what the host has (volumes/, io.pcm.id containers) that no source defines is `undefined`. canon falls back, bare names only, to an inactive source's definition of a service the host already has (svc_inactive), so show/up/down/rm/logs by name work on it; new services stay unreachable by a bare name (xe2c). "not found" carries anfs_inactive_hint. psm records full addresses and pmm reaches machines by machine name (<source>-<name>): no change needed. Test in pcm/tests/sources.bats. Verified on mbp2: `pcm ls` exits 0, lists `lgat/twenty inactive`; `pcm path twenty` resolves.
