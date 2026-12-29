---
type: item
id: anfs-ov2uo
title: "Release gate: unbacked claims, and the leftovers of chorus"
kind: plan
state: draft
unit_id: report
tags: [opening-night]
name: dingo
created_at: "2026-12-23T21:27:01+08:00"
generated: {by: claude-code, at: "2026-12-23T21:26:38+08:00"}
---

# Release gate: unbacked claims, and the leftovers of `chorus`

Found by the 0.51.0 release's gate (`vrm gate anfs`, 2026-12-23), which stopped on four blocking
`claim` findings. The person chose to waive the gate once for 0.51.0 (`gate.waits: none` for that
freeze, then back to `blocking`) and to file this for the fix.

## What the gate found

rsm's reconcile (`packages/rsm/home/.local/lib/rsm/report.sh`, `claim`) asks of every item done in
the window for one commit, in the release's repos, whose trailer names it. Four items are done,
and their work is real, but no such commit exists:

1. anfs-t0r8s (organisations as the namespace): built in kernel 99479fb8, whose only trailer is
   `Dsm-Item: anfs-25m4x` (the message names t0r8s).
2. anfs-gnla6 (setup needs stm): fixed in homebrew-tap 1336444, trailer `Dsm-Item: anfs-zx2g6`;
   then superseded by anfs-core in anfs-k61py. The tap is not a window repo either.
3. anfs-anre3 and anfs-z4sd7 (every organisation's `.anfs` brought up to date): done in
   lgat-io/.anfs 42f385b, cnfs-io/.anfs 22c6871, rws-io/.anfs fea348f and maxcole/.anfs da0d340,
   repos the gate never reads. z4sd7 lists them in its text.

Minor findings of the same run: 23 commits with no trailer (kernel bf43288b 2de628fb e2eaefd7
50c6a11f f093f60a 20c78235 d90c17ff 899dfe89; extensions bec110e 18a9b12 1342270 6b3c1a4; anfs
88791e8 7493714; docs 0d1a608 9213d18 c15b283 fb776b9 cfee2d0 05584d2 90894bb 0e5b251 5fc5400),
and 5 items shipped with no document changed (anfs-1whd, anfs-2bqah, anfs-4uh9n, anfs-avjd,
anfs-lwwy7).

## The causes

- A slip of the workflow: a commit that serves two items carries one trailer. rsm already reads
  every `Dsm-Item:` line of a commit (`lib/rsm/facts.sh`, `_RS_JQ_EVIDENCE`), so a second trailer
  would have backed t0r8s and gnla6.
- A blind spot of the gate: work in a repo outside the release's parts (another organisation's
  `.anfs`, the tap). The store's `commits-map.tsv` (`DSM_MAP_FILE`) maps commits from before dsm,
  in the store's own repo only.
- No check at commit time: the untrailered commits accumulate until release day.

## The fixes for good

1. At commit time: core's git hook runner (kernel AGENTS.md "Git hooks") gets a commit-msg piece
   that warns, in a repo a space governs, when a commit has no `Dsm-Item:` (a warning: never a
   refusal, a hook fails open).
2. The rule, written where agents read it: the dsm skill says one `Dsm-Item:` line per item a
   commit serves.
3. Evidence from elsewhere: `commits-map.tsv` takes `<repo> <sha> <item>` rows for any repo (a
   command writes them: `dsm attach <item> <repo> <sha>`), and rsm reads them as evidence; or rsm
   reads an item's own list of commits. One of the two, the person to choose.
