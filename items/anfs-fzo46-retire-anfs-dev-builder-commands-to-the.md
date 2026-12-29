---
type: item
id: anfs-fzo46
title: "Retire anfs/dev: builder commands to the kernel, bench to vrm, boxes deleted, e2e to tests/"
kind: plan
state: done
unit_id: toolkit-api
blocked_by_ids: [anfs-0iq1y]
created_at: "2026-12-24T08:52:44+08:00"
closed_at: "2026-12-24T11:15:57+08:00"
generated: {by: claude-code, at: "2026-12-24T08:50:57+08:00"}
---

# Retire anfs/dev: builder commands to the kernel, bench to vrm, boxes deleted, e2e to tests/

The person (2026-12-25) asked what to do with anfs/dev, the package from anfs-dev's early days.
The inventory, each piece's callers, tests and duplicates, is the
[research](anfs-fzo46-retire-anfs-dev-builder-commands-to-the.research.md).

anfs/dev is six jobs in one package: three developer commands over core's libraries (`anfs tool`,
`anfs callback`, `anfs hook`), the release's benchmarks by hand (`anfs tool bench`), three `ppm`
extensions for throwaway machines (`container`, `vm`, `user`), and the organisation's end-to-end
tests (round trips, lifecycle loops, harness, fixtures) plus a test of the anfs space's
`space.yml`. No door installs it; a developer gets it from anfs/anfs by hand. Its suites pass (70 of
74; space.bats's 4 fail against anfs-3x19l's rules-off space.yml, and skip silently from the
sources layout); `anfs tool check anfs/dev` has 2 fails (callback reads ppm's state; the wrapper
hides the library's `anfs_wrote`). Most of it wraps code that is already core's, and what it adds
of its own is legacy (the dev 0.4 hooks move, the `upgrade` loop from 2026-11-29's core) or
already planned away (anfs-hps9).

Verdict: retire the package, split by what each piece serves.

**Decided:** the person's go (2026-12-25), every recommendation below as written, in the order
Q4, Q6, Q7, Q5, Q3, Q2 (last, on the hooksPath fix and anfs-0iq1y's runner), then Q1. Q1's name
is `anfs/tool`: "good for now; maybe we'll change it later". Once nothing is left in anfs/dev, the
package is deleted.

The questions as they were put:

1. `anfs tool new|check` and `anfs callback list` go to a kernel package for developers, beside
   tool.sh and the anfs-tool skill, with bats-core: its name (`anfs/builder`? `anfs/tool`?) and
   whether a consumer who writes their own tool installs it the same way. Breaks cim's
   `tests/linux/run` path.
2. `anfs hook` goes into `anfs source`: every source clone wired to core's runner when cloned or
   linked (state and repair are already there); `anfs hook` and `ANFS_HOOKS_REPOS` deleted; the
   runner's tests (hooks.bats) to core. Yes or no: every developer's clone then runs the pieces.
3. `anfs tool bench` goes to vrm as `vrm perf <release> --now`, with bench.bats.
4. `ppm container`, `ppm vm`, `ppm user` deleted (anfs-hps9 done in passing; ppm then loads no
   commands from `ppm.d`).
5. The round trips, harness, lifecycle (onboard, reinstall, remote), fixtures and space.bats to
   anfs/anfs's own top-level `tests/`; firstmate's roundtrip follows the harness's new path.
6. Delete the legacy: the lifecycle `upgrade` loop and its old fixtures, `replaces: [anfs/anfs]`,
   the `ppm-hooks` moves (anfs-hook and agm work), bash.bats, install.sh.
7. space.bats: rewritten for the rules-off space.yml, or deleted with the rules.

## Log

### 2026-12-24

- state: draft → done (claude-code)
- Q2 built (claude-code; kernel 5a89145f; anfs/anfs cb2cfec), merged ff, not pushed: anfs hook folds into anfs source update, no command of its own: update points every source with no core.hooksPath at the runner's fixed place (repo.sh's anfs_repo_hooks_wire, said once), beside moving one on a runner core left; a path of the repo's own is left. A repo that is no source sets it itself (git config core.hooksPath ~/.local/lib/anfs-git-hooks; vrm gate's fix says so). ANFS_HOOKS_REPOS gone with it. hooks.bats: the runner's and core's pre-commit tests are packages/core/tests/hooks.bats (5/5), the wiring's source-update.bats (10/10). anfs/dev deleted: anfs/anfs has no packages/ now; its AGENTS.md says so. The sources on this Mac with no hooks path (cnfs, lgat, rjayroach, roteoh) are wired at the next anfs source update.

- Built (claude-code, 2026-12-24), each piece merged to main (ff) before the next, not pushed:
  - Q4: `ppm container`, `ppm vm`, `ppm user` deleted (dev 0.8.0); the test boxes are pcm's and
    pmm's resources, an install in one `install.sh --sources /src` (anfs/anfs AGENTS.md). ppm
    loads no commands from `ppm.d` now (kernel AGENTS.md says so). anfs-hps9 done in passing.
    First, `anfs callback list` asks ppm's library (`ppm_installed`), never its records: the
    ownership fail gone. anfs/anfs 96da3b0, c86901a; kernel 7c0fa2c9.
  - Q6: the legacy deleted (dev 0.9.0): lifecycle's `upgrade` loop, `lc_pin_env`,
    `lc_old_core_known`, lcuser's old shape (`fixtures/lifecycle` is the one shape now),
    `replaces: [anfs/anfs]`, the `ppm-hooks` move in anfs hook and in agm work, bash.bats,
    install.sh. `ppm install core/pmm` is `anfs/pmm`. Nothing called them. anfs/anfs 84ea3d4;
    kernel d322586a.
  - Q6's kernel commit found the kernel's layering ratchet red on the whole checkout: 86 hits no
    pre-commit had seen while core.hooksPath named a runner that was not there (anfs-mku3m's
    move, repaired in 99e8c4ec), and 10 paid entries. Listed under anfs-6g8un (kernel e7b82037)
    so a commit that stages `.layering-allow` lands; bbd464ab has since dropped 48 of them as
    core's own words.
  - Q7: space.bats deleted with the rules, and `depends: [go]` with it (dev 0.10.0). anfs/anfs
    887eb4e.
  - Q5: the round trips, harness, lifecycle (onboard, reinstall, remote), LIFECYCLE.md and
    fixtures to anfs/anfs's top-level `tests/`; firstmate's roundtrip uses
    `tests/harness`. anfs/anfs e20e962; kernel 6ac4e5b9; extensions a87ea0d.
  - Q3: `vrm perf <release> --now [package...]`: the release's benchmark set timed by hand, its
    rows on stdout only (BENCHMARK SIZE MS, `--header`, `--json`), the compare with this host's
    last release on stderr with the resource's thresholds, exit 1 on a fail; core's
    `anfs_tool_bench` gone, bench.bats is vrm's (`packages/vrm/tests/bench.bats`). anfs tool
    bench gone (dev 0.11.0). kernel 0a383e64; anfs/anfs 76df439.
  - Q1: the kernel package `anfs/tool` (`packages/tool/`: anfs tool new and check, anfs callback
    list, bats-core, tool.bats and callback.bats) and the stack `anfs/tool` (the package and the
    anfs-tool skill); cim's `tests/linux/run` checks with `/src/anfs/kernel/packages/tool/...`;
    the docs say `stm install anfs/tool` (dev 0.12.0). kernel 0896a1bf; extensions 855eceb;
    anfs/anfs 747d07a.
  - Tests: only the suites moved or touched, each in a temp HOME: lifecycle.bats 24/24,
    hooks.bats 10/10, tool.bats 21/21, callback.bats 2/2, vrm's bench.bats 7/7 and perf.bats 5/5,
    vrm.bats 8/8, agm's work.bats 32/32, core's callbacks.bats 19/19, tests/ownership.bats 10/10;
    `tests/ownership.sh` 0 on kernel, extensions and anfs/anfs; `anfs tool check` no new fail on
    each touched package (anfs-tool's `commit` fail is the one it had). The round trips and
    lifecycle were not run (they install on a host). core's isolation.bats has 3 fails, none
    anfs/tool's (cxm, tsm, wsm and others').
- **Waiting on:** Q2 (`anfs hook` into `anfs source`, hooks.bats to core) waits for anfs-0iq1y's
  runner calling `<tool> git check <hook>`, not on kernel main yet (the hooksPath fix is,
  b294cb3f). What is left of anfs/dev is that: `anfs hook` and hooks.bats; once Q2 lands the
  package is deleted.
- On this machine anfs/dev 0.7.0 is installed (a link install). Its `~/.local/bin/anfs-tool`,
  `anfs-callback` and `~/.local/lib/ppm.d/dev` links now dangle; `anfs-hook` still works.
  Installing anfs/tool here instead: `ppm remove anfs/dev` first (its links, and bats-core if
  ppm brewed it; go stays, requested by manual too), then `stm install anfs/tool` (the package,
  bats-core again, the anfs-tool skill). Not done: the person's.
