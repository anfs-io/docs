---
type: document
kind: research
created_at: "2026-12-24T08:52:44+08:00"
description: "anfs/dev is six unrelated jobs in one package from the anfs-dev era: split it by what each serves and retire the package"
generated: {by: claude-code, at: "2026-12-24T08:51:08+08:00"}
---

# Research: Retire anfs/dev: builder commands to the kernel, bench to vrm, boxes deleted, e2e to tests/

For [anfs-fzo46](anfs-fzo46-retire-anfs-dev-builder-commands-to-the.md).
The person (2026-12-25): "that dev package came from a way earlier time when this tool was almost
nothing... we're 100 years past that now." Read against anfs/anfs `e1330f5` (dev 0.7.0, installed
as a link), kernel `0e5c9235`, runtime `f504cda`, 2026-12-24. Nothing changed.

## Where it is and how it gets onto a machine

- `anfs/anfs/packages/dev` (the source anfs-io/.anfs; it is that source's only package, beside its
  `containers/anfs-test-{debian,fedora}`, `images/anfs-dev`, `images/anfs-test-macos`,
  `machines/anfs-test-macos` and `spaces/space.yml`). `rg 'name: dev'` over kernel and extensions
  finds dvm (`name: devices`), not this.
- No door brings it: no formula in homebrew-tap, no stack. It is `ppm install anfs/dev` by hand
  (`ppm show`: requested by manual) after `anfs source update anfs/anfs`, a source only the
  organisation anfs's builders have.
- Layer mark `agents-extensions`; `ppm validate anfs/dev` warns: depends on no agents package, by
  the rule it is `common`. Its one dependency is `go`, there to build anfsd for `space.bats`.
- `replaces: [anfs/anfs]` (anfs-hook's path from the old anfs/anfs package, before it was
  anfs/core): legacy.
- Version 0.7.0 since 2026-12-23; `anfs tool bench` (10f26aa) and the `anfs hook` changes
  (e1330f5), both 2026-12-24, came without a bump.

## The inventory

Lines, last change (`git log -1 --format=%ad`), who calls it outside the package (`rg -L` over
kernel, extensions, runtime, sdk, anfs/anfs, the skills, vrm, the git hook pieces; no CI in kernel,
extensions or anfs/anfs runs any of it), what it duplicates, whether it works.

### Commands (`anfs-<name>` in `~/.local/bin`, run as `anfs <name>`)

