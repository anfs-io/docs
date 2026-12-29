---
plan: agents/06-coordinator (polish)
job: coord-polish
created_at: "2026-10-24T14:00:00+08:00"
---

# Log: coordinator polish (five small changes)

The person decided five changes after 06b, 06b2, 06c and the status line. Built on core `f98e452` (the status line, unpushed).

## What changed

**1. Coordinator candidates only at a space's root** (core/anfs `lib/anfs/claude/hook`):

- A session is a candidate for space S's coordinator only when its input's `cwd` is S's directory, the deepest space at or above `cwd`. `~/spaces/lgat` is lgat's candidate, `~/spaces/lgat/next` lgat/next's (not lgat's), `~/spaces/lgat/some-dir` nobody's.
- The space is found by walking up from `cwd`, so the strings match unless `cwd` is spelled with `.` or `..`; then the physical directories are compared (`cd -P`, a builtin: no fork; the directory restored), as the gate does.
- Below the root: no claim, no takeover, no listen, and no process walk (so no `ps` per prompt there). `session-start` prints one line; prompts carry the inbox line as before.
- A holder whose `cwd` later moves below the root (its `.lease` file names this space) stays the holder: its prompts stay silent, Stop re-arms, SessionEnd releases. A holder below the root that lost the lease is told once, as before, and then is a candidate no more (its `.lease` file goes).
- `_hook_claim` returns 76 (not a candidate) before claiming when the session is neither a candidate nor the lease's own holder.

**2. Status line text** (`hook statusline`):

- In a space: `space: <space path> role: coordinator` when the lease names this session and is live (listening or working by its TTL), else `space: <space path> role: none`. A space with no id (no lease possible) prints `role: none`. Outside the spaces, in runs, without `WSM_SPACES_HOME` or input: nothing, as before.
- Still one lease read: no `ps`, no wsm, no yq, no event (the test's marking stubs are kept).
- The wsm README and AGENTS.md say so.

**3. `wsm id --new` records the coordinator policy** (core/wsm):

- For each installed space it gives an id, `wsm id --new` runs install's own helper (`_space_coordinator`), so `coordinator.policy` is written beside the lease at once and `wsm ls` does not say `coordinator outdated`.
- Its output follows the rows: `<space>: coordinator: claude hooks`. Not with `--json` (the rows only).
- A space that is not installed gets no file: `wsm remove` deletes the file only for an installed space, so one written for an uninstalled space would be left behind; `wsm install` records it when the space is installed.

**4. `anfs inbox ls` ends with the count** (core/anfsd `anfs-inbox`):

- After the rows, `N waiting` (`0 waiting` when nothing waits); with `--all`, `N in the last 30 days` (answered and dismissed rows are not waiting).
- Only in the table's aligned form: stdout a terminal, or `ANFS_TABLE=aligned` (table.sh's switch for tests). Never piped, never with `--json`.
- table.sh has no footer convention; this is the first. The wording matches `anfs bus status`'s inbox row (`0 waiting`, `3 waiting (...)`).
- The change is one new function (`_ib_table`) beside `cmd_list` and its last line, plus a help sentence: nothing near the `yq -p json` calls fix-r-20261024-3 is changing.
- Its commit carries `Closes r-20261024-1`.

**5. `anfs report list [--open] [--package PKG]`** (core/anfs `lib/anfs/report.sh`), alias `ls`, declared with `cli_cmd` like every other list (`--help`, completion):

