---
type: item
id: anfs-m8dwu
title: "A site host's reboot brings the lab back: pmm machines, pcm stacks and OpenBao start in order"
kind: task
state: dropped
unit_id: mgjj62c0y0
name: glen
created_at: "2026-12-18T08:26:57+08:00"
closed_at: "2026-12-30T14:23:48+08:00"
generated: {by: claude-code, at: "2026-12-18T08:26:41+08:00"}
---

# A site host's reboot brings the lab back: pmm machines, pcm stacks and OpenBao start in order

Found on node2's lab (2026-12-18, anfs-dnae I6). node2 was not rebooted, because nothing would
bring the lab back:

1. pmm 0.19.0 runs pve1-3 and truenas as plain qemu processes started by ansible: no libvirt
   domain, no unit, so nothing starts them at boot (the libvirt networks pmm-pve_mgmt and pve_ring
   do autostart). pmm needs an `autostart:` that writes a user unit per machine, after its
   networks.
2. podman-restart.service starts only `restart-policy=always`. openbao is `always`; telemetry,
   authentik and postgres are `unless-stopped`, so they would stay down. Either pcm stacks use
   `always`, or pcm writes a user unit per stack (linger is on).
3. openbao (and anything else bound to 10.40.0.1) must start after pmm-pve_mgmt has that address,
   or the bind fails.
4. The snapshots NFS mount is `nofail`; a hard mount would hang the sidecar until the NAS VM is
   up. Order the sidecar after the mount, or make it skip a run when the mount is missing.

**Done when:** a reboot of node2 brings back pve1-3, the NAS, the router, telemetry, authentik
and OpenBao (unsealed), and `cim host|service|cluster verify` pass with no hand step.

## It happened (2026-12-18)

node2 lost power or was hard-reset (the previous boot ends in "crash" at 16:53:25 mid-run, the
new boot began 18:30). Only dnsmasq came back:
- podman-restart.service (restart-policy=always) started dnsmasq at 18:31:02, then hung until
  systemd killed it at 18:32:32 (stop-sigterm timeout, exit 125): OpenBao bind-mounts
  /mnt/nas/snapshots/openbao, a hard NFS automount whose NAS VM (truenas) was down, so podman
  blocked; openbao_server and openbao_snapshots, also `always`, never started.
- telemetry, authentik and postgres are `unless-stopped`: never in scope after a reboot.
- pmm has no autostart: pve1-3 and truenas stayed off.

So this item's order is the fix: machines (truenas first), then the mounts, then OpenBao and the
pcm stacks; and no container's start may hang on a mount whose server is a VM on the same host
(soft/`nofail`/x-systemd.mount-timeout, or the snapshots mount made optional to OpenBao's
start). The person chose to restore the lab by hand as the test case (node2's session, 2026-12-19);
its findings land here.

### The restore (node2's session, 2026-12-19)

- 14:16 truenas up (https about +50 s); 14:17:49 pve1-3 up (`pmm up -y`).
- ssh to pve*.lab failed until `cim site agent` was rerun: its socket under /run/user went with
  the reboot (anfs-nwwkm).
- Quorum 3/3, HA quorum OK, vm:1041 started on pve1; storages active; replication OK.
- ZFS: all pools healthy on pve1-3 and TrueNAS; first-ever scrubs of rpool on pve1-3 repaired 0 B;
  TrueNAS tank and boot-pool scrubs 0 errors. TrueNAS API: `pool.scrub.run` silently does nothing
  inside its 35-day threshold; `pool.scrub.scrub` takes the pool's name, not its id.
- Services: the NAS automount mounted on first access; telemetry, authentik (with postgres),
  openbao up 14:41; OpenBao initialized, unsealed, raft leader healthy; a fresh snapshot saved at
  start-up (the newest had been 30 h old on a 24 h interval: nothing missed). No restore drill
  needed: nothing damaged.
- cim verify: host, cluster, network, nas, dns ok. telemetry: its recorded version lagged (pcm's
  auto-update had pulled stack, then `pcm up` ran outside cim). openbao: anfs-3pzz2.

### 2026-12-19, from anfs-dnae

anfs-dnae's check "a reboot of node2 comes back unsealed" moves here (dnae done with its core).
node2's user journal for the 12-18 boot: podman-restart.service's error for openbao_server_1 is
"setting up Pasta: pasta failed with exit code 1: Couldn't set IPv4 route(s) in guest: Invalid
argument" (point 3: 10.40.0.1 not yet up), then "internal libpod error" for openbao_snapshots_1;
the 90 s hang was dnsmasq's conmon (killed at 18:32:32). Both causes need fixing, the bind order
first.

## Log

### 2026-12-30

- state: draft → dropped (claude): moved to rws/technical: rws-833w (talc Q12; ctm and cim are rws's)
