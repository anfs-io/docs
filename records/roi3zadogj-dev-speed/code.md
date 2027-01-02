# Audit: what slows implementation agents (codebase and conventions)

Scope: core (`~/.local/share/anfs/sources/core`), runtime (`~/spaces/anfs-dev/runtime`), anfs-dev (`~/.local/share/anfs/sources/anfs-dev`), docs logs from 2026-10-17 to 2026-10-24 (16 `*-log.md`). Read-only: git log/show, grep, wc. Date: 2026-10-24.

## TL;DR

- The biggest cost is reading: core AGENTS.md is 2790 lines / 238 KB (about 60k tokens), and it grew from 686 lines (2026-10-10) to 1262 (10-17) to 2790 (10-24). It roughly doubles each week, and every dispatched agent is told to read it in full.
- The biggest collision point is AGENTS.md itself: 64 of core's 178 commits this week touched it, against 28 for wsm, the next hottest file.
- The biggest repeated by-hand work is test isolation: every job writes its own `<iso>` wrapper (env -i, a fresh HOME, every XDG_*), because `anfs work run` only sets TMPDIR, ports and sockets. One job got it wrong and overwrote the live NATS config.
- The version-bump hook does nothing useful for parallel jobs: every log spends lines on "already bumped in this unpushed series", and several carry a "bump by hand if main was pushed first" trap.
- Splitting wsm into `lib/wsm/*.sh` is worth doing, mainly to cut what an agent reads. It will not cut merge conflicts much. Moving `wsm listen` to Go is plausible but not urgent.

## 1. Instruction docs

### What an agent reads before it starts (bytes, ~4 bytes per token)

- core `AGENTS.md`: 237,671 B, 2790 lines (about 59k tokens). `CLAUDE.md` is just `@AGENTS.md`, so Claude Code loads all of it into every session that has core in it.
- anfs-dev `AGENTS.md`: 9.6 KB. runtime `AGENTS.md`: 9.7 KB. docs `ROADMAP.md`: 28.8 KB, of which the "For an agent running this list" section (ROADMAP.md:239-282) is what applies. `records/4oxn1ouk65-agents.md`: 7.7 KB.
- The plan: `records/anfs-604g-coordinator.md` is 53.9 KB (about 13k tokens). `05-spec/plan.md` is 742 lines. Sub-plans such as `02d-safe.md` (576 lines) come on top.
- Earlier logs in the same unit: 100-311 lines each (`06b-log.md` is 17 KB).
- A typical 06-series job therefore reads about 110-130 KB before writing a line, which is 30-35k tokens, plus the 60k already loaded through CLAUDE.md. That is roughly 90k tokens of context per job, before any code.
- The dispatch prompt (`~/spaces/anfs-dev/prompts/report-filed.md:2`) says "Read the AGENTS.md of each repo in your job". A one-line pcm bug therefore pays for all 2790 lines, including 319 lines on pmm, whose tests are switched off.

### Largest AGENTS.md sections (lines)

- Package Structure 544. pmm 319. Development 259 (Lib Structure is about 160 lines of it, a hand-kept file index). Dispatch 249. wsm 218. Events 152. Leases 113.
- Dispatch (core AGENTS.md:1914-2163) describes anfsd, which is runtime code. It lives in core's file, and runtime keeps its own AGENTS.md and README (195 lines) on the same subject.

### Duplication

