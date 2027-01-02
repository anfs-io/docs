---
type: item
id: anfs-epnzw
title: "pmm trusts a stale pid after reboot, down's limits fixed, pcm can't start one service"
kind: bug
state: done
unit_id: vyc5p2ov6a
name: cupcake
created_at: "2026-12-31T17:09:46+08:00"
closed_at: "2026-12-31T18:44:45+08:00"
generated: {by: claude, at: "2026-12-31T17:09:47+08:00"}
---

# pmm trusts a stale pid after reboot, down's limits fixed, pcm can't start one service

## Reports

rws/technical, making a lab come back at boot (rws-833w), 2026-12-31:
1. **2638d7e7** (pmm): after a host's reboot pmm trusts the pid it recorded before (`kill -0` alone). When another process of the same account has that number, the machine reads as running and is not started, and `pmm down` could end that process. Read in the code, not seen happen. Wanted: check the pid is this machine's qemu (its command and the machine's name), or that it was written since this boot.
2. **96acdf06** (pmm): `pmm down`'s limits (60 s over ssh, 30 s ACPI) cannot be set; a nested Proxmox node or a NAS needs longer to stop cleanly. Wanted: a setting per machine (machine.yml).
3. **2dc7232e** (pcm): one compose service of a resource cannot be started alone: openbao cannot come up while its snapshots service (on the NAS) cannot. Wanted: an option on `pcm up` (services named), or a service marked optional (x-pcm), started when it can, its failure not failing the resource.

## Fix

Each with a test failing before (fakes; never real VMs or containers on macOS): 1 never signals a pid unless it is the machine's own process (and a pid file older than the boot is stale); 2 `down.timeout` / `down.acpi_timeout` in machine.yml, validated; 3 `pcm up <resource> --service <name>...` and `x-pcm.optional: true` on a service.

## Log

### 2026-12-31

- state: draft → done (claude): the three reports fixed and landed (anfs/kernel 8e1e8174)
- Fixed, landed in anfs/kernel (8e1e8174, not pushed). 2638d7e7: pmm takes a recorded pid as the machine only when it is its own process (qemu-system-* with the machine's QMP socket, or tart run of its VM) and the pid file is newer than the host's boot (kern.boottime, /proc/stat btime); otherwise the record is stale, removed, the machine stopped, nothing signalled (336d040e, 8e1e8174). 96acdf06: machine.yml down: {timeout, acpi_timeout}, whole seconds, defaults 60/30 qemu, 120 tart, validated (a666f14c). 2dc7232e: pcm up <container> --service <name>... (-s), and services.<name>.x-pcm.optional: true, started after the others, its failure a warning, its health not waited for; validate's x-pcm.optional rule (e73669e1). Tests: pmm tests/down.bats, pcm tests/optional.bats, each failing before; pmm and pcm related suites, anfs tool validate pmm pcm and the kernel fix suite fail only as main does.
