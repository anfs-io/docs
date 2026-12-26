---
type: unit
id: ovm
objective: "Vaults are a tool's business, not the toolkit's — pvm leaves core as `ovm`, the Obsidian Vault Manager in stack's `obsidian` package, and nothing in anfs knows what a vault is"
state: active
v1_status: "01 merged; 03, 04a, 04b, 02 written (order 03 → 04a → 04b → 02); decisions taken 2026-10-21 and 2026-10-22"
---

pvm (Personal Vault Manager) came into core from the user source on 2026-10-16 (core 450241b) and
was made a resource kind on the way: `anfs vault`, `vaults:` in a stack manifest, a place in the
toolkit API's allowlist and two panels in anfs-ui. None of that does anything a vault needs. pvm
never read a source: it finds vaults by their marker file and keeps its own registry, and
`anfs install` of a stack with `vaults:` only says "pvm does not install vaults from sources yet".
No source on this machine has a `vaults/` directory, and no stack names one.

This unit moves the tool to where a tool for one kind of documents belongs, the `stack` source,
next to the Obsidian editor config it serves, and takes every vault-as-resource tie out of core.

Decided with the person, 2026-10-21: the name (`ovm`), the place (`stack/obsidian`), vaults are
not resources, and ovm stays a compliant anfs tool.

(Vocabulary of 2026-12-22, [anfs-l2q6l](../items/anfs-l2q6l-catalog-vocabulary-g-definitions-become.md):
one item of the catalog is a *resource*, of a *kind*; from 2026-12-17 to 2026-12-22 it was a *definition*.) Vaults are still
no kind.

Depends on: nothing. Runs beside `linker` (see "linker" below).

## What pvm is today

`core/packages/pvm`: one script (`home/.local/bin/pvm`, 1193 lines), a zsh completion file, an
`install.sh` that registers a wsm listener, and three bats files (52 tests). It depends on
`wsm` and yq.

- **A vault** is any directory with a `pvm.yml` at its root (`id`, `name`, `links`, `profile`).
  The marker is the source of truth; `$XDG_STATE_HOME/pvm/vaults` is a registry that `pvm scan`
  rebuilds (a vault found at a new path is the same vault, moved), and a vault you stand in is
  registered as a side effect.
- **Commands**: `init`, `new`, `list`, `scan`, `remove`, `prune`, `path`, `docs`, `show`,
  `validate`, and the `link` group (`add`, `remove`, `list`, `apply`, `validate`).
- **Links into wsm levels**: `pvm.yml`'s `links:` map a vault directory to a level
  (`source`, `source/ws`, `source/ws/space`). pvm reads `wsm ls --json` for the level's
  directory and puts an absolute symlink there, recorded in `$XDG_STATE_HOME/pvm/links`. wsm
  emits `install`/`remove` per level (`lib/anfs/callbacks.sh`) and pvm's `link apply --event`
  answers; wsm knows nothing about pvm.
- **Documents** have frontmatter with a stable 10-character `id`; `docs`, `show`, `path ID`
  find them, `validate` checks them against the vault's `profile`.
