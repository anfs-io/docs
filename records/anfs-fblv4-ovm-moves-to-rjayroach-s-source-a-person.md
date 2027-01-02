---
type: item
id: anfs-fblv4
title: "ovm moves to rjayroach's source; a person's links into a space become wsm's, outside space.yml"
kind: plan
state: draft
unit_id: ebotqd2g6g
needs: person
tags: [opening-night]
name: postcard
created_at: "2026-12-25T16:48:08+08:00"
generated: {by: claude-code, at: "2026-12-25T16:47:43+08:00"}
---

# ovm moves to rjayroach's source; a person's links into a space become wsm's, outside space.yml

## Why

The person (2026-12-25): ovm is their own thing and does not belong in anfs's extensions; it
belongs in their source (rjayroach's, `~/.local/share/anfs/sources/rjayroach/anfs`) as an
obsidian package there. What they want from it: a folder of their iCloud Obsidian directory shown
inside a given space, with nothing in `space.yml`, which is shared and stays portable (one
person's machine paths do not belong in it). How was left open. This item is the evaluation and
the recommendation; nothing is changed yet.

## What ovm does today (extensions `packages/obsidian`, 0.10.1)

One package: `ovm` (`home/.local/bin/ovm`, 2596 lines of bash on core's libraries), the
obsidian.nvim config (`~/.config/nvim/lua/plugins/obsidian.lua` and `obsidian/default.lua`),
`obsidian.sh` (macOS: the `ob` alias, `OBSIDIAN_DATA_HOME` set to
`~/Library/Mobile Documents/iCloud~md~obsidian/Documents`, `cdi`; `oconf`), `ovm.sh` (completion,
the `ovm cd` function), `~/.local/lib/ovm` (one link: `plugins.yml`, the pins of Templater, Shell
commands and Meta Bind with their sha256s; `vault/`, the skeleton `init` copies). Eight bats files,
104 tests. `depends: [wsm]`. Its commands:

| Area | Commands | What they touch |
| --- | --- | --- |
| Vaults | `list`, `path`, `cd`, `new`, `init` | a vault is an entry of `$XDG_DATA_HOME/ovm/vaults` (`OVM_VAULTS_HOME`; `~/vaults` while it is still there, the old default) with a `vault.yml`; a vault elsewhere (iCloud) is a link there, made by a `links:` entry of the person's layer of the package (`platforms: [macos]`). `init` writes `vault.yml` into the vault |
| Plugins | `sync`, `update` (and `init`) | download the pinned plugins into `$XDG_CACHE_HOME/ovm/plugins`, check them, place them in the vault's `.obsidian/plugins/` and `community-plugins.json`; the settings and templates copied into a fresh vault |
| Documents | `docs`, `show`, `tasks`, `validate vault`, `mint` | read the vault's markdown by frontmatter id; `tasks --json` is the ten-key contract `rjayroach/pjm` reads; `mint` writes ids into notes |
| Links into spaces | `space list\|add\|link\|unlink\|remove\|apply` | `~/.config/ovm/links.yml` (+ `links.local.yml` for one machine): `{vault, space, to: [wsm spaces], as}`; a relative link `<space's directory>/<as>` -> `<vault>/<spaces_path>/<space>` (`lib/anfs/link.sh`), the space's directory from `wsm ls --json`; what it made recorded in `$XDG_STATE_HOME/ovm/links`, with a lock beside it |

How it hears of spaces: `install.sh` registers `ovm space apply --callback` as a wsm listener
(`anfs_callback_register`; `anfs callback list wsm` shows `anfs/obsidian ok`); wsm runs it with
`space.installed <id>...` (ovm makes that space's declared links) and `space.removed <id>...`
(ovm takes the links its record says it made there). wsm knows nothing of ovm and, by its README
and core's AGENTS.md, never lists, changes or removes other tools' links in a space.

What it reads from `space.yml`: nothing. No `space.yml` in any source names ovm, obsidian or a
vault (`rg -L` from the space root); the mapping is already the person's CONFIG, keyed by the
space's path as `wsm ls` has it. So the portability the person wants is already kept: what is
wrong is where the tool lives and how much machinery the mapping takes (four hops: iCloud folder ->
a link in the vaults home -> a vault with `vault.yml` and `spaces_path` -> a `links.yml` entry ->
a link in the space).

A machine without iCloud or the vault: the vaults-home link is `missing src` in `ppm show`, the
vault `unreachable` in `ovm list` (also one that does not answer in `OVM_PROBE_SECONDS`, for a hung
iCloud), its links `no vault` in `ovm space list`, skipped by `apply`; wsm's install never fails.

On this Mac today: `anfs/obsidian` installed, no vaults home, no `links.yml`, no record: ovm links
nothing. `rjayroach/pjm` (not installed) depends on obsidian and its shipped config still runs
`ovm items --json --space user/dev`, which no ovm has (`tasks`, and `user/dev` is gone).
`anfs callback list wsm` also has `anfs/pvm` `stale` (`pvm link apply --event`): pvm's
registration, left since pvm became ovm (anfs-b619).

## Compliance with today's rules

- `anfs tool validate obsidian -a`: one fail, `grammar` (no verb last: `sync`, `docs`, `tasks`
  and 2 more; `new` is a short form of `create`; the noun `space` is no kind of the package;
  `--alias` on `list`, `space list`, `space remove`; `init` takes `-n` but is not `--changes`), one
  warn (the description unquoted); `kinds` skip (it declares none: vaults, documents, tasks and
  its links are all things it lists). The rest ok.
- The grammar (anfs-gptfs): not done; its 8 renames are listed there (`new` -> `create`, `sync` ->
  `apply`, `update` -> `upgrade`, `docs` -> `doc list`, `tasks` -> `task list`, `show` -> `doc
  show`, `space add` -> `space create`, `validate vault`). No `CLI_NOUN`.
- The plan shape: `space link|unlink|apply -n` print plan lines of their own, not THING CHANGE
  STATUS DETAIL rows (`anfs_change`, gptfs Q11); validate's `dry-run` row passes them.
- Reversible (core AGENTS.md "Every change to the machine is shown and reversible"): not kept.
  `ppm remove obsidian` leaves the links in the spaces, `links.yml` and the record, and says so;
  there is no `ovm implode`. The links are shown only by `ovm space list`: not by `wsm show`, `ppm
  show` or `anfs status`.
- Home outside XDG: its own files are XDG (config, data, cache, state); the `~/vaults` fallback
  is a compatibility shim (nothing is in production). The links are in the spaces home (wsm's
  tree), refused inside a git repository. `init`, `sync`, `update` and `mint` write into the
  vault, which is the person's content, by explicit commands: acceptable as content, not settings.
- Layering: core names ovm in prose and one test (`kernel/tests/layering.sh` `STACK_TOOLS`;
  AGENTS.md's callback example, "stack's ovm" in several rules; `docs/reference/README.md`'s
  `obsidian` row with a stale `anfs-io/stack` URL); `anfs/tests/roundtrip*` check "no ovm by
  default"; extensions' AGENTS.md lists ovm's `--json` keys. The word "stack" there is stale too.
- Small: `obsidian.lua`'s win32 branch calls `vm.fn.has` (a typo for `vim`); it uses
  `epwalsh/obsidian.nvim`, which a community fork (`obsidian-nvim/obsidian.nvim`) is said to have
  replaced: not checked here (no network auth).

## A person's values on a shared space: what exists

- Each tool's `<tool>.env` with `<tool>.local.env` beside it for one machine (`ovm.env`,
  `wsm.env`), and wsm's settings cascade (`on_enter`: wsm's default, the machine's default, the
  spaces, the machine's override; `wsm show`'s settings with their layer, layers.sh).
- A package of the person's source shipping a tool's config (rjayroach's `vsm` ships
  `accounts.yml`), a machine's file beside it (`links.local.yml`, pcm's
  `containers/<name>/local.env`).
- Not there: a per-person or per-machine layer over one space's own declarations. `space.yml`'s
  `links:` was removed (anfs-mtsyn); `~/.config/wsm/` holds `wsm.env` only. anfs-xjqse (cascade,
  draft) is about sources at the space and the machine; this would be its first concrete case.

## Recommendation

1. Where it lives. The whole package moves to rjayroach's source as `rjayroach/obsidian`
   (`ppm move anfs/obsidian rjayroach`, which keeps its history): ovm, the nvim config, the shell
   files, the pins and skeleton, the tests. Nothing stays in extensions: the parts that could be
   generic (an editor plugin's config, an alias) are the person's working setup, and a stub
   package of them is the dumping ground the tool rules warn of. reference-nvim's README line goes.
2. The mapping is wsm's, and generic. A link from any folder on the machine into a space is
   not about Obsidian: a Dropbox folder, a mounted share or a scratch directory wants the same.
   wsm already makes, shows and removes a space's links; ovm rebuilds that from outside (a
   listener, its own record and lock, a status vocabulary) and still cannot be undone. So wsm gains
   a person's links:
   - Declared in wsm's config, never in `space.yml`: `~/.config/wsm/links.d/<name>.yml`, each a
     package's (rjayroach/obsidian ships `links.d/obsidian.yml`, so every machine of the person
     has it), and `~/.config/wsm/links.local.yml` for one machine. An entry: `{space: anfs, src:
     "~/Library/Mobile Documents/iCloud~md~obsidian/Documents/apex/spaces/anfs", as: notes,
     platforms: [macos]}`. Merged through layers.sh, each entry with its layer (`person`,
     `machine`).
   - Applied with the space's own links: `wsm install`, entering (`on_enter`), `wsm space move`;
     `wsm ls` says `incomplete` while one is missing. Removed with the space (`wsm remove`,
     `wsm implode`). What wsm made is recorded in `$WSM_STATE_HOME` (a link's target is arbitrary,
     so it cannot be read off the disk), and a link no file declares any more is taken by the
     next apply.
   - Shown: `wsm show <space>`'s Links (the layer and the status beside the `source:` links),
     `wsm link list`, `-n` plans as THING CHANGE STATUS DETAIL rows.
   - Undone: `wsm link remove`; `ppm remove rjayroach/obsidian` takes its drop-in, and its remove
     hook runs `wsm link apply`, whose rows nest in ppm's plan; `wsm implode` takes them all.
   - A machine without the folder: off macOS the entry is skipped (`platforms`); on a Mac without
     it the link is `missing src`, nothing is made (no dangling link), `wsm validate` warns, and
     install or entering never fails. wsm only checks that the folder exists and never reads into
     it (iCloud's placeholders can block a read).
3. The commands (the grammar): wsm's `link` kind (state, declared in wsm's `meta.kinds`):
   `wsm link list [SPACE]`, `wsm link show <space>/<name>`, `wsm link create <space> <src> [--as
   NAME] [--source ORG]` (this machine's `links.local.yml` by default; `--source` writes the
   person's package file, `--writes-source`, `--commit`), `wsm link remove <space>/<name>`, `wsm
   link apply [SPACE]`; each change `-n`, `--json`. The space named by its path, as `wsm ls`
   names it (what a person types; `wsm space move` rewrites `links.local.yml` and warns with a
   `next:` for an entry a shipped file holds).
4. ovm, in rjayroach/obsidian: keep and drop. Keep the vault tooling: list, path, cd, create,
   init, the plugins (`apply`, `upgrade`), `doc list|show`, `task list` (pjm's contract),
   `validate vault`, `mint`. Drop the link machinery: `space link|unlink|remove|apply`, `links.yml`
   and `links.local.yml`, the record and lock, the wsm listener and `depends: wsm`, `--to <wsm
   space>` (a scope names a vault, a vault space or a folder); a vault space stays a folder under
   `spaces_path` (the documents' `space` key). Drop the `~/vaults` fallback. Bring it to the
   grammar in the same job (`CLI_NOUN=vault`, gptfs's renames, the plan rows, `implode`, no
   `--alias`), so `anfs tool validate` is all ok when it lands.
5. Mentions. Core and extensions stop naming ovm: `layering.sh`'s `STACK_TOOLS`, core
   AGENTS.md's examples (the callback example becomes a generic listener), the reference README's
   row, extensions' AGENTS.md ovm rows, the roundtrip tests' "no ovm" check (its intent kept:
   nothing of Obsidian by default). The unit `ovm` gets its new objective. `anfs/pvm`'s stale
   callback is unregistered (routine).

## Migration

1. Kernel job: wsm's person links (code, `meta.kinds`, README, AGENTS.md, a bats suite in a temp
   HOME; the term through `domain-modeling`).
2. Move job: `ppm move anfs/obsidian rjayroach`; strip the link machinery and bring ovm to the
   grammar in rjayroach's source; add `links.d/obsidian.yml` with the person's mapping (the
   person names the folder and the space); pjm's config to `ovm task list --json <vault or folder>`;
   the mentions in kernel, extensions and anfs/anfs.
3. The person, as the end-to-end test: `ppm remove anfs/obsidian`, `ppm install
   rjayroach/obsidian`, `wsm link create anfs "<the iCloud folder>" --as notes -n` then without
   `-n`, `wsm show anfs`, `wsm link remove`, `ppm remove rjayroach/obsidian -n` (the link in its
   plan). Push is the person's.

No live data moves: this Mac has no vaults home, `links.yml` or record today.

## Size

- wsm's person links: about 300 lines and 20 tests in kernel; one job.
- The move: ovm loses about 600 lines (1490-2123 less `space list|add`) and most of `spaces.bats`
  (22 tests); the renames touch every test file; pjm a config line; the mentions a few lines each.
  Smaller than the wsm job.

Agents in a space whose notes are linked in will read them (`rg -L`, `find -L`): that is the point
(the notes beside the code), and the reason the mapping is per space.

**Needs the person:**

1. ovm moves whole to rjayroach's source as `rjayroach/obsidian` (by `ppm move`, history kept),
   and extensions keeps nothing of it: no stub package for the nvim config or the aliases.
   Rec: yes.
2. Mapping a folder into a space becomes wsm's, generic: a person's links declared in
   `~/.config/wsm/links.d/<package>.yml` (shipped by the person's packages) and `links.local.yml`
   (one machine), never in `space.yml`; made, shown, moved and removed with the space; what wsm
   made recorded in its state. (No: ovm keeps its own `links.yml` and wsm listener, moved as they
   are.) Rec: yes.
3. The commands are wsm's `link` kind: `wsm link list|show|create|remove|apply`, `create` writing
   this machine's file unless `--source` names the person's, the space named by its path as `wsm
   ls` has it. Rec: yes.
4. A machine without the folder: `platforms` skips the entry elsewhere; a missing folder is
   `missing src`, nothing made, a warn in `wsm validate`, never a failed install or enter; wsm never
   reads inside the folder. Rec: yes.
5. ovm keeps the vault tooling (vaults, plugins, documents, tasks, validate, mint) and drops the
   link machinery, `--to <wsm space>`, the wsm dependency and the `~/vaults` fallback. Rec: yes.
6. The move brings ovm to the grammar in the same job (`CLI_NOUN=vault`, anfs-gptfs's renames,
   THING CHANGE STATUS DETAIL plans, `implode`), `anfs tool validate` all ok. Rec: yes.
7. The order: wsm's person links first (kernel), then the move (rjayroach's source, extensions,
   the mentions), then your end-to-end test. Rec: yes.
