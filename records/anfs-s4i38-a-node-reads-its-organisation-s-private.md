---
type: item
id: anfs-s4i38
title: "A node reads its organisation's private .anfs without a person's GitHub key"
kind: idea
state: draft
unit_id: ov6mkzcl1q
name: coast
created_at: "2026-12-30T14:08:04+08:00"
tags: [fleet]
generated: {by: claude, at: "2026-12-30T14:08:05+08:00"}
---

# A node reads its organisation's private .anfs without a person's GitHub key

## Why

rws/technical (note 28b61390, 2026-12-30): node3 has no GitHub key, so the private `rws-io/.anfs` cannot be cloned there: `rws/anfs` is missing and every `anfs source pull` says failed; `clone: false` is refused for a default source. Since talc (anfs-xd0jk) an organisation's `.anfs` may be private while its `anfs-extensions` is public, so a node can need the organisation's public packages and its private operation without holding a person's GitHub key.

## Questions

1. How a fleet node reads its organisation's private `.anfs`: a read-only deploy key per node made at `fleet join` (beside its age key, parade anfs-mrzy0), a GitHub App installation token, or the node takes only what fleet renders for it (no `.anfs` clone at all).
2. Whether a default source may be absent on a machine that only subscribes (`clone: false` allowed, the organisation's public `<owner>/anfs-extensions` still installed), and what `anfs source pull` says then (skipped, not failed).