- It is already a `cli.sh` tool: `table.sh` lists (rule 5, not of a source's resources),
  `--json`, `-y`, `-i`, `complete_<kind>`, exit codes as wsm's.

## Where vaults are a resource today (all of it goes)

| Where | What |
| --- | --- |
| core `packages/anfs/home/.local/bin/anfs` | `_anfs_tool vault pvm` (`anfs vault`, alias `anfs pvm`, described as "Secrets"); header comment; `install`'s help ("vaults"); the rpc allowlist, its error and `_rpc_version` add `pvm` to `ANFS_TOOLS` |
| core `packages/anfs/home/.config/sh/anfs.sh` | `vault\|pvm` in the `anfs` shell function |
| core `packages/anfs/home/.local/lib/anfs/stacks.sh` | `vaults` in `STACK_KINDS`, `stack_tool`, the manifest's keys, the "not installed" note in the plan |
| core `containers/ui/lib/anfs/kinds.rb` | the `vaults` and `links` panels |
| core tests | `registry.bats` (`anfs vault`, "vault, pvm" in help), `stacks.bats` (`vaults:` in a manifest, two notes), `bash.bats` (pvm in the entry-point list), `system.bats` (no pvm in `system`), ui's `kinds_spec.rb`, `rpc_spec.rb` |
| core `AGENTS.md` | the stack manifest and its keys, `system`'s "not pmm, qemu or pvm", the vaults bullet, the rpc allowlist, the repository layout, the `anfs <resource>` table and "the six", the callbacks, readers, rule-5, verbs and completion examples |
| core `stacks/system/stack.yml` | the comment "Not pmm, pmm-network, qemu or pvm" |
| anfs-dev `packages/dev/tests/roundtrip`, `roundtrip-macos` | "no pmm, qemu or pvm by default" |
| docs | `units/stacks.md` (`vaults/` pvm, the kinds), `BACKLOG.md` ("pvm is a core tool now"), `ROADMAP-apps.md` (vaults as a primitive; "after pvm leaves core") |

Not resource ties, but readers of pvm that move with it: `user/pjm` depends on `pvm` and runs
`pvm items` (a command pvm does not have), and the live install on this Mac still has `user/pvm`
installed, its `~/.local/bin/pvm` dangling and its wsm listener registered as `user/pvm`.

## Decisions

- **The package is `stack/obsidian`**, which today holds the nvim plugin config and the `ob`
  alias. It gains `ovm`, its completion, the listener and the tests, and `depends: [wsm]`. No
  new package: one package for Obsidian, the editor config and the vault manager.
- **The behaviour is pvm's, renamed.** Commands, options, exit codes, list keys and the
  registry format are unchanged. Plain-markdown vaults still work; "Obsidian" is the name, not a
  restriction. Obsidian-specific commands are later plans.
- **The marker is `ovm.yml`; the state is `$XDG_STATE_HOME/anfs/tools/ovm`; variables are `OVM_*`.** No
  fallback to `pvm.yml` (alpha: no backward compatibility), and no migration code: the
  person's one vault is moved by hand after merge (`mv ~/.local/state/pvm ~/.local/state/anfs/tools/ovm`, `pvm.yml` renamed
  to `ovm.yml` in apex). Ids are kept, so links and document ids are the same.
- **Vaults are found as today**: the marker, the registry, `ovm scan [dir...]`, the vault you
  stand in. Nothing reads a source. No `vaults/` directory, no `vaults:` key, no source
  resolution.
- **Not an `anfs <resource>`, and not on the toolkit API.** `anfs vault`/`anfs pvm` go; ovm is
  a tool on PATH like `ventoy` or `opm`, with stack's "Tools shipped by packages" contract
  (`lib/anfs/{bash,paths,log,cli,table}.sh`, `zcomp ovm`). anfs-ui loses its two panels, so
  nothing needs ovm through `anfs rpc`; the special case for `pvm` there goes and `run[0]` is
  `anfs` or `ANFS_TOOLS`. No `anfs-ovm` executable through the package seam (decided 2026-10-21).
- **Links stay links into wsm levels**, by `wsm ls --json` and the wsm listener, registered by
  `stack/obsidian`'s `install.sh`. A level is still a wsm thing; ovm is a reader of it.
- **No shims.** `pvm` is not kept as an alias; `user/pjm` is changed to `ovm` in the same job.

## linker

`../items/anfs-r88t-link-library.md` (job `linker-01`) replaces stow in ppm and wsm with
`lib/anfs/link.sh`. It touches pvm only in prose: its section 3 says "pvm's links into wsm levels
(`pvm link`, `_link_make`) are not in any tracker and are left alone by remove, as today". That
stays true of ovm's links, which are absolute symlinks into a vault outside the sources: wsm's new
plan pass sees one only if a level ships a file of the same name (a `conflict`, as wsm's own walk
says today), and `anfs_link_owner` (plan 03) will call it the user's.

- No code is shared: ovm keeps its own `ln -s` (absolute, because a vault can be on iCloud and
  the level anywhere). Using `anfs_link_one` is a later choice, after linker 01 merges.
- Both jobs edit core's `AGENTS.md` and `packages/anfs/tests/bash.bats` (linker adds `link.sh`
  to the parse list; this one drops `pvm` from the entry-point list). Different lines; whichever
  merges second rebases. Neither plan's text needs the other.
- linker 01's plan keeps saying pvm; its log or the person updates the word after both merge.

## Plans

In this order: 03 → 04a → 04b → 02 (decided 2026-10-22).

