---
type: item
id: anfs-guka
title: "Detail views"
kind: plan
state: done
unit: cli
alias: [cli/08]
created: 2026-12-14
objective: "Every detail view (show, info, a one-object status) prints through one library, by ppm show's rules, with --json from the same calls; the generator and anfs tool check hold new tools to it"
v1_status: "done"
---

# 08 — Detail views

Draft from `anfs-guka-detail-views.findings.md` (2026-12-14). The person decided the open questions the same day
("Decided", below); done the same day (anfs-guka-detail-views.log.md).

## Context — read these first

- `anfs-guka-detail-views.findings.md` here: the inventory, the YAGNI answer, the proposed API, the effort.
- core AGENTS.md: "Lists and --json" (the model, and the detail-view line this replaces), "The
  Command Line" (`cli_cmd`, `--table`), "The toolkit API (anfs rpc)" (a read gets `--json`).
- core `packages/ppm/home/.local/lib/ppm/packages.sh` `cmd_show`, `_show_list`, `_show_section`,
  `_show_ppm_marked` (0.7.4): the reference text, and its tests (list, manifest, names, records,
  upgrade .bats).
- core `lib/anfs/table.sh` (`anfs_table`, `anfs_result`, `_anfs_json_str`, `_anfs_tone`),
  `lib/anfs/cli.sh` (`--table` parsing, `CLI_TABLE`), `tests/registry.bats` (the `--table` rule).
- core `lib/anfs/tool.sh`, `lib/anfs/tool/template/` (`cmd_show`), `tests/tool.bats`.
- `anfs-p295-ux-review.md`: A5, A7, L8, C1-C4; `anfs-buwx-tool-generator.log.md`.

## Overview

Lists have one library and one shape; detail views have four shapes and five ways of making JSON
(findings §1). The person set the text rules on `ppm show`. This plan puts them in a library, so
a tool cannot print a detail view another way, and takes `--json` from the same calls, so the ui
and agents get keys without per-tool JSON code. Then the generator emits it and `anfs tool check`
holds tools to it.

## Implementation

### 1. `lib/anfs/detail.sh` and `cli_cmd --detail` (core/anfs)

As findings §3: `anfs_field`, `anfs_list`, `anfs_item`, `anfs_group`/`anfs_group_end`,
`anfs_block`, `anfs_detail`; `cli_cmd … --detail "<key[:Label]>[[]][!] ..."`, `--detail text`
(exempt), `--detail-json records`. Text rules 1-8, JSON rules as written there. registry.bats:
every `show`/`info` declares `--detail`; an emitted key not declared fails in tests. AGENTS.md: a
"Detail views and --json (lib/anfs/detail.sh)" section beside "Lists and --json", with a keys
table per show; the old line (and its `pcm inspect`) goes.

### 2. `ppm show` on it (core/ppm), same series

The text unchanged: ppm's bats files pass without edits; that is the library's acceptance test.
`--json` added (keys: `ppm list`'s, then the sections). `--files`: a `files[]` section.

### 3. The template and `anfs tool check` (core/anfs)

Findings §4: the template's `show` on the library (`Requested by` as a list), its bats tests;
rules `detail`, `detail-json`, `detail-text`, and no `anfs_result` in a `cmd_*show*`. tool.bats
proves the template passes.

### 4. Core's other shows

pcm show; pmm show, pmm network show, pmm image show (its JSON keys kept); iso catalog show
(and its column-0 bug); anfs report status (per the answer to question 3); anfs agents show and
anfs inbox show (text only, `--detail-json records`). Each its own commit and version.

### 5. Stack

chorus show and project show (keys kept), remotefs show, tsm show and info, ventoy disk status,
pikvm status (onto stdout), opm status (to a `CHECK STATUS DETAIL` table). cim last, as its own
plan or when it is next worked on.

## Test Spec

- `tests/detail.bats` (core/anfs): header fields, a list in the header, sections with one blank
  line, an empty section left out, a note on an item, a group, a block (text, `--yaml`), several
  things (blank line; JSON array), `~` paths in text and whole in JSON, empty → left out / `null`,
  a `[]` key always an array, `!` lists always `{value, note}`, Status coloured only on a terminal,
  `-q` still prints, an undeclared key fails.
- registry.bats: the `--detail` rule. tool.bats: the template passes the new rules.
- Per tool: its existing show tests pass with the text unchanged where it already meets the rules
  (ppm), or rewritten once (pcm, pmm, iso, …); one `--json` test each (keys, the list's keys among
  them).

## Verification

- `ppm show pcm` byte-identical before and after step 2; `ppm show pcm --json | yq .status` equals
  `ppm list --json` 's status for core/pcm.
- `anfs tool new demo` then `anfs tool check user/demo`: `detail`, `detail-json`, `detail-text` ok.
- `anfs tool check` over core: no `detail` fail after step 4; over stack: only cim's left.
- `printf '%s\n' '{"run":["pcm","show","stack/n8n"]}' | anfs rpc` answers `{"exit":0,"data":{…}}`,
  not `"out"`.

## Decided (2026-12-14, the person)

1. **Labels**: `Name:` is the first label in text everywhere; the kind (`package`, `container`,
   `machine`, ...) is its JSON key, as in the lists.
2. **pcm's and pmm's trailing YAML** (`# machines/<n>/machine.yml`): dropped. The fields say it,
   and `<tool> path` gives the file.
3. **`anfs report status`** stays a check (one line on stderr, the answer the exit code),
   declared `--detail text`.
4. **Notes in JSON** are the fact as its own key per item (`{"name": "gum", "by_ppm": true}`),
   and the text note is made from it (not a generic `{value, note}`).
5. **cim** is out of scope: left until it is next worked on (a BACKLOG line).

Scope: everything above but cim; and the loose ends findings and BACKLOG name: AGENTS.md's `pcm
inspect`, `Asked for by` (AGENTS.md, the template), `pikvm status` on stderr, `iso catalog show`'s
unlabelled second `checksum_url`, `remotefs show`'s full paths.