- `ID STATUS PACKAGE TITLE AGE`, read-only, where `ANFS_REPORT_TO` files them.
- A file: its `## r-<date>-<n>` entries in file order (other headings skipped). STATUS as `report status` judges it: from the record when there is one, else from the file's own `Status:` line (an entry filed before the records). PACKAGE from the `Package:` line. AGE in days from the id's date (`3d`). No file: nothing, exit 0.
- github: one `gh issue list --repo <repo> --state all|open --limit 100 --json number,state,title,createdAt,body,comments` on the repo of `--package`'s source (core's by default; the same owner rule as `new`). The state and the last `Fixed in <source> <sha>` comment are judged as `status` does. PACKAGE from the body's `Package:` line. AGE from `createdAt` (`45s`, `12m`, `3h`, `2d`). Oldest first.
- `--open` keeps `open` only (github: `--state open`, so closed issues are not even fetched). `--package` keeps that package's reports.
- `_anfs_report_state`'s judging is split into `_anfs_report_status_of` (a file's Status value), `_anfs_report_fix_of` (a GitHub comment) and `_anfs_report_judge` (open, fixed, available), shared by `status`, `wait` and `list`.
- The list's head is registered in `registry.bats`'s lists that are not of a source's resource.

**Docs**: AGENTS.md (the adapter, the status line, `wsm id --new`, the inbox count, `report list` and its `--json` keys), the wsm README, the anfs README.

**Versions**: anfs 0.2.19, wsm 0.1.13 (and `WSM_VERSION` 0.13.0), anfsd 0.3.3 were already bumped in this unpushed series; the pre-commit hook said so each time and did not bump again.

## Commits (branch coord-polish, not pushed)

| Repo | Commit | What |
| --- | --- | --- |
| core | `45a530e` | anfs: candidates only at a space's root; the status line's `space: ... role: ...`; claude-hook.bats; AGENTS.md; wsm README |
| core | `a332839` | wsm: `wsm id --new` records an installed space's coordinator policy; ids.bats; help, AGENTS.md, README |
| core | `1f67f58` | anfsd: `anfs inbox ls` ends with the count on a terminal; inbox.bats; help, AGENTS.md (`Closes r-20261024-1`) |
| core | `5fa7b0f` | anfs: `anfs report list`; report.bats with a fixture BACKLOG.md and the stub gh; registry.bats; AGENTS.md, README |
| docs | (this) | this log |

## Decisions

