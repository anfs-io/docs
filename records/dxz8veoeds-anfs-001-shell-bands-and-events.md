---
type: document
kind: adr
id: dxz8veoeds
name: anfs-001-shell-bands-and-events
title: "ADR anfs-001: Shell load-order bands and in-shell events"
created_at: "2026-12-11T13:35:43+08:00"
status: accepted
decision_makers: ["Roberto, with Claude"]
---

# ADR anfs-001: Shell load-order bands and in-shell events

**Status:** Accepted
**Date:** 2026-12-11
**Authors:** Roberto, with Claude

## Context

Packages increasingly extend each other inside the shell: op adds the service account token to
`ssh`, ghostty adds terminfo to `ssh`, and the next one (fnox) has packages give their tools
secrets on demand: `gh` gets `GH_TOKEN`, nvim gets avante's key, without putting either into the
shell's environment. Each of these needs the same few things: a place to load from, a guarantee
that the extended tool is defined first, a way to register, and a way for the tool to call what
registered. Today every case does this its own way.

What an inventory of all sources found (33 extension points; the ones that matter here):

| Mechanism | Where | Problem |
|---|---|---|
| `ssh_register <fn>` + `~/.config/zsh/ssh/*.zsh` | stack/ssh `ssh.zsh` | its own registry code; zsh-only (`$+functions`, `(Ie)`, `functions[...]=`); hook files load after `ssh.zsh` only because `.` sorts before `/` in zsh's `**` glob; bash gets no ssh hooks at all |
| `anfs_callback_register <tool> <name> <handler>` | core `lib/anfs/callbacks.sh` | sound, shared, cross-process (ppm, wsm emit); but every listener gets every event, names mix orders (`anfs_callback_register`, `anfs_callbacks_run`, `ppm_register_callback`) |
| `anfs_emit <type> <subject>` | core `lib/anfs/events.sh` | writes the durable CloudEvents log (anfsd moves it onto the bus); nothing else; becomes `anfs_publish` (§2) |
| snippet loading `$ZSH_CONFIG/**/*.zsh`, `.bashrc`'s two-level glob | stack/zsh, stack/bash | order is whatever the sort gives; zsh and bash order differently; `zcomp`, `os`, `load_conf` called unguarded and working because `aliases.zsh` sorts first |
| fnox package secrets `~/.config/fnox/*.toml` (`gh.toml`, rjayroach's `rjayroach/*.toml`) | rjayroach | nothing loads them: fnox reads only `config.toml`, its `import` takes explicit paths (no globs, a missing file is an error) |

`records/b0oglj82jg-shell-sort.md` (proposed, never implemented) already designed the load-order half:
numbered phase bands. Nothing designed the other half: how one package hooks into another at
runtime.

Constraints: anfs is shell-agnostic (zsh and bash 5.2, the floor; only the
bootstrap set stays on 3.2, and none of this is in it), so shell code uses what bash and zsh
share: their associative arrays differ in syntax, so none; configs move forward (no compatibility shims); the layering
and `ppm move` rules in `shell-sort.md` §1.4 hold.

## Decision

### 1. Adopt the bands from `records/b0oglj82jg-shell-sort.md`

As written there (§2, §3, §5), with this ADR's additions:

| Band | Holds |
|---|---|
| `00-env` | exports, PATH |
| `10-lib` | functions others call at load time, definitions only: `zcomp`, `load_conf`, `os`, `zsrc`, **the event functions (§2)** |
| `20-tools` | per-tool setup, guarded on `command -v` |
| `30-ui` | keys, prompt, interactive aliases |
| `80-user` | personal redefinitions that must run last |
| `90-local` | machine-local, uncommitted |

The same bands in `~/.config/sh/`, `zsh/` and `bash/`; every file one level deep; the rc loads
tier-major (`sh/*/*.sh`, then `<shell>/*/*.<shell>`), so zsh and bash load in the same order.
Within a band, order must not matter. The `ssh/` subfolder goes away (its files become
`20-tools/` files that register for an event, §2). `ppm shell order|doctor` (§2.4 there) is
deferred: useful, not needed for this.

### 2. In-shell events: `anfs_on` / `anfs_emit`

A small library in core/anfs, `~/.config/sh/10-lib/anfs-events.sh`, written in the subset bash
5.2 and zsh share:

```sh
anfs_on   <event> <function>         # register; idempotent; runs in registration order
anfs_off  <event> <function>         # unregister
anfs_emit <event> [args...]          # call each handler with args
anfs_emit --once <event> [args...]   # the same, and remember it happened: a later anfs_on
                                     # for this event calls its handler at once
anfs_on   --list [event]             # what is registered, for debugging
```

- **Event names** are `<tool>.<event>`, in the event log's style (`package.installed`):
  `<verb>ing` fires before the action, `<verb>ed` after it (Rails' `before_`/`after_`).
  `ssh.connecting`, `ssh.disconnected`, `fnox.loaded`.
- **Before-events can change or stop the action.** A handler runs in the firing function's scope,
  so it can append to that function's local variables (dynamic scope, which bash and zsh both
  have; `arr+=(x)` and `"${arr[@]}"` work in both). A non-zero return from a handler of a
  `<verb>ing` event stops the remaining handlers and `anfs_emit` returns that status; the tool
  decides whether that aborts. After-events run every handler and ignore failures.
- **`--once` makes load order irrelevant.** A tool fires `<tool>.loaded` once, at the end of its
  own snippet. A package that registers before that is called when it fires; one that registers
  after is called immediately. A package can register for a tool that is not installed: the event
  never fires and nothing happens, so registration needs no guard.
- **Handlers are shell functions.** Storage is one plain variable per event holding the function
  names (no associative arrays); the implementation splits it the same way in both shells.
- **Naming:** `anfs_emit` is the in-shell, synchronous call. Today's `anfs_emit`, which only
  writes the durable event log that anfsd publishes to the bus, is renamed `anfs_publish`
  (not `anfs_log`: `anfs_log_*` in `log.sh` is the diagnostic log). Neither replaces the other:
  emit reaches handlers in this shell now, publish reaches other processes and agents later.
  There is no `anfs_subscribe`: what receives published events needs something that keeps
  running, and that already exists as anfsd's `dispatch:` rules, `wsm listen`, `anfs events
  follow` and NATS consumers.

### 3. Cross-process callbacks keep their mechanism, and get the same vocabulary

`anfs_callback_register` (persisted in `$ANFS_STATE_HOME/callbacks/<tool>.yml`, handlers run in
subshells) is the right design for ppm and wsm, which run as separate processes. It gets:

- consistent names, tool-thing-verb throughout: `anfs_callback_register`, `…_unregister`,
  `…_emit` (was `anfs_callbacks_run`), `…_list` (was `anfs_callbacks_ls`);
- no per-tool wrappers: `ppm_register_callback`/`ppm_unregister_callback` go, and packages call
  `anfs_callback_register ppm "$PPM_CURRENT_PACKAGE" <fn>` (what the wrapper did, plus a
  migration from the old `installed/callbacks.yml`, which goes too). What stays ppm's is how its
  handlers run (`ppm_callback_invoke` sources the package's `install.sh`), and that is keyed on
  the tool name, not on how the handler was registered;
- an optional per-event filter, `anfs_callback_register <tool> <name> <handler> --on <event>...`,
  with event names in the same `<tool>.<verb>ed` style.

This part is its own step (Migration step 7): it touches core's persisted registrations and every
listener's `$1` branch, and nothing in steps 1-6 needs it.

### 4. First users

- **ssh** (stack/ssh): `ssh()` moves to `sh/20-tools/ssh.sh`, portable; it fires
  `ssh.connecting "$@"` (handlers append to `ssh_opts`, `ssh_env`) and `ssh.disconnected` (replaces
  the `ssh_cleanup` list). It still chains to an `ssh` defined before it (Ghostty's).
  `ssh_register` is removed.
- **op** (stack/op): `_op_ssh_hook` registers with `anfs_on ssh.connecting`; ghostty's hook and
  restore with `ssh.connecting` / `ssh.disconnected`. bash gets ssh hooks for the first time.
- **fnox** (stack/fnox), the secrets owner:
  - package secrets live in `~/.config/fnox/<package>.toml` (`git.toml`, `nvim.toml`), shipped by
    the user's layer of that package: values (references), with `env = "exec"` so the shell hook
    never exports them. Ordinary ppm layering: the highest-priority source's file wins;
  - fnox's snippet lists them and writes `$XDG_STATE_HOME/fnox/config.toml` (an `import` of the
    shipped `~/.config/fnox/config.toml` and every other `~/.config/fnox/*.toml`), only when the
    list changes, and exports `FNOX_CONFIG_DIR` there (a generated file is state, not config);
  - it defines `fnox_wrap <command> <VAR>...`, which defines
    `<command>() { fnox exec --only <VAR>... -- <next> "$@"; }` (chaining to an existing function
    of that name, else `command <command>`; warning once and running without the secret if fnox
    cannot resolve it), then runs `anfs_emit --once fnox.loaded`;
  - tool packages register what their tool reads: stack/git `anfs_on fnox.loaded _git_secrets`
    with `_git_secrets() { fnox_wrap gh GH_TOKEN; }`; stack/nvim the same for
    `AVANTE_ANTHROPIC_API_KEY`. Without fnox installed, `gh` stays plain `gh`.
  - the `gh()` function in git.zsh and the `gh.toml` paths in git's and op's onboarding go.

## Consequences

**Positive**
- One way to extend another package's shell behaviour, in both shells; no per-tool registry code,
  no "is X loaded yet" guards, no sort-order tricks.
- Secrets reach only the command that needs them, from any directory, cached by the fnox daemon;
  a project's `fnox.toml` still overrides them there.
- Event names read the same in the shell, in callbacks and in the event log.

**Negative**
- Moving every snippet into a band touches most packages (mechanical `git mv`, incremental; the rc
  accepts both shapes meanwhile).
- Handlers that change the firing function's variables rely on dynamic scope: powerful, implicit.
  Each before-event documents the variables its handlers may change.
- Wrapped commands only exist in interactive shells: scripts, GUI apps and cron calling `gh` get
  no secret. If that matters later, `fnox_wrap` can generate small executables in `~/.local/bin`
  instead of functions.

**Risks**
- Word splitting and array indexing differ between bash and zsh: the library is tested under
  both (bats, run with each shell), not just written for both.
- `fnox exec --only` and the generated `import` list are fnox 1.52 behaviour; the fnox package
  declares `latest`, which is what we want, and its tests should catch a change.

## Migration

Each step is its own commit and leaves a working shell.

1. **rc loops accept bands**: stack/zsh `.zshrc` and `zsrc`, stack/bash `.bashrc` load
   both shapes. Within a tier: `00-env/`, `10-lib/`, then top-level files (standing in for
   `20-tools/` until they move), then the other bands. Top-level first would load unmigrated
   snippets that call `zcomp` before `10-lib/` defines it.
2. **`anfs_emit` becomes `anfs_publish`** in core and its callers (lease, report, sources, ppm's
   installer, wsm and stack/claude tests, runtime's README and e2e), so the name is free.
3. **`10-lib`**: core/anfs `anfs-events.sh` with bats tests under bash and zsh; stack/zsh's
   `aliases.zsh` into `10-lib/`.
4. **ssh, op, ghostty** onto events (§4), portable; tests (op's `ssh-hook.bats` updated).
5. **fnox**: the generated config, `fnox_wrap`, `fnox.loaded`; git and nvim register; rjayroach's
   files move to `~/.config/fnox/<package>.toml` with `env = "exec"`; the gh wrapper and `gh.toml` paths go; stack/fnox gets an AGENTS.md
   describing the secrets model (user layer, project layer, remote via op).
6. **The rest of the snippets into bands**, one package at a time; then tighten the rc to
   `*/*.sh` only and drop guards that only covered ordering.
7. **Callback vocabulary** (§3), in core: renames, `--on`, psm and wsm call
   `anfs_callback_register` directly.
8. **Docs**: core AGENTS.md "Shell Integration" (bands, events) and "Callbacks"; mark
   `records/b0oglj82jg-shell-sort.md` as adopted by this ADR.

## Not covered

Data-merge directories (nvim `plugins/*`, mise `conf.d`, `~/.ssh/config.d`), pcm/pmm providers
and onboarding steps work as directories and are left alone. Secrets on remote hosts work as
today (ADR op-001): the same files are installed there and resolve through the forwarded service
account token, for references in vaults that token can read.

## Addendum (2026-12-12): band-major loading, `ANFS_SHELL`, `anfs_complete`

Decided with the person for `records/anfs-jg01-portable.md` (its plan and log). §1 is left as
written; this changes it in three places.

**Band-major, not tier-major.** The rc loads, for each band in order, `sh/<band>/*.sh` and then
`<shell>/<band>/*.<shell>`: `sh/00-env`, `zsh/00-env`, `sh/10-lib`, `zsh/10-lib`, and so on.
§1's tier-major order (the whole `sh/` tier, then the whole `<shell>/` tier) is replaced.

- Needed, not taste: moving our aliases from `zsh/20-tools` to `sh/20-tools` under tier-major
  would load them before oh-my-zsh (`zsh/10-lib`), and an oh-my-zsh plugin alias of the same name
  would beat ours, where it had lost before. oh-my-bash (`bash/10-lib`) has the same problem.
- The band says when a file loads, across tiers. A later `sh/` band can use what an earlier
  `<shell>/` band set up (mise activated in `00-env`, for every `20-tools` guard).
- Nothing new is allowed: §1's "within a band, order must not matter" already forbids a `sh/` file
  calling, as it loads, a function a `<shell>/` file of its band defines.

**One file by default.** A package's shell code is `sh/<band>/<pkg>.sh`. A `zsh/` or `bash/` file
is only for code that won't parse in the other shell (bash parses a whole file, so a zsh glob
qualifier fails it even on a branch never taken). A line or two branching on the shell is fine
inside a `sh/` file.

**Two helpers for the one-word differences:**

- `ANFS_SHELL` (`zsh` or `bash`) is set by each rc in its base-environment block, a shell variable,
  not exported. One line then serves both shells: `eval "$(mise activate "$ANFS_SHELL")"`.
- `anfs_complete <cmd> [args...]` (core/anfs, `sh/10-lib/anfs-shell.sh`) replaces `zcomp`, which was
  zsh-only and stack/zsh's (no shim left). It runs `<cmd> <args...> $ANFS_SHELL` (no args: `<cmd>
  completion $ANFS_SHELL`) and caches the output with `zcomp`'s staleness rules, in
  `$PPM_FPATH/_<cmd>` in zsh and in `$XDG_CACHE_HOME/bash/completions/<cmd>` in bash, where it is
  sourced unless `complete -p <cmd>` already has one. An absent tool does nothing.
- `os` and `load_conf` move to the same file from stack/zsh, so core's `mconf` and `sconf` work in
  bash and core no longer borrows from a package repo. §1's band table lists `zcomp` in `10-lib`:
  read `anfs_complete`. `zsrc` stays stack/zsh's (zsh's reload); bash's is `_ppm_shell_reload`
  sourcing `.bashrc`.
