---
type: item
id: anfs-2su7
title: "onboard.bats: 'profile: applied, the stack is installed' fails on main (demo/alpha install failed)"
kind: bug
state: done
unit_id: v2w88ouq21
created_at: "2026-12-16T17:44:33+08:00"
closed_at: "2026-12-16T18:07:52+08:00"
generated: {by: claude-code, at: "2026-12-16T17:44:09+08:00"}
---

# onboard.bats: 'profile: applied, the stack is installed' fails on main (demo/alpha install failed)

Found 2026-12-16 running core's `packages/anfs/tests/onboard.bats` for anfs-d7ro: test 33,
"profile: applied, the stack is installed (its packages claimed by it), then its steps run",
fails on core 0040b54 (before that change) as well as after it. Its output: `anfs install
demo/onboard-small` reports `demo/alpha failed package`, "Installed 0 of 1 resources", exit 1.
The other 42 tests of the file pass. Not looked into further.

## Log

### 2026-12-16

- state: draft → done (claude-code)
- Cause (claude-code): the test's ppm stub, not the code. anfs install runs `ppm -q install`,
  which the stub (matching a first argument of `install`) ignored, and since anfs-p81v anfs
  install reads `ppm list --json` back and fails a package not there, which the stub answered
  with nothing. Fixed in core b9f0111 (test only): the stub skips ppm's own options and lists what
  it recorded. onboard.bats: 43 pass.
