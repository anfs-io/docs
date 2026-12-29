---
plan: agents/06-coordinator (lib-d)
job: lib-d
created_at: "2026-10-28T14:00:00+08:00"
---

# Log: `~/.local/lib/<tool>.d/`, where packages extend a tool

The plan is `lib-d.md`. Built on core `5086dba`, stack `b6d9458`, anfs-dev `832d41a`, runtime `18e7c79`, docs `38ac47f`.

## What moved where

| From | To |
| --- | --- |
| core/ppm: `~/.local/lib/ppm`, a real directory of per-file links (ppm's own and other packages') | `links: [.local/lib/ppm/]`: one directory link into core/ppm, ppm's own only |
| stack/ruby `home/.local/lib/ppm/ruby.sh` | `home/.local/lib/ppm.d/ruby/ruby.sh`, `links: [.local/lib/ppm.d/ruby/]` |
| anfs-dev/dev `home/.local/lib/ppm/{container,user,vm}.sh` | `home/.local/lib/ppm.d/dev/`, `links: [.local/lib/ppm.d/dev/]` |
| stack/claude `home/.local/lib/claude/anfs/{hook,settings}` (installed as a real `~/.local/lib/claude/anfs/` of two links) | `home/.local/lib/anfs.d/claude/`, `links: [.local/lib/anfs.d/claude/]` |
| core `paths.sh`'s `anfs_lib_files <name>` (lib/ppm's files, each the job's copy) | `anfs_lib_ext <name>`: each `<name>.d/<package>` directory, as `anfs_lib_dir` maps it under `ANFS_WORK` |

