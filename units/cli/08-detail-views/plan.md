---
status: draft, not started
objective: Every detail view (show, info, a one-object status) prints through one library, by ppm show's rules, with --json from the same calls; the generator and anfs tool check hold new tools to it
---

# 08 — Detail views

Draft from `findings.md` (2026-12-14). Not started; the person decides the open questions first.

## Context — read these first

- `findings.md` here: the inventory, the YAGNI answer, the proposed API, the effort.
- core AGENTS.md: "Lists and --json" (the model, and the detail-view line this replaces), "The
  Command Line" (`cli_cmd`, `--table`), "The toolkit API (anfs rpc)" (a read gets `--json`).
- core `packages/ppm/home/.local/lib/ppm/packages.sh` `cmd_show`, `_show_list`, `_show_section`,
  `_show_ppm_marked` (0.7.4): the reference text, and its tests (list, manifest, names, records,
  upgrade .bats).
- core `lib/anfs/table.sh` (`anfs_table`, `anfs_result`, `_anfs_json_str`, `_anfs_tone`),
  `lib/anfs/cli.sh` (`--table` parsing, `CLI_TABLE`), `tests/registry.bats` (the `--table` rule).
- core `lib/anfs/tool.sh`, `lib/anfs/tool/template/` (`cmd_show`), `tests/tool.bats`.
- `../06-ux-review/review.md`: A5, A7, L8, C1-C4; `../07-tool-generator/log.md`.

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

## Open questions (for the person)

1. **Labels**: sentence case `Name:` for the first field everywhere (ppm's), or the kind (`Package:`,
   `Container:`) as lists' first column is? Findings proposes `Name:` in text, the kind as the
   JSON key.
2. **pcm's and pmm's trailing YAML** (`# machines/<n>/machine.yml`): keep as a `definition` block,
   or drop it (the fields already say it, and `pmm path` gives the file)?
3. **`anfs report status`**: an answer (one line on stderr, the exit code the result), or a detail
   view on stdout? Proposed: declare it `--detail text`; it is a check, not a view.
4. **`!` lists in JSON as `{value, note}`**, or the fact as its own key per item
   (`{"name": "libyaml", "by_ppm": false}`) with the note made from it in text? The first is
   generic; the second is what a ui would want for ppm's brew/cask lists.
5. **cim**: in this plan, or left until cim is next worked on (proposed: left)?