| Piece | Lines, changed | What | Callers | Duplicates | Works |
| --- | --- | --- | --- | --- | --- |
| `anfs tool new` | 104 (the file), 12-24 | a new tool to the standard from core's `tool/template` | the anfs-tool skill (step 3), agents' briefs | a 1-line wrapper over core's `lib/anfs/tool.sh` `anfs_tool_new` (1191 lines, 12-24) | tool.bats 21/21 |
| `anfs tool check` | (same file) | the standard's mechanical rules, CHECK STATUS DETAIL | the anfs-tool skill, every agent brief, `extensions/packages/cloud-infrastructure-manager/tests/linux/run` (runs `/src/anfs/anfs/packages/dev/home/.local/bin/anfs-tool` by path), kernel AGENTS.md "Writing a tool" | wrapper over `anfs_tool_check` (core) | yes; on dev itself 2 fails (below) |
| `anfs tool bench` | (same file) | the release's benchmark set by hand, compared with `vrm perf anfs --last` | vrm README (named only); nothing runs it | wrapper over core's `lib/anfs/bench.sh` `anfs_tool_bench`; vrm's gate sources `bench.sh` and `tool.sh` itself because vrm does not depend on anfs/dev; the compare it prints is vrm's history | bench.bats 7/7 |
| `anfs callback list` | 66, 12-23 | who listens to which tool's callbacks | none (kernel's callbacks.bats says it is dev's) | over core's `callbacks.sh` `anfs_callback_list`; its `ppm_callback_state` reads `$PPM_STATE_HOME/installed/...` | callback.bats 2/2; `anfs tool check`: `keeps` fail (ppm's state) |
| `anfs hook status\|install\|uninstall` | 171, 12-24 | sets a repo's own `core.hooksPath` to core's runner `lib/anfs/git-hooks` | the releases skill, vrm README, kernel `docs/guides/releases.md`, kernel AGENTS.md "Git hooks", core's `git-hooks/run` header | core's `repo.sh` (`anfs_repo_hooks`, `anfs_repo_hooks_repair`) and `sources.sh` already report a source's hooks (`anfs source list/show`) and repair a missing runner (`anfs source update`); agm work moves `~/.config/git/ppm-hooks` to the runner too. Only "wire a repo not yet wired" is its own | hooks.bats 9/9 |

`anfs tool check anfs/dev`: two fails. `dev keeps`: anfs-callback:52 reads ppm's state. `anfs-tool
commit`: it declares `--writes-source` and calls no `anfs_wrote` (the library does): the check
cannot see through a wrapper to its library.

### ppm extensions (`~/.local/lib/ppm.d/dev/`, one link)

| Piece | Lines, changed | What | Callers | Duplicates | Works |
| --- | --- | --- | --- | --- | --- |
| `ppm container` (container.sh) | 136, 12-23 | pcm's `anfs-test-<distro>` services; adds only `install` (install.sh `--sources /src`) | the two compose.yml comments, anfs/anfs AGENTS.md; no script | `pcm up/shell/snapshot/reset anfs-test-<distro>` for all but install; `tests/harness` is a frozen copy of it without pcm | no test |
| `ppm vm` (vm.sh) | 149, 12-23 | pmm's `anfs-test-macos` machine; adds only `install` | images/anfs-test-macos README, roundtrip-macos's header comment (the script itself calls pmm) | pmm for all but install | no test |
| `ppm user` (user.sh) | 188, 12-22 | a throwaway user on this host, sudo, the installer from GitHub's main | none | `ppm container`'s `other` user and roundtrip `--scratch`; it installs GitHub's main, never the working tree | no test |

These are the last `cmd_` functions ppm loads from `ppm.d` (kernel AGENTS.md: "the last of that
use, until the anfs space's plan 03 replaces them"). anfs-hps9 (Retire ppm vm and ppm container,
ready since 2026-12-15) already plans the first two away.

### Tests and what they test

| Piece | Lines, changed | Tests what | Callers | Works |
| --- | --- | --- | --- | --- |
| bash.bats | 29, 12-23 | dev's entry points source bash.sh first, parse; no anfs-work | none | 3/3; globs `home/.config/git/ppm-hooks/pre-*`, gone since 0.5.0; core's own bash.bats would cover the entry points were they in the kernel |
| tool.bats | 495, 12-23 | core's tool.sh, template, calls.awk | none | 21/21 |
| bench.bats | 145, 12-24 | core's bench.sh | none | 7/7 |
| callback.bats | 52, 12-23 | core's callbacks.sh through the command | none | 2/2 |
| hooks.bats | 207, 12-24 | anfs-hook, and core's runner and every pre-commit/pre-push piece (manifests, bands, layering, ownership, bumps) | none | 9/9. The kernel has no other test of its runner's pieces |
| space.bats | 92, 12-23 | the anfs space's `spaces/space.yml` through `anfsd rules`/`match` | none | skips all 6 from the sources layout (it looks for `runtime` beside `sources/anfs/`, which is never there); with `ANFSD=` built from runtime: 2 pass, 4 fail. The rules are off and `post_merge:` commented out since anfs-3x19l (2026-12-24); the test still wants them on. Not dev's: anfs/anfs's spaces/ |
| lifecycle.bats | 403, 12-22 | the lifecycle script's helpers | none | 26/26 |
| lifecycle, lifecycle.bash, LIFECYCLE.md | 462, 385, 100; 12-23..24 | four loops on pmm debian-13 guests: onboard, reinstall, upgrade, remote | anfs/anfs AGENTS.md | not run (minutes, pmm, network) |
| roundtrip, roundtrip-macos, roundtrip-sources | 233, 181, 42; 12-23 | install.sh `--sources /src`, `anfs source install acme`, implode, `$HOME` compared | `extensions/packages/firstmate/tests/roundtrip` (uses `harness` by path and its bootstrap image) | not run |
| harness | 207, 12-23 | podman boxes without pcm | roundtrip, firstmate's roundtrip | not run |
| helper.bash | 80, 12-22 | temp HOME, bare repos | the bats files | yes |
| fixtures/acme, fixtures/lifecycle | 31 files, 10-19..12-22 | a stand-in org source; lcuser old/new | roundtrip*, lifecycle | yes (lifecycle.bats parses them) |

Run: each `bats tests/<file>.bats </dev/null` with `timeout 900`, a temp HOME and XDG under the
scratchpad, `PCM_*` unset, `ANFS_TEST_UNSET=CLAUDE`, `ANFS_CORE_DIR` the installed kernel: 74
tests, 70 pass, 4 fail (space.bats, only when given an anfsd; skipped otherwise).

The `upgrade` loop is legacy kept on purpose: it installs core at 2026-11-29 (bp1's anfs 0.2.19)
with lcuser's old shape and works around old core's own failures (`lc_old_core_known`,
`lc_pin_env`, `lc_build_user_source`, `fixtures/lifecycle/old`, `ppm install core/pcm`,
`sources/core`, `user.list`). With nothing in production there is nothing to upgrade from.

### The rest

| Piece | What | Recommendation |
| --- | --- | --- |
| package.yml `brew: bats-core` | every suite's runner (moved here from anfs/node, anfs-k61py) | goes with the builder commands (a consumer never runs a suite). This machine also has mise's npm bats first on PATH: two bats |
| `depends: [go]` | builds anfsd for space.bats | goes with space.bats |
| `replaces: [anfs/anfs]`, `HOOKS_OLD` (`~/.config/git/ppm-hooks`) in anfs-hook, its tests, agm work's same move, README "Git Hooks" | migrations off dev 0.4 and the old anfs/anfs | delete |
| install.sh | a comment only | delete |
| README.md (108, 12-24) | the commands, three ways to test, why a VM | rewritten where each piece lands |

## Leftovers

- Chorus: none in the package, its source or the libraries it wraps (61f0841 took the last).
- Old names: `lifecycle:61` asks for `ppm install core/pmm` (anfs/pmm); the upgrade loop's
  `core/pcm`, `core/nats`, `core/ui`, `sources/core` are deliberate (old core's), and go with it.
- Glossary: the package's README and AGENTS text use builder and consumer as the glossaries do;
  `machine` for the test boxes holds (pmm's virtual machine). The layer mark is the glossary's
  `layer mark`; the old mark `anfs-extensions` no longer appears. `box` (the test boxes) is in
  neither glossary: used in ppm container's help, the harness and the README; if it stays (in
  tests/), a word for the domain-modeling skill.

## Recommendations, per piece

| Piece | Move | Cost | Breaks |
| --- | --- | --- | --- |
| `anfs tool new`, `anfs tool check` | into a kernel package for builders (its name the person's: recommendation 1 of the item), beside tool.sh and the anfs-tool skill; tool.bats with it | the file and its test move; skill step 3, kernel AGENTS.md "Writing a tool", README text | cim's linux/run (a path into anfs/anfs): changed to the kernel's path |
| `anfs tool bench` | to vrm: `vrm perf <release> --now` (time the set here, compare with the history vrm keeps); bench.bats to vrm's tests | vrm's command gains an option; its README's paragraph | nothing runs it |
| `anfs callback list` | with tool and hook in the kernel's builder package; it asks ppm (`ppm show --json`) instead of reading ppm's state | small | nothing |
| `anfs hook` | into `anfs source`: a source is wired when it is cloned or linked (`source update`/`install`), its state already in `source list/show`, a missing runner already repaired by `update`; a repo that is no source wires itself with `git config core.hooksPath`. `anfs hook` and `ANFS_HOOKS_REPOS` deleted; hooks.bats's runner and pieces tests to core's tests | every builder's clone gets the pieces, each deciding whether it applies (they do already: layering and ownership only where declared, bumps only when asked) | the releases skill, vrm README, guides/releases.md, core's runner header: their `anfs hook install` lines. Fixes the gap that vrm's and dsm's pieces run only where a builder package was installed |
| `ppm container`, `ppm vm` | delete (anfs-hps9's plan): `pcm`/`pmm` on the `anfs-test-*` resources, the install one line in AGENTS.md | anfs-hps9 done in passing | the README's "Three Ways"; ppm can drop command extensions from `ppm.d` |
| `ppm user` | delete | none | none |
| roundtrip*, harness, lifecycle (onboard, reinstall, remote), fixtures, LIFECYCLE.md | to anfs/anfs's own top-level `tests/` (the organisation's end to end: what tests the toolkit's install across sources), not a package's | paths in anfs/anfs AGENTS.md, two compose.yml comments, the macOS image README, kernel AGENTS.md line 5416 | firstmate's roundtrip (`packages/dev/tests/harness` by path) |
| lifecycle's `upgrade` loop | delete with its old fixtures and helpers | none | none |
| space.bats | to anfs/anfs `tests/`, rewritten against anfs-3x19l's rules-off space.yml, or deleted with the rules when they go | small | nothing |
| bash.bats | delete (core's bash.bats covers kernel entry points) | none | none |
| bats-core | the builder package's brew | none | none |

For the package as a whole: retire it. What remains of a builder package after the moves is three
small commands on core's libraries; their right place is where those libraries, the anfs-tool
skill and every builder already are, the kernel, so that a person who extends anfs in their own
source (a builder, by the glossary) gets them without the organisation anfs's source.