- Each feature gets documented three times: in AGENTS.md, in the package README and in `--help`. 35 of the 64 commits that touched AGENTS.md this week also touched a README. "lease" appears 41 times in AGENTS.md, 6 in the anfsd README and 3 in the wsm README.
- Logs restate the commit messages (wsm's messages are already paragraph-length, e.g. 7796219) and the AGENTS.md text under "What was built".
- AGENTS.md has turned into a history file: 13 references to plans or reports (e.g. "agents/06b", "r-20261023-1") and dated incidents such as "the 2026-10-23 loop" (AGENTS.md:1735). That belongs in logs or commit messages.

### Outdated or contradicting statements found

- AGENTS.md:2707 and ROADMAP.md:202 and :268 say the full run is "about 30 s". The logs measured 57 s (02d, 05b), then 123-136 s (06a, 06c, polish, feedback). Agents plan around a number that is 4x too low.
- AGENTS.md:2534 says plans are "cloned in the `anfs` wsm space". The space is `anfs-dev`; there is no `~/spaces/anfs`.
- AGENTS.md:2539 and ROADMAP.md:262 say "Write `log.md` beside the plan". The convention is now `<sub>-log.md` (06b-log.md, polish-log.md and so on).
- `~/spaces/anfs-dev/space.yml:30` says wsm writes the hooks into the space's `.claude/settings.json`. 06b2 moved them to `~/.claude/settings.json` (06b2-log.md:21).
- The anfs-orchestration memory still says "rebase the second job and re-bump versions if two jobs bumped the same package". With once-per-series, that only happens across a push.

### Missing: a per-package quick reference

- No single table gives, for each package: entry file, lib dir, tests dir, test command, slow or off suites, and the meta tests a change trips.
- The entry files sit five levels deep (`packages/<p>/home/.local/bin/<tool>`), which is why agents reach for `./bin/anfs`. The only near-miss is the toolkit-api log calling it `bin/anfs` (units/toolkit-api/01-rpc/log.md:34).
- The meta tests that catch convention misses only fire in the final full run:
  - polish-log.md:84: `registry.bats` 42 failed on the first full run.
  - 06c-log.md:77: `anfsd.bats` 7, "the settings list in anfsd.env".
  - 06b2-log.md:55: `isolation.bats` caught a literal `~/`.
  - The convention suites (`registry.bats`, `settings.bats`, `isolation.bats`) belong in the "files you touch" set from the start. Some agents already learned this (statusline-log.md:75, polish-log.md:83).
- Suggested shape: about 60 lines at the top of AGENTS.md, one row per package (anfs, ppm, pcm, pmm, psm, wsm, anfsd, nats, ui container, anfs-dev/dev, runtime), plus "if you add a command: registry.bats; a setting: `<tool>.env` and settings.bats; any test: isolation.bats".

## 2. Code hot spots

### Biggest files

- core entry scripts (lines): wsm 3545 (147 KB, about 37k tokens), anfs 929, psm 575, anfs-inbox 535, anfs-bus 446, anfs-agents 437, pmm 256, pcm 221, ppm 178.
- core `lib/anfs/*.sh`: 29 files, 10.2k lines. The biggest are report.sh 994, events.sh 958, cli.sh 919, link.sh 645, iso.sh 603, stacks.sh 603.
- pcm, pmm and ppm are already split: pcm has 3011 lines in 19 lib files, pmm 4538 in 27, ppm 2971 in 10. wsm is the only big tool that is one file.
- runtime Go: 19k lines in all. The biggest are supervise.go 1068, land.go 795, space.go 722, cloudevent.go 621, notify.go 559, dispatch.go 492. That is a healthy size.
- anfs-dev: anfs-work 567, anfs-hooks 205.

### Most-touched files, last 7 days (`git log --since=7.days --name-only | sort | uniq -c`)

- core (178 commits):
  - Hottest: AGENTS.md 64, wsm 28, bin/anfs 26, wsm/README.md 22, registry.bats 19.
  - Version files: anfs/package.yml 15, manage.bats 15, anfs/README.md 14, ui/container.yml 12, ui/kinds.rb 12, pcm/package.yml 10, events.sh 10, sources.sh 10.
- runtime (27 commits): README.md 14, cmd/anfsd/main.go 14, AGENTS.md 10, dispatch_test.go 9, e2e.bats 8.
- anfs-dev (27 commits): dev/README.md 10, work.bats 9, dev/package.yml 9, anfs-work 8.
- docs (189 commits): ROADMAP.md 76, BACKLOG.md 30, records/4oxn1ouk65-agents.md 11, AGENT-NATIVE.md 11.
- Pattern: the docs (AGENTS.md, README, ROADMAP) and the version manifests are touched more often than any code file. They are the shared, append-only hot spots.

### AGENTS.md growth

- 686 lines (10-10), 1262 (10-17), 1478 (10-20), 2095 (10-22), 2790 (10-24): +3278/-488 lines in 7 days.

### Where parallel jobs collided (from the logs)

- 06a-log.md:11: "rebased onto main after 04a merged; events.sh's type list merged by hand".
- 05b-log.md:190: "the Events page's `event_log.rb` and `container.yml`'s version may conflict; take both".
- polish-log.md:89: "rebase core on fix-r-20261024-3 if it landed first", with the agent mapping both jobs' anfs-inbox hunks by hand (polish-log.md:38).
- 04a-log.md:116: runtime rebased onto main before committing.
- 06c, 06b2 and statusline: "after 06b / after 06b2; rebase if main moved". The 06 series was serialized on wsm and AGENTS.md by hand ordering.
- Version manifests: 57 commits touched package.yml or container.yml this week (66 `+version:` lines). Each job's log carries a version paragraph:
  - 06a-log.md:68 and 05b-log.md:106: "If main is pushed before this branch is rebased, bump ... by hand". A rebase does not run the hook.
- `docs/BACKLOG.md` is rewritten in the main checkout by anfsd's report sink (`runtime/go/internal/sink/sink.go:1`, "BACKLOG.md as a view") and never committed.
  - Right now the docs main tree has 361 uncommitted lines in it, after the last commit at 17:07 (f14dd9c).
  - The coordinator then hand-commits "BACKLOG: ..." (30 commits this week), and a job's docs merge that touches BACKLOG.md hits a dirty tree.
- Untracked plan files: 06b2-log.md:9 says the plan was "copied into this job's docs from main's working tree, where it was untracked". A plan written but not committed before `anfs work new` is missing from the job's worktree.
- Job leftovers:
  - `anfs work remove` refuses any file in the job directory that is in no worktree (anfs-work:499-507, 532-535). A harness's `.claude/` there forces `-f`, and `-f` also force-removes dirty worktrees (anfs-work:548).
  - Stale jobs still sit in `~/work`: `config-03` (created 2026-10-22) and `audit-tests`.

### Test infrastructure workarounds agents reinvent

- `<iso>` wrapper, written by every job:
  - 06c-log.md:66: "`<iso>` (in the job's TMPDIR) runs the command under `env -i` with a fresh HOME, every `XDG_*`...". The same in 06b-log.md:184, polish-log.md:77, time-log.md:42 and 05b-log.md:144. 06a-log.md:131 did the same by hand.
  - `anfs work run` sets only ANFS_WORK_JOB/NUMBER, ROUNDTRIP_SRC_ROOT, PMM_SOCK_DIR, PMM_SSH_PORT_BASE and TMPDIR (anfs-work:321-332). HOME and XDG_* are untouched.
  - The cost of getting it wrong (orchestration memory, 2026-10-24): 05b "ran a test with temp HOME but the real `XDG_STATE_HOME`, overwrote the live `~/.local/state/nats/server.conf`, and printed live NATS passwords into the transcript".
- ui rspec (time-log.md:42): "gems in `$TMPDIR/bundle` (`BUNDLE_PATH`), a no-op `mise` on PATH for the ruby install's reshim plugin", plus nats-server and node on PATH (06c-log.md:76, 03-ui/log.md:117-123). None of this is written down for the ui container.
- Full-run flakes under parallel load:
  - 06b2-log.md:55: `rpc.bats` 3 "failed once under the parallel load".
  - 06b-log.md:199: a Go `supervise.TestRunSpoolRefusals` "pre-existing millisecond race".
  - Suites with fixed sleeps: claude-hook.bats 12, events.bats 11, anfsd/agents.bats 8, report.bats 6, listen.bats 5, bus.bats 5. The full run went from 57 s to 136 s in about four days, starting with 06a's lease/listen.

## 3. Language and structure

### Split wsm into `lib/wsm/*.sh`: yes, it is cheap and has a precedent

- The precedent is in place: pcm uses `PCM_LIB_DIR="${PCM_LIB_DIR:-$(anfs_lib_dir pcm)}"` (pcm:187-188), and `anfs_lib_dir` already resolves a job's copy under ANFS_WORK (AGENTS.md:2510-2520). wsm would get the same with no new mechanism.
- Natural seams, from the section markers in wsm:
  - Output and sources: 253-518
  - Specs and state: 518-800
  - Linking: 800-1033
  - Repositories: 1033-1171
  - Manifest (links/files/skills): 1171-1549
  - Claude Code hooks: 1549-1845, about 300 lines
  - install and commands: 1845-2001
  - move: 2001-2266
  - ids and events: 2266-2416
  - leases: 2416-2589
  - listen: 2589-3274, about 685 lines
  - skill: 3274-3543
  - bootstrap and dispatch stay in `bin/wsm`
- Saving: a coordinator-series job touched one or two of these (claude, listen, lease). Reading 300-700 lines instead of 3545 cuts about 30k tokens per job that touches wsm, and grep hits become file-scoped.
- Conflict saving is modest: git already merges distinct hunks in one file. The real collisions were in shared lists (events.sh's type list) and in AGENTS.md, not inside wsm. Do not sell the split as a conflict fix.
- Cost: one mechanical job (move the functions, source them in order, `lib/wsm` links in package.yml, keep the `work.bats` preamble check). Tests stay as they are. Risk is low: the functions keep their names.
- The same logic applies weakly to bin/anfs (929 lines, 26 touches): moving its rpc and hook subcommands into lib/anfs would help. psm (575) and the anfsd wrappers are fine as they are.

### Go vs bash: be selective

- Candidate: `wsm listen` (685 lines) together with `lib/anfs/lease.sh` (434). It is a long-running loop: a tick a second, lease renewal with 30/60/120/300 s back-off, cursors, a batching window, and it is driven by a Claude Code hook.
  - That is daemon logic. Its bats tests are the sleep-heavy, timing-sensitive ones, and runtime already has `cloudevent`, `supervise` and a bus client in Go.
  - An `anfsd listen` subcommand (or a small binary in runtime) would shrink wsm by about 20% and make the tests deterministic with Go fakes.
  - Costs:
    - It ties wsm's hook to the anfsd release: pins and checksums, `anfs bus` install.
    - ANFS_WORK cannot hand over to a job's copy of a Go binary without a build step.
    - The lease file format becomes a cross-language contract.
  - Do it only if listen keeps growing or its flakes keep costing reruns. It is not first.
- Keep in bash: link.sh, manifest.sh, cli.sh and the tools themselves. They are bash-3.2/5.2 bootstrap code that runs before anything else exists. A rewrite would lose `ANFS_WORK` hand-over and the install-time bootstrap set.
- `events.sh` (958) with `anfs_events_follow_from`: the follow and read side duplicates what runtime's Go already parses. Leave emit in bash (one O_APPEND write, fine) and consider a Go reader later, under the same caveats as listen.

## 4. Process: which steps pay for themselves

- Plan-before-job: keep it, but cap it.
  - Pays: decisions surface before code, and the logs show the person changing design mid-job anyway (06b2-log.md:44 "three iterations"; statusline-log.md:53 "the person's change during the job"). A plan review catches some of that earlier.
  - Costs: plans of 50-54 KB and 742 lines (05-spec) are read in full by the implementer and refreshed by another sub-agent.
  - Suggest: a plan section per sub-job (06a/06b/...), so the implementer reads only its own section plus a shared "decisions" block.
- Docs log per job: keep three of its parts, drop the rest.
  - High value: "By hand, for the person", "Open questions" and "Decisions/deviations". These are what the coordinator relays.
  - Low value: "What was built" and the test inventories. They restate commit messages and AGENTS.md (06b-log.md:56-123 and 182-240 are about 125 of its 307 lines).
  - Suggest a template capped at about 60 lines: commits (sha + one line), deviations, tests (counts + command), by hand, open questions.
- Version bump once per unpushed series: the cost is now higher than the return.
  - Inside a series it never fires: every job is cut from unpushed main, so every job's log says "already bumped" (06a:68, 06b:175, 06b2:37, 06c:47, polish:52, statusline:49, feedback:74, time:37, 05b:103, 02a:60, 02b:46, 02c:35).
  - The one case where it matters (main pushed between cut and merge) is the one it cannot handle, because a rebase skips hooks. That is a by-hand trap (05b-log.md:106, 06a-log.md:68) and a memory note to "re-bump".
  - wsm also carries a second version, `WSM_VERSION=0.13.0` (wsm:33), next to package.yml's 0.1.13. Agents bump it by hand.
  - Fix: bump at push time, not at commit time. A pre-push step in `anfs src push`/`wsm repo push` that compares with `@{upstream}` and makes one "versions" commit for the resources changed since. Then jobs never edit `version:`, manifests stop colliding, and the log paragraph and the by-hand trap go away.
  - Cost: about 50 lines moved within anfs-dev's hook lib plus the push path, and a bats test. Also drop WSM_VERSION, or derive it from package.yml.
- "Tests only for the file you touch, full run once": right, but add the convention suites (registry, settings, isolation) to the touched set. That moves the first-full-run failures (polish:84, 06c:77, 06b2:55) earlier.
- "No migration code; by-hand steps after merge": the by-hand sections are long (06b-log.md:252-290; 06b2-log.md:65 is a one-line jq program for the person). That is consistent with policy and costs the person, not the agent, so no change is suggested here.

## 5. Recommendations, ranked by saving vs cost

1. **`anfs work run --iso` (or the default)**: env -i with a fresh HOME, every XDG_*, `*_HOME`, TMPDIR under the job, BUNDLE_PATH, and a no-op `mise` shim.
   - Saving: every job's hand-rolled `<iso>`, the prompt boilerplate (report-filed.md:3-4), and the live-state incident class.
   - Cost: about 40 lines in anfs-work plus work.bats cases.
2. **Shrink what agents must read**:
   - AGENTS.md becomes an index of about 300 lines: what this is, the quick-reference table, the hard rules (isolation, set -e/pipefail traps, the XDG rule), and links to per-package `AGENTS.md`/README sections.
   - Move the pmm, pcm, Dispatch (to runtime), Events and Leases detail into those files, and drop history (plan ids, dated incidents).
   - Change the dispatch prompt to "read core AGENTS.md's index and the section for the package you touch".
   - Saving: about 50k tokens per job and the #1 merge hot spot (64 commits a week).
   - Cost: one docs job, done mechanically by moving sections. Freeze AGENTS.md edits for that job's duration.
3. **Per-package quick reference** (entry file, lib, tests, test command, convention suites, gotchas such as ui rspec's PATH/BUNDLE_PATH/mise and pmm/pcm off). This is part of #2, and it alone fixes `./bin/anfs`-style misses. Cost: about 60 lines.
4. **Version bump at push, not commit**; drop `WSM_VERSION`. Saving: the manifest conflicts, a paragraph in every log, the hand-bump trap and the "re-bump" memory rule. Cost: small (anfs-dev hook lib plus the push path).
5. **BACKLOG.md out of git's way**:
   - Option (a): the sink writes to a gitignored `BACKLOG.md` (the records are the truth, and the file is a view).
   - Option (b): the sink commits its own rewrite.
   - Saving: the 30 hand commits a week and the permanently dirty docs tree. Cost: small (sink.go plus `.gitignore`), but the person must choose a or b.
6. **`anfs work new` refuses or warns on untracked or dirty files in an origin's main tree** (the 06b2 plan case), and **`_job_extras` ignores harness directories** (`.claude/`) so `remove` needs no `-f`. Cost: about 15 lines plus tests.
7. **Fix the stale facts**: full run "about 30 s" is really 130 s (AGENTS.md:2707, ROADMAP.md:202/268); the `anfs` space is `anfs-dev` (AGENTS.md:2534); `log.md` is `<sub>-log.md`; space.yml:30's `.claude/settings.json`. Cost: minutes.
8. **Split wsm into `lib/wsm/*.sh`** along the existing section markers, on pcm's `anfs_lib_dir` pattern. Saving: about 30k tokens per wsm job and file-scoped greps; conflicts drop a little. Cost: one mechanical job.
9. **Log template capped at about 60 lines**: deviations, by-hand, open questions, commits, test counts. No "What was built" restating the commits. Saving: writing and reading time for agent and coordinator. Cost: a template in ROADMAP's agent section.
10. **Test-suite time**: replace fixed sleeps in claude-hook/events/listen/agents bats with poll-until helpers, and keep an eye on `-j` under parallel jobs (the rpc.bats flake). Saving: about a minute per full run plus fewer reruns. Cost: medium.
11. **Later, if listen keeps growing**: move `wsm listen` and lease renewal into runtime Go. Cost: high (a cross-language contract, release pins, no ANFS_WORK hand-over), so it is not now.
