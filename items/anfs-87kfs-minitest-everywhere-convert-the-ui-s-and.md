---
type: item
id: anfs-87kfs
title: "Minitest everywhere: convert the ui's and its plugins' RSpec suites, and remove RSpec"
kind: task
state: draft
unit: ui
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T10:47:12+08:00"}
---
# Minitest everywhere: convert the ui's and its plugins' RSpec suites, and remove RSpec

**Decided:** (the person, 2026-12-21) anfs's Ruby tests use the built-in Minitest only, as cnfs's
already do; RSpec is removed wherever it is.

Where it is today: core/containers/ui (`spec/`, 370 examples; the Gemfile and Gemfile.lock),
core/packages/dsm/ui/spec (118), stack/packages/chorus/ui/spec, the plugin runner
`core/containers/ui/bin/plugin-spec`, and the docs and agent briefs that give the test command.
The Ruby SDK (anfs-73dj6) is written in Minitest from the start.

Order (Claude, proposed): convert the suites first, behaviour unchanged, so the ui's move onto the
Ruby SDK (next, anfs-73dj6) is made under its final tests.

The suites evaluated before the conversion, with a proposed order: anfs-l2j0l.
