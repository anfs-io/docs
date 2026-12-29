---
type: item
id: anfs-xq0h
title: "`anfs src show <source>` (detail.sh"
kind: task
state: done
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# `anfs src show <source>` (detail.sh

**Done** (core 33e3f28, anfs 0.27.0; the lead's request 2026-12-15, after a lead agent wrote
`git fetch; git rev-list --count origin/main..main` per repo because `anfs src ls` could not
answer): `anfs src show <source>` (detail.sh: list, URL, path and link target, branch, upstream,
ahead, behind, last fetch, changes, last commit, provides, counts per kind; `--json` typed);
`anfs src ls` is `SOURCE STATUS BRANCH AHEAD BEHIND FETCHED` in 80 columns (url, list,
provides, upstream, fetched, path in `--json`/`--columns`; no key removed), `next: anfs src
show`; `--fetch` on both (git fetch of every clone at once, nothing pulled: a flag of the read
commands, not `update`'s job nor a verb; a failure warns and exits 1). detail.sh has a number
shape (`key#`). The rule "ask anfs's tools before your own commands; a gap goes here" is in
core AGENTS.md ("What This Is") and the anfs-tool skill (section 0). Left:
- ~~The list's `ahead`/`behind` are strings in `--json`~~ **Done** (core b82721e, anfs 0.30.0):
  table.sh's typed keys, `key#` a number and `key?` a boolean in `--json` only (the key's name
  everywhere else; a value not of the type is 70); `src list` declares `ahead#`/`behind#`. The
  shape is unchanged. Readers checked: vsm reads only `.list`/`.source`; the ui's Sources kind
  shows neither (and `cell` is `to_s`); src-show.bats now checks the types.
- core/ui's Sources kind shows neither branch, behind nor fetched (kinds.rb columns).
- ~~`anfs tool check anfs` fails `errors` and `json`~~ **Done** (core b82721e): it passes but
  for its documented skips (claims; src show's and iso catalog show's detail rows in an empty
  HOME).
- `anfs tool check core/anfsd` fails for `anfs-bus` and `anfs-inbox` (and likely `anfs-agents`):
  in the check's empty HOME there is no core/nats, so the bare help and an unknown command exit
  69 (`no ~/.local/lib/anfs.d/nats/bus.sh`) where 0 and 64 are wanted, and the help is 96-98
  wide. Not this change's (the exit was 69 before; only its words changed): check for bus.sh
  after `cli_wants_help`/the line is read, or let the check link core/nats beside core/anfsd.