| # | Plan | What |
| --- | --- | --- |
| 01 | `01-pvm-to-ovm` | Merged 2026-10-21. `ovm` in `stack/obsidian`, pvm's tests with it; every vault-as-resource tie out of core, anfs-ui and the docs; `user/pjm` on ovm |
| 03 | `03-vaults-home` | `~/vaults` (`OVM_VAULTS_HOME`) is the list of vaults; a vault elsewhere is a `links:` entry in the person's repo; registry, `scan`, `remove`, `prune` go |
| 04a | `04a-vault-spaces` | `ovm.yml` → `vault.yml` (`spaces_path`, `exclude`, the vocabulary); vault spaces; `~/.config/anfs/tools/ovm/links.yml` (+ `links.local.yml`); `ovm space list\|add\|remove\|link\|unlink` (and `apply` for wsm's events) replaces `ovm link`; `docs`' space is the vault space; `validate` reads the vocabulary |
| 04b | `04b-workflow-init` | `ovm init` places pinned Templater, Shell commands and Meta Bind (cached, sha256-checked), copies our settings and templates when missing; `init --update`; the per-device clicks said plainly |
| 02 | `02-tasks` | `ovm tasks`: open `- [ ]` lines of a vault, a vault space, a wsm space (through `links.yml`) or a dir, in pjm's ten-key contract; `user/pjm`'s source line |

04 is two plans because 04a rewrites how ovm reads a vault and its links (and `links.bats`), and
04b is a downloader, pins and shipped files: each is a session, they share only `cmd_init`'s
template, and 04b's tests need 04a's `vault.yml`.

Later (not written): open a document by id in the app, a `skills/` entry so an agent finds
documents by id.

## Decided with the person (2026-10-22)

1. **`ovm.yml` → `vault.yml`**, the marker named for the kind, as `space.yml` is. No migration
   code; the person renames apex's by hand (plan 04a).
2. **`ovm new <name>`** creates `$OVM_VAULTS_HOME/<name>` (03) and runs `ovm init`.
3. **`ovm init` makes a vault workflow ready**: pinned Templater, Shell commands and Meta Bind
   (not Buttons), placed as files, downloads cached in `$OVM_CACHE_HOME`; their settings and our
   templates shipped in `stack/obsidian` and copied when missing, never overwritten (`files:`
   semantics: the vault is the person's content). `init --update` refreshes the plugins' code to
   the pins and touches nothing the person edits. Shell commands ships with our command only, and
   ovm says plainly that it makes notes able to run commands (a synced vault becomes executable).
   Restricted mode cannot be turned off by a file (checked, below), so init tells the person to
   open the vault and turn community plugins on once (plan 04b).
4. **Vault spaces**: a folder directly under `spaces_path` (in `vault.yml`, default `spaces`),
   named freely. Vault spaces and wsm spaces are many-to-many. *Revised the same day:* the links
   are **not** in `vault.yml`, and wsm knows nothing about vaults: ovm is the only bridge. They
   are the person's declaration in `~/.config/anfs/tools/ovm/links.yml` (CONFIG; their repo's obsidian layer
   can ship it; `links.local.yml` beside it for one machine):

   ```yaml
   - vault: apex
     space: product              # a folder under the vault's spaces_path
     to: [anfs-dev, lgat/tech]   # wsm space ids
   ```

   `ovm space list|add|remove` work on a vault's folders (`list` shows each one's links from
   `links.yml`); `ovm space link|unlink <vault>/<space> <wsm-space>` edit `links.yml` and make or
   remove the link (relative, `lib/anfs/link.sh`). `remove` unlinks and leaves the folder (notes
   are the person's). ovm keeps listening to wsm's events to relink (`ovm space apply --event`).
   `ovm space` replaces the `ovm link` group. Every vault is in `~/vaults` (a directory, or a link
   such as the iCloud one).
5. **The validation vocabulary is ovm's**, in `vault.yml` (vault-wide and per vault space under
   `spaces:`): tags, frontmatter field types, document kinds; `ovm validate vault` reads it. pjm's
   judgement (lanes, thresholds, questions, `#go`, projects by space) stays in pjm's own config.
   No `space.yml` in vault folders and no `judge.yml` dropped into vaults (a tool writing config
   into content). pjm reads ovm's output.
