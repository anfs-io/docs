---
type: item
id: anfs-m8dwu
title: "A site host's reboot brings the lab back: pmm machines, pcm stacks and OpenBao start in order"
kind: task
state: draft
unit: deploy
created: 2026-12-18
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
