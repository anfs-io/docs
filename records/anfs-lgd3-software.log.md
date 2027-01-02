---
status: complete
summary: ppm software list (ppm 0.8.0), the software the installed packages bring in as a list; ppm upgrade -n is that list and ppm list, as tables, built on the same rows
started_at: "2026-12-14"
---

# 02 — ppm software list; ppm upgrade -n as lists: log

## Commits

- core `d46cfda` (rebased on `8788735`, anfs 0.18.0) ppm 0.8.0: `lib/ppm/software.sh` (new: `cmd_software_list`, `_software_collect`,
  the upgrade hook helpers moved from upgrade.sh), `upgrade.sh` (`_upgrade_plan` from the lists'
  rows; `_upgrade_dry`), `packages.sh` (`_list_status`; `_list_row` adds `latest`), `bin/ppm`
  (the `software` group, `list`'s LATEST, upgrade's help), README ("The Software Packages Bring
  In", "Upgrading"), core AGENTS.md (the `ppm upgrade` bullet, a `ppm software list` bullet, rule
  5, the keys table: `ppm list`'s `latest`, `ppm software list`), tests: `software.bats` (new, 13),
  `upgrade.bats` (22: 3 new, `-n`'s rewritten; `! grep` is `not grep`), `list.bats`,
  `records.bats`, `categories.bats` (the declaration's new column), anfs `registry.bats` (the
  SOFTWARE list is rule 5's; a table by reference, `${CLI_TABLE_HEADS[...]}`, is checked with
  its declaration).

## What was built

`ppm software list` (`ls`, `--greedy`): `SOFTWARE STATUS KIND VERSION LATEST PACKAGES`, `:by_ppm`.
`_software_collect` reads the installed layers (every tracker whose source still has the
package; `upgrade` gives it its own layers) and makes the rows, kind by kind, each by name:

- **brew, cask**: what the layers declare, by platform as `meta_deps` reads it, in one yq call
  over every package.yml (a tap's formula by its own name). Installed: `brew list --versions
  --formula|--cask` (local); a declared name brew does not list is asked for by that name, which
  brew resolves (an alias: stack/ruby's `openssl` is `openssl@4`), and brew outdated's answer for
  the formula it names is this name's (`PPM_SW_ALIAS`, also used by upgrade's check after a
  batch). Waits: one `brew outdated --json=v2` (`HOMEBREW_NO_AUTO_UPDATE=1`, `--greedy` when
  given); `pinned` its pinned flag. `by_ppm`: the trackers' `installed_deps` (one yq call).
- **mise**: the tools in the tomls the layers linked (as before). Installed: `mise ls --json`
  from `$HOME` (the active, installed version); waits: `mise outdated --json <tools>`. `by_ppm`
  true (ppm's `mise install` from ppm's toml).
- **hook**: each `upgrade_check` line; `<from>` = `<to>` is `current`; a check that lists nothing
  is one `current` row named for the package; no check, or a failed one, one `unknown` row (it
  runs on every upgrade). `by_ppm` true.
- **system**: the declared distro packages (Linux): `dpkg-query -W` and `apt list --upgradable`
  (Fedora: `rpm -q`, `dnf -q -C check-update`, untested here). No `by_ppm`.

`missing`: declared, not installed (no brew at all: every formula and cask). `unknown`: the
manager could not be asked (brew outdated failed: one warning), or while completion runs the list
(`anfs_list_completing`: no outdated question and no `upgrade_check`, so the 2 s budget holds).

`ppm upgrade`'s plan is the rows: packages whose `_list_status` is `outdated` (the function
`ppm list` uses), software rows `outdated` (brew, cask, mise, hook), `pinned`, and `hook`
`unknown` (runs). The run itself is unchanged (06's A lines), but brew formulas come in name order
now (`brew upgrade --formula bat podman`), as the list has them.

`-n` prints: the heading (`48 packages checked: 39 upgrades waiting (-n: nothing is changed)`),
the packages table (`ppm list`'s declaration and `_list_row`), the software table (`ppm software
list`'s declaration and rows), notes for a hook that runs every time and for `--system`'s whole
host, `next: ppm upgrade`. On a terminal blank lines between; piped, the rows tab-separated with
one blank line between the two tables. `-n --json`: `{"packages":[...],"software":[...]}`, `[]`
when nothing waits (also with no packages installed).

## Decisions

- **The name is `software`**: no command or extension uses it (ppm: list, category, install,
  upgrade, remove, prune, show, deps, path, cd, file, implode, move, config; anfs-dev: container,
  user, vm), and core's docs already call it "declared software". `deps` is the package tree.
- **`-n --json` is one object, `{packages, software}`**, each array exactly that list's `--json`
  (tests compare them). "Lists and --json" says a list's `--json` is an array of its rows; `-n` is
  two lists, not one, and `anfs_table "<HEADERS>"` (a screen of several tables) has no `--json`
  form of its own. An object keyed by the lists keeps each array the list's own, which a reader
  of `ppm list --json` or `ppm software list --json` already reads; precedent for an object
  holding arrays: `wsm list <id> --json` (`files`, `links`).
- **`ppm list` gets `latest`, headed (LATEST)**: `ppm list --status=outdated` had no column for the
  version an upgrade brings, so "printed as that list prints them" would have lost `→ 0.17.0`.
  A key added, none renamed (its readers read `--json`). On a terminal `ppm list` is four columns.
- **-n's software also shows `pinned` rows**: the old `-n` said them (`pinned ... waits (brew
  pin)`), and `pinned` in STATUS says it better than a note. So it is `--status=outdated,pinned`.
- **A hook without `upgrade_check` is a note under `-n`**, not a row: its software list row is
  `unknown` (nothing says it is outdated), but upgrade runs it; `ppm: core/plain: its upgrade hook
  runs (it has no upgrade_check)`. `--system`'s whole host is a note too (`--system: 2 packages of
  the whole host wait (apt)`): it is not the packages' software. Declared system rows are shown,
  never part of the plan.
- **Two more read-only questions**: `brew list --versions` and `mise ls --json`. The plan's four
  (brew outdated, mise outdated, upgrade_check, apt) say only what is outdated; `current`,
  `missing` and `version` need what is installed. Both read only the machine (28 ms and 40 ms
  here). System packages: `dpkg-query`/`rpm`, local.
- **`pinned` is a pin holding a newer version** (brew outdated's flag), so `outdated` always means
  "ppm upgrade changes it". A pinned formula with nothing newer is `current`.
- **`by_ppm` is `"true"` or null**, a string like every JSON value from `anfs_table` (`pcm ps`'s
  `oneoff`, `pmm image list`'s `tested`). Mise tools and hook things are always true; system
  packages null (ppm installs them but does not record them, and never removes them).
- **A row per thing, not per (thing, layer)**: `packages` lists every installed layer that
  declares it, in tracker order (`core/app core/base`).
- **Rule 5**: SOFTWARE is the plain name; software is no source's resource (registry.bats knows the
  header).
- **anfs-ui**: a kind is a `Kind.new` with a meaning per status (kinds_spec holds it to AGENTS.md),
  not one line: BACKLOG.

## Found

- The old upgrade missed a formula declared by an alias: stack/ruby's `openssl` (brew's
  `openssl@4`, 4.0.2 → 4.1.1) was never in `-n`; it is now (39 waiting where 38 were).
- `runner.bats` (no line starts with a bare `!`) fails on main in other files (BACKLOG).

## Tests

Every ppm bats file in a temp HOME with every XDG variable inside it (`timeout 300 bats <file>
</dev/null`): backup 18, brew 3, callbacks 8, categories 9, confirm 3, events 7, exit-trap 3, extensions 3, layered-deps 17, list 15, login-shell 12, manifest 17, messages 2, move 7, names 2, plan 4, records 29, **software 13 (new)**, **upgrade 22**: all pass (after the rebase). anfs registry.bats: 76, all pass. `anfs tool check` on the worktree's ppm:
every check ok (`json`: valid for list, software list, category list, config list; `help-width`:
55 outputs ≤ 80).

## Real HOME (read-only; the worktree's ppm through ANFS_WORK, then main's after the merge)

Before (ppm 0.7.4):

```
48 packages checked: 38 upgrades waiting (-n: nothing is changed)
  core/anfs            outdated   0.16.3 → 0.17.0
  ...
  bash-completion@2    outdated   2.18.0 → 2.19.0 (brew, stack/bash)
  ...
  claude               outdated   2.1.345 → 2.1.346 (mise, stack/claude)
next: ppm upgrade
```

After (ppm 0.8.0, the worktree's through ANFS_WORK; ANFS_TABLE=aligned, 2.8 s):

```
48 packages checked: 39 upgrades waiting (-n: nothing is changed)

PACKAGE          STATUS    VERSION  LATEST
core/anfs        outdated  0.16.3   0.18.0
...
stack/ventoy     outdated  0.3.2    0.4.0

SOFTWARE             STATUS    KIND  VERSION   LATEST     PACKAGES
bash-completion@2    outdated  brew  2.18.0    2.19.0     stack/bash
...
openssl              outdated  brew  4.0.2     4.1.1      stack/ruby
...
1password-cli        outdated  cask  2.39.0    2.43.0     stack/1password
claude               outdated  mise  2.1.345   2.1.346    stack/claude
pi                   outdated  mise  1.9.1     1.10.0     stack/pi

next: ppm upgrade
```

`ppm upgrade -n --json`: 18 packages, 21 software. `ppm software list`: 45 rows (29 brew, 6
cask, 9 mise, `stack/herdr current hook`; `openssl` found through its alias).

## Merge

core: `git merge --ff-only ppm-software` in the main checkout **failed** (exit 1): main's working
tree has an uncommitted change to `packages/ppm/package.yml` (its description, someone else's
edit, not this plan's), which the merge would overwrite. Not stashed or discarded; the worktree
`~/work/ppm-software` (branch `ppm-software`, `d46cfda`) is kept for the merge once that change is
committed or set aside. The version line (0.7.4 -> 0.8.0) and the description line are adjacent
but separate: a rebase after it is committed should apply cleanly.
