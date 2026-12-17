---
type: item
id: anfs-zi1pp
title: "pmm 0.18 live snapshot: a nested-KVM guest (pve2) spun at 520% CPU after it"
kind: task
state: ready
unit: machine-images
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T23:08:48+08:00"}
---

# pmm 0.18 live snapshot: a nested-KVM guest (pve2) spun at 520% CPU after it

Seen on node2, 2026-12-17 (anfs-k1ur's storage run): `pmm snapshot create --all pre-storage`
(pmm 0.18.0, anfs-74nh: QMP pause, `blockdev-snapshot`, resume) saved pve1-3 without restarts, and
`cim cluster verify` was 3/3 right after. Minutes later, after pve1 alone was restarted, pve2 (never
restarted) was out of the cluster: its qemu at 520% CPU, mostly host system time, no disk I/O; the
console at a normal login prompt; ping, port 22 and :8006 answering; ssh, `pmm exec` and the guest
agent hung. pve1 and pve3 fine. Candidates: the live snapshot on a nested-virtualization guest
(a paused vCPU's clock or nested state after resume; kvm-clock jump; the vCPU's L2 state), or the
corosync/knet rejoin when pve1 returned. Evidence in node2's `~/lab/evidence/pve2-spin/`
(dmesg, QMP `query-cpus-fast`, `info kvm`, per-thread CPU). Reproduce: a running snapshot of a
nested guest, then watch it. Fix candidates: `--stop` by default for a machine with `nested: true`
until a running snapshot is proven safe there, or a guest-agent freeze/thaw and a clock resync
(`guest-set-time`) after resume.