- ppm (`bin/ppm`): `PPM_LIB_DIR` stays `~/.local/lib/ppm` (ppm's own); new `PPM_EXT_DIR`, `~/.local/lib/ppm.d`. It sources `$(anfs_lib_dir ppm)/*.sh`, then each `anfs_lib_ext ppm` directory's `*.sh` (by package, then file). A file directly in `ppm.d`, or one in a subdirectory of a contributor's directory, is not sourced.
- `installer.sh`'s `_reload_stowed_libs` re-sources what an install just linked under `.local/lib/ppm.d/`: a directory link `ppm.d/<package>` (its `*.sh`), or a `ppm.d/<package>/*.sh` file. Nothing under `.local/lib/ppm/` is re-sourced any more (it is ppm's own, loaded at start).
- `implode.sh` lists and deletes `PPM_EXT_DIR` beside `PPM_LIB_DIR`.
- The hook finds core's libraries as `${BASH_SOURCE[0]%/anfs.d/claude/hook}/anfs` (else `~/.local/lib/anfs`), the settings script as `%/anfs.d/claude/settings`. The written hook path is `$ANFS_LIB_ROOT/anfs.d/claude/hook`; ours are the handlers whose command matches `/anfs[.]d/claude/hook$` and the statusLine whose command ends in that path (optionally quoted) and `statusline`. An entry at the old `/claude/anfs/hook` is not ours: kept by install and remove (a test says so), so the by-hand step takes it out first.
- `lib/ppm/shared/` is not in any repo: it is an empty real directory in the live install, created by something long gone. It goes with the real `~/.local/lib/ppm` in the by-hand steps.
- Docs: core AGENTS.md "Linking (lib/anfs/link.sh)" has the rule (`<tool>/` always one link, `<tool>.d/<package>/` per contributor, only where a tool has extensions, the ppm.d and anfs.d examples, a contributor's siblings in its own directory); "Declared Resources", the re-sourcing and load order, "Key Files", "Running a job's code", "Lib Structure", the library sourcing paragraph, the claude mentions. Core's ppm README, wsm README, `sh/wsm.sh` and wsm's coordinator comment name `anfs.d/claude/hook`. stack AGENTS.md: where a stack package extends a tool (ruby, claude), and the adapter's paths. anfs-dev AGENTS.md (Layout), dev README, the three files' headers, `package-meta.sh`'s comment. runtime README line 118: stack/claude's adapter.

## Choices the plan left to me

1. **`PPM_EXT_DIR`** for `~/.local/lib/ppm.d`, as the plan suggested; `PPM_LIB_DIR` keeps meaning ppm's own. The other users of `PPM_LIB_DIR` (stack/op, ssh, git `install.sh`, anfs's `onboard.sh`, the anfs CLI) source ppm's own libraries and are unchanged.
2. **`anfs_lib_ext` replaces `anfs_lib_files`** in core's `paths.sh`, generic over a tool name like `anfs_lib_dir`, rather than a loop private to ppm: `ANFS_WORK` mapping stays in one place, and a job with anfs-dev runs anfs-dev's copy of `ppm.d/dev`. `anfs_lib_files` had no other user and its "file only the job has" case is gone with the per-file layout (a new file in a contributor's job copy is in that directory).
3. **Load order**: ppm's own first, then extensions. Before, one alphabetical glob mixed them (`container.sh` before `core.sh`).
4. **The reload** takes a contributor's directory link (the rule) and also a file under `ppm.d/<package>/` (a contributor that lists its files one by one still works); it skips anything deeper.
5. **Tests**: core `packages/ppm/tests/extensions.bats` (new, 3): an extension in `ppm.d/<package>/` is one directory link, its handler runs in the same `ppm install` that links it (`greet` depends on `ext`'s `ppm_resource_greeting`), its command is there at the next start after ppm's own libraries, a file the source gains is there with no reinstall, remove takes the link; only `ppm.d/<package>/*.sh` is sourced; `core/ppm` installs `lib/ppm` as one relative directory link (tracked as one path), and a real directory there is in the way. The first test fails with the old `_reload_stowed_libs` (checked). core `work.bats`: the HOME is laid out with `lib/ppm` and `ppm.d/{dev,ruby}` as links; `anfs_lib_ext ppm` with and without a job (the job's anfs-dev copy, stack's installed). stack: `settings.bats` +1 (old-path entries and statusLine untouched), `hook.bats`'s gate test runs a copy at `<lib>/anfs.d/claude/hook` and proves it sources `<lib>/anfs` (fails with the old strip pattern), `helper.bash` links `anfs.d/claude` as one link; `default-gems.bats` +1 (the package declares `ppm.d/ruby/` and it holds only `ruby.sh`), and its setup now sets every `XDG_*` under the temp HOME and its PATH is the stub and the system's.
6. **roundtrip-macos** gains one check, `~/.local/lib/ppm` is a link; its bootstrap check names ppm's own files, still right through the link.
7. Each repo one commit.

## Tests

Every run was `anfs work run lib-d <repo> -- <cmd> </dev/null`. The tests use a temp HOME with every `XDG_*` (and the anfs, wsm, anfsd and ppm homes) under it; `ANFS_WORK` is never set in one; PATH is stubs and system directories; no real claude, harness, tart or podman ran; nothing was installed against the real HOME.

- core, `bats packages/anfs/tests/work.bats` (while working): 14 tests, 0 failures, 5.5 s wall.
- core, `bats packages/ppm/tests/extensions.bats` (while working): 3 tests, 0 failures, 2.4 s wall; test 1 fails with the old `_reload_stowed_libs` (checked).
- core, `bats packages/ppm/tests` (while working): 92 tests, 0 failures, 40.5 s wall.
- core, `packages/anfs/tests/all` (after the core commit): `888 passed, 1 failed, 64 files (pmm and pcm off), 8 at a time, 81s` (wall 1:23.01). The one failure is `events.bats` 17 ("anfs events ls: --type ..., --after"), the known date-dependent one; nothing else failed. ppm's suites are on in `tests/all`, as before.
- stack, `bats packages/claude/tests packages/ruby/tests`: 41 tests, 0 failures, 43.7 s wall (against the job's core beside it). The `Killed: 9` lines are the hook tests' teardown, as before.
- anfs-dev, `bats packages/dev/tests`: 51 tests, 0 failures, 0 skipped, 41.2 s wall (none needs a VM).
- Not run: a real Claude Code session, Linux, the round trips, any install against the real HOME.

## Rehearsal of the by-hand steps

The steps below were rehearsed once in a scratch HOME (not a test, not committed): the three repos at their base commits (`git archive`) as its sources, installed by the old ppm (`lib/ppm` a real directory of links with an empty `shared/`, `~/.local/lib/claude/anfs/` of two links, six adapter entries in its `~/.claude/settings.json`), then step 2's sources replaced by the job's commits, then steps 3 to 6. Results: between the update and step 3 the new ppm runs from the old real directory (`ppm list` fine, the dangling extension links skipped); after step 4, `lib/ppm` is one link, `ppm.d/{dev,ruby}` and `anfs.d/claude` one link each, the trackers hold one path for each, the old links in `~/.local/lib/claude/anfs/` were taken away by the reinstall (that directory left empty, so step 6's `rmdir` works), `ppm help` lists `container`, `user` and `vm`, the settings file has 6 entries at the new path and 0 at the old, `settings status` is `ok`; no source was written to. In the scratch HOME, stack/ruby and anfs-dev/dev were installed with `-c -s` (their hooks need a real mise and git; stack/go is not a dependency there), which the real install does not need.

## By hand after merge (no migration code)

Order matters for two reasons: the old adapter's entries in `~/.claude/settings.json` are taken out only by the old `settings` (the new one does not own them), and `~/.local/lib/ppm` is a real directory, which blocks the new directory link. No step needs the old ppm; step 1 needs the old stack checkout (before the update); steps 4 and 5 need the new ppm.

1. **Before the update** (the old stack/claude, still at `~/.local/lib/claude/anfs/`): `~/.local/lib/claude/anfs/settings remove`. It prints `claude settings: stack/claude's hooks (and status line) taken out of ~/.claude/settings.json` (or nothing when they are not there).
   - Already updated? Take them out with jq: `f=~/.claude/settings.json; jq '.hooks |= (map_values(map(.hooks |= map(select((.command // "") | test("/claude/anfs/hook$") | not))) | map(select(.hooks | length > 0))) | with_entries(select(.value | length > 0))) | if ((.statusLine.command // "") | test("/claude/anfs/hook.?[[:space:]]+statusline$")) then del(.statusLine) else . end | if .hooks == {} then del(.hooks) else . end' "$f" > "$f.new" && mv "$f.new" "$f" && chmod 600 "$f"`.
2. Merge `lib-d` (core, stack, anfs-dev, runtime, docs); rebase first if main moved. Then `anfs src update core stack anfs-dev`. ppm still runs: the new one reads its own libraries from the old real directory and skips the now dangling extension links.
3. Replace the real `~/.local/lib/ppm` (ppm's per-file links, the old extension links and the empty `shared/`) by the directory link core/ppm declares, in one line so ppm is never without its libraries: `rm -rf ~/.local/lib/ppm && ln -s ../share/anfs/sources/core/packages/ppm/home/.local/lib/ppm ~/.local/lib/ppm` (`rm -rf` on a directory of links removes the links, never what they point at).
4. `ppm install core/ppm stack/ruby anfs-dev/dev stack/claude` (the new ppm). Expect `claude settings: written (~/.claude/settings.json: the coordinator's hooks and the status line)` from stack/claude. The reinstall takes away the old per-file links in `~/.local/lib/claude/anfs/` and the trackers' old paths.
5. Check: `ls -l ~/.local/lib ~/.local/lib/ppm.d ~/.local/lib/anfs.d` shows `ppm` a link, `ppm.d/{dev,ruby}` and `anfs.d/claude` links; `grep -c /anfs.d/claude/hook ~/.claude/settings.json` is 6 (5 with your own statusLine), `grep -c /claude/anfs/hook ~/.claude/settings.json` is 0; `~/.local/lib/anfs.d/claude/settings status` says `claude settings: ok (~/.claude/settings.json)`; `ppm help` lists `container`, `user` and `vm`.
6. `rmdir ~/.local/lib/claude/anfs ~/.local/lib/claude` (both empty after step 4).
7. Restart open Claude Code sessions: they keep the old hook command until restarted, and the old hook file is gone, so their hooks fail until then. A coordinator lease they held is taken over as usual.
8. A composed statusLine of your own that ran `~/.local/lib/claude/anfs/hook statusline` must now run `~/.local/lib/anfs.d/claude/hook statusline`.

## Open questions

1. **Historical docs name the old paths**: the logs and plans under `units/` (to-stack, anfs-key, linker, config and others) and `notes/` say `lib/ppm/` or `claude/anfs`. Left as they are: they record what was true then.
2. **`ppm install` of a package that declares nothing about `ppm.d` but ships files there** (a contributor without `links:`) still works (per-file links in a real `ppm.d/<package>/`, re-sourced and loaded), but breaks the rule silently. **Recommendation:** accept for now; a later polish could make `ppm install` warn when a package ships `.local/lib/<tool>.d/<package>/` without the directory link, or a file directly in `<tool>/` that is not the tool's own package.
3. **An emptied `ppm.d`** (every contributor removed) stays as an empty directory: `ppm remove` prunes no directories (as `~/.local/lib/claude` was left before). **Recommendation:** accept; `ppm implode` deletes it.
4. **A higher-priority source can no longer replace one of ppm's library files** (ppm's README said any file could be): `lib/ppm` is one link now, like `lib/anfs`. **Recommendation:** accept, it is the plan's rule; overriding a library file was never used.