4. Before release day: `dsm state <id> done` warns when no commit backs the item yet, and rsm's
   reconcile runs on a schedule (a space's report), so the gate meets no surprise.

5. The release waits on what it watches, not on a URL: today `vrm freeze` polls a part's release
   asset (`releases_to.sums`) every 30 s for `VRM_WAIT_TIMEOUT` (3600 s). In 0.51.0, runtime's
   workflow failed after 71 s (13:28:46 to 13:29:57 UTC) and the freeze waited the full hour for a
   file that never came. vrm watches the workflow run the tag started instead (GitHub's API shows
   its status without a login for a public repo) and stops at once when it fails, naming the
   failing job and step and the run's link; the asset is waited for only after the run succeeds.
6. Each part's CI is green before vrm tags it: runtime main's own CI had failed (run
   51243828011, 04:06 UTC) before the release tagged it. The gate (or `freeze`, before each
   tag) reads the part's last CI run on its branch head and stops on a failure (asked first; `-y`
   tags anyway, recorded in the release's record).

**Decided:** (the person, 2026-12-23) fix 3 is not built: work committed in another organisation's
repos happens only while anfs is under heavy development; tight boundaries between organisations
will end it, and soon a commit into another organisation's repo will be flagged with a warning.
The gate stays as it is; for a heavy development spell it is overridden with a yes: `vrm gate`
on blocking findings asks to go on (a terminal; `-y` without one), and the release's record
says it was overridden and which findings, instead of editing `gate.waits` in release.yml.

## The leftovers of `chorus`

`chorus`'s work has moved (records to dsm, the guard and skips to agm in anfs-1cmao, reports and the
reconcile to rsm, dispatch and notify to anfsd, commit checks to core's git hooks), but `chorus` was
still installed and running (inventory of 2026-12-23):

- The package anfs/chorus 0.37.4 in extensions (layer marked in anfs-k61py), installed on this
  Mac; extensions' stack `chorus`.
- Its hooks in `~/.claude/settings.json` (`~/.local/lib/chorus/claude/hook`, twice), and its
  brief at every session's start ("chorus: this is anfs ... which chorus manages",
  "Only the person runs chorus skip", where the skip is `agm skip` now); the opencode and pi
  adapters.
- Its commands: `check`, `brief`, `skip`, `hook`, `store`, `lint`, and about twenty records verbs
  that pass through to dsm "for a while".
- Its skills, `chorus` and `chorus-hello`, installed and loaded by agents.
- `~/.config/chorus` (`chorus.env`, `chorus.local.env`, hubs.d, repos.d; several of them dangling
  links from the old `~/.local/share/ppm` sources).
- The text that names it: 29 files in kernel, 48 in extensions, 5 in anfs/anfs, 30 in this store,
  among them the spaces' AGENTS.md ("the `chorus` skill", "chorus guards both").
- Its items still open: anfs-hgiui (draft) and anfs-1cmao (draft, active).

The cleanup:

