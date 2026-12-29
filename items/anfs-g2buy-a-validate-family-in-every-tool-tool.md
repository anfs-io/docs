---
type: item
id: anfs-g2buy
title: "A validate family in every tool: <tool> validate <kind>|config|installed, one row shape for all"
kind: plan
state: draft
unit_id: toolkit-api
name: parrot
created_at: "2026-12-24T10:14:51+08:00"
generated: {by: claude-code, at: "2026-12-24T10:14:24+08:00"}
---

# A validate family in every tool: <tool> validate <kind>|config|installed, one row shape for all

The person (2026-12-25): "validate should be a standard command. It feels like we're validating
several different things at different times. So maybe validate has subcommands, like validate
config, validate whatever other things we're validating. A validation family of commands."

An evaluation, no code changed: every command in kernel and extensions that validates anything,
what is validated, and a family for every tool, from core's cli.sh as the git group is
(anfs-0iq1y), respecting one tool keeping each kind (anfs-860hm).

## Today

Read from each tool's declarations (`cli_cmd`) and libraries, kernel `distro/` and `packages/`,
extensions' `packages/*` with a bin. Input: path (a checkout or a file), name (resolved through
the sources), state (this machine's records), live (a running service, hardware, the network),
config (settings), secrets.

| Command | What it checks | Input | When | Output |
| --- | --- | --- | --- | --- |
| `ppm validate [pkg...]` | a package's `meta.layer` against its dependencies' | name | authoring, CI | PACKAGE STATUS LAYER DETAIL, exit 1 on fail |
| `ppm check [pkg...]` | every installed package's links: ok, missing, wrong, in the way, missing src, gone | state | after install | PACKAGE STATUS PATH, not-ok only (`--all`), summary, exit 1 |
| `ppm install` (buried) | package.yml: unknown top-level key, `links:`/`files:` (manifest.sh), src entries | name | install | refuses: "invalid package.yml, not installed", event `failed` |
| `ppm git check pre-commit` | each staged package.yml a map, `categories` a list, `description` one line | path (index) | pre-commit | message, exit 1 |
| core's pre-commit piece | manifests (a resource without one, a version), shell snippet bands, `tests/layering.sh`, `tests/ownership.sh` | path (index) | pre-commit | messages, refuses |
| dsm's commit-msg piece | a `Dsm-Item:` trailer above the last paragraph (refused), none at all (warned) | the message | commit-msg | messages |
| core's and vrm's pre-push pieces | not checks: version bumps (go with anfs-0iq1y) | | pre-push | |
| `anfs tool check <pkg>` | the tool standard: package.yml, description, libraries, settings, tests, completion, claims, stack-blind, calls, onboard, keeps, kinds, commit, help sizes and time, unknown command, `--json`, 80 columns, detail views, colour | path or name, run in a temp HOME | authoring, before install | CHECK STATUS DETAIL (`:package :rule`), ok/warn/fail/skip, exit 1 |
| `anfs event validate [spec-or-file]` | event log lines against the event spec (runs `anfsd validate`) | state (the log), path | after, by hand | FILE:LINE RULE message, a count, exit 1 |
| `anfsd validate FILE` | the same, the engine (Go) | path | called by the above | lines, exit 1 |
| `anfsd rules` | each rule of the spaces' `rules:`: ok, invalid, disabled, unenforced, partial, off | state (`wsm ls --json`) | after editing rules | RULE STATUS SPACE ON AS HARNESS |
| `anfs bug check` | can this machine file a report: report-to setting, the file writable, the skill linked | config, state | before `anfs bug new` | CHECK STATUS DETAIL, exit 1 |
| `anfs bus status` | nats, jetstream, anfsd, shipper lag, recorder, dispatch, harnesses, podman, notify, linger, inbox, post-merge suites | live | any time | SERVICE STATUS DETAIL, exit 1 |
| `anfs bus test-notify` | a notification through the running anfsd | live | by hand | message |
| `anfs-ui status` | the service runs, answers at its address, Ruby, bundle, plugins | live | any time | detail, exit 1 |
| `pcm validate [svc...]` | compose.yml and `x-pcm` (depends_on, provides, ingress, overrides, allow_mounts), container.yml, volumes, `.env` against `.env.schema` through varlock, host ports and hosts shared with others | name, and secrets (varlock loads `.env`), the podman socket | authoring; `pcm up`, `install`, `build` run it first | free text: error/warning lines, "pcm: valid: ...", exit 1 |
| `pmm validate [machine...]` | machine.yml or a project's pmm.yml, names, keys, sizes, images; every network | name, path | authoring; `pmm up` runs it first | free text (`echo`), "N error(s)", exit 1 |
| `pmm image validate [image...]` | image.yml, `from:` chain, the ISO a release of iso's catalog with a pinned sha256 (reads iso's catalog itself) | name | authoring; `pmm image build` runs it first | free text, counts, exit 1 |
| `pmm image test <image>` | boots a throwaway copy and runs the image's test.sh | live (a VM) | after build | messages |
| `wsm validate [spec]` | space.yml against `space.schema.yml` (its own schema reader, not core's `schema.sh`), the guard's `except`, policies tightened only down the tree | path or name | authoring | SPACE LEVEL FIELD MESSAGE, exit 1 on an error |
| `wsm ls` | each space's state, and what fixes it | state | after install | a list |
| `cxm validate [space]` | a space's `context:` section against what cxm reads | name | authoring | SPACE STATUS DETAIL |
| `stm install` (buried) | stack.yml: a map, known keys only | name | install | refuses, 64 |
| `stm show` | a stack's resources and their status | state | after install | a list |
| `psm list` (alias `status`) | each recorded skill: ok, partial, missing, replaced, moved, waiting | state | after install | a list |
| `agm list` | each agent.yml against `agent.schema.yml` (core's `schema.sh`): ok, invalid, refused | name | authoring | a list's STATUS |
| `agm check` | harness drift: instructions, skills, mcp, hooks, guard per harness and scope | state | after install, sync | HARNESS PART SCOPE STATUS DETAIL, exit 1 (0 through RPC) |
| `agm guard check <path>` | may this path be changed now: not governed, allowed, warn, block | path, state | before an agent's edit (the harnesses' adapters) | a line, `--json` verdict, exit 1 on block |
| `dsm lint [dir]` | a store against format 2, done items' commits merged, the glossaries' shape and avoided words | path | authoring, after every write | FILE LINE RULE SEVERITY MESSAGE, exit 0/1/2 (`--warn-ok`) |
| `dsm verify <id>` | not a check: records the person's review (`verified: {by, at}`) | | | |
| `hrm lint` | people records and seats: parse, handle, level, a secret's key, identity claimed twice, seats | name | authoring | RECORD LEVEL RULE MESSAGE, exit 1 |
| `dvm lint` | the hosts' records: parse, name, owner known by hrm, bus key, joins | name | authoring | RECORD LEVEL RULE MESSAGE, exit 1 |
| `rsm check <file>` | a written report's narrative against its window's facts (trace, internals, percent) | path, git history | `rsm run` runs it; the gate | CHECK DETAIL, exit 1 |
| `vrm gate <release>` | rsm's reconcile of the window, perf against the last release, each part's repo runs the hooks | state, the store, live (benchmarks) | release | messages, asks, exit 1; `-n` |
| `vrm status` | the release under way | state | release | STAGE PART STEP OUTCOME DETAIL |
| `tsm prereqs`, `tsm status` | the manual tailnet setup and what can be checked; tailscale's status | live, config | onboarding | text |
| `iso pull` (buried) | each download's sha256 | the network | pull | refuses |
| `pim blueprint check` | each implementation's variables and outputs against blueprint.yml, categories listed (tofu show, no network) | name | authoring | BLUEPRINT IMPLEMENTATION STATUS DETAIL, exit 1 |
| `cim status` | every layer's state from records and an ssh probe, the next thing | state, live | any time | detail text, exit 0 always |
| `cim verify`, `cim <layer> verify` (host, cluster, network, service) | each layer's checks against the live site, recorded | live | after apply | messages, recorded STATUS |
| `cim media verify` | the boot media end to end (NFS, the image, PiKVMs) | live | before enrolling | messages |
| `cim setup -n` | this machine's toolchain (uv, tofu, nmap, yq, the Ansible venv) | state | before first use | ITEM STATUS DETAIL |
| `cim apply` (buried) | the gate: a layer applies only while the layer below is ok; entries `invalid` | state | apply | refuses, 75 |
| `ovm validate [path]` | documents against the vault's vocabulary (vault.yml); `--fix` mints ids (writes) | path | authoring | messages, exit 1 only with `--strict` |
| `vsm status` | accounts signed in, vaults stamped, fnox's providers file, no secret in a private vault, references to declared vaults, files committed | live, config, secrets' metadata | after setup | CHECK STATUS DETAIL, exit 1 |
| `opm status` | what exists in 1Password for a scope | live | setup | CHECK STATUS DETAIL |
| `ventoy disk status`, `pikvm status`, `bitwarden status` | a disk's Ventoy against the pinned release; a PiKVM; the vault's lock | live | any time | detail |
| `<tool> config set` (buried, every tool) | only that a name is a setting's name | config | set | refuses |

Counted: 14 commands named validate, check or lint in 12 tools, 3 named verify (cim; dsm's is not a
check), 10 status commands that validate a live thing, 6 checks buried in install, up, build or
apply, 3 hook pieces; 9 different output shapes; 3 tools print free text where the standard says
`anfs_table` (pcm, pmm, ovm). No tool validates its own settings: `config set` checks the name
only. Kinds with no validate at all: stacks, skills, agents (a list's STATUS only), nodes,
reports, releases, targets, isos.

## What is validated

1. A definition (a resource) before it is installed or applied: package.yml (ppm validate, ppm
   install, ppm's pre-commit, core's pre-commit, anfs tool check), compose.yml and container.yml
   (pcm), machine.yml, pmm.yml, networks, image.yml (pmm), space.yml (wsm, cxm for `context:`,
   anfsd rules for `rules:`), stack.yml (stm install), agent.yml (agm list), blueprint.yml (pim),
   cim's site files (`invalid` at plan), vault.yml documents (ovm).
2. A tool against the tool standard: anfs tool check (its help, `--json`, exit codes, settings,
   ownership), the one validation that runs the thing it validates.
3. Records: the document store (dsm lint), people and seats (hrm lint), the hosts' records (dvm lint),
   the event log (anfs event validate, anfsd validate), a written report's narrative (rsm check).
4. A tool's settings: nobody (config set checks a name).
5. What a tool put on this machine still matching its records: links (ppm check), skills (psm
   list), harness files (agm check), spaces' links and clones (wsm ls), a stack's resources (stm
   show), the toolchain (cim setup -n), reporting (anfs bug check), the hooks path (vrm gate).
6. A running thing's health: the bus (anfs bus status), the ui (anfs-ui status), a site (cim
   status), hardware (pikvm, ventoy), an account (vsm, opm, bitwarden, tsm).
7. A live exercise: pmm image test, cim verify and media verify, anfs bus test-notify.
8. A commit or a message at a hook: ppm's and core's pre-commit, dsm's commit-msg.
9. A release: vrm gate (reconcile, perf, hooks), composing rsm.
10. A verdict on an action about to happen: agm guard check (an edit), the hooks (a commit),
    vrm gate (a release), cim's apply gate (a layer).

1 to 5 are what is written and what was put here: static, read-only, no network. 6 and 7 are
now, live. 8 to 10 are moments that should compose 1 to 5, not hold their own rules.

## The proposal

### Three words, one meaning each

- `validate`: is this thing right? What is written (definitions, records, settings) and what
  was put on this machine. Read-only, no network, no running service; deterministic. One group
  in every tool.
- `status`: how is a running thing now (the bus, the ui, a site, an account). Unchanged: lists
  with STATUS, exit 1 when not ok, `next:` lines (the anfs-tool skill's MAY).
- `test`: exercise a live thing (boot a VM, probe a site, send a notification). `pmm image test`
  is the shape.
- `check` stays only for a verdict on an action about to happen: `<tool> git check <hook>` (may
  git go on) and `agm guard check <path>` (may this edit). Each composes validate; it holds no
  rules of its own beyond the moment's (a message's trailer block).

### The family

From core's cli.sh, declared as the git group is (`cli_standard`):

```
<tool> validate [<kind>] [NAME|PATH...] [--all] [--staged] [--at REV] [--strict] [--json]
<tool> validate config                         every tool: its settings
<tool> validate installed [NAME...]            a tool that puts things here
anfs validate                                  every installed tool's config and installed
```

- `validate <kind>`: a kind the tool declares in `meta.kinds` (resource or record), by name
  through the sources or by a path (a checkout, before install). A tool's first kind is the
  default (`cli_group validate --default <kind>`): `ppm validate pcm`, `pmm validate image
  debian-13`. The schema rows come free when the kind declares one (`meta.kinds[].schema:`),
  through core's `schema.sh` (wsm's own reader goes); the tool adds its semantic rules.
  `--staged` reads the index's records (core's git.sh puts them in a temp tree, so the tool reads
  paths as usual); `--at` is the git group's rule.
