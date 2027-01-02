---
type: document
kind: findings
created_at: "2026-12-14T18:22:44+08:00"
description: How every tool's detail views print today, who reads them, whether a standard (and --json) is worth it, and what it would cost (surveyed 2026-12-14)
---

# 08 — Detail views: findings

Surveyed 2026-12-14. Code on main: core cde1f89 (ppm 0.7.4, `ppm show`'s new layout, taken as
given), stack c18bf87. Read-only runs against the real HOME (`<cmd>` and `<cmd> --json`, outputs
compared); anfsd, cim, tsm and pikvm are not installed on this Mac, so theirs were read from the
code and their bats files. No code changed.

Context read: core AGENTS.md "Lists and --json" (and its line "Detail views (`pcm inspect`, `ppm
show`) are not tables and do not go through this"), "The Command Line", "The toolkit API (anfs
rpc)"; `../units/cli.md`; `anfs-p295-ux-review.md` (finding 11, L8, A5, A7); `anfs-buwx-tool-generator.md`
(plan and log); `../units/toolkit-api.md` ("Decisions", "Out of Scope"); stack AGENTS.md "Tools
shipped by packages"; `core/containers/ui` (`lib/anfs/kinds.rb`, `cli.rb`, `app.rb`, README).

A **detail view** here is a command that prints one thing rather than rows of things: `show`,
`info`, a one-object `status`, `site key`. Excluded and why:

- **Status screens that are tables** already go through `anfs_table`: `anfs show <stack>`, `vsm
  status`, `anfs bus status`, `cim status`, `chorus hooks status`, `anfs report check`, `anfs
  tool check`, `pikvm msd status` (a table, or one object with `--json`).
- **One value, plumbing**: `<tool> path`, `<tool> config get`. Text is the value; `--json` is
  ignored and should stay so (nothing to structure).
- **Pass-through**: `tsm status` is `tailscale status "$@"` (tailscale's own `--json` after `--`).
- **No detail view at all**: psm, wsm (`wsm list <id> --json` adds `files` and `links`: the detail
  is a list's JSON), git-account, ssh-key, gem-local; firstmate, rpi-imager and bip39 are not
  cli.sh tools.

## 1. Inventory

Format: **fields** = `Label: value` lines (*aligned* when the values are padded to a column),
**indented** = a bare title line then `  label  value` under it, **sections** = blank-line separated
blocks with their own heading, **YAML** = a file or record printed raw, **text** = prose or a
document. "JSON today": *real* (an object or array), *ignored* (the text, as without `--json`).

| Command | Format today | JSON today | Read by (besides people) | A JSON consumer today? |
| --- | --- | --- | --- | --- |
| **core** | | | | |
| `ppm show <pkg>` | fields (Name, Description, Version, Status, Categories inline), then list sections (`Label:` / `  - item`, a blank line before each, exceptions marked on the item, Requested by last); several matches: one block each, a blank line between. **The reference** (0.7.4) | ignored | tests: list, manifest, names, records, upgrade, events .bats; COMMANDS.md; `anfs rpc` (a read: gets `--json`, answers `{"out": text}`) | no |
| `pcm show <svc>` | indented: `source/name  path`, then lowercase labels aligned at 12, a label repeated per value (`image`, `privilege`), a list on one line (`reads env A B C`), `—` for none; then a section `declared (not created)` / the containers, as unheaded columns | ignored | tests: pcm-local-env.bats (2); the pcm-containers skill (agents read it); `anfs rpc` (text) | no |
| `pmm show <machine>` | indented (lowercase labels aligned at 11), then `# machines/<n>/machine.yml` and the settings as YAML | ignored | tests: machine.bats, project.bats; errors point at it (`pmm show web1`); topics.sh says it prints "the YAML a definition holds" | no |
| `pmm image show <img>` | indented, continuation lines for a multi-valued label (`vars`, `provision`), then a nested block per build (`build arm64` / `    key ...`) | **real**: one object (`_image_show_json`), built from the same plan records as the text | tests: image-sources.bats (2 with JSON), holds.bats; pmm's e2e reads `--json` (`.provision[]`); the pmm-images skill tells agents to read the text | yes: pmm's e2e |
| `pmm network show <net>` | indented, then `# machines/networks/<n>/network.yml` and YAML | ignored | tests: network.bats; errors point at it | no |
| `iso catalog show <id>...` | aligned `field:` labels at 14, a label repeated per value (`url:`), a sub-label (`  match:`); several ids or a glob: each entry in turn. **Bug**: a second `checksum_url` value prints at column 0 with no label | ignored | tests: iso.bats (12); pmm's error message names it | no |
| `anfs report show <id>` | text: the record file as written, or `gh issue view --comments` | real: the record in an object (`anfs_result`, the record a string), or gh's own JSON | the report-filed prompt (anfs-dev) and the anfs-bug-report skill: agents read the text | no |
| `anfs report status <id>` | one line on stderr (`anfs_info "<id>: <status> (<detail>)"`), the answer in the exit code | real (`anfs_result` id, status, source, commit, detail) | report.bats (16); the anfs-bug-report skill (the word, the exit code) | no (callers use the exit code) |
| `anfs agents show <run>` (anfsd) | aligned lowercase `label:` fields at 11, then sections `summary:`, `command:`, `event:` (raw JSON on one line), `files:` | real: the records as written, `{"run":…,"event":…}` | agents.bats; `anfs inbox show` points at it | no |
| `anfs inbox show <id>` (anfsd) | as agents show; sections `summary:`, `policy of <space>:`, `repos:` (padded columns) | real: `{"approval":…,"run":…,"verify_tail":[…]}`, the records as written | inbox tests (1); approvals name it in their prompt | no |
| template `<tool> show <item>` (`anfs tool new`) | aligned `Label:` fields at 14; `Asked for by:` inline (the old word, and not a list) | real (`anfs_result`, flat strings) | the generated `tests/<tool>.bats`; `anfs tool check` does not run it | no |
| **stack** | | | | |
| `chorus show <doc>` | `key: value` (YAML-like, the frontmatter's keys), `plans:` then `  - item` | real (`_json_doc`, frontmatter lists as arrays) | chorus tests (8) | no |
| `chorus project show <p>` | `key: value`, `repos:` then `  - item (note)`. **Closest to the ppm standard** (labels lowercase) | real, hand-built nested (`source: {type, path}`, `repos: […]`) | chorus tests (6) | no |
| `chorus check <path>` | text only when there is something to say (allowed: nothing) | **real** | **the Claude Code hook and the Pi adapter** read `chorus --json check` before every edit | **yes** |
| `chorus brief [dir]` | text: prose for an agent's system prompt | ignored | **the hooks inject the text** (SessionStart, Pi's before_agent_start) | no: the text is the product |
| `remotefs show <label>` | aligned lowercase `label:` at 12; the mountpoint as an absolute `/Users/...` path (A7) | ignored | none (no test) | no |
| `tsm show` | aligned `label:` at 8, then prose paragraphs (TAGGED / USER-OWNED) | ignored (`--json` is tsm's; tailscale's goes after `--`) | tsm.bats | no |
| `tsm info` | aligned `label:` at 12 | ignored | tsm.bats | no |
| `pikvm status` | aligned `label:` at 10, several values on one line; **printed with `anfs_info`, so on stderr: piped, stdout is empty** | real (`anfs_result`, 17 keys, documented in stack AGENTS.md) | pikvm.bats (every key) | no (tests only) |
| `ventoy disk status` | aligned `Disk:` / `Ventoy:` at 8 | real (`anfs_result`, documented) | tests (5) | no |
| `opm status <name>` | two unheaded columns (`%-22s`), `MISSING` in capitals: really a CHECK/STATUS table | ignored | none (no test) | no |
| `ovm show <id>` | text: the document as written (or `--body`) | real: frontmatter as an object and the body | ovm tests (7) | no |
| `cim site show`, `site key` | aligned `Label:` at 11, then `Outputs:` with JSON on each line | real; `site show` hand-built with `printf` (nested `outputs`), `site key` `anfs_result` | cim.bats; documented in stack AGENTS.md | tests and docs (`site show --json` in examples) |
| `cim device show`, `host show` | aligned `Label:` at 9, then sections `Defined (<file>):` (YAML), `Record (…)`, `Failed:`, `Log:` | real (`anfs_result`, flat) | cim.bats | no |
| `cim cluster show`, `network show`, `service show` | aligned lowercase labels at 11-12, then `Record (…):` (YAML), `By hand:` (commands) | real (`anfs_result`); `outputs` is tofu's JSON passed as a **string** (anfs_result knows no objects) | cim.bats (70 references across the shows); `outputs.tf` and entries.sh point people at `network show --json` | named as the place to read what an entry publishes; cim itself reads the outputs through its functions, not this command |

### What the inventory says

- **Four text shapes**, not one: ppm's (labels, `  - item` lists, sections); pcm/pmm's indented
  label column (a title line, lowercase labels, repeated labels for several values); aligned
  `Label:` fields (cim, remotefs, tsm, pikvm, ventoy, iso, the template, anfsd); YAML-ish `key:
  value` (chorus). Alignment widths differ per command (8 to 14). Several values: a repeated
  label (pcm, iso), continuation lines (pmm image), one line with spaces (pcm `reads env`, pmm
  `shares`), or a list (ppm, chorus).
- **`--json`: 16 real (9 outside cim), 9 ignored** of the 25 non-exempt commands. Where real, it is built five
  ways: `anfs_result` (flat strings; empty is `""` where a list says `null`), hand-written
  `printf` JSON (cim site show, chorus project show), `yq` over records (pmm image show), the
  records as written (anfsd, ovm), gh's (report show). Nested data in `anfs_result` becomes a
  string (cim's `outputs`).
- **Where `--json` is ignored, the text comes back as if it were the answer.** Exit 0, no
  warning. A program cannot tell (rpc falls back to `{"out": …}` because the text does not start
  with `[` or `{`).
- **The core three the ui would show first (ppm, pcm, pmm machines) are all text-only.**
- **Only one detail view has a JSON reader that is not a test: `chorus check`.** pmm's e2e reads
  `pmm image show --json`; cim documents its `--json` for people and agents.
- **Text is read by agents** today: skills and prompts send them to `pmm image show`, `pcm show`,
  `anfs report show`, `anfs report status`, `chorus brief`. The text is an interface too.
- Loose ends found on the way (none fixed here; BACKLOG): AGENTS.md's `pcm inspect` does not
  exist (it is `pcm show`, in `lib/pcm/inspect.sh`); `pikvm status` prints its fields on stderr;
  `iso catalog show` prints a second `checksum_url` value unlabelled at column 0; `remotefs
  show` prints `/Users/...` paths (A7); the template still says `Asked for by:` where ppm now
  says `Requested by:`, and so does AGENTS.md's detail-view line.

## 2. Is a standard (and --json) YAGNI?

**Hand-writing `--json` for each detail view is YAGNI. The library is not.** Reasons:

**Consumers now**

- **People and agents reading text**: every detail view; the skills and prompts above. The
  person has set the text rules (on `ppm show`) and wants them everywhere. That is the need, and
  it exists today.
- **`anfs tool new`**: generates a `show` in every new tool. Today it emits a fifth shape (aligned
  labels, `Asked for by` inline). Without a library, the template copies printf patterns and new
  tools keep drifting.
- **JSON, machine readers**: `chorus check` (the edit hooks: real, and it already has JSON),
  pmm's e2e (`pmm image show --json`). That is all.
- **`anfs rpc`**: `show` and `status` are reads and get `--json` already. For the 9 that ignore
  it, the API answers `{"out": "<text>"}`. Nothing breaks, and nothing can be rendered either.

**Consumers planned**

- **anfs-ui**: no detail page today (every view is a list, `Kind#command` = `<list> --json`). Its
  notes are the origin of `toolkit-api.md`'s "`show --json` real in every tool", left as a
  follow-up unit there. The first detail pages would be the rows it already has actions on:
  packages, containers, machines, images. **Those are exactly the four core shows that are text
  (pmm image show aside).**
- **Agents through rpc or an MCP layer** (`toolkit-api.md` open question 6): an agent asking "what
  does stack/n8n need" wants `pcm show`'s depends/secrets/ports as keys, not column-12 text.
- **Onboarding** (setup/06): reads lists (`ppm list --meta … --json`) only. No detail-view need.
- **anfsd** (`ppm upgrade` JSON in BACKLOG) is an action's `anfs_result`, not a detail view.

**So**: the text standard is wanted now. Once text goes through a library, `--json` costs a key
declaration per command and nothing else, so it comes with the text, as it does for lists. What
would be YAGNI: a JSON branch written by hand per tool (what 16 commands do today), and
converting the tools whose JSON already works (cim, chorus, anfsd) ahead of their next change.

## 3. Proposed standard

Modelled on `anfs_table`: **the command declares its keys once (`cli_cmd … --detail`), emits
fields and lists, and the library picks the form.** One file, `lib/anfs/detail.sh` (beside
table.sh, sourced by cli.sh like it), so that a tool cannot print a detail view any other way.

### The text rules (from `ppm show` 0.7.4)

1. **Header**: single-valued fields, `Label: value`, one per line, no blank lines, no padding to a
   column. The first field is the thing (`Name: core/pcm`); `Status:` holds the same word as the
   list (L8). A short list may sit in the header (`Categories:`) as a list (rule 2), no blank line.
2. **Anything that can hold several values is always a list**, however many it holds: `Label:`
   alone on a line, then `  - <item>` per item. Never a repeated label, a continuation line or
   space-separated values on one line.
3. **Sections**: after the header, each list or group of fields is a section: a blank line, then
   it. An empty section is not printed.
4. **Exceptions are marked on the item**: `  - libyaml  (not installed by ppm: kept on remove)`.
   What is normal carries no note.
5. **Values** as in lists: a path at or under `$HOME` as `~` (A7); an empty single field is left
   out of the text (not `-`, not `—`); `Status:` coloured by `_anfs_tone` on a terminal, never
   piped.
6. **Raw blocks** (a record's YAML, a command to run by hand, a summary) are a section whose
   lines are indented two spaces under `Label:`; they are the exception, for content the tool
   does not own the shape of.
7. **Several things** (`ppm show` matching two sources, `iso catalog show 'deb*'`): one block
   each, a blank line between.
8. Labels are sentence case (`Requested by`), and the same label means the same thing in every
   tool (`Status`, `Version`, `Description`, `Requested by`, `Depends on`/`Dependencies`: pick one).

### The JSON rules

- One object per thing; a command declared `--detail` that can show several (a glob, several
  args, several sources) always prints an **array**, even of one.
- **A show's keys are its list's keys, plus more**: `ppm show --json` has `package`, `status`,
  `version`, `description`, `categories`, `by` as `ppm list --json` does, then `dependencies`,
  `placed`, …. So a ui that has a row can ask for the detail and read the same keys.
- Values as in `anfs_table`: strings; `null` for empty; a list key an array (`[]` when empty); a
  path whole. A section of fields is a nested object; a list with notes an array of
  `{"value": …, "note": …}` (`note` null when normal), declared as such so its shape never depends
  on the data.
- A raw block is a string, or with `--yaml`/`--json` the parsed value.
- `--json` prints only the JSON (A5); `-q` changes nothing (data still prints).

### The API

```bash
cli_cmd show "A package: what it declares and what is installed" --arg "package" \
  --detail "package:Name description version status categories[] dependencies[] platforms[] \
            brew[]! cask[]! system[] placed[]! upgraded[] resources requested_by:by[]"
```

`--detail` mirrors `--table`: `key[:Label-or-jsonkey]`, `[]` a list, `!` a list whose items carry
notes; a key the command emits that is not declared is an error in tests (as registry.bats does
for tables). Then:

```bash
cmd_show() {
  ...
  anfs_field package "$repo/$name"            # Name: core/pcm         "package": "core/pcm"
  anfs_field description "$desc"              # (left out when empty)  "description": null
  anfs_field version "$version"
  anfs_field status "$word" "v$installed"     # Status: outdated (v0.4.3) "status": "outdated"
  anfs_list categories $(meta_categories …)   # header list, no blank line
  anfs_list dependencies "${deps[@]}"         # a section: blank line, Dependencies:, - items
  anfs_item brew libyaml "not installed by ppm: kept on remove"   # one item, its note
  anfs_group resources "Resources"            # a section of fields: a nested object
    anfs_field resources.containers "…"
  anfs_block record "$(< "$rec")" --yaml      # a raw section; JSON parsed
  anfs_detail                                 # print it: text, or the JSON object
}
```

- `anfs_field <key> <value> [<note>]`: a single value. The note is text only (`(v0.4.3)`); a fact
  in it that a program needs is its own key (`installed_version`).
- `anfs_list <key> <item>...` and `anfs_item <key> <item> [<note>]`: a list (and one item of it).
  Before the first section it stays in the header; after, it is a section.
- `anfs_group <key>` … `anfs_group_end`: a section of fields (cim's `Record`, pcm's containers).
- `anfs_block <key> <text> [--yaml|--json]`: a raw section.
- `anfs_detail`: renders what was emitted since the last call (one thing). A command showing
  several calls it per thing; the library prints the blank line between them, or the array
  brackets.
- State is bash arrays in the shell (no subshell, no temp file), like cli.sh's `CLI_OPT`. Bash
  only; `yq` only to parse a `--yaml` block.
- **Exempt**, declared `--detail text`: a document as written (`ovm show`, `anfs report show`), a
  prompt (`chorus brief`), pass-through (`tsm status`). They keep (or have no) `--json`; `anfs
  tool check` skips them by the declaration, not a list in the checker.
- **JSON as the records are written** (`anfs agents show`, `anfs inbox show`, `ovm show`), as
  `events ls` is for lists: declared `--detail-json records`, the text through the library, the
  JSON unchanged.

AGENTS.md: "Lists and --json"'s detail-view line becomes a pointer to a new "Detail views and
--json (lib/anfs/detail.sh)" section beside it, with a keys table per show as lists have.

## 4. What `anfs tool check` and the generator gain

**`anfs tool check`**, new rules (in the temp HOME, as today):

- `detail` (static, like `--table` in registry.bats): every `show`, `info`, and one-object
  `status` declares `--detail` (or `--detail text`); `fail` otherwise. Its keys parse.
- `detail-json` (run): take the first row's first column of the tool's `list` (or the group's) and
  run `<tool> show <it> --json`: valid JSON, an object (or array when declared so), its keys
  those declared, the list's keys among them. `skip` with no rows (as `list-width` does). This is
  the one generic fixture a detail view has.
- `detail-text` (run, same item): no line padded into a label column (`^[A-Za-z ]+: {2,}`), no
  label repeated in a block, no colour piped (the `color` rule covers it once the show is run),
  data printed under `-q`.
- `calls`-style static check: no `anfs_result` inside a function named `cmd_*show*` (the old way).

**The generator** (`lib/anfs/tool/template/`):

- `cli_cmd show … --detail "item:Name status description path"` (with `--records`, `
  requested_by:by[]`), and `cmd_show` as five `anfs_field`/`anfs_list` calls and `anfs_detail`,
  no printf, no JSON branch.
- `Requested by:` as a list (the template's `Asked for by:` inline goes).
- `tests/<tool>.bats`: `show` text (`Name:` first, `Requested by:` then `  - manual`), `show
  --json` keys equal `list --json`'s row plus `path`, an unknown item (≤ 3 lines with `next:`).
- tool.bats generates it and runs `anfs tool check`, so the new rules pass on the template from
  the first commit.

## 5. Effort and order

S: under a day, one file and its tests. M: a day or two, the command's tests rewritten. L: several
days.

| Work | Effort | Notes |
| --- | --- | --- |
| `lib/anfs/detail.sh`, `cli_cmd --detail`, registry check, AGENTS.md section | M | ~200 lines bash, a bats file (text, JSON, nulls, `~`, notes, sections, several, colour, `-q`) |
| `anfs tool check` rules, template, tool.bats | S | after the library |
| `ppm show` | M | text unchanged (it is the reference: the test is that its bats pass untouched), JSON added; `--files` tree becomes a `files[]` section |
| `pcm show` | M | 105 lines in inspect.sh; repeated labels become lists; the containers section a group per container; pcm-local-env.bats and the pcm-containers skill's wording |
| `pmm show`, `pmm network show` | M together | the trailing YAML becomes a `definition` block (or goes: the fields say it); machine, project, network .bats |
| `pmm image show` | M | already records → text and JSON; keep its JSON keys (e2e reads `.provision[]`), move the text to the library |
| `iso catalog show` | S | fixes the column-0 bug on the way; several → array |
| `anfs report status` | S | stays one line? It is an answer, not a view: move to stdout as `Status:`… or declare `--detail text`. Decide in the plan |
| `anfs agents show`, `anfs inbox show` | M each | text only; JSON stays the records (`--detail-json records`) |
| `chorus show`, `chorus project show` | S each | nearly there; keep the JSON keys (`source` object, `repos`) |
| `remotefs show`, `tsm show`, `tsm info`, `ventoy disk status` | S each | tsm show's prose paragraph becomes a `note` field or stays a block |
| `pikvm status` | S | onto stdout; keys kept |
| `opm status` | S | becomes a `CHECK STATUS DETAIL` table (as vsm status), not a detail view |
| cim: site show, site key, device, host, cluster, network, service show | L (7 × S-M) | its own conventions and 70 test references; keys kept, `outputs` becomes a real object |
| exempt: `ovm show`, `anfs report show`, `chorus brief`, `chorus check`, `tsm status`, paths, `config get` | none | declared `--detail text` (chorus check: JSON first, text when blocked) |

Core total about a week; stack another week, half of it cim.

**Order** (each tool its own commit, its version bumped):

1. The library, `--detail`, the AGENTS.md section. ppm show on it in the same series: it proves
   the library reproduces the reference text byte for byte.
2. The template and `anfs tool check`'s rules (so every new tool is right from here on; the
   checker's survey then lists every show still to do).
3. pcm show, pmm show, pmm image show, pmm network show: the ui's next pages, and rpc's
   `{"out": …}` cases.
4. iso catalog show, anfs report status, anfsd's two (text).
5. Stack's small ones: chorus ×2, remotefs, tsm ×2, ventoy, pikvm, opm (to a table).
6. cim, last, when it is next worked on: its JSON has readers and its own shape; nothing is
   gained by moving it early.
