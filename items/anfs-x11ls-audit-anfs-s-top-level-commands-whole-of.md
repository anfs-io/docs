---
type: item
id: anfs-x11ls
title: "Audit anfs's top-level commands: whole-of-anfs stays, the rest moves to its kind's tool"
kind: idea
state: draft
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T05:29:46+08:00"}
---

# Audit anfs's top-level commands: whole-of-anfs stays, the rest moves to its kind's tool

The person (2026-12-23): `anfs` risks becoming a dumping ground of commands that seemed useful
once; the person's tendency is to formalise what was done a couple of times, which cuts both ways.
Is `anfs tool` (new, check) necessary?

Claude (proposed, not decided): `anfs tool check` earns its place (it holds 20-odd tools to one
standard; every agent brief ends with it); `anfs tool new` is a once-per-tool generator. A test
for the top level: `anfs` holds what operates on anfs as a whole (organisations, sources, the
install: setup, implode; the log, events, rpc); a command managing one kind of resource belongs to
that kind's tool. Candidates found by it (2026-12-23, 23 commands of its own and 5 from
packages): `ls|show|install|rm|path` (stacks: one kind, in the top level); `catalog` (blueprints
and targets: pim's kinds); `tool`, `interaction` (builder concerns: a builder package through the
`anfs-<name>` mechanism, as `work` and `hook` are, so a consumer's `anfs -h` stays short); also
`onboard` beside `setup`, `notify`, `callback`, `report`. Apply the test to each and propose a
home; a discussion, not a change yet. Related: anfs-rcld0 (the tool test), the anfs-tool skill.
