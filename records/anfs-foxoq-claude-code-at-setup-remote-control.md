---
type: item
id: anfs-foxoq
title: "Claude Code at setup: Remote Control asked once, anfs's folders trusted by default"
kind: task
state: done
unit_id: 4s0uotm6r0
name: treetop
created_at: "2026-12-31T09:03:16+08:00"
closed_at: "2026-12-31T09:53:36+08:00"
generated: {by: claude, at: "2026-12-31T09:03:17+08:00"}
---

# Claude Code at setup: Remote Control asked once, anfs's folders trusted by default

## Why

The person (2026-12-31), for confetti (anfs-11wbv, Melissa's install on Friday): a Claude Code agent's first run asks "Enable Remote Control? (y/n)" and "Trust this folder?" in its screen; a non-terminal person should meet neither.
- **`anfs setup` asks once whether to enable Remote Control** (use your agents from your phone), in plain words.
- **anfs's folders are trusted by default, not a question**: every organisation's and space's directory (and jobs' worktrees) written into Claude Code's config where it keeps trust.

## What

1. Find, from Claude Code's docs (code.claude.com), where trust and the Remote Control enablement are kept (user settings `remoteControlAtStartup`; the trust state per project, and whether a parent's trust covers its children) and write them by declaration: the anfs/claude package (its install and `agm apply`), shown in the plan and undone by its remove (every change to the machine is a package's).
2. `anfs setup`: the Remote Control question (and its answer in `--answers`); the adapter turns it on per session as rugby-remote builds.
3. New organisations and spaces (wsm install, create) get trusted as they appear.
4. Tests in a temp HOME only; on this Mac the person applies it (their live config).

## Log

### 2026-12-31

- state: draft → done (claude): built, tested and merged (kernel 605660ed, extensions 83fac60); not pushed
- treetop built and merged: setup's phone question, Remote Control at start, anfs's folders trusted
  **Decided:** the person, 2026-12-31 (through the coordinator): `anfs setup` asks only "Do you want to use your agents from your phone?", naming no harness. Setup only collects the answer, into agm's `ANFS_AGM_REMOTE` (on, off); it configures nothing itself. Each harness's package reads it at its install (`ppm install anfs/claude`) and at `agm apply`, and does what its harness needs; a harness with no such feature ignores it. Changing it later and running `agm apply` applies it. Folder trust: by default, no question.

  What Claude Code's docs say (code.claude.com, read 2026-12-31):
  - Trust is kept in `~/.claude.json`, per project: "Holds account details, per-project trust decisions" (https://code.claude.com/docs/en/claude-directory.md; https://code.claude.com/docs/en/settings.md, "a fifth file, `~/.claude.json` ... per-project state such as trust decisions").
  - Writing it by hand is the documented way: "trust it by hand: set `projects["<path>"].hasTrustDialogAccepted` to `true` in `~/.claude.json`, where `<path>` is the repository root, or the folder itself outside a repository" (https://code.claude.com/docs/en/permissions.md, "Project allow rules and workspace trust").
  - A parent's trust: in a repository it is keyed on the git root (a worktree: the main checkout's root); outside one on the start directory, covering subdirectories but not a nested git repository; the home directory's is never saved. But "Trusting a parent folder doesn't count for allow rules or additional directories" (the dialog appears again for those): so each organisation's and space's directory is trusted by itself, with the jobs' root (same page).
  - `remoteControlAtStartup`: "Scope: Any file"; `true` in user settings (`~/.claude/settings.json`) turns auto-connect on; a project's or local `true` is ignored, a `false` honoured; `--remote-control` turns it on for one session (https://code.claude.com/docs/en/settings-reference.md#remotecontrolatstartup; https://code.claude.com/docs/en/remote-control.md, "Enable Remote Control for all sessions").
  - The one-time "Enable Remote Control? (y/n)": the docs say it is asked "until you accept Remote Control's one-time confirmation" and, for a script, "Run `claude remote-control` once in a terminal ... and answer `y`" (https://code.claude.com/docs/en/remote-control.md; https://code.claude.com/docs/en/errors.md, "Remote Control did not start: got no answer"). Where it is kept is not documented, nor writing it: not written.
  - Remote Control needs a claude.ai subscription (Pro, Max, Ultra, Team, Enterprise; not an API key); `claude remote-control` in an untrusted directory without a terminal exits "Workspace not trusted" (https://code.claude.com/docs/en/remote-control.md, Requirements; https://code.claude.com/docs/en/errors.md).

  Done (merged, not pushed): kernel 605660ed (agm: the `phone` step in agm's package.yml, `--phone yes|no`, answers key `phone`, default yes; install.sh's onboard_phone sets `ANFS_AGM_REMOTE` with `agm config set`, then `agm apply` when a harness is installed; agm.env declares it; agm apply hands it to each adapter's hooks sync and check; anfs/agm in onboard-minimal and onboard-full; tests/onboard.bats). extensions 83fac60 (anfs/claude 0.13.0: the settings writer sets `remoteControlAtStartup: true` in `~/.claude/settings.json` while it is on, and trusts every organisation's directory, its jobs' root and every space's directory in `~/.claude.json`, keyed on a git root as Claude Code keys it; what it changed and what was there before recorded in `~/.local/state/anfs/tools/claude-anfs/changes.json`, so `ppm remove anfs/claude`, the setting off and a space gone undo only that; wsm's space.installed and space.removed run it (registered by post_install); `ppm install anfs/claude -n` lists each change; tests/trust.bats).

  Tests (temp HOMEs): claude settings, trust, agm, mcp, failsafe, cc, migrate, hook (hook.bats "wsm.anfs beats ANFS_WSM_ANFS" and guard.bats 4 fail on main too); agm onboard and agm; core onboard.bats 44/44; layering, calls, ownership; `anfs tool validate` agm (only sessions.sh's grammar fail, on main too) and claude: ok.

  Open: Claude Code rewrites `~/.claude.json` while sessions run, so a trust written beside a running session can be lost; `agm installation validate` then says outdated and `agm apply` writes it again. A session started inside a space's clone (a nested git repository) is keyed on that clone, which is not trusted here. `CLAUDE_CONFIG_DIR` is not followed (as the hooks' writer).
- Q1 (a changed setting announced) moved to its own item anfs-rdviw, deferred by the person (2026-12-31): callback locally, event fleet-wide, thought through later. treetop itself unchanged: setup asks, harness packages apply at install and agm apply.
