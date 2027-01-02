---
status: verified
summary: ppm upgrade [-n] [--greedy] [--system] [pkg...] built (ppm 0.5.0), herdr's upgrade hook (herdr 0.3.0) the first; all named tests pass
started_at: "2026-12-14"
---

# 01 — ppm upgrade: log

## Commits

- core `ced0ad8` ppm 0.5.0: `lib/ppm/upgrade.sh` (new), `bin/ppm` (the command, `CLI_COMMON`,
  the run lock but `-n`), `packages.sh` (the tracker keeps `upgraded:`; `ppm show` says it),
  `tests/upgrade.bats` (new, 20), README "Upgrading", core AGENTS.md (Records' tracker fields,
  the `ppm upgrade` bullet under declared software, the upgrade hooks, Homebrew Ownership).
- core `e060004` ppm 0.5.1: `brew.bats` keeps every XDG dir in its temp HOME. Found here: its
  `brew update` run log (anfs_run, since cli/03 phase 2) went to the real
  `~/.local/state/anfs/runs/` (three 51-byte logs, removed).
- stack `5c10762` herdr 0.3.0: `upgrade_check` and `upgrade` (install.sh), the curl stub answers
  `latest.json` (tests/helper.bash), 5 tests, README.

## What was built

`ppm upgrade [-n] [--greedy] [--system] [installed...]`. With no names every installed layer a
source still has; with names those layers and their installed dependencies (`ppm upgrade pcm`:
pcm, anfs, ppm, podman, varlock). In order:

1. **Packages** whose source version is newer (`ppm list`'s outdated comparison) are installed
   again through `cmd_install` in a subshell with `PPM_CLAIM=""`, so `by:` is not changed (a dep
   stays a dep, not `manual`). Their declared software, links, hooks and callbacks come with it.
2. **brew/cask**: the formulas and casks the layers declare (`meta_deps`, a tap formula by its
   own name) that `brew outdated --json=v2` lists, `HOMEBREW_NO_AUTO_UPDATE=1`; one `brew upgrade
   --yes --formula ...`, one `brew upgrade --yes --cask [--greedy] ...`. Pinned: a `pinned` line,
   not counted. Not the owner: `skipped` lines and a note naming the owner and the command.
3. **mise**: the tools in the tomls the layers linked (`$HOME/<rel>` resolves to the package's
   file, so another layer's or platform's toml is not theirs) that `mise outdated --json` lists
   (from `$HOME`); one `mise upgrade` without `--bump`.
4. **Hooks**: `upgrade_<os>` else `upgrade` in install.sh, once per layer (anfs_run, so the log).
   An optional `upgrade_check` prints `<thing> <from> <to>` per thing it would change and must
   change nothing: ppm calls it for `-n`, runs the hook only when it lists something, and calls it
   again after to tell `upgraded` from `failed`. Without it (or when it fails) the hook runs every
   time and its line is `ran`/`failed`.
5. **--system**: apt (`apt list --upgradable` for `-n`; sudo `apt-get update`, `apt-get upgrade
   -y`) or dnf (`check-update`; `dnf upgrade -y`), one `system` line with the count; on macOS a
   note and nothing.

After each batch ppm asks brew/mise again: what is still outdated is `failed`. Exit 1 when
anything waiting was not upgraded (failed or skipped), `next: ppm upgrade -v <package>`. Each
thing upgraded goes into the trackers of every layer that declares it: `upgraded.<kind>.<name>:
{version, at}`; `meta_mark_installed` keeps it across reinstalls; `ppm show` prints `Upgraded:`.

Output (06): `<n> packages checked: upgrading <k>` (or `: <k> upgrades waiting (-n: nothing is
changed)`, or `Nothing to upgrade: <n> packages checked, all current`), a line per thing
(`podman  upgraded  6.0.0 → 6.2.1 (brew, core/podman)`, packages `updated 0.4.3 → 0.6.1`), a
summary when more than one or a failure, notes, `next:`. Children (the re-install, brew, mise,
hooks, apt) into the run's log; `-v` shows them; `-q` only failures.

**-n is read-only by design**: no `update_ppm_if_needed` (pull), no `update_brew_if_needed`, no
run lock, no run log; it calls `brew outdated --json=v2` (no auto-update), `mise outdated --json`,
each layer's `upgrade_check` (herdr: a GET of `latest.json`), and with `--system` `apt list
--upgradable`. install.sh files are sourced in subshells to see which hooks they define; every
source's install.sh was checked to hold only assignments and functions at top level.

## herdr

`upgrade_check`: nothing when no core is installed (install's job, and no download); else reads
`HERDR_CORE_LATEST` (`https://releases.herdr.dev/core/latest.json`, parsed with sed as the vendor
installer does) and prints `herdr-core <have> <latest>` when newer; an unreachable server is a
non-zero exit (so not "current"). `upgrade`: the vendor installer with `HC_VERSION=<latest>` when
newer (`_herdr_run_installer` takes a version now; default still `HERDR_CORE_MIN`). On macOS the
installer restarts the core; kept terminals come back (its own message). `HERDR_CORE_MIN` and
post_install unchanged.

