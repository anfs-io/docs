---
type: item
id: anfs-ecylx
title: "A launched OpenCode hangs: fnox's wrap blocks on the secrets backend, unseen by a remote person"
kind: bug
state: done
unit_id: 4oxn1ouk65
name: newt
created_at: "2026-12-31T14:48:28+08:00"
closed_at: "2026-12-31T16:12:06+08:00"
generated: {by: claude, at: "2026-12-31T14:48:29+08:00"}
---

# A launched OpenCode hangs: fnox's wrap blocks on the secrets backend, unseen by a remote person

## Report

The person (2026-12-31): Launch agent (OpenCode) in rjayroach/technical; attached from the remote Mac (ssh, `agm session attach rjayroach/technical/1`): the pane shows mise's warning, the start hook's text and cxm's context JSON, then hangs. `agm session logs`: "fnox: ANTHROPIC_API_KEY did not resolve; opencode runs without it". No opencode process runs; a fnox process started at the launch (06:45Z) is still waiting, detached: anfs/fnox's wrap of `opencode` (opencode's meta.fnox.wrap; 10-lib/opencode.sh) blocks on the secrets backend (likely a 1Password approval or unlock on this Mac's screen, which the person, remote, cannot see).

## Fix

1. A launched agent never blocks on secrets: the wrap resolves with a timeout and never prompts when the session was started for the person (agm session create, the ui), saying in the pane what did not resolve and starting the harness without it; a `fnox check` hint.
2. A harness that signs in by subscription (opencode, claude) does not need an API key: the wrap asks for none unless the person declared one for it.
3. The start hook's and cxm's output do not fill the pane before the harness (mise's deprecation warning, the context JSON): they go to the hook's log.
4. The ui's session page shows "starting" until the harness runs, and the reason when it does not.
Tests with fakes (a fnox that never answers; agents never run real fnox or op).

## Log

### 2026-12-31

- state: draft → done (claude)
- Fixed: a launched session never waits on the secrets store; its start stays off its screen; the ui says Starting
  - 1, fnox (extensions 625df05): in a session agm started (ANFS_AGM_SESSION_NAME) the wrapper's fnox calls are bounded (ANFS_FNOX_WRAP_TIMEOUT, default 10s; `--non-interactive`, `get --timeout`, a watcher that ends a fnox 2s past it); a store that does not answer is one line in the pane ("did not answer within 10s; opencode starts without ..."), the rest not asked, and the harness starts. wrap.bats: a fnox that never answers (get, list), one that fails fast.
  - 2, `meta.fnox.own: [<command>]` (fnox's install.sh, `fnox_wrap <cmd> --own`): only `<CMD>__<VAR>` is fetched for it; anfs/opencode declares it. Claude Code declares no wrap: it asks for no key already.
  - 3, agm (kernel 4b254096): `session create --shell` sends the login shell's start-up stderr to the session's start log (`~/.local/state/anfs/tools/agm/starts/<name>.log`); the start hook's text goes there and into the session's outbox, its first input at its first idle (agm session watch), never typed into a shell still starting the harness. mise's deprecation warning: no package sets a default_packages_file (anfs/ruby's went 2026-12-16; nothing in any source, no ~/.default-* file) and it does not reproduce here; whatever an rc prints on stderr is now in the start log, not the pane.
  - 4, `agm session show`: status `starting`, `harness_running` and `why` (the screen's last line) while the harness's process is not in the session; the ui's session page says Starting and its screen below. `why` reaches the ui's hint with the SDK's next build and vendoring (its typed show drops fields it was not built with).
  - Tests: fnox wrap.bats and wraps.bats 30/30 (wraps.bats' trackers moved to ppm's current state path: it failed on main); opencode service and migrate ok, guard.bats 2 fail on main too (node); agm.bats, hooks, message ok; agm ui plugin-test 38/38, RuboCop clean; kernel fix suite: no new fails by name against main (registry 7, isolation 2, path 2, job 1, system 1, rpc-declared 13, settings 16 fail on main too; repo-move 5 fails under agm job run on main as well). fnox's real-fnox suites (scope, precedence, profiles, values, cache) not run: no real fnox for agents.