1. Each command still used moves to its owner, or goes: the brief to agm's session start, `check`
   to `agm guard check`, `skip` to `agm skip` (already there), the records verbs gone (dsm's).
2. `ppm remove anfs/chorus` undoes everything the package did (kernel AGENTS.md "Every change to
   the machine is shown and reversible"): its hooks out of each harness's settings, its links,
   `~/.config/chorus` restored as it was before; the stack `chorus` removed.
3. The skills: what the `chorus` skill still teaches moves into the dsm and agm skills; both `chorus`
   skills retired (`psm` removes them).
4. The text: every mention that describes `chorus` as current is rewritten to its owner; history
   (logs, decisions, old items) stays as written.
5. anfs-hgiui and anfs-1cmao closed (done or dropped) with a pointer here.

## Log

- runtime's artifacts (claude-code, 2026-12-23): `vrm freeze anfs` stopped at runtime's artifacts.
  The release run (51343982894) on v0.51.0 (2c2da14) failed at `go test ./...`. main's CI
  (51243828011, same sha, `go test -race ./...`) failed in the same step earlier. Its log needs
  `gh auth`, so the cause there is inferred, not read. Two flaky tests, fixed in runtime b479533
  (test files only; on local main, not pushed):
  - `internal/land`: four checks read an approval's `Settled` right after waiting for the run's
    state (TestMergeThenInstall, TestAutoAndSkippedInstall, TestRefused, the manual request's
    test). But `finishDone` writes settle last, on purpose: anfs inbox waits for it. Under the
    full suite's load the read came first. The rig's `settled(id)` now polls for it.
  - TestOutcomeClosed named `head[:7]` in its verdict. About 1 in 27 commits has an all-digit
    short sha (here 8976302), which `CommitOf` takes for a number, so the close had no
    `--commit`. The test names the full sha now. This one showed up under `-race -count=20`.
  - With the fix: `go test ./...` passed 4 times, `go test -race ./...` passed, `go test -race
    -count=20 ./internal/land` passed (before the second fix it failed once in 20 runs), and the
    e2e bats gave 7 ok and 1 skip (notify: no `ANFS_CORE_LIB`). gofmt and vet are clean.
  - The four archives and `SHA256SUMS` are built locally as release.yml builds them. These are
    not the sums to pin: tar and gzip differ from the runner's.
- Finding for the fixes: the freeze tags and pushes each part without asking whether that
  part's CI passed at the commit it tags. runtime main's CI had already failed at 2c2da14 an hour
  before the tag, and the release workflow ran the same tests again and failed. A fix: before
  the tag step, the freeze (or the gate) reads the part's CI status for the head, refusing on a
  failure and saying so when the status is unknown.
- Finding: `vrm freeze` stops when a part's branch moved from the head the cut recorded, and no
  command records a new head. So a fix to a part after its tag is pushed means editing
  `~/.local/state/vrm/anfs/current.json` by hand, or putting the branch back.
- Asked of the person: rerun the job at the old tag, or push main and move v0.51.0 to b479533
  (recommended: at 2c2da14 the flaky tests are still there). Then `vrm freeze anfs -y`. The exact
  commands, the vrm state step included, are in the session's scratchpad
  `runtime-release/NEXT.md`.
- The release fixes built (claude-code, 2026-12-23), kernel branch `ov2uo-release` (worktree
  `~/work/ov2uo-release-kernel`): 17d1bb5a (dsm) and 326d3d48 (vrm), not merged: the
  coordinator merges after 0.51.0. Fix 3 is not built (the person's decision above).
  - Fix 1: `packages/dsm/home/.local/lib/anfs.d/dsm/hooks/commit-msg`, dsm's piece of the
    runner (dsm's `links:` gains `.local/lib/anfs.d/dsm/`). In a repo a store counts (its source
    or one of its repos, by git common dir, so a job's worktree too: `dsm store list --json`), a
    message with no `Dsm-Item:` trailer gets a warning on stderr; exit 0 always. Merges and
    fixup!/squash!/amend! are skipped; no dsm, or a dsm that fails, says nothing.
  - Fix 2: `skills/dsm/SKILL.md`, "Commits carry the item": one `Dsm-Item:` line per item a
    commit serves, and the two warnings.
  - Fix 4: `dsm state <id> done` warns when no commit on a default branch of the space's repos
    names the item (dsm's own progress, `_fmt_progress`; the store's repo is not counted, as in
    progress). A warning, not a refusal: work in another organisation's repo is still done.
  - Fix 5: the artifacts step watches the run the tag started (GitHub's REST API, runs at the
    tag's commit whose `head_branch` is the tag) and stops at once on a failure, naming the
    workflow, the first failed job and step, and the run's link; the sums are waited for after
    it passes, or alone when no run shows in `VRM_RUN_APPEAR` (120 s) or the API cannot be read.
  - Fix 6: a new first step of each part, `ci`: the last run of each workflow at the commit the
    cut found on the part's branch. A failure stops the freeze before the part is changed; at a
    terminal it asks, `-y` tags anyway (outcome `waived`, in the record's steps and its "Gone on
    past" section). Still running: waited for. None, or another forge: unknown, said.
  - The gate's yes: `vrm gate` on findings that stop it asks to go on (a terminal; `-y`),
    outcome `overridden`, the notes written; `vrm freeze` on a stopped gate gates again, so
    `freeze -y` goes on too. The record's front matter has `gate.override` (by, at, findings)
    and its body a section "The gate overridden" listing them.
  - From the log: `vrm head <release> <part> [commit]` records a part's new head (default its
    branch's now) once the freeze has begun; the commit must hold the one recorded; a step
    `cut <part> head` says it in the record; it warns when the tag is not on the new head and
    never moves a tag. freeze's "moved" message names it.
  - Tests (bats, temp HOME): dsm `hooks.bats` 4 and `write.bats` 9; vrm `ci.bats` 5 (a stub
    curl answers api.github.com from files, runtime's remote reads as GitHub's and pushes to its
    bare remote through `pushInsteadOf`), `freeze.bats` 8, `vrm.bats` 7, `bump.bats` 5: 38 ok.
    `anfs tool check` and the layering check: no new failures (vrm's help-width and dsm's
    six were failing on main already).
  - Claude's choice, not confirmed by the person: the commit-msg piece is dsm's, not anfs/anfs's
    (dsm knows the stores; core's runner still names no piece). The `ci` step reads the cut's
    commit, not the head at tag time (vrm's own versions and pins commits are not pushed before
    the tag, so they have no run). vrm now names one forge for its runs, GitHub
    (`VRM_GITHUB_HOST`, `VRM_GITHUB_API`, `GH_TOKEN` else `GITHUB_TOKEN`); kernel AGENTS.md's
    "vrm names no forge" now says the sums template names none. Unauthenticated, GitHub allows
    60 API calls an hour: a run watched for over about 30 minutes at the 30 s interval can meet
    the limit, and then the freeze falls back to waiting for the sums, saying so. The command is
    `vrm head`, refused before the freeze begins (`cut -f` is the way there). One existing
    test changed: `vrm.bats`'s gate test now expects freeze on a stopped gate
    to gate again and stop ("or -y"), not "the gate has not passed".
- **Decided:** (the person, 2026-12-23) way (b): "just push the release to GitHub and maybe
  temporarily disable whatever the gate is that's blocking us".
- 0.51.0 released (claude-code, 2026-12-23). runtime main pushed and v0.51.0 moved to b479533;
  that release run (51363177420) failed at `go test ./...` again. A Linux container
  (golang:1.27, podman) reproduced it: the flakes were not only the two of b479533. runtime
  b9c6cec (test files only) fixes six more:
  - rpc TestListenBesideTheOldConnections fails on Linux every time: Linux refuses the bind
    while a connection from a listener without SO_REUSEADDR is open. Skipped off darwin.
  - land TestSummaryFollowsTheRecords: its "or never" check compared inodes, and Linux gives a
    renamed-over file's inode to the next file. land TestPolicy: a 200 ms sleep for a
    refusal, now a poll for the refused state. supervise TestConcurrencyPerRoleAndHost: a
    record is saved ended before its slot is freed, so it waits for the counts. sessionwatch
    TestRunningAndStopped: the orphaned child is init's to reap, so it waits 2 s and a zombie
    counts as gone. rpc TestFallback (macOS, about 1 in 9): the calls interleave, so it counts
    results instead of reading `got[1]`.
  - Five clean full runs in the container after the fixes, and one on macOS. The commit's
    subject says "four more", but it fixes six.
  - The release run at b9c6cec (51367495107) still failed at `go test`, and ci.yml's
    `go test -race` at the same sha passed. The log needs a sign-in, so runtime 3ff39f6 makes
    release.yml's test step put the failing lines in an `::error` annotation, which the API
    serves without auth. v0.51.0 moved to 3ff39f6 (vrm's state head with it), and run
    51368014463 passed: the four archives and SHA256SUMS are on
    https://github.com/anfs-io/runtime/releases/tag/v0.51.0. So the b9c6cec failure is unread:
    a flake is still there.
  - `vrm freeze anfs -y` resumed at the artifacts and finished: core is tagged v0.51.0 on
    8fb44a72, pins.yml pins anfsd v0.51.0 with GitHub's SHA256SUMS, and tap 0d3bea4 has
    anfs-core.rb, anfs.rb and fleet.rb on anfs-io/system's v0.51.0 tarball, sha256 88b2e9dc...,
    equal to the download's. `brew style` finds no offenses. `vrm record anfs` committed
    releases/anfs-0.51.0.md and the release-notes report (docs 6bfbd7c).
  - The gate is back to `{waits: blocking}` (kernel bd717643, pushed).
- Finding: the record (releases/anfs-0.51.0.md) gives runtime `cut` 2c2da14 and `commit`
  3ff39f6, and the window's `to` is 3ff39f6. But its steps table still says "tag: v0.51.0 on
  2c2da14ceb0b", the step it recorded before the tag moved. A tag moved by hand leaves that
  row wrong. b479533, b9c6cec and 3ff39f6 change only tests and the release workflow.
- Finding: when release.yml's test step fails, its log can't be read without a sign-in. The
  annotation step (3ff39f6) shows the failing lines now. ci.yml has no such step.
- The release fixes merged (claude-code, 2026-12-23), after 0.51.0: `ov2uo-release` rebased on
  kernel main bd717643 with no conflict (17d1bb5a → d483046a dsm, 326d3d48 → 68ae8c2e vrm) and
  merged `--ff-only` into kernel main at 68ae8c2e; the worktree and branch removed, nothing
  pushed. Tests at the rebased head: dsm hooks.bats and write.bats 12/12; vrm ci.bats,
  freeze.bats, vrm.bats and bump.bats 26/26. `ppm validate`: 73 ok, 27 warn, no fail. `ppm
  upgrade -y` on this Mac re-stowed dsm and vrm (0.51.0); `ppm check` 240 ok; `anfs bus status`
  ok but `post-merge core`, failed at 066a667 (2026-12-15), an old run.
- The `chorus` cleanup built (claude-code, 2026-12-24), branches `ov2uo-chorus`, not merged: kernel
  e6c08291 (worktree `~/work/ov2uo-chorus-kernel`), extensions e27f6f6
  (`~/work/ov2uo-chorus-extensions`), anfs/anfs 0c837d8 (`~/work/ov2uo-chorus-anfs`), this store
  ddeae10 (`~/work/ov2uo-chorus-docs`: the text, and anfs-hgiui done).
  - What still ran through `chorus` on this Mac (`chorus` 0.37.4, by manual and stack:anfs/chorus):
    `~/.claude/settings.json`'s SessionStart and PreToolUse handlers running
    `~/.local/lib/chorus/claude/hook`: session-start wrote CHORUS_AGENT, DSM_AGENT, DSM_SESSION
    into CLAUDE_ENV_FILE and printed `chorus brief`; pre-edit ran `chorus check` and was the only
    live guard (agm's before-edit handler is installed beside it but allows everything: the anfs
    and rws spaces still state the old top-level `guard:`, which only chorus reads; `agm guard
    check ~/spaces/anfs/kernel/README.md` says not governed, `chorus check` says blocked).
    OpenCode's `plugins/chorus.ts` and Pi's `extensions/chorus.ts` beside agm's `agm-guard.ts`.
    The links `~/.local/bin/chorus`, `~/.local/lib/chorus`, `~/.config/chorus/chorus.env`, the
    20-tools snippet; `~/.config/chorus` (chorus.local.env with CHORUS_UI_URL only, which dsm
    has as DSM_UI_URL already; hubs.d and repos.d: 13 dangling links into the old
    `~/.local/share/ppm`); `~/.cache/chorus`, `~/.local/state/chorus`; the skills chorus and
    chorus-hello (manual), the stack record anfs/chorus (nats, anfsd, the ui container, the skills
    anfs-ui-page, orient, project-eval). Nothing calls chorus's commands any more but its three adapters.
  - Where each went: AGM_AGENT, DSM_AGENT and DSM_SESSION are written by agm's start hook already
    (anfs/claude 0.6.3). The brief: agm's start hook, whose shipped default now reads `agm guard
    show` (the level, the repos covered, a live skip) before CONTEXT.md and `cxm show` (kernel);
    the rest of what the brief said is the agm and dsm skills'. The guard: agm's before-edit hook,
    live once `wsm migrate` moves each space's `guard:`. `chorus check`: `agm guard check`.
    `chorus skip`: `agm skip`. The records verbs, lint, store: dsm's (chorus 1.0.0 has no tool).
    The skills: agm's and dsm's hold what the chorus skill taught (checked line by line); chorus
    and chorus-hello deleted, the coordinator loads agm's. The stack: core's agents and ui.
  - `chorus` 1.0.0 (from 1d244ad on chorus-1.0, rebased and reworked): install.sh only. Its
    pre_remove refuses (`-f`: anyway, said) until agm guards in chorus's place: agm installed,
    `agm check` with no user-scope hooks row missing, outdated or failed and no guard row missing
    or invalid, and no installed space (`wsm ls --all --json`'s files) with a top-level `guard:`.
    post_remove: chorus's Claude Code handlers out (everyone else's kept; the file goes when
    empty), OpenCode's and Pi's chorus.ts links out, the old notify and timer services, then
    `~/.config/chorus` as it was before chorus: CHORUS_LEVEL, CHORUS_UI_URL, CHORUS_NOTIFY_CMD
    copied to agm's, dsm's, anfs's local env once each when that tool has none, chorus.local.env
    deleted when it holds only CHORUS_ lines and comments, dangling links deleted, empty
    directories deleted, anything else left and named; `~/.cache/chorus` deleted; the state left,
    said. post_install (an upgrade over 0.x) does the harness part with the same refusal.
  - ppm (kernel): `unstow_package` skipped the tracker's links when the package's source has no
    `home/` any more, so `ppm remove` of an emptied version left its old links dangling (proven
    by the new records.bats test, failing before the fix).
  - The guard's test, end to end (extensions packages/chorus/tests/guard.bats, temp HOME): the real
    wsm installs a space from a local organisation with the old `guard: {level: block}` and a
    real clone; settings.json holds chorus 0.x's handlers (its hook gone, as after the merge) and
    anfs/claude's, written by its real settings writer; each PreToolUse handler is run as Claude
    Code runs it. Before the migration: chorus's missing, agm's nothing, pre_remove refuses naming
    the space.yml. After the real `wsm migrate`: agm's denies and `agm guard check` exits 1;
    pre_remove passes; after post_remove only agm's handler is left and it denies; on a branch it
    allows. Tests: chorus install.bats 7/7, guard.bats 1/1; claude guard.bats 4/4; extensions
    agents.bats 4/4; agm hooks.bats and guard.bats 22/22; ppm records.bats 30/30, upgrade.bats
    23/23, backup.bats 25/25. ppm move.bats fails 3, 4 and 7 on main too (not this change).
  - The text: kernel (AGENTS.md, overview, security, reference, psm, wsm, the ui README, comments),
    extensions (AGENTS.md, README, pde, obsidian), anfs/anfs (spaces/AGENTS.md, space.yml's first
    comment, the lifecycle test), this store (README, COMMANDS, BACKLOG, GLOSSARY, DELIVERABLE, two
    standards, units ui and setup; units chorus and workflow open with a superseded note). History
    (decisions, logs, notes, reports, release notes, FORMAT.md's changelog) as written; tests'
    sample data naming chorus, layering.sh's STACK_TOOLS and CHORUS.md's community kept.
  - Claude's choice, not confirmed by the person: `chorus` 1.0.0 is removed directly (its remove
    does everything; no upgrade step needed). Its state directory is kept (history), its cache
    deleted. The brief's guard part is `agm guard show` in agm's shipped start hook, for every
    space (0.5 s here; "Level: none" where no guard is stated). The chorus and workflow units keep
    their states (active, idea), with the superseded note; the chorus unit's open items (about
    30) are not moved to agm and dsm yet. anfs-1cmao is closed at the merge, not before (dsm
    refuses done while its commits are on a branch). space.yml's guard: is moved by `wsm
    migrate` (the person's command), not by hand on the branch.
  - Rebase: against `mku3m`, kernel, anfs/anfs and this store merge clean; extensions conflicts
    in AGENTS.md (take ov2uo's: its Stacks paragraph is gone) and packages/chorus/package.yml
    (take ov2uo's, with mku3m's `layer: agents-extensions`).
  - The live runbook, in order (the coordinator's, but step 3, the person's; each step's check,
    then its way back):
    1. Merge kernel ov2uo-chorus (ff, after the rebase). Check: `agm hook run start --json --dir
       ~/spaces/anfs | jq -r .text | head -2` begins "Space: anfs". Back: `git revert` the merge's
       commit in the clone.
    2. Merge anfs/anfs ov2uo-chorus (text only). Check: `git -C ~/spaces/anfs/anfs log -1`. Back:
       `git revert`.
    3. The person: `wsm migrate -n anfs`, then `wsm migrate --commit anfs`; the same for rws (its
       diff moves only guard:; anfs's also turns dispatch: into rules:, which anfsd v0.51.0
       reads, and drops the comment above guard:). Check: `agm guard check
       ~/spaces/anfs/kernel/README.md` says block and exits 1; `agm check` shows a guard row ok
       for anfs and rws; in a new Claude Code session an edit to kernel/README.md on main is
       denied by "agm guard". Back: `git revert` the migrate's commit in each source (chorus
       guards again).
    4. Back up what the remove changes: `mkdir -p ~/.local/state/anfs/ov2uo-backup && cp -a
       ~/.claude/settings.json ~/.config/chorus ~/.local/state/anfs/ov2uo-backup/`. Then merge
       extensions ov2uo-chorus, and at once do 5 (merged, chorus's links dangle: its Claude Code
       handlers fail as missing files, which Claude Code shows and does not block on). Check:
       `ppm list | grep chorus` says 0.37.4 installed, 1.0.0 latest. Back: `git revert` the
       merge's commit.
    5. `stm install bus ui` (they take over nats, anfsd, agm and the running ui container:
       check `pcm ps` shows anfs/ui up, not restarted), `stm remove chorus` (lets go of its
       claims; keeps what bus and ui hold), `ppm remove anfs/chorus` (its pre_remove refuses
       until 3 holds), `psm remove anfs/chorus anfs/chorus-hello`, `psm install anfs/agm` if the
       bus stack did not link it. Check: `jq -r '.. | .command? // empty'
       ~/.claude/settings.json | grep -c chorus` is 0; `ls ~/.local/bin/chorus ~/.local/lib/chorus
       ~/.config/chorus ~/.cache/chorus` all missing; `ls ~/.config/opencode/plugins
       ~/.pi/agent/extensions` show agm-guard.ts only; `stm list`, `ppm list`, `psm list` name no
       chorus; `printf '{"cwd":"%s","tool_input":{"file_path":"%s/kernel/README.md"}}' ~/spaces/anfs
       ~/spaces/anfs | ~/.local/lib/agm.d/claude/hook before-edit` prints a deny; `psm list` still
       has anfs-ui-page and project-eval (else `wsm install anfs` links them, the space's skills).
       Back: `git revert` the extensions merge, `ppm install anfs/chorus` (0.37.4 writes its hooks
       again), `stm install chorus`, `psm install anfs/chorus`, and `cp -a` the backup's chorus
       directory to `~/.config/chorus`.
    6. `dsm state anfs-1cmao done --note "chorus emptied and removed: anfs-ov2uo"`. Check: `dsm show
       anfs-1cmao` says done.
- **Decided:** (the person, 2026-12-24) "chorus is eliminated from the vocabulary going forward."
  Its jobs moved long ago (records to dsm; the guard, skips and hooks to agm; reports to rsm;
  dispatch and notify to anfsd). The go for this round: merge ov2uo-chorus, run the live runbook
  on this Mac, delete the package and its code, clear the document store (`CHORUS.md`, the glossary's
  `chorus` section, the unit and its open items) and sweep every current mention, merging kernel's
  and extensions' `no-chorus` branches.
- `chorus` eliminated (claude-code, 2026-12-24). Each step checked before the next; after every
  live step `agm guard check README.md` in ~/spaces/anfs/kernel exited 1 (block) and in a branch
  worktree 0.
  - Merged: extensions ov2uo-chorus rebased on main (one conflict, packages/chorus/README.md,
    ov2uo's taken) to df1e6a7 and 1341026; chorus install.bats 7, guard.bats 1, claude
    guard.bats 4, agents.bats 4: 16/16; `--ff-only` exit 0. The store's ov2uo-chorus rebased
    clean (5c115d2, a81ed40, 1e0e7fa), `dsm lint` 0 errors, `--ff-only` exit 0. The four
    ov2uo-chorus worktrees and branches removed (kernel's and anfs/anfs's were merged already),
    and extensions' superseded chorus-1.0 (1d244ad, ~/work/chorus-1), whose commit named
    anfs-1cmao and kept it from done.
  - Live, in order. Backup first: `~/.local/state/anfs/ov2uo-backup/` (settings.json, chorus/).
    `stm list` showed bus and ui not installed and the chorus stack's record still holding the
    ui container, orient and anfs-ui-page alone: `stm remove chorus` would have run `pcm remove
    anfs/ui`. `stm install bus -y`: claims only (all 15 there), plus the skill agm linked; ui
    not installed, because its status step runs `pcm up ui`, which podman-compose recreates when
    the config hash moved (a ui restart). `STACK_REMOVE_KEEP='containers|anfs/ui' stm remove -y
    chorus`: claims let go, nothing removed but the user-scope anfs-ui-page link (the space links
    its own), the ui container kept running (`pcm ps`: up 6 hours). ppm has no `-n`: `ppm remove
    anfs/chorus </dev/null` printed its plan ("About to remove: anfs/chorus") and stopped at the
    confirm (77). `ppm remove -y anfs/chorus`: "Took chorus's Claude Code hooks out of
    ~/.claude/settings.json (agm's guard and start hooks are there)", OpenCode's and Pi's
    chorus.ts out, "Took ~/.config/chorus away (as it was before chorus)", the state left
    (history). `psm remove -y anfs/chorus anfs/chorus-hello`: chorus-hello unlinked, chorus kept
    for the stack's claim stm had skipped ("already gone": its source missing); `psm remove -y
    --by stack:anfs/chorus anfs/chorus` unlinked it. Checks: no chorus command in settings.json;
    ~/.local/bin/chorus, ~/.local/lib/chorus, ~/.config/chorus, ~/.cache/chorus gone; opencode
    and pi hold agm-guard.ts only; `stm list`, `ppm list`, `psm list` and every record name no
    chorus; agm's before-edit hook denies kernel/README.md on main. The full output is in the
    session's scratchpad (no-chorus/log/live.log).
  - Deleted: packages/chorus (extensions a77ebac), the text (2fea489, f847911: AGENTS.md,
    README, obsidian, herdr-tui, 1password, firstmate, claude, opencode, pi, telemetry,
    project-eval); `ppm validate` 76 ok, 28 warn, no fail. Kernel 7 commits (ed8ea3d7 to
    1de76dc2): comments and AGENTS.md, layering (chorus out of STACK_TOOLS, 23 allow lines), the
    tests' sample data (rpc-declared 13/13, rpc 44/44, events 36/36, pcm plugins 6/6 and
    packages 12/12, agm guard 17/17 and hooks 7/7, dsm glossary 9/9 and store-migrate 5/5;
    system.bats 6 and 10, upgrade-leftovers 1-3, rail_test's Toolkit test and app_test's helper
    fail on main too); merged `--ff-only`. anfs/anfs 61f0841 (dev's lifecycle test),
    rjayroach/anfs 9faf993 (agents-conf AGENTS.md: "a space agm guards"). rws-io/.anfs already
    said "guarded by agm" (48917d8).
  - This store: `CHORUS.md` deleted (four old items link its last version, 40ccd23); the
    glossary's chorus section removed: section, guest section, voice, sitting, section leader,
    lead and crew were chorus's only (nothing in agm, dsm, wsm, anfsd or the ui uses them so;
    "voice", "lead", "section" appear only as plain English), none moved; agm and dsm added, chorus
    their Old names (the trailer's old name moved into dsm's). Units agm and dsm made (anfs-1cmao
    question 13); the chorus unit's 40 open items: 22 to dsm, 4 to agm, 3 to agents, 1 to report,
    2 to ppm, 1 to ui, 1 to wsm-spaces; done anfs-1cmao, anfs-2tsy, anfs-krd7m; dropped
    anfs-2h75h, anfs-gc63c, anfs-j0ud (reasons in their logs). The unit is `dropped`, history
    kept. 18 open items retitled to the commands' owners. README, COMMANDS, DELIVERABLE,
    AGENT-NATIVE, ROADMAP and seven units' current text rewritten.
  - What `rg -i -w chorus` still finds, all history or data: kernel's release notes (0-50,
    0-51), dsm's FORMAT.md changelog and the old file and trailer names dsm migrate reads
    (`chorus.yml`, `Chorus-Item:`: FORMAT.md 248 and 895, README, dsm.sh's DSM_OLD_FILE and
    DSM_OLD_TOOL, store-migrate.bats and helper.bash); in this store, items, logs, reports,
    releases, notes, dev-process's Thread 1, MIGRATION.md, the chorus and workflow units, the
    units' generated lists (done items' titles, file slugs), the glossary's two Old names, and the
    outside "Chorus" projects anfs-aq89 and anfs-s148 surveyed. Extensions, anfs/anfs, the
    person's source and rws-io/.anfs: nothing.
  - Claude's choice, not confirmed by the person: the ui stack not installed (the container runs,
    held by no stack: `stm install ui` when a ui restart is fine); STACK_REMOVE_KEEP used to keep
    the container; anfs-ui-page's user-scope link removed (the anfs space links it); dsm's
    migrate of old stores kept (its names are data in other organisations' history); the chorus
    unit `dropped` (the format has no archived state; done is derived); the chorus-1.0 branch
    deleted.