- `validate config`: core's, no code in the tool: every name in `<tool>.local.env` and in the
  environment under the tool's prefix is declared in `<tool>.env` (an unknown one: warn, a
  typo), what the environment overrides (warn), a value never printed.
- `validate installed`: what the tool put here against its records (links, trackers, harness
  files, clones), read-only. A list that shows the same state reads the same function.
- `anfs validate`: the machine as a whole, through each installed tool's `validate config
  --json` and `validate installed --json`, never their files.

An install, up, build or apply that acts on a definition calls the same validation in-process,
refuses on a fail and names `<tool> validate <kind> <name>` as its next: one set of rules, one
place.

### One output

- A list from table.sh: THING RULE STATUS DETAIL. THING is the record (`<org>/<name>`, a path
  for a file outside a source, a setting's name); RULE a stable id (`layer.depends`,
  `schema.required`, `trailer.block`); STATUS `ok`, `warn`, `fail`, `skip` (anfs tool check's
  words); `--json` adds `file`, `line`, `field`, `fix` (the command that puts it right), `tool`.
- On a terminal, the rows not ok (`--all`: every row), then `anfs_summary` (counts) and
  `anfs_next`. Under `--json`, every row.
- Exit 0 with no fail, 1 with one; `--strict` makes a warn a fail. dsm lint's exit 2 and
  `--warn-ok` go; ovm's `--strict` becomes the common flag; through the toolkit API 0, the rows
  say it (as agm check). `--grant read` on every subcommand.
- Never a write: ovm's `--fix` becomes a command of its own.
- The library: `lib/anfs/validate.sh` (`anfs_finding <thing> <rule> <status> <detail> [k=v...]`,
  the summary, the exit) and the group's declaration in cli.sh; `anfs tool validate` gains a
  `validate` row: the group is there, each kind it keeps has its subcommand.

### Who calls it

- `<tool> git check <hook>` (anfs-0iq1y's name, kept): pre-commit is core's, no tool code: for
  each installed tool whose kinds' files are staged, `<tool> validate <kind> <records> --staged`.
  ppm's `cli_git_check_pre_commit` and core's pre-commit manifests and bands go into `ppm
  validate package`; layering and ownership (repo-wide, core's) become `anfs validate source
  [dir]`. commit-msg stays dsm's own rule (the trailer block), in the same rows. The linked hook
  pieces go, as decided. Budget: a second (only `validate <kind>`, never config or installed).
- `vrm gate`: for each part's repo at the cut, `anfs validate source` and each tool's `validate
  <kind> --all --at <tag> --json`; the hooks path from `anfs validate installed --json`; its own
  rows (rsm's reconcile, perf) in the same shape, so `vrm gate -n --json` is one table.
- `anfs tool check` is a member, not only a caller: it validates the kind "tool" (a package's
  executables) against the anfs-tool standard. It becomes `anfs tool validate <pkg-or-dir>`. It
  keeps what the standard is: libraries, `cli_cmd`, settings, tests, completion, claims,
  stack-blind, calls, keeps, kinds (a list, a show and a validate each), commit, the help's levels
  and widths and time, an unknown command, `--json`, 80 columns, detail views, colour, `Error:`
  lines, exit codes and `next:` lines, run in a temp HOME. It asks ppm for the manifest, as
  anfs-y7xwg decided: `ppm validate package <dir> --json` (parses, version, description,
  `anfs.min`, `meta.kinds` shape, `meta.scripts`, layer, bands, onboard questions, sibling
  titles), shown as its own rows with `tool: ppm`; nothing of package.yml parsed in tool.sh.
- `wsm validate space` asks each section's tool for its section, through the sections contract
  (`section_<key>_validate`, beside `_default`, `_questions`, `_value`): dsm `stores:`, agm
  `agents:`, psm `skills:`, cxm `context:` (cxm declares its section), anfsd's `rules:` through
  `anfsd rules --json`.
- pmm asks iso, not its catalog: `iso validate <id>` (a release with a pinned sha256).

### What each command becomes

| Today | Becomes |
| --- | --- |
| `ppm validate` | `ppm validate package` (layer rules, plus the manifest: install's errors, the pre-commit shape, bands, tool check's rows) |
| `ppm check` | `ppm validate installed` |
| `pcm validate` | `pcm validate container` (static: compose.yml, `x-pcm`, container.yml, `.env.schema`'s shape); the `.env` load through varlock goes to `pcm validate installed` and up's preflight |
| `pmm validate`, `pmm image validate` | `pmm validate machine`, `pmm validate image`, `pmm validate network` (rows, not `echo`) |
| `wsm validate` | `wsm validate space`; `wsm validate installed` (ls's states) |
| `cxm validate` | `cxm validate context`, and its section's validator |
| `dsm lint` | `dsm validate` (the store: items, units, documents, the register, the glossaries) |
| `hrm lint`, `dvm lint` | `hrm validate`, `dvm validate` |
| `agm check` | `agm validate installed`; `agm list`'s STATUS from `agm validate agent` |
| `rsm check <file>` | `rsm validate output <file>` (a report's outputs are records); `rsm validate report` for the definition |
| `pim blueprint check` | `pim validate blueprint`; `pim validate target` |
| `anfs event validate` | `anfs validate events` (anfsd validate the engine) |
| `anfs bug check` | rows of `anfs validate installed` (`bug.*`) and `anfs validate config` |
| `anfs tool check` | `anfs tool validate` |
| `ovm validate --fix` | `ovm validate vault`; the minting a command of its own |
| `vsm status` | `vsm validate` (references, private vault, providers file, committed) and `vsm status` (accounts signed in, vaults stamped) |
| `cim verify`, `cim <layer> verify`, `cim media verify` | `cim test`, `cim <layer> test`, `cim media test`; `cim validate site` (the files: today's `invalid` found before plan); `cim validate installed` (setup's rows) |
| `pmm image test`, `anfs bus test-notify`, every `status`, `agm guard check`, `dsm verify` | unchanged |

### The gaps

New subcommands, beyond the renames: `validate config` in every tool (core); `stm validate stack`
and `installed`; `psm validate skill` (SKILL.md's front matter) and `installed`; `agm validate
agent`; `fleet validate node`; `vrm validate release`; `rsm validate report`; `pim validate
target`; `iso validate`; `anfs validate source` and `installed`; `pcm validate installed`.

## Plan

1. Core: `lib/anfs/validate.sh`, the group in cli.sh with `validate config`, `meta.kinds[].schema`,
   `--staged` in git.sh; ppm as the reference (`validate package`, `validate installed`); `anfs
   tool validate` on ppm's rows, with its `validate` row.
2. The hook runner calls `validate <kind> --staged`; ppm's and core's pre-commit pieces go.
3. One job a tool, each deleting its old command: pcm, pmm, wsm with the sections contract, dsm,
   agm, psm, stm, cxm, hrm, dvm, rsm, pim, iso, vrm; then the extensions (cim, ovm, vsm).
4. `vrm gate` and `anfs validate` on the family; the skills (anfs-tool, pcm-containers,
   pmm-images, dsm, anfs-bug-report) name the new commands.

Asked (answered below):

1. Q1: The words: `validate` for what is written and what was put here, `status` for a running
   thing now, `test` for exercising a live thing, `check` only for a verdict on an action about
   to happen (`git check <hook>`, `agm guard check`)? Recommended: yes, one verb for validation,
   not two.
2. Q2: The family from core's cli.sh: `validate <kind>` per kind in `meta.kinds` (the first the
   default), `validate config` in every tool, `validate installed` where a tool puts things here,
   and `anfs validate` over every installed tool's config and installed? Recommended: yes.
3. Q3: One output: THING RULE STATUS DETAIL, STATUS ok/warn/fail/skip, `--json` with file, line,
   field, fix; not-ok rows on a terminal, summary and `next:`; exit 0/1, `--strict` for warnings;
   dsm's exit 2 and `--warn-ok` go; validate never writes? Recommended: yes.
4. Q4: `validate <kind>` is static (no network, secrets or running service), so pcm's `.env` load
   through varlock moves to `pcm validate installed` and up's preflight? Recommended: yes.
5. Q5: `anfs tool check` is a member of the family: renamed `anfs tool validate <pkg-or-dir>`,
   keeping the tool standard's rows (help, `--json`, exit codes, `next:`, settings, ownership,
   kinds, run in a temp HOME) and taking the manifest's rows from `ppm validate package <dir>
   --json`; and `git check <hook>` keeps its name (the git group as decided, a verdict on a
   commit) but holds no rules of its own beyond the message's: pre-commit is core's call of each
   tool's `validate <kind> --staged`, in the family's rows? Recommended: yes to both; the other
   way is `git validate <hook>`, which reads as a check of git rather than of the commit.
6. Q6: `dsm lint` becomes `dsm validate`, and `dsm verify` keeps its name (it records the
   person's review, not a check)? Recommended: yes.
7. Q7: `wsm validate space` asks each section's tool through the sections contract
   (`section_<key>_validate`), cxm declares `context:` as its section, and wsm's own schema
   reader goes for core's `schema.sh`? Recommended: yes.
8. Q8: The release gate composes the family (`anfs validate source`, each tool's `validate <kind>
   --at <tag>`, `anfs validate installed` for the hooks path) and keeps only its reconcile and
   perf rows? Recommended: yes.
9. Q9: cim's `verify` family becomes `test` (`cim test`, `cim <layer> test`, `cim media test`),
   and cim gains `validate site` for its files? Recommended: yes.
10. Q10: `vsm status` splits: `vsm validate` for the references, the private vault, the
    providers file and what is committed; `status` for accounts and vaults now? Recommended: yes.
11. Q11: The plan's order: core's library, ppm and `anfs tool validate` first in one release, then
    the hook runner, then one job a tool deleting its old command, no aliases? Recommended: yes.

**Decided:** (the person, 2026-12-25) questions 1 to 5 as recommended: `validate` the one verb for validation (`status` a running thing now, `test` exercising a live thing, `check` only a verdict on an action about to happen); the family from core's cli.sh (`validate <kind>`, `validate config`, `validate installed`, `anfs validate`); one output (THING RULE STATUS DETAIL, `--json`, exit 0/1, `--strict`, never writes); `validate <kind>` static; `anfs tool check` becomes `anfs tool validate`, the manifest's rows from `ppm validate package <dir> --json`, and `git check <hook>` keeps its name, calling each tool's `validate <kind> --staged`. Questions 6 to 11 are open.

**Decided:** (the person, 2026-12-25) questions 6 to 11 as recommended: `dsm lint` becomes `dsm validate` (`dsm verify` stays); `wsm validate space` asks each section's tool; the release gate composes the family and keeps only its reconcile and perf rows; cim's `verify` becomes `test`, plus `cim validate site`; `vsm status` splits into `vsm validate` and `status`; the order of the plan as written, no aliases.

## Log

### 2026-12-24

- Step 3 landed (not pushed): kernel 98c65977..62c7dcc1, extensions 1375122..866e8ef, anfs/anfs aa1921b 666f8ef, runtime 02a5a20, docs 003746d d64c59e; one commit a tool, each old command deleted, no alias. dsm lint is dsm validate (store the default; item, unit at pre-commit; an info an ok row; exit 0/1, --strict); hrm validate person|seat, dvm validate device, rsm validate report|output (check gone), cxm validate context, agm validate installed|agent (check gone; replaced now exits 0 unless --strict), pcm validate container|installed (a compose.yml that does not parse now fails), pmm validate machine|image|network, anfs validate events|source|installed (event validate gone), vrm gate composes the family at the cut (anfs validate source on a worktree of the tag, each tool's validate <noun> --at, the hooks from anfs validate installed; its reconcile and perf rows; _vr_hooks gone), cim test (verify gone) and cim validate site, vsm validate secret|installed (status keeps accounts and vaults), ovm validate vault and ovm mint (--fix gone), pim validate blueprint. Core fix: anfs_git_tree read a record kind's rules by IFS (an empty field shifted), so no record kind was validated at --staged until 98c65977. ppm: no version yet is ok (vrm freeze sets it, anfs-0iq1y), else pre-commit and the gate refused a new package. settings.bats passes (anfs.env: 14 internal names declared, ANFS_SKILLS_CLI_VERSION gone). Left: wsm (validate space, the sections contract, cxm's section validator) after anfs-98gdy; cim validate installed; the generated SDKs (anfs-ts6zw); iso validate, stm/psm/fleet/vrm validate gaps; vrm.bats and rsm's tests now pass (helpers speak dsm's wsm_repo), registry.bats 41-43, events.bats 4/17, dvm.bats 11 fail as on main; pcm's and pmm's suites updated, not run (off).
- Step 2 landed (kernel e2a50ca1..59725a49, not pushed): `<tool> git check pre-commit` is core's (validate.sh's anfs_validate_hook): each kind the tool keeps as validate --staged, in-process, the rows not ok on stderr with the counts and next:, a fail refusing; the runner calls every installed tool whose kinds' files the index changes (git.sh's anfs_git_validators, one awk over the register's rules) besides meta.git.checks; ppm's own pre-commit hook and its git: {checks} gone (validate package gains a YAML map, categories a list, no package.yml for one deleted alone); dsm's commit-msg in rows (trailer.block fail, trailer.none warn); validate <kind> --at REV (anfs_git_tree, git archive) for the gate; core's pre-commit piece keeps bands, layering and ownership and says so. Probe commits in a worktree: a categories: string refused (ppm git check pre-commit, 1 fail), a split Dsm-Item: refused (dsm git check commit-msg, next: git commit -e -F). Also kernel 9271aa37: anfs.env declares its 11 internal ANFS_ names, ANFS_SKILLS_CLI_VERSION gone: settings.bats passes.
- Step 1 landed (kernel 25adac3c..5566cef6, extensions 81acd35, anfs/anfs 7a860eb; not pushed): core's validate group from cli_standard (validate <noun> per kind, the first the default with its arguments; validate config, core's rules; validate installed; anfs validate over every installed tool's config and installed; THING RULE STATUS DETAIL, --json with file/line/field/fix/tool, exit 0/1, --strict, --staged through git.sh's anfs_git_staged); ppm validate package (manifest and layer) and ppm validate installed (was ppm check, gone); anfs tool validate (was anfs tool check, gone), its new validate row. Over 87 packages: 371 s against check's 390 s; no new fail (the description rule fails only a package that ships a command). Left: the generated SDKs' ppm.check and anfs tool methods (sdk's bin/generate), the document store's COMMANDS.md row and units' prose, rpc-declared.bats's anfs bug grants (anfs bug's deletion).
