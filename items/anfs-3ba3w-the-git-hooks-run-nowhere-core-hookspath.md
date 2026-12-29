---
type: item
id: anfs-3ba3w
title: "The git hooks run nowhere: core.hooksPath names core's runner at sources/core, gone since anfs-mku3m"
kind: bug
state: done
unit_id: toolkit-api
created_at: "2026-12-24T08:35:56+08:00"
closed_at: "2026-12-24T08:36:11+08:00"
generated: {by: claude-code, at: "2026-12-24T08:29:15+08:00"}
---

# The git hooks run nowhere: core.hooksPath names core's runner at sources/core, gone since anfs-mku3m

`git config core.hooksPath` in the three anfs sources (anfs/kernel, anfs/extensions, anfs/anfs)
was `~/.local/share/anfs/sources/core/distro/lib/anfs/git-hooks`: core's runner where core was
before it became anfs/kernel (anfs-mku3m). The path is absolute and written once, by `anfs hook
install` (anfs/dev), so when core moved it went stale, and git runs no hook from a missing
hooksPath and says nothing: pre-commit (manifests, bands, layering), dsm's commit-msg and the
pre-push bumps have run on no commit since. `anfs hook` could not repair it either: it resolved a
name as `sources/<name>`, before the organisations' `sources/<org>/<label>`.

The fix:

- lib/anfs/repo.sh: `anfs_repo_hooks` (a clone's own hooksPath: none, ok, missing) and
  `anfs_repo_hooks_repair` (a missing `…/lib/anfs/git-hooks` moved to the loaded library's runner;
  a missing path of the repo's own is left alone).
- `anfs source list` warns of a source whose hooks path is not there (`hooks` in --json), `anfs
  source show` names it (Git hooks), `anfs source update` repairs it; `agm work` moves it too
  when a job is made.
- `anfs hook` (anfs/dev): a source by its id (`anfs/kernel`) or a label one organisation alone
  has; status `missing: <path>`, which install moves.
- The pre-commit piece finds core's checkers from the core checkout its library is in (its
  layering fallback still named `sources/core`), and runs the ownership ratchet
  (`tests/ownership.sh --cached` on the staged files) beside layering, where the repo has an
  `.ownership-allow` (`anfs.ownership warn|off`, `anfs.ownershipCheck`).

## Log

### 2026-12-24

- state: draft → done (claude-code): fixed, merged, this Mac repaired
- fixed and merged (fast-forward), not pushed (claude-code): kernel 99e8c4ec, anfs/anfs e1330f5.
  Tests: core source.bats, source-update.bats, repo.bats, agm work.bats, dsm hooks.bats,
  tests/ownership.bats, anfs/dev hooks.bats, all passing; anfs tool check agm and core: no new
  fail; tests/ownership.sh exits 0 on kernel.
- this Mac repaired with `anfs hook install anfs/kernel anfs/extensions anfs/anfs` (moved from
  sources/core's runner, not there, to sources/anfs/kernel's); `anfs source ls` warns of none
  now. A commit in a worktree runs them (probe: pre-commit refused a snippet outside a band,
  commit-msg warned of no trailer).
- what the checks find, now that they run: kernel's tree has 312 layering hits in 69 files
  beyond its .layering-allow (telemetry 133, claude 44, pim 42, pi 27, herdr 23, ...; core's
  layering.bats 8 fails on main), so a commit staging one of those files is refused until its
  entries are added or the hit removed (logged on anfs-6g8un). Ownership: kernel and extensions
  clean; anfs/anfs has one hit (packages/dev/home/.local/bin/anfs-callback:52 reads ppm's state)
  but no .ownership-allow, so the hook does not check it there.
- the person's two additions (via the coordinator), built and merged (fast-forward), not pushed
  (claude-code): kernel b294cb3f, anfs/anfs 3aefa94.
  - **A fixed place**: `~/.local/lib/anfs-git-hooks`, anfs/core's `links:` entry (`{src:
    "${ANFS_LIB_INSTALLED}/git-hooks", dest: .local/lib/anfs-git-hooks}`; paths.sh's
    `ANFS_GIT_HOOKS`). A repo's core.hooksPath names it (repo.sh's `anfs_repo_hooks_runner`: the
    link when it leads to a runner, else the library's own); `anfs hook install`, `anfs source
    update` and `agm work` move a hooks path on core's runner elsewhere (missing, or a
    checkout's) to it. Moving core re-makes the link with every other link into the checkout
    (rename.sh's links step); no repo's config changes. The runner finds its library from the
    anfs on PATH, not its own path, so running through the link changes nothing for it, and a
    later runner that calls `<tool> git check <hook>` keeps the same folder and path.
  - **Not `~/.local/lib/anfs/git-hooks`** (the suggestion): `~/.local/lib/anfs` was the
    library's own directory link before the library was found from the anfs on PATH (core's
    work.bats forbids a tool naming it), and an older machine that still has that link would get
    this one written inside core's checkout (the link resolves into distro/lib/anfs, where
    git-hooks/ is a real directory: "in the way"). A name of its own avoids both.
  - **vrm gate** checks each part's repo before the reconcile: core.hooksPath set, there, with
    core's runner (`run`) in it; any other fails the gate, every such part named, `next: anfs
    hook install <dir>...`.
  - this Mac: `ppm install anfs/core` made the link (it also took anfs/ppm and anfs/core to
    0.52.0-dev.1, main's version), then `anfs hook install anfs/kernel anfs/extensions anfs/anfs`
    moved the three clones from the checkout's runner to `~/.local/lib/anfs-git-hooks`; a probe
    commit in a worktree was refused by pre-commit through the link.
  - tests: repo.bats (runner, core, repair), source-update.bats (moved to the fixed place),
    agm work.bats, ppm manifest.bats (core's own entry makes the link), vrm.bats (the gate),
    anfs/dev hooks.bats (the fixed place wired, a checkout's runner moved, a commit through the
    link); layering.sh and ownership.sh exit 0. The accrued layering hits were allowed on main
    by another session first (e7b82037), so my own commit for them was dropped in the rebase.
