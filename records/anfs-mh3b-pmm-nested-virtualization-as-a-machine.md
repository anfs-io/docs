---
type: item
id: anfs-mh3b
title: "pmm: nested virtualization as a machine setting (QEMU -cpu host, kvm nested)"
kind: task
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-17T14:05:30+08:00"
generated: {by: claude-code, at: "2026-12-17T14:05:18+08:00"}
---

# pmm: nested virtualization as a machine setting (QEMU -cpu host, kvm nested)

From anfs-whxu (the Proxmox lab, decided 2026-12-17): proposed pmm addition, see that item's research file for the detail.

## Log

### 2026-12-17

Done in core@019600d (pmm 0.14.0, one commit with anfs-0hby): `nested: true`. `nested_check` (qemu.sh) asks the host and `up`/create refuse before anything is made, saying why and the fix: Linux amd64 `kvm_intel|kvm_amd` `parameters/nested` (Y/1; else `options kvm_amd nested=1` in /etc/modprobe.d/kvm.conf and a reload); Linux arm64 `kvm-arm.mode=nested` on the kernel's command line, then `virtualization=on`; macOS an M3 or later, macOS 15 and QEMU 11.1, then `virtualization=on`; an Intel Mac's hvf and any tcg guest never. amd64's `-cpu host` was every kvm guest's already, so on amd64 the setting is the check. validate (true/false), show and `--json` (`nested`), `pmm help definition`; tart refuses it. Tests: core's pmm lab.bats (9), plus qemu, machine, media, tart, sources, project, snapshot-qcow2 bats green. Not tried on a real nested host (the Ryzen lab box is not reachable yet).
