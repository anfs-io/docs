---
type: item
id: anfs-74nh
title: "pmm: a project's snapshot (snapshot create --all, reset --all) (G4)"
kind: plan
state: done
closed_at: "2026-12-17T22:36:32+08:00"
unit_id: machine-images
created_at: "2026-12-17T21:42:00+08:00"
generated: {by: claude-code, at: "2026-12-17T21:41:44+08:00"}
---

# pmm: a project's snapshot (snapshot create --all, reset --all) (G4)

From anfs-j0v8 (cim lab: a lab is a cim site on virtual metal, restored from the org's repo),
accepted by the person 2026-12-17; its gap list has the detail. One repo, rws-infra: sites/ and
tenants/ (the answers there). G3, G6 and G8 landed in cim 0.6.0 (anfs-xd44).

## Log

### 2026-12-17

Done in core@19f529d (pmm 0.18.0). The restart was `cmd_snapshot_create` itself: it stopped a running machine (`mach_stop`), froze the disk, then ran `up`. Now a running qemu machine is snapshotted running: QMP `stop`, each qcow2 disk moved to its layer and a new overlay made at its path (`qemu-img create -u`, the size from `query-block`), `blockdev-add` (`backing: null`) and one `transaction` of `blockdev-snapshot`, then `cont`; the guest pauses a moment, no reboot. Crash-consistent; `--stop` keeps the old clean-shutdown way, and a tart machine or one with no QMP socket falls back to it. Checked by hand against a real paused qemu (no guest, two snapshots in a row): after the first switch `query-block`'s `file` is a `json:` string, so drives are found by device (`virtio0`/`disk0`, `xdisk-<n>`). `snapshot create --all [name]` pauses every running machine of the pmm.yml, freezes each, resumes all (one instant; a failure drops the snapshot from every machine); with `--stop` or a machine that cannot pause, all stop together (in parallel) and one `up` starts them in `depends_on` order. `reset --all <name>` refuses unless every machine has it, stops together, resets, starts in order. `snapshot list --all`: NAME MACHINES MISSING. `--json` results for cim's metal provider. Tests: new `tests/snapshot-project.bats` (6, a fake QMP socat) and `snapshot-qcow2.bats` (9): all pass.