1. **Below the root, `session-start` says who coordinates** rather than nothing. The model in that session should know the space has a coordinator and that it is not it, so it does not try to handle the space's events; it is one line, the same one a second session at the root already gets (`anfs: the coordinator of lgat is claude:5a52b1c0 (another session, listening, since 10:00); this session does not listen.`). With nobody holding the role: `anfs: lgat has no coordinator now (a session started at its root, ~/spaces/lgat, becomes it); this session does not listen.`
2. **Candidacy, not holding, is gated on the root.** A holder whose `cwd` moves below the root (Claude Code's Bash `cd`) keeps the role, so it is still released at SessionEnd and re-armed at Stop. Otherwise a holder that changed directory would leave a lease to expire and a listener to die.
3. **The root test is "cwd is the space's directory"**, by string, then by physical directory. Since the space is found from `cwd`, this is the same as "cwd holds the space.yml".
4. **The status line prints for a space with no id** (`role: none`): it is a space, and the line says where the session is.
5. **The inbox count is gated like the table's aligned form** (`ANFS_TABLE=aligned` or a terminal), so a test can see it without a pty; a real pty was checked by hand once with `script` (`0 waiting`; nothing when piped).
6. **`report list` in github mode fits the existing paths**: the owner and repo come from `_anfs_report_owner` and `_anfs_report_source_repo` (as `new`), the judging is `status`'s. So github is in, not file mode only.
7. **A file's records not (yet) in the file are not listed.** The file's entries are the list; a record anfsd has not rendered yet appears once it is. Its status is the record's even when the file's line lags.
8. **Fields between bash and awk/jq are `$ANFS_US`-separated**, not tabs: `read` folds an empty field (PACKAGE) away around tabs.

## Tests

Every run was `anfs work run coord-polish core -- <iso> <cmd> </dev/null`. `<iso>` (a script in the session's scratchpad) runs the command under `env -i` with a fresh HOME, every `XDG_*` (`XDG_RUNTIME_DIR` too) and TMPDIR in a new directory under the job's TMPDIR, so every `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME` and `ANFSD_STATE_HOME` derives from them (the wsm helper redirects them explicitly again). PATH: the system's directories plus links to bats, yq, bash, git, jq and zsh. `ANFS_WORK` was never set. No real claude, gh or report.

- `claude-hook.bats` **17** (2 new, 2 changed): a candidate only at the root (below it: the no-coordinator line, no listen, the inbox line, no claim in a plain directory of the space; `sub/..` claims; the holder named below the root; no takeover of a dead holder below the root; a nested space's root claims its own lease and not the parent's; below the nested root, no claim); a holder below its root (silent prompt, Stop re-arms with the same claim, SessionEnd releases); the status line's `space: ... role: coordinator|none` (holder, other, unknown session, subdirectory, expired, released, no-id space, nested, parent space, dead holder; no `ps`, no wsm).
- `ids.bats` **8** (1 new): `id --new` records `claude task` and `claude hooks` for installed spaces, none for an uninstalled one; `wsm ls` then says `ok`; `--json` is the rows only.
- `inbox.bats` **8** (1 new): `2 waiting`, `3 in the last 30 days`, `0 waiting` (empty spec, no state); piped and `--json` never.
- `report.bats` **38** (2 new, 1 changed): the fixture `tests/fixtures/report-backlog.md` (open, available and fixed text-only entries, one closed by hand, one whose record wins, a heading of the person's skipped), `--open`, `--package`, `--json`, the aligned header, no file, `--help`; github through the stub gh (the one read-only `issue list` call and its arguments, `--state open`, the stack repo for `--package stack/widget`, ages `2h` and `5m`, gh failing is 1). The `--jq` program itself was checked with jq against a sample of gh's JSON (the stub returns its output).
- The touched files together with `claude-settings.bats` and `isolation.bats`: **92 passing**.
- `packages/anfs/tests/all` (pmm and pcm off): a first run **846 passed, 1 failed**: `registry.bats` 42, the new list's head was not among the lists that are not of a resource (fixed in `5fa7b0f`). Then **847 passed, 0 failed**, 60 files, 136 s.
- Not run: a real Claude Code session, real gh, Linux.

## By hand after merge (no migration code)

1. Merge `coord-polish` (core, docs); rebase core on fix-r-20261024-3 if it landed first (its anfs-inbox edits are the `yq -p json` lines; this branch's are `_ib_table` and `cmd_list`'s last line).
2. `anfs src update core`, then `ppm install core/anfs core/wsm core/anfsd`.
3. A session already started below a space's root (a clone) that holds the role keeps it until it ends; the next one there will not claim. Start the coordinator at the root (`wsm cd <space>; claude`).
4. Running sessions show `space: <space> role: ...` at their next status line update.
5. `anfs report close r-20261024-1 --commit <the merged sha of 1f67f58>` if the closing is not done by the merge flow.
6. Try `anfs report ls --open` and `anfs inbox` at a terminal.

## Open questions

1. **A holder whose `cwd` moves into a nested space** (`cd next` from lgat's root) is seen in next's space by the hook: Stop does not re-arm lgat's listener and SessionEnd does not release lgat's lease (it expires by TTL, or a new root session takes it as dead after the process ends); at next's root it is even a candidate for next, and its `.lease` file is per session, not per space. This predates this job. **Recommendation:** accept; if it shows, have `session-end` and `listen` use the space the `.lease` file names rather than `cwd`'s.
2. **Whether Claude Code's hook `cwd` follows a Bash `cd`** is not verified (no real session). Decision 2 covers both answers.
3. **`report list` in github mode lists every issue of the repo** (the newest 100), not only those `anfs report` filed. **Recommendation:** accept (the repos' issues are bug reports); a label on `new` would allow `--label` filtering later.
4. **A file's AGE is in days** (the id carries only the date). **Recommendation:** accept.
