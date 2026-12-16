---
type: item
id: anfs-2su7
title: "onboard.bats: 'profile: applied, the stack is installed' fails on main (demo/alpha install failed)"
kind: bug
state: draft
unit: config
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T17:44:09+08:00"}
---

# onboard.bats: 'profile: applied, the stack is installed' fails on main (demo/alpha install failed)

Found 2026-12-16 running core's `packages/anfs/tests/onboard.bats` for anfs-d7ro: test 33,
"profile: applied, the stack is installed (its packages claimed by it), then its steps run",
fails on core 0040b54 (before that change) as well as after it. Its output: `anfs install
demo/onboard-small` reports `demo/alpha failed package`, "Installed 0 of 1 resources", exit 1.
The other 42 tests of the file pass. Not looked into further.
