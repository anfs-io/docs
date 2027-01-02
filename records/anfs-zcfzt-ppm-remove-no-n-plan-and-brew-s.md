---
type: item
id: anfs-zcfzt
title: "ppm remove: no -n plan, and brew's autoremove takes formulae the run never showed"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-24T10:22:55+08:00"
closed_at: "2026-12-24T10:23:01+08:00"
generated: {by: claude-code, at: "2026-12-24T09:50:08+08:00"}
---

# ppm remove: no -n plan, and brew's autoremove takes formulae the run never showed

`ppm remove -y anfs/dev` (2026-12-24) had no dry run (`ppm remove -n`: unknown option), and its
`brew uninstall bats-core` let brew's autoremove take libgit2 and libiconv too, which the run
never showed. Against the kernel's rule "every change to the machine is shown and reversible".

## Done (kernel, branch ppm-remove-n)

1. **`ppm remove -n` / `--dry-run`**: the plan, nothing changed. remover's own decisions in its
   order (keep, refuse, remove; the layers planned so far count as gone; `_ppm_remove_decide`
   writes nothing under -n), then per layer: `unlink` each link, the remove hooks it runs, each
   formula and cask that goes (`ppm installed it for X, and no other installed package asks for
   it`) or stays (`Y asks for it too`, `not installed by ppm`, Homebrew owned by another), the
   home's system packages (never removed), the mise tools that stay (ppm never uninstalls them),
   the backups it restores; last `brew autoremove would then take: ...` from brew's own `brew
   uninstall --dry-run` (autoremove on for that dry run only). Without `-y` the same plan comes
   before the question. `ppm prune -n` prints the same plan.
2. **Autoremove off**: every brew ppm runs (its hooks' too) has `HOMEBREW_NO_AUTOREMOVE=1`
   (`lib/ppm/platform.sh`). That covers `ppm install`/`upgrade` as well: brew's periodic install
   cleanup runs `Cleanup.autoremove` (Homebrew 7.0, `cleanup.rb`). After a remove that uninstalled
   formulae, a notice names what brew's autoremove would take now (`brew autoremove --dry-run`),
   left to the person. `PPM_BREW_AUTOREMOVE=true` (ppm.env) leaves it to brew. brew's install
   cleanup (old kegs, cache) stays brew's (`HOMEBREW_NO_INSTALL_CLEANUP` not set): it deletes no
   software. `anfs upgrade` already sets it for its own rollback.
3. **Reversible**: the run ends `To put it back: ppm install [--by <claim>] <layers>`; reinstalling
   brings the links and the declared software (what the remove uninstalled is missing again, so
   installed and recorded); an autoremoved formula is a dependency and returns with its formula.
   Not restored: a version the source has moved past, and under `-f` the claims of others (the
   package.removed event records the version, not `by:`). Help, README and AGENTS.md say so.
4. **Other managers**: `stm remove -n` (the plan, then each tool's own `remove -n` where its help
   lists `--dry-run`: ppm's and pcm's) and `pcm remove -n` (its summary, then `ppm remove -n --by
   container:<id>` for the packages it lets go of) added.

Tests: `packages/ppm/tests/remove-plan.bats` (a brew stub whose autoremove takes libgit2 and
libiconv: `-n` changes nothing and names them; the real run's `brew uninstall` has autoremove off,
takes neither and names them; reinstalling puts it back; install's brew runs with it off;
`PPM_BREW_AUTOREMOVE=true`), `packages/stm/tests/stacks.bats` and `packages/pcm/tests/packages.bats`
(-n).

## Still open (bigger; each its own item when taken)

- `pmm remove`: no `-n`; it deletes disks and snapshots, and `project_nets_gc` takes a project's
  networks with its last machine, unsaid before the question.
- `psm remove`: no `-n`; the question names only the arguments, not which go and which are kept
  (`_rec_unclaim` writes as it decides), nor what `anfs_skill_remove` unlinks per agent.
- `wsm remove`: no `-n`; the question names the spaces, not the links and directories
  `_remove_space` takes.
- `anfs implode` and `ppm implode`: no `-n` (only `-y`), so the whole teardown has no plan.
- `stm remove -n` shows psm's and pmm's parts only as stm's own lines until those tools take `-n`.

## This Mac: libgit2 and libiconv

Not installed now; `brew uses --installed` names nothing for either, no package of any source
declares them (`rg -L` over the space's sources), and no binary under mise's installs, ~/.cargo,
~/.local/bin or Homebrew's Cellar references `opt/libgit2` or `opt/libiconv` (Homebrew's libiconv
is keg-only; macOS has its own). Nothing needs them: they stay off. Were one needed, it would come
back as the dependency of the formula its package declares (`ppm install <package>`), never by
hand.

## Log

### 2026-12-24

- state: draft → done (claude-code)

- 2026-12-24: merged to kernel main as aee2ea62 (not pushed). Suites: ppm's and stm's whole
  `tests/` and pcm's packages/remove, all pass but five that fail on main as well (ppm
  move.bats 3, 4, 7; scope.bats 10; pcm packages.bats "a missing allowed mount under the
  service's own volumes"). `anfs tool check packages/ppm` no fail; `tests/layering.sh` and
  `tests/ownership.sh` 0.
