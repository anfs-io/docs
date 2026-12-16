---
type: item
id: anfs-xe2c
title: "Sources as YAML: every source cloned, only the active ones installed"
kind: plan
state: draft
unit: machines
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T15:47:33+08:00"}
---

# Sources as YAML: every source cloned, only the active ones installed

## Spec

The person's idea, 2026-12-16. Today a cloned source is an active one: every user source's
layers are installed on the host and several ship an anfs layer, which conflicts (anfs-6p3i:
rws/anfs and rjayroach/anfs both ship user.list). Wanted: every Mac has every source cloned,
identical, with no conflicts; only the person's own is active.

- `user.list` and `system.list` become YAML, in the shape of `space.yml`'s repos, so a source
  can carry options:

  ```yaml
  sources:
    rjayroach: {url: git@github.com:rjayroach/anfs}
    lgat:      {url: git@github.com:lgat-io/anfs, active: false}
  ```

- **An inactive source** (`active: false`; not `skip:`, which reads as "don't clone") is cloned and
  updated like the rest; its resources are reachable only by full path (`lgat/solana`), never by
  a bare name through priority; its layers are never installed on the host.

**Decided:** (the person, 2026-12-16) two files, as now: the system list core ships, the user's
own list.
**Decided:** (the person, 2026-12-16) no migration tooling: the person converts the four hosts (two
Macs, two Raspberry Pis) by hand. Every reader of the lists switches at once (anfs src, ppm, pmm's
anfs provisioner, which writes user.list today).

Then anfs-j9p7.
