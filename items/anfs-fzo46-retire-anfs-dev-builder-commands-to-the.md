---
type: item
id: anfs-fzo46
title: "Retire anfs/dev: builder commands to the kernel, bench to vrm, boxes deleted, e2e to tests/"
kind: plan
state: draft
unit: toolkit-api
needs: person
created: 2026-12-24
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

**Needs the person:**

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
