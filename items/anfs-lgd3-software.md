---
type: item
id: anfs-lgd3
title: "ppm software list; ppm upgrade -n as lists"
kind: plan
state: done
unit: ppm
alias: [ppm/02]
created: 2026-12-14
objective: "The software packages bring in is a first-class list (ppm software list), and ppm upgrade -n is that list and ppm list, as tables"
v1_status: "built"
---

# 02 — ppm software list; ppm upgrade -n as lists

Asked for by the person on 2026-12-14, after running `ppm upgrade -n` (ppm 0.7.4), verbatim:

> I just ran `ppm upgrade -n` and got what looks like a table list, but not really. like it has
> `old -> new` and then `(pkg mgr, package)` as free text. Shouldn't all these be proper columns
> and support `--json` so our UI could show it too? Also, I note that upgrade has both ppm
> packages and brew stuff, but `ppm ls --status=outdated` does the same thing for ppm packages at
> least. Here i'm thinking that the UI tool or other tools might start diverging since there is
> more than one way to get the info. For example, if we had some command to list package manager
> managed packages in a table then we could list and filter them like first class citizens rather
> than via `ppm upgrade -n` which is odd man out.

## Context — read these first

- core `AGENTS.md`: "package.yml" (the `ppm upgrade` bullet), "Lists and --json" (the one shape,
  rules 1-5; the keys table).
- `items/anfs-imju-upgrade.md` (plan and log): what upgrade asks, and why `-n` is read-only.
- `packages/ppm/home/.local/lib/ppm/upgrade.sh` (`_upgrade_plan*`), `packages.sh` (`cmd_list`,
  `_list_row`), `bin/ppm` (the declarations), `lib/anfs/table.sh`.

## 1. A first-class list: `ppm software list` (`ls`)

The name: `software`, as core's docs already say ("declared software"). No collision: ppm's
commands are list, category, install, upgrade, remove, prune, show, deps, path, cd, file,
implode, move, config; anfs-dev's extensions add container, user, vm. `deps` is a package's
dependency tree (packages, not software), so it is not the place.

One row per formula, cask and mise tool the installed layers declare, per thing an upgrade hook
brings, and per system package (shown; upgraded only by `--system`). Keys:

| key | |
| --- | --- |
| `software` | first column (rule 5: no source's resource, so the plain name) |
| `status` | `current`, `outdated`, `missing` (declared, not installed), `pinned`, `unknown` |
| `kind` | `brew`, `cask`, `mise`, `hook`, `system` |
| `version` | the installed one |
| `latest` | |
| `packages[]` | the installed layers that declare it |
| `by_ppm` | `--json` only: true when ppm installed it |

Through `anfs_table` (`cli_cmd --table`): the filters, `--json` and completion come with it. What
is installed and what waits comes from read-only questions only: `brew outdated --json=v2` with
`HOMEBREW_NO_AUTO_UPDATE=1`, `mise outdated --json`, `upgrade_check`, `apt list --upgradable`. No
network beyond what those do, no `brew update`.

## 2. One source of truth

One function computes the rows (`_software_collect`). `ppm software list` prints them; `ppm
upgrade` builds its plan from them, and `-n` prints its plan as tables through `anfs_table`: its
packages are `ppm list --status=outdated`'s rows, printed as that list prints them; its software
`ppm software list --status=outdated`'s. `--json`: one object with `packages` and `software`
arrays, or what fits "Lists and --json" (decide, log it). No free-text `old -> new (mgr, pkg)`
line. A real `ppm upgrade` keeps its per-item lines (06's A); only the plan becomes tables.

## 3. Documentation

core AGENTS.md (the keys table; the upgrade paragraph: `-n` is those two lists), ppm's help (`ppm
software -h`, `ppm upgrade -h` pointing at `software list`), the README. anfs-ui's kinds: only if
adding the list is one line; else BACKLOG.

## Test spec

- `upgrade.bats` updated: `-n`'s two tables (aligned and piped), that they are the lists' own
  rows (compared with `cli_call list --status=outdated` and `software list --status=outdated`),
  `-n --json`'s object, the call log still read-only.
- `software.bats` (new), brew, mise, apt and dpkg-query stubbed: the rows by kind, `--json`'s keys
  and `by_ppm`, the filters, read-only calls, pinned, `--greedy`, an alias formula, brew outdated
  failing, no brew, hooks (outdated, current, none listed, no check, failed check), system on
  Debian and macOS, completion asks nothing slow, the help.
- Every ppm bats file, anfs registry.bats; `anfs tool check ppm`.

## Verification

- `ppm upgrade -n` on the real HOME prints two tables and `next:`; `--json` parses with `.packages`
  and `.software`.
- `ppm software list --status=outdated` lists the same software rows `-n` shows.
- `ppm` minor version bumped; `yq .` on its package.yml.
