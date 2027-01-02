---
type: item
id: anfs-unabz
title: "A lock of what a machine resolved: each source's commit, to reproduce or roll back a machine"
kind: plan
state: ready
unit_id: v2w88ouq21
blocked_by_ids: [anfs-25m4x]
tags: [fleet, security]
name: meatball
created_at: "2026-12-22T12:00:45+08:00"
generated: {by: claude-code, at: "2026-12-22T12:00:20+08:00"}
---

# A lock of what a machine resolved: each source's commit, to reproduce or roll back a machine

From Claude's review of the addressing design (2026-12-22, gap 2); the person: soon, right after
anfs-25m4x. Builds on anfs-eg9ko (pin and upgrade), whose rollback needs the same record.

An address names a resource but not its version; refs are per source and per machine, and nothing
records what a machine actually resolved, so "this machine has exactly what that one has" cannot be
said or done (Nix, Cargo and Go each keep a lock).

1. Every `anfs source update` (and install) writes a lock: per source, its origin, ref and the exact
   commit checked out; per installed package, the source and version it came from
   (`~/.local/state/anfs/organizations.lock`, the format to decide).
2. `anfs organization show` reports each source's locked commit beside its ref.
3. Reproduce: `anfs source update --lock <file>` checks every source out at the lock's commits (a
   host following another, a new machine set up like this one, a test bench).
4. Roll back: the previous lock is kept, so anfs-eg9ko's `anfs upgrade --rollback` returns to it.
5. Whether a lock can also travel with an organisation (a space or a stack pinned to commits), or
   stays a machine's record only: open.

**Decided:** the lock is a machine's record only for now (points 1–4). Whether a lock travels with
an organisation, a space or a stack (point 5) is deferred to the multi-machine work, where it will
come up anyway (the person, 2026-12-22).