## The help

```
$ ppm upgrade -h
Bring what the installed packages brought in up to date

Usage: ppm upgrade [FLAGS] [INSTALLED…]

Arguments:
  [INSTALLED…]   Installed packages (pcm, core/pcm); none: every one

Flags:
  -n, --dry-run  Print what waits; change nothing
      --greedy   Casks that update themselves too (brew's --greedy)
      --system   The system's packages too (apt, dnf): sudo, the whole host

Global flags: -d -v -q -y -i --json --color --trace (ppm upgrade --help)
```

`--help` 47 lines, 80 wide; bare `ppm` 11 lines (upgrade among the common commands).

## The real `ppm upgrade -n` on this Mac (2026-12-14, after the merge; 4.3 s)

48 packages checked, 38 waiting: 19 packages outdated in their sources (core/anfs 0.3.2 → 0.9.0,
core/ppm 0.2.13 → 0.5.0, stack/herdr 0.2.0 → 0.3.0, ...), 15 formulas (podman 6.0.0 → 6.2.1,
qemu 10.2.0 → 11.1.4, neovim, tmux, varlock, tart, ...), 2 casks (1password-cli,
raspberry-pi-imager), 2 mise tools (pi 1.9.1 → 1.10.0, claude 2.1.345 → 2.1.346). herdr-core
0.1.23 is the newest release: no line. brew outdated also listed formulas no package declares
(ca-certificates, capstone, certifi, cffi, ...): not shown, as planned. No run log was written,
nothing changed.

## Tests

core (temp HOME, every XDG var inside): every ppm file — backup 18, brew 3, callbacks 8,
categories 9, confirm 3, events 7, exit-trap 3, extensions 3, layered-deps 17, list 12,
login-shell 12, manifest 17, messages 2, move 7, plan 4, records 26, **upgrade 20 (new)** — anfs
registry 74, bash 10, stacks 38: all pass. settings.bats 1, 2, 4 fail as on main (BACKLOG; the
names listed are the same, none of upgrade's). stack: herdr install 19 (5 new), shell 10: pass.

upgrade.bats stubs brew, mise, sudo, apt and apt-get (logging every call): -n changes nothing and
calls only `brew outdated --json=v2` and `mise outdated --json` (checked against the call log);
the run's order and batches; undeclared formulas untouched; the record; `by:` kept on re-install
and the record kept across `install -r`; names and dependencies; not installed (exit 1, `next: ppm
install x`), `core/` refused (64); pinned; `--greedy`; a brew failure (its last lines, the log,
`next:`); not the owner; a mise failure; hooks with and without `upgrade_check`, a failing hook
and check; a package without the hook is not touched; `-q`; `-v`; `--system` on macOS and Debian;
`ppm show`; the help's width.

## Decisions the plan did not make (taken conservatively)

- **Declared, not only ppm-installed**: brew software a package declares is upgraded even when the
  person had it before ppm (not in `installed_deps`): the plan says "the packages declare".
- **A name brings its installed dependencies**, as install resolves them (the plan's `ppm upgrade
  pcm: podman and varlock` are pcm's dependencies). Gone layers are skipped. Names only: no
  `source/` or `@category` (usage error).
- **`upgrade_check`** is this plan's addition: without it `-n` could not say what a vendor
  installer would change. Optional; the hook runs regardless when it is missing or fails.
- **A run pulls stale sources and runs the daily `brew update` first**, as install does; `-n`
  does neither, so it answers from the index as it is (up to a day old).
- **Not Homebrew's owner is not success**: `skipped` and exit 1 (not current), with a note.
- **Pinned formulas** are a `pinned` line and do not make the exit 1 (the person's choice).
- **--system is one line** (a count), not a line per distro package: it is the whole host.
- **Package notes from a re-install** (post_install's `user_message`) go into the run's log with
  install's own output, not the terminal.
- **-n exits 0** whatever waits; no `--json` yet (BACKLOG, for anfsd).
- No `package.upgraded` event; the re-install emits `package.installed` as before.

## Open

- mise and yq (ppm's own bootstrap software) are not covered: no package declares them (BACKLOG).
- `--json` for anfsd's daily check (BACKLOG).
- Not run for real here (by the rules): a real `brew upgrade`, `mise upgrade`, a herdr upgrade.
  The person's first `ppm upgrade` will re-install 19 packages and upgrade 15 formulas, 2 casks
  and 2 mise tools; a casks' upgrade may ask for a password (brew's own prompt, through the log:
  run it with `-v` the first time).
