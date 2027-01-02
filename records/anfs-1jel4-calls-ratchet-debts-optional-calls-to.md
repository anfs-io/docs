---
type: item
id: anfs-1jel4
title: "Calls ratchet debts: optional calls to tools when installed, undeclared calls, nats's bus library"
kind: task
state: draft
unit_id: 6uto690puj
needs: person
name: lever
created_at: "2026-12-24T13:06:04+08:00"
generated: {by: claude-code, at: "2026-12-24T12:58:20+08:00"}
---

# Calls ratchet debts: optional calls to tools when installed, undeclared calls, nats's bus library

The calls ratchet (anfs-vkbjd: kernel `tests/calls.sh`, `.calls-allow` in kernel and extensions) landed with these hits listed against this item; agm's two with anfsd (its library, and its `anfs-bus` probe) and anfs-bus's podman row (pcm) are anfs-1e99h's. Each line here is a `.calls-allow` entry to remove.

Three kinds:

- **Optional calls: a tool run when it is installed** (`anfs_tool_bin X`, `command -v X`, `[[ -x .../X ]]`), from a package that does not, and often may not, depend on it:
  - core (`distro/`): `anfs` asks anfsd's version (anfs_tool_bin anfsd) and wsm's `__event_spaces` (anfs event validate); `lib/anfs/stacks.sh` psm `__reclaim` (a stack's rename); `lib/ppm/upgrade.sh` psm `__adopt` (ppm upgrade's tidy). Core may depend on core only.
  - wsm: agm `__section_check` (wsm ls; agm depends on wsm: declaring it is a cycle), psm `__skill_md` (wsm skill show).
  - nats (`lib/anfs.d/nats/bus.sh`): dvm `__bus` (the device joins).
  - extensions: claude's wsm.d hook probes `anfs-inbox` (anfsd); pim (common) asks wsm for its deployments, and common may not depend on agents.
- **Plain undeclared calls** (the tool is needed, not probed): vrm calls dsm (`dsm show`, `dsm new doc`; vrm depends on rsm, which depends on dsm); claude's agm.d and wsm.d hooks call wsm (claude declares agm only); firstmate calls `wsm path`.
- **nats's bus library** (`~/.local/lib/anfs.d/nats/bus.sh`) loaded by core's `lib/anfs/events.sh` (to find anfsd's validator), agm's `runs.sh` and `upgrade.sh`, and anfsd's `anfs-bus` and `anfs-inbox`: Q5 says no tool loads another's library.

**Needs the person:**
1. Optional calls: the inversion (the called tool registers what it adds, a callback or a drop-in core runs without naming it, as `anfs.d/` and the `__` hooks half-do now), rather than a declared optional dependency (`meta.uses:` that ppm installs nothing for but the check accepts): which?
2. The plain ones: declare them (vrm: dsm; claude: wsm; firstmate: wsm), each a one-line package.yml change: yes?
3. nats's `bus.sh`: core's library (it moves into `lib/anfs/`, nats ships the server only), or nats's commands (`anfs bus` grows what agm and core need)? It is the bus's client, which anfs-1e99h makes every service's way to talk.

## Log

### 2026-12-31

- Two more optional calls: distro/bin/anfs's anfs file show --repo and anfs url call wsm (repo list) and dsm (config list, store list, show --url) when installed (anfs-sgokm)

### 2026-12-30

- A new optional call (badger anfs-gu7u9 Q2, kernel 2d32fb55): fleet calls wsm repo list for the spaces' repositories, when wsm is installed; fleet's layer may not depend on wsm's (agents), pim's case; listed in kernel .calls-allow under this item. Q1's answer (the inversion or a declared optional dependency) covers it.
