---
type: item
id: anfs-pwpn
title: "anfs-ui: a Software kind"
kind: idea
state: draft
unit_id: 6uto690puj
tags: [toolkit]
name: frog
created_at: "2026-12-14T14:00:00+08:00"
---

# anfs-ui: a Software kind

**anfs-ui: a Software kind** (2026-12-14, records/anfs-lgd3-software.md): `ppm software list --json` is ready
for the ui, but a kind is a `Kind.new` with every status's meaning (`containers/ui/lib/anfs/
kinds.rb`, held by kinds_spec to core AGENTS.md's keys table), not one line: not added. Its
first column is not `source/name` (`sourced: false`), `packages` is a list (tags), statuses
current/outdated/missing/pinned/unknown. `ppm list`'s new `latest` key is not in the Packages
kind's columns either.
