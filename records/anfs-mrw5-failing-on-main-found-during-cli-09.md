---
type: item
id: anfs-mrw5
title: "Failing on main, found during cli/09"
kind: bug
state: done
unit_id: 88snwjneq8
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# Failing on main, found during cli/09

**Done** (iso: core `375a7ed`, anfs 0.25.2, code: `iso ls`'s SIZE was `ls -lh`'s, `18B` on macOS and `18` on GNU; the B is dropped. remotefs: stack `625903f`, remotefs 0.3.1, a stale test: the help's command list has had summaries only since cli/03; also add's and cd's summaries, which ran on mid-sentence and had a literal `\n`, are one line): ~~**Failing on main, found during cli/09**~~ (2026-12-15): core `iso.bats` 29 ("iso ls: an older
release is outdated ...": the first `iso ls` row) and stack `remotefs.bats` 1 ("help lists the
commands": `mount, up [-a] [label...]` is not in the help). Both fail with main's own lib.
`onboard.bats` 23 failed once under load and passed alone.

