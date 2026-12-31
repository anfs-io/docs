---
type: item
id: anfs-326d5
title: "A skill that reviews a repo's human-facing Markdown before a release: reader, sense, truth, changes"
kind: task
state: draft
unit_id: docs-cleanup
name: pixel
created_at: "2026-12-31T11:45:30+08:00"
generated: {by: claude, at: "2026-12-31T11:45:31+08:00"}
---

# A skill that reviews a repo's human-facing Markdown before a release: reader, sense, truth, changes

## Why

The person (2026-12-31, given in rws/technical, note 59ba82ec): every layer releases from public repos, and a repo's human-facing pages are what a first reader meets. The case that raised it: rws-io/terraform-provider-rws's README put "build it with Go" under Install, so its first reader took building to be how one installs it (fixed in rws's de5a74a). RWS will use the skill on its own releases.

## What

A skill that reviews a repo's human-facing Markdown before a release: README first, then docs/, CHANGELOG, examples; never AGENTS.md or skills (agents' pages). For each page:
1. **Who it is for**: on GitHub mostly developers who use the thing, not always; the repo or the release says it (a declared audience wins over a guess).
2. **Does it make sense to that reader**: their goal first (install, use, configure), in their words; nothing that sends them down a builder's path by mistake (the Go build under Install).
3. **Is it true of what is being released**: commands, flags, versions, paths and examples checked against the release's code and its `-h`.
4. **What to reword, move or remove**, as proposed changes (a diff or a list per page); a person or the release's agent accepts them, the skill never commits them itself.

Its place: near anfs-6j6jt (the docs skill and its audit) and a step of the release's gate (the releases skill, vrm gate), so each release runs it and its findings hold the release until accepted or answered. Ours to place: a step of vrm's gate, the skill packaged with the docs skill's family.