6. **An item is an open `- [ ]` task line**, plugin-independent. Plan 02 becomes `ovm tasks`
   (`02-items` → `02-tasks`), in pjm's field contract (vault_id, vault, file, line, doc, space,
   section, parent, tags, text); `exclude:` globs in `vault.yml` skipped by `tasks` and `docs`
   (`.obsidian/`, `.trash/` always); fenced code skipped; section the nearest heading; parent the
   enclosing task; tags the `#tags`. **`space` is the vault space, `<vault>/<space>`** (decided in
   plan 02, as asked: one value per task, the same on every machine; a wsm space is neither unique
   to a task nor machine-independent). pjm's source line becomes `ovm tasks ...` (plan 02 changes
   the user repo's shipped `config.yml`).

## Obsidian, checked 2026-10-22

What plan 04b relies on, with where it was verified (the app's 1.14.4 bundle and each plugin's
source at its release tag; nothing was tried in a running Obsidian).

- **Plugins as files**: `<vault>/.obsidian/plugins/<id>/{main.js,manifest.json,styles.css}`,
  enabled by listing `<id>` in `.obsidian/community-plugins.json` (a JSON array), settings in
  `<plugin dir>/data.json`, which Obsidian reloads when it changes on disk. Sources: the sample
  plugin's "Manually installing the plugin"
  (https://github.com/obsidianmd/obsidian-sample-plugin); the app code
  (https://github.com/obsidianmd/obsidian-releases/releases/tag/v1.14.4). Obsidian's help does not
  document manual installation.
- **Restricted mode is not a file.** The app reads `localStorage["enable-plugin-<appId>"] ==
  "true"`; "Turn on community plugins" writes it. A vault with plugins and no key shows the trust
  dialog. One click per device and vault; nothing in `.obsidian/` changes it. The string
  `community-plugin-directory` (which apex's `bin/apex` writes into `app.json` to skip the prompt)
  is not in the 1.14.4 bundle: it does nothing. Sources: the 1.14.4 bundle; staff reply "stored
  outside of that folder" (https://forum.obsidian.md/t/failure-to-write-config-in-app-json-no-community-plugins/112922);
  https://forum.obsidian.md/t/unable-to-exit-restricted-mode-on-macos-26-obsidian-1-12-7/115741.
  Not verified: that `appId` is the vault id of `obsidian.json`, and which version moved it.
- **Ids and releases**: Templater `templater-obsidian` (SilentVoid13/Templater, 2.26.0 of
  2026-10-11, minAppVersion 1.13.0); Shell commands `obsidian-shellcommands`
  (Taitava/obsidian-shellcommands, 0.23.0 of 2024-11-09, 1.4.0, desktop only); Meta Bind
  `obsidian-meta-bind-plugin` (mProjectsCode/obsidian-meta-bind-plugin, 1.5.1 of 2026-06-16,
  1.13.1). Each release has `main.js`, `manifest.json`, `styles.css` as separate assets. Source: the
  GitHub API, each `manifest.json`, `obsidian-releases/community-plugins.json`.
- **Templater**: the templates folder is `templates_folder` in `data.json`; new-note templates
  are `trigger_on_file_creation_mode` (`none`, `folder`, `regex`) with `folder_templates:
  [{folder, template}]` or `file_templates: [{regex, template}]`, `"data_version": 2`. Since
  2.24.0 the switch "Trigger Templater on new file creation" (and startup templates, system
  commands) is per device in localStorage (`templater-local-settings`, default off): a second
  click per device, which no file can make. Source:
  https://github.com/SilentVoid13/Templater/tree/2.26.0/src/settings.
- **Shell commands**: a minimal `data.json` is accepted and filled in; `settings_version` newer
  than the plugin disables it; a command is Obsidian command `obsidian-shellcommands:shell-command-<id>`.
  Source: https://github.com/Taitava/obsidian-shellcommands/tree/0.23.0/src.
- **Meta Bind**: works with no `data.json`; `excludedFolders` defaults to `["templates"]`; a
  button action `{type: command, command: <id>}` runs any Obsidian command, Shell commands' too.
  Source: https://github.com/mProjectsCode/obsidian-meta-bind-plugin/tree/1.5.1/packages/core/src.

## Decided with the person (2026-10-21)

1. **No `anfs ovm`.** ovm is a tool on PATH like ventoy; vaults are not anfs's.
2. **Not on the toolkit API.** If a later app needs vaults, `anfs rpc` gets a rule for tools that
   are not core's then; noted against `toolkit-api`, not this unit.
3. **No migration code**: the person's one vault is moved by hand (decided 2026-10-21; this
   reverses the first answer, an automatic migration from `post_install`).
4. **pvm was never a secrets vault.** The "Secrets" description goes with `anfs vault`, and
   `ROADMAP-apps.md`'s two credential lines that wait on pvm (41, 102) are removed; credentials
   are `op`/`fnox`'s.
5. **pjm stays its own tool** in the user source, on ovm by name only.

## Open questions

- `links.local.yml` adds links; can it take one away from a shipped `links.yml`? (04a: no.)
- `init` on a plain-markdown vault: 04b gives `--no-plugins`; should the default be the other way
  round for a vault that has no `.obsidian/`?
- apex's own Shell commands `data.json` is kept as it is, so ovm's command is not in it: add it by
  hand, or should `init` add commands by id to an existing file (an edit of the person's file)?
- A key beyond pjm's ten in `ovm tasks` (the wsm space a task was reached through, the task's
  checked state for done-tracking) is a contract change with pjm; none is added now.
- `ROADMAP.md` still names `ovm/02-items` and has no 04a/04b lines; the person updates it.

## Completion Criteria

- `grep -rn 'pvm\|vault' packages stacks containers/ui install.sh` in core finds only onboard's
  1Password vault (`lib/anfs/onboard.sh`, `lib/ppm/onboard.sh`) and wsm's tests' `opm.yml`
  fixture; `anfs vault` is an unknown command (64), `anfs help` lists five tools, and a
  `stack.yml` with `vaults:` is 64.
- `ovm` from `stack/obsidian` passes pvm's 52 tests renamed, plus `install.bats`'s; its lists,
  `--json`, `-i`, help and completion work as stack's other tools'.
- anfs-ui has no Vaults or Vault links panel and its suite passes.
- On this Mac, after the person installs `stack/obsidian`, removes `user/pvm` and moves apex by
  hand (`mv ~/.local/state/pvm ~/.local/state/anfs/tools/ovm`, `pvm.yml` → `ovm.yml`, `ovm scan`): `ovm list`
  shows `apex`, `ovm link list` shows its link into `anfs/` as `ok`, and `anfs callbacks wsm`
  lists `stack/obsidian` and nothing stale.

## Decided 2026-10-22 (overnight authority; the coordinator's recommendations, accepted by the person)

- `links.local.yml` only adds links; it never removes one the shipped `links.yml` declares.
- `ovm init` installs the plugins by default (`--no-plugins` skips them).
- `ovm init` never edits an existing Shell commands `data.json`; it prints how to add ovm's command.
- `ovm tasks` has exactly pjm's ten fields.
- `#go` is validated like any tag: the person lists `go` in `tags:`.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-w2yw](../items/anfs-w2yw-pvm-left-core-as-stack-s.md) idea, draft: pvm left core as stack's `ovm` (`units/ovm.md`).
- [anfs-ck9e](../items/anfs-ck9e-apex.md) idea, draft: apex
- [anfs-5hi9](../items/anfs-5hi9-review-pjm-what-it-is-where-it-lives.md) task, draft: Review pjm: what it is, where it lives (rjayroach's source), keep, move or remove
- [anfs-fblv4](../items/anfs-fblv4-ovm-moves-to-rjayroach-s-source-a-person.md) plan, draft: ovm moves to rjayroach's source; a person's links into a space become wsm's, outside space.yml
- [anfs-b619](../items/anfs-b619-pvm-to-ovm.md) plan, done: pvm leaves core as `ovm`, in `stack/obsidian`; vaults stop being a resource
- [anfs-0o0q](../items/anfs-0o0q-vaults-home.md) plan, done: `~/vaults` is where vaults are; no registry, no scan
- [anfs-v5b1](../items/anfs-v5b1-tasks.md) plan, done: `ovm tasks`: the open tasks of a vault, the source `pjm` pulls from
- [anfs-r0hj](../items/anfs-r0hj-vault-spaces.md) plan, done: `vault.yml`, vault spaces, `links.yml`: `ovm space` replaces `ovm link`
- [anfs-2ekh](../items/anfs-2ekh-workflow-init.md) plan, done: `ovm init` makes a vault workflow ready: pinned plugins, their settings, our templates
<!-- /dsm:items -->
