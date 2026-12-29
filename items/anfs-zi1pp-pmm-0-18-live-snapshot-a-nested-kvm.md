---
type: item
id: anfs-zi1pp
title: "pmm 0.18 live snapshot: a nested-KVM guest (pve2) spun at 520% CPU after it"
kind: task
state: ready
unit_id: machine-images
created_at: "2026-12-17T23:08:49+08:00"
needs: person
name: quarry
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

## The cause (node2's analysis, 2026-12-17) and the stopgap

Not a spin from the pause: **the running path corrupts the disk.** `snapshot.sh`'s live path
moves `disk.qcow2` to the layer, `qemu-img create -u -b <layer>` at the old path, then
blockdev-add and a blockdev-snapshot transaction. Afterwards the running qemu (pve3, never
restarted) holds `disk.qcow2` open twice (rw and ro) and **no fd on the moved layer**: the old top
node was reopened read-only by filename, which now names the new empty overlay. The guest then
sees the disk as of the previous layer plus new writes; what was written between the previous
layer and the snapshot is no longer in its view. pve2's ZFS spun on inconsistent blocks, and on
reboot its `rpool` would not import ("Returning the pool to its state as of ... ~82 seconds of
data must be discarded"). pve1 survived because it was restarted and booted from its layer.

- **Stopgap, pmm 0.18.1** (core 1f01073): `snap_live_ok` is false unless `PMM_SNAPSHOT_LIVE=1`;
  every snapshot stops the machine, as before 0.18.
- **Recovery on node2**: `pmm reset --all pre-adopt` (layers from 0.17's stop-and-up path), the
  bad `pre-storage` removed, a stopped one taken again.
- **The fix to come**: never rename the open file. Either leave the active file where it is and
  snapshot onto a new file (`blockdev-snapshot-sync` / `blockdev-add` of a new overlay at a new
  path, the record pointing at that path), or reopen the old node by node-name, not filename; then
  prove it on node2 with a nested guest (write a marker file, snapshot running, write another,
  reboot, both there; ZFS scrub clean), not only on a plain qemu. The 0.18 agent's hand check
  missed it: its guest wrote nothing between layers that was read back after.
- Evidence: node2 `~/lab/evidence/pve2-spin/` (dmesg, QMP, `info registers -a`, fds, layers).

## Log

- 2026-12-24: the fix (kernel 1a66d966): no file qemu has open is renamed while it runs. The
  layer is a second name of the open disk (`ln`: nothing moved or copied), the overlay a new file
  at `live/<id>/disk.qcow2` in the machine's directory (`live/current` the newest; a second
  running snapshot takes its files from there), and `disk_settle` makes it `disk.qcow2` again
  once qemu is gone (mach_stop, `down` of one not running, `_up_qemu`, an offline snapshot, a
  rename), dropping only names that are a layer's too. Proven on a plain qemu without a guest:
  snapshot-project.bats "a real qemu" runs qemu-system-aarch64 `-M none` on the machine's disk,
  writes and reads through HMP `qemu-io` before and after two running snapshots, then settles and
  resets to each. On 0.18's path the same test fails at the read-back ("Pattern verification
  failed"), and lsof showed node2's picture: `disk.qcow2` open twice (rw, ro), no fd on the layer.
  `PMM_SNAPSHOT_LIVE` stays opt-in.

**Needs the person:** the nested proof on node2 (another host): with `PMM_SNAPSHOT_LIVE=1`, a
running snapshot of a nested Proxmox guest: write a marker file, snapshot it running, write
another, reboot, both there, `zpool scrub` clean. Rec: when it passes, make the running path the
default (drop the opt-in, `snap_live_ok`) as a follow-up commit, and this item is done.
