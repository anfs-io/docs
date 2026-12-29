---
type: item
id: anfs-m8de7
title: "tests/all hangs in a job: mise's bats shim ignores SIGPIPE, urandom pipes never end"
kind: bug
state: draft
unit_id: foundation
name: barn
created_at: "2026-12-30T04:54:40+08:00"
generated: {by: claude, at: "2026-12-30T04:54:41+08:00"}
---

# tests/all hangs in a job: mise's bats shim ignores SIGPIPE, urandom pipes never end

Found by bluegrass's fix (anfs-x5367, 2026-12-30): kernel tests/all line 34 takes `command -v bats`, which in a job's sandbox is mise's shim; it ignores SIGPIPE, so `tr -dc a-z2-7 </dev/urandom | head` in the wsm suites never ends and a suite runs past 10 minutes. `BATS=/opt/homebrew/bin/bats` avoids it. Fix: the runner resolves the real bats (past a shim), or the tests stop reading /dev/urandom through a pipe that needs SIGPIPE; a test of the runner under a shim.
