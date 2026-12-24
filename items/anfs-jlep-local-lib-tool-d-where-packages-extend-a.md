---
type: item
id: anfs-jlep
title: "`~/.local/lib/<tool>.d/`, where packages extend a tool"
kind: plan
state: done
unit: agents
alias: [units/agents/06-coordinator/lib-d.md, lib-d]
created: 2026-10-28
closed: 2026-10-28
generated: {by: claude-code, at: "2026-12-15T19:54:12+08:00"}
---

Part of [anfs-604g](anfs-604g-coordinator.md).

# Plan 06: `~/.local/lib/<tool>.d/`, where packages extend a tool

2026-10-28. Decided by the person (option A of three, directories per contributor, only where needed). It fixes two inconsistencies at once: stack/claude's adapter at `~/.local/lib/claude/anfs/` (named backwards, because `~/.local/lib/anfs` is one directory link and nothing can be added inside it), and `~/.local/lib/ppm`, a real directory where core/ppm's own libraries and other packages' extensions are mixed.

## The rule

- **`~/.local/lib/<tool>/` is the tool's own and is always one directory link** (`links: [.local/lib/<tool>/]` in its package.yml), so a library a pull brings is there at once, with no reinstall. Today: anfs, pcm, pmm, ovm; after this plan ppm too.
- **`~/.local/lib/<tool>.d/` is where other packages extend that tool:** a real directory holding one entry per contributing package, a directory named after that package, itself one directory link (`links: [.local/lib/<tool>.d/<package>/]` in the contributor's package.yml). Ownership is the path; every entry updates live.
- **Only where a tool has extensions:** after this plan, `anfs.d` and `ppm.d`. No empty `.d` directories.
- The rule goes in core's AGENTS.md, "Linking (lib/anfs/link.sh)", with the two examples; stack's and anfs-dev's AGENTS.md say where their extensions are.

## The changes

1. **core/ppm:**
   - `package.yml`: `links: [.local/lib/ppm/]`.
   - ppm loads its own libraries from `lib/ppm/` as now, and extensions from `lib/ppm.d/*/*.sh` (sorted; what it sourced from `lib/ppm/*.sh` beyond its own files before). The re-sourcing after an install (`installer.sh`, "Re-source library files a package just stowed into PPM_LIB_DIR", the `.local/lib/ppm/*.sh` case) follows: `.local/lib/ppm.d/*/*.sh`. `PPM_LIB_DIR` stays ppm's own; add one name for the extension directory (e.g. `PPM_EXT_DIR`) rather than reusing it. `implode.sh` removes both.
   - `lib/ppm/shared/` goes: nothing uses it.
   - ppm's comments, help and AGENTS.md sections that say packages contribute to `lib/ppm` say `lib/ppm.d/<package>/`.
2. **stack/ruby:** `home/.local/lib/ppm/ruby.sh` moves to `home/.local/lib/ppm.d/ruby/ruby.sh`; `links: [.local/lib/ppm.d/ruby/]`; its tests (`packages/ruby/tests/default-gems.bats`) follow.
3. **anfs-dev/dev:** `home/.local/lib/ppm/{vm,user,container}.sh` move to `home/.local/lib/ppm.d/dev/`; `links: [.local/lib/ppm.d/dev/]`; their comments ("Stowed to ~/.local/lib/ppm/"), `README.md`, `AGENTS.md`, `tests/roundtrip-macos`, and core's `packages/anfs/tests/work.bats` (it expects `$HOME/.local/lib/ppm/container.sh`) follow. Check anything else that finds a sibling through `PPM_LIB_DIR` (a contributor sourcing another file of its own must now look in its own `ppm.d/<package>/`).
4. **stack/claude:** `home/.local/lib/claude/anfs/{hook,settings}` move to `home/.local/lib/anfs.d/claude/`; `links: [.local/lib/anfs.d/claude/]`. The hook finds core's libraries at `<lib>/anfs` from `<lib>/anfs.d/claude/hook`. `settings` recognises our handlers and statusLine by the new path ending (`/anfs.d/claude/hook`); entries with the old `/claude/anfs/hook` are not its concern (no migration code): the by-hand steps take them out first, with the old `settings remove`. `install.sh`, README, tests, stack's AGENTS.md, and core's mentions (wsm, `sh/wsm.sh`, the wsm README, core's AGENTS.md) follow.
5. **runtime:** `README.md` line ~118 still names core's old `lib/anfs/claude/hook`: point it at stack/claude's adapter.
6. Search every repo in the job for `lib/ppm/`, `claude/anfs`, `PPM_LIB_DIR` and fix what refers to a moved file. The other users of `PPM_LIB_DIR` (stack/op, ssh and git `install.sh`, anfs's `onboard.sh`, the anfs CLI) source ppm's own libraries and stay.

## Rules

- No backward compatibility and no migration code: no fallback to the old paths. The by-hand steps go in the log. Expected: before the merge, the installed (old) `~/.local/lib/claude/anfs/settings remove`; after it, remove the old per-file links (`~/.local/lib/ppm` is a real directory of links, and a real directory blocks the new directory link), then `ppm install core/ppm stack/ruby anfs-dev/dev stack/claude`, check `~/.claude/settings.json` points at `anfs.d/claude/hook` and no longer at `claude/anfs/hook`, `rmdir ~/.local/lib/claude`, restart Claude Code sessions. Write the exact commands, in order, so the coordinator can run them; say which step needs the old ppm and which the new.
- Docs prose: one line per paragraph or bullet.
- Tests use a temp HOME and redirect every `XDG_*`, `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME`, `PPM_*_HOME` and any other state path; PATH holds only stubs and system dirs; ANFS_WORK is never set in a test; never a real claude, harness or podman. Never install, remove or implode against the real HOME, never touch the real `~/.claude/settings.json`. Never print secrets.
- bats: never a bare `wait`; never a mid-test bare `! cmd` (use `not`).
- Run tests with `anfs work run <job> <repo> -- ... </dev/null`.
- Tests to add: ppm loads an extension from `lib/ppm.d/<package>/` and re-sources it after an install; `lib/ppm` installs as one directory link; a contributor's `ppm.d/<package>/` is one directory link; the hook works from `anfs.d/claude/`.

## Known unrelated failure

`core/packages/anfs/tests/events.bats` test 17 fails until 2026-11-02 (fixture dates around "now"; fixed separately). Do not fix it here; say whether it was the only failure.

## Done when

- Core's full suite (`anfs work run <job> core -- packages/anfs/tests/all </dev/null`, last line quoted verbatim) fails at most `events.bats` 17; ppm's own suites are off in `tests/all` only if they already are; stack's ruby and claude suites pass; anfs-dev/dev's bats tests pass if it has any that run without a VM.
- `lib-d-log.md` beside this plan: what moved where, the choices made, the exact by-hand steps.
