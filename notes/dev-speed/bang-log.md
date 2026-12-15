# The bare `!` in bats tests: log

2026-10-24/25. Job `bang`, from [slow-log.md](slow-log.md) ("Found", and "Decide: the bare `!`"). Repos core, stack, anfs-dev and docs, branch `bang`. Not pushed; no versions bumped.

## Commits

- core
  - `e4a09ba` tests: `not <command>` for every bare `!` check; `packages/anfs/tests/not.bash`; nats.bats's reader-block check fixed
  - `7e729be` runner.bats: the guard; AGENTS.md, Testing: one bullet on `not`
- stack
  - `9910c77` tests: `not <command>` for every bare `!` check
- anfs-dev
  - `30a28ab` work.bats: `not <command>` for the five bare `!` checks
- docs: this log.

## What changed

- The rule: a line `! command` fails a bats test only as the test's last line (bash's errexit ignores a negated command). `not() { ! "$@"; }` is a plain call, so errexit fails the test wherever it is.
- Last lines: converted too, so every check reads the same way and the guard stays simple (no "is this the last line" logic).
- core: one definition, `packages/anfs/tests/not.bash`. anfs's suites `load not`, the other packages' `load ../../anfs/tests/not`, and wsm's, pcm's and pmm's `helper.bash` load it, so their files (and claude-hook.bats, pcm-local-env.bats, through those helpers) need nothing of their own. listen.bash's own copy is gone. tests/affected follows the load lines: a change to not.bash maps to every file that loads it, helpers followed.
- stack: no shared helper across packages (each package is installed on its own), so obsidian's `helper.bash` defines `not` and the six files with no helper each have their own one-line copy: git/onboard, op/opm, op/ssh-hook, pikvm, remotefs, ruby/default-gems.
- anfs-dev: `packages/dev/tests/helper.bash` defines it.
- Shapes: `! a && ! b` split into two `not` lines (claude-hook.bats, manifest.bats ×3); `a && ! b` split (pmm provision.bats); a pipeline's last part through a process substitution, `not grep -q x < <(a | b)` (events.bats, nats.bats, lease.bats, anfs-dev work.bats).
- Left alone, because they are correct: `! a || b` guards (listener.bats and nats.bats's `! command -v plutil || plutil -lint`, onboard.bats's `! x_detect || return 0`, registry.bats's `! grep ... || bad+=`, work.bats's and ids.bats's `! ... || { ...; return 1; }`), `if`/`while` conditions, `[[ ! -e ]]`, find's `! -name`.

## Lines converted

| Repo | `!` lines | `not` lines after | Files |
| --- | --- | --- | --- |
| core | 120 (incl. 1 `a && ! b`) | 123 (124 at the sweep, the commit message's count; the nats.bats one is a `[[ ]]` now) | 38 (pmm 9, pcm 7 of them) |
| stack | 23 | 23 | 9 |
| anfs-dev | 5 | 5 | 1 |

## Tests that failed once converted

Only one, in all three repos:

- `core/packages/nats/tests/nats.bats:155` (now 155–157), test "ANFS_BUS_LAYERS: a publisher user per layer…". It asserted "the reader's block is unchanged: no publish of anfs.>" with `! sed -n '/user: "reader"/,/^    }/p' server.conf | grep -q '"anfs\.'`. The reader's block always has `subscribe: {allow: ["anfs.>", "_INBOX.>"]}`, so the grep always matched and the check could never pass; as a mid-test `!` it never failed either. Wrong assertion, not a bug: bus.sh writes reader's publish list as `$ANFS_BUS_CONSUMER_API` only (no `anfs.` subject). Fixed: the block's subscribe line is checked, and its publish part (`${block#*publish: }`) has no `"anfs.`, the way the same test checks cnfs's block. Checked that the new form fails on a reader block that publishes `"anfs.x.>"`.

Nothing skipped for you.

## The guard

- core `packages/anfs/tests/runner.bats`, beside the bare-`wait` check: "no test line starts with a bare !". It greps every `packages/*/tests/*.bats` and `*.bash` for a `!` at the start of a command (`^`, `&&` or `;` before it) followed by a word that is not an option, and drops lines with `||` (a guard) and `if`/`elif`/`while`/`until` conditions. A probe file checks it flags `! grep` and `a && ! b` and none of `! a || b`, `if a && ! b; then`, `[[ x && ! -e y ]]`, `not grep`, `find . ! -name`. Run against the tree before this job, it flags 120 lines.
- stack and anfs-dev: neither has a convention suite (stack's tests are per package; anfs-dev's space.bats is about space.yml), so no guard there: left over.

## Tests

Every run was `anfs work run bang <repo> -- <iso> <cmd> </dev/null`. `<iso>` is my script (in this session's scratchpad, `bang/iso`): `env -i`, a new directory per run under the job's TMPDIR with HOME, `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`, `XDG_RUNTIME_DIR` and TMPDIR in it, so every `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME` and `ANFSD_STATE_HOME` derive from them. `XDG_CACHE_HOME` is one temp directory kept across runs (the times file). PATH is a directory of links (bats, yq, bash, git, jq, nats-server, nats, zsh, python3, perl, stow) plus the system's: no claude, harness, podman or anfs on it. `ANFS_WORK` never set. Nothing installed, no service touched. Base runs (to tell old failures from new ones) were in temp clones of the branch heads in the job's TMPDIR.

- core, each converted file alone (22 files outside pmm/pcm): 380 ok, 1 failed (nats.bats, above); after the fix, nats.bats 12/12.
- core, pmm's and pcm's 16 converted files with `ANFS_TESTS_PMM_PCM=1` (their tools stubbed; podman and qemu are not on the PATH): 162 ok, 9 failed, and the same 9 fail in the base clone: none from this job. They are edges.bats 8–13 (cloudflare-tunnel: `lib/anfs/bash.sh` is not in the test HOME), pcm manifest.bats 20 (`machine resize` without -y: status not 1), pcm toolkit.bats 3 (`ANFS_RPC_TOKEN` not in compose's environment), pmm sources.bats 5 (`PMM_INSTALL=validate`: status not 0). Four converted lines sit after a failing line in those tests and so ran in no test: pcm edges.bats 235 and 247, pcm manifest.bats 344, pmm sources.bats 106.
- core, the full suite once at the end (both core commits' tree), `packages/anfs/tests/all --slow`: `895 passed, 0 failed, 63 files (pmm and pcm off), 8 at a time, 110s` (1:52 wall).
- stack, every bats file (`bats <file>`, `ANFS_TEST_LIB` the bang core checkout's lib/anfs): 282 ok, 5 failed, the same 5 in the base clone, none on a converted line: op/ssh-hook.bats 1, 7, 10, 11 (ssh.zsh line 108 calls `zcomp`, which the test's `zsh -f` does not have: "command not found: zcomp" in the output) and tailscale/tsm.bats 25 (`tsm show --yes` is not a usage error any more: core's cli.sh gives every command -y/--yes, registry.bats "every command takes -y and --yes"). Stale since those changes; not this job's.
- anfs-dev, `packages/dev/tests/*.bats`: bash 2/2, hooks 18/18, work 24/24, space 6/6 (all 6 skipped: no runtime beside this checkout to build anfsd from).

## Left over

- A guard in stack and anfs-dev: neither has a convention suite to hold one.
- stack's 5 old failures above (ssh-hook's `zcomp`, tsm's `--yes`), and pmm's/pcm's 9 (their suites are off).
- The same errexit rule hits `a && b` mid-test: when `a` fails, the list fails but the test goes on (only the command after the last `&&` counts). For example core manifest.bats:76 (`has … docs/one.md && has … docs/sub/two.md`) and config.bats:241 (`[ "${lines[0]}" = … ] && [ "${lines[1]}" = j ]`). A grep finds a few hundred `&&` lines in core's tests, most of them setup (`cd … && pwd`) and not checks: they need sorting by hand, and a guard for them is harder than for `!`. Could be a follow-up job.
