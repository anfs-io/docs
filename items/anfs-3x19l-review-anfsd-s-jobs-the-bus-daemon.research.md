---
type: document
kind: research
created_at: "2026-12-24T01:24:08+08:00"
description: "Of anfsd's 17 jobs, 12 are the bus's (moving events in, recording them, delivering them, keeping their receivers alive); 5 are the report-fixing work (event runs, the verdict, landing, approvals, the post-merge suite), which leaves anfsd for the coordinator and agm, ppm, dsm and anfs bug"
generated: {by: claude-code, at: "2026-12-24T01:20:38+08:00"}
---

# Research: Review anfsd's jobs: the bus daemon against the work it took on before agm, dsm, rsm and fleet

For [anfs-3x19l](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.md).

Read only, 2026-12-24, against main of the docs store, runtime (3ff39f6, anfsd v0.51.0), kernel
(56a07d21), extensions (dfb0613) and the anfs source (5a3ac8d), this Mac's `~/.local/state/anfsd/`
listed, never the live anfsd, NATS or the bus. Written against the person's decision of
2026-12-24 in the item: anfsd is the bus, like the IP layer (it moves events and coordinates their
delivery, never the work); the report-fixing flow is legacy; the coordinator fixes reports with
the tools. Production limits are [anfs-ip65w](anfs-ip65w-anfsd-in-production-what-limits-it-scale.md)'s
(its [research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md)): not repeated
here; where this changes its list, recommendation 12 says so.

## In brief

- anfsd has 17 jobs. 12 are the bus's: moving events in (shipper, podman, webhooks), recording
  and federating them (recorder, the hub), the toolkit API's transport (rpc), delivery
  (matching and waking, the notify sink, the report sink's hand-off, the clock) and keeping the
  processes that receive deliveries alive (resident agents, the session watch).
- 5 are work: event runs (the supervisor: harness command lines, the footer, budgets per event),
  their outcomes (the verdict, redispatch, closing reports), landing (verify, merge, install,
  push), approvals and the inbox path, and the full suite after a merge. They came with agents/02b
  and 04 (2026-10-23), when there was no coordinator, agm, dsm or rsm; AGENT-NATIVE.md principle
  9 already named the risk ("anfsd accreting workflow opinions until it is chorus again").
- They are barely used here: the only run record on this Mac is a smoke test (`rjayroach/smoke`,
  2026-12-16), there is no approvals directory, and dispatch is paused (the person's, since
  2026-12-16; restored 2026-12-23 after anfs-ne9ln). Removing them costs no live workflow.
- The target needs little that is new: the coordinator is already woken on `report.created` (it
  is in `wsm wait`'s default wake set, `ANFS_LEASE_WAKE`), `agm work` makes and checks jobs,
  `anfs inbox ask merge --job J` already records a merge for a job worked by hand, and `anfs bug
  close` closes. Missing: a skill with the subagent's brief, a merge command in a tool (`agm work
  merge`), ppm saying which installed packages a change touches, and the inbox in agm (anfs-1msga
  decided it).
- One gap first: with this Mac's `ANFS_REPORT_TO` (a file under `~/.local/state`, in no space)
  `report.created` is written in the machine scope (REGISTRY: "the space of the report file"),
  which neither the anfs space's rules nor its coordinator read.

## 1. What anfsd does today, one row a job

Triggers are NATS durable consumers (named), signals (SIGHUP reload, SIGUSR1 answers), timers or
child processes. "Calls" are the programs it runs; "duplicates" what it knows that a tool owns.

| # | Job (package) | Triggered by | Reads | Writes | Calls / duplicates |
| --- | --- | --- | --- | --- | --- |
| 1 | Shipper (`shipper`, `spool`) | fsnotify on `~/.local/state/anfs/events/<scope>/`, a 30 s reconcile | the month files `<scope>/<YYYY-MM>.jsonl`, `cursors.json` | stream `ANFS` (`anfs.<scope>.<type>`, `Nats-Msg-Id`), `cursors.json` | none |
| 2 | Recorder (`recorder`) | consumer `anfsd-recorder` (`anfs.>`), and one per joined hub and space | the stream; the month files' ids | `<scope>/<YYYY-MM>.bus.jsonl` | none |
| 3 | Hosts on one bus (`bus`, `config`) | start, each ensure | `~/.local/state/nats/link.env` (role, host, sources, hubs) | the staging streams `ANFS_SRC_<device>` and `ANFS`'s sources (a hub); `host` on its own events | none |
| 4 | Dispatcher: matching (`dispatch`, `space`) | consumer `anfsd-dispatch` (each rule's subjects, `source.updated`); SIGHUP; `source.updated` reloads | `wsm ls --json`; each space.yml's `id`, `dispatcher`, `rules` (legacy `dispatch`), `agents`, `access`, `approvals`, `post_merge`; a rule's `prompt_file` | run records `runs/<id>/` (`run.json`, `event.json`, the prompt), `run.submitted`/`rejected`; `redispatch/` requests | parses `agents:` itself (agm owns what an agent is: anfs-1msga) |
| 5 | Run supervisor (`supervise`, `harness`) | a submitted run with a free slot; held runs' timers; a 10 s adoption tick | the rule and role (harness, model, tools, budget), `access:`, the method table (`anfs __rpctable`'s write commands, for the denials), `paused`, `dispatch.json`'s spend | `out.log`, `claude.json` settings, `run.working`/`completed`/`failed`/`canceled`, the run's spool moved into the log stamped, `paused` (the breaker), `dispatch.json` | `agm work new|path|env`; the harness (claude, opencode, pi, agy) with per-harness argv, settings and env; `systemd-run`; duplicates agm's harness adapters (`agm.d/<pkg>/adapter turn`) and anfs-6g8un's debt 13 |
| 6 | Outcomes (`supervise/outcome.go`, `verdict.go`) | a `land:` run ending with exit 0 | the final answer's last `VERDICT:` line, the job's commits | `verdict`, `outcome` in `run.json`; `run.resolved`; a redispatch of its own | `anfs bug close <id> --reason` as anfsd |
| 7 | Landing (`land`, `supervise/land.go`) | `fixed` with commits; an answer (SIGUSR1); each rule load and wake (expiry) | `.job.yml` (agm's, read directly), the origins' `main`, `$ANFS_SOURCES_HOME/<org>/<label>` (anfs source's layout), ppm's trackers (`<org>/<name>.yml`, read directly) | `approvals/<id>/` (`approval.json`, `commits.txt`, `diffstat.txt`, `verify.log`, `step.log`), `approval.*`, `source.updated` | the rule's `verify:` argv; `git merge --ff-only`, `git push`; `ppm install <org>/<name> -y`; `anfs bug close --commit --source`; duplicates which package a path is (ppm's), which source an origin is (anfs source's), a job's repos (agm's) |
| 8 | Approvals and the inbox path (`land/policy.go`, `cmd/anfsd/inbox.go`) | rule load (policy changes); `anfsd inbox answer|ask` | `approvals:` (each space's own only: anfs-30w1u), `policy/<space id>.json`, `answer.json` | `policy/`, `approval.requested` for a policy, `inbox/summary.json` | refuses inside a run by process ancestry (`ps`); the kernel's `anfs inbox` (anfs/anfsd's `anfs-inbox`, 598 lines) wraps it; duplicates the policies cascade (kernel `lib/anfs/policies`, anfs-r43pk) |
| 9 | Report sink (`sink`) | consumer `anfsd-sink-report` (`anfs.*.anfs.report.>`); the hub takes other hosts' too | the event | through `anfs bug __sink`: the report file or the docs store's item; then `git commit --only --no-verify` of that path (`Dsm-Item:`, `Generated-By:`) | `anfs bug __sink`; the commit is Go of its own (`sink/commit.go`), where cxm and rsm commit through the kernel's `commit.sh` |
| 10 | Full suite after a merge (`postmerge`) | `source.updated` on a source's main | the space's `post_merge:`, the source's origin, the runner's history lines | a scratch clone in `/tmp`, `post-merge/<org>/<label>/`, `tests.passed`/`failed` | the suite; `anfs bug new --package` / `bug note` / `bug status` as anfsd; duplicates the package of a failing file |
| 11 | Notify sink (`notify`) | consumer `anfsd-notify` (the `notify: person` rules' subjects, `notify.test`, `approval.>` when named) | the rules, the inbox's approvals | `notify.json`, one notification a window | `anfs notify --json --from anfsd` |
| 12 | The clock (`schedule`, anfs-qn379) | every so often per job (status.json's last start) | `ppm list --meta schedule --json` (packages' `meta.schedule`) | `schedule/<org>/<pkg>/<name>/`, `schedule.failed` | `cxm gather --due -a --commit`, `rsm run --due -a --commit` |
| 13 | Resident agents (`resident`, anfs-1msga) | `agm status --json` at start and SIGHUP; a 10 s tick | `agents/<space id>/<role>/` (agm's `up`, `down`, `agent.json`, `session.json`, the adapter's `spend.jsonl`), `paused` | `state.json`, `out.log`, `agent.*` | `agm __exec <space>/<role>`; `systemd-run --scope` on Linux |
| 14 | Session watch (`sessionwatch`, anfs-k61py) | start; the child's end | none | `session-watch.json`, `.log` | `agm session watch` |
| 15 | Podman follower (`podman`, agents/02c) | the child's lines | `podman events --format json` | `container.*`, `pod.*`, `podman.connected`/`disconnected` (machine scope), `podman.json` | `podman events`; knows pcm's label (`data.pcm`) |
| 16 | Webhook receiver (`hooks`, anfs-mszto) | a POST on `127.0.0.1:$ANFSD_HOOKS_PORT` | the body, `hooks/token` | `error.created`, `telemetry.alert` (machine scope), `hooks/seen.json` | none |
| 17 | The toolkit API (`rpc`, anfs-rgori) | a connection (TCP 47100 on macOS; two unix sockets on Linux) | `anfs __rpctable` (the CLI's method table), `~/.local/state/anfs/rpc/token.*` | nothing of its own | the tool's own command with `--json`; else `anfs rpc --grant` |

Its own commands: `anfsd run`, `ship --once`, `validate` (the event profile), `rules` and `match`
(read by `agm rules` and `agm match`), `render` (a run's log, for `agm run logs`), `inbox answer`
and `inbox ask` (for `anfs inbox`), `hooks url|serve`, `version`. Its settings: `anfsd.env` and
`anfsd.local.env` (`ANFSD_MAX_RUNS`, `ANFSD_DAILY_USD`, `ANFSD_BREAKER`, `ANFSD_AGENTS`, ...).

## 2. The report flow, end to end

### Today

| Step | Who | What |
| --- | --- | --- |
| 1. File | the reporter (an agent through the anfs-bug-report skill, or the person): `anfs bug new` (kernel `distro/lib/anfs/report.sh`) | the record in `~/.local/state/anfs/reports/<space id>/<id>.md` (or, when `ANFS_REPORT_TO` is in a docs store, the item through `dsm new item`); `report.created` in the space around the file (data `package`, `source`, `title`, `to`, `summary`); it renders the file itself when anfsd is down |
| 2. Ship | anfsd's shipper | the line to `anfs.<id>.anfs.report.created` |
| 3. Render | anfsd's report sink, then `anfs bug __sink` | the report's section or item; anfsd commits that one path |
| 4. Match | anfsd's dispatcher | the anfs space's `fix-core-report` (`data: {to: file, source: anfs/kernel}`) or `fix-stack-report`; the guards; a run record. In parallel `wsm wait` wakes the space's coordinator from the files (report.created is in its default wake set) |
| 5. Run | anfsd's supervisor | `agm work new fix-<id> kernel`, then `claude -p` with anfsd's settings, the allow-listed environment, the rule's prompt (`prompt_file: prompts/report-created.md`, in the anfs source's `spaces/prompts/`, linked into the space) and anfsd's footer; the agent reproduces, fixes, commits, ends with `VERDICT:` |
| 6. Verdict | anfsd's outcomes | `fixed` with commits: verify (`agm work run {{job}} kernel -- packages/core/tests/all --changed main --rerun --no-timing`), once more by a redispatch if it fails; `already-fixed`, `not-a-bug`: anfsd runs `anfs bug close --reason`; `needs-decision`: the inbox |
| 7. Approve | the person, `anfs inbox approve` (or the ui) | `anfsd inbox answer` writes `answer.json`, SIGUSR1; anfsd checks it again |
| 8. Land | anfsd's lander | `git merge --ff-only` per repo, `source.updated`; then an install approval, `ppm install` of each installed package the merge changed (not anfsd or nats); push stays by hand (the anfs space's `land: [merge, install]`) |
| 9. Close | anfsd | `anfs bug close <id> --commit <head> --source <source>`; `report.closed`; cnfs's `anfs bug wait` returns |
| 10. Suite | anfsd's post-merge | the kernel's whole suite on main's new commit; a failure is `anfs bug new` (back to 1) or a note |

Why anfsd does 3 to 10: agents/02b (dispatch, 2026-10-23) replaced a session that grepped
BACKLOG.md, and agents/04 (the inbox) made landing a declared step, before any coordinator, agm,
dsm or rsm existed; the hand-run pipeline of 2026-10-22/23 needed something that stayed up.
Since then: the coordinator role and its wake (agents/06), dsm (anfs-hgiui), agm with jobs, runs,
harness adapters and the inbox decided its (anfs-1msga, anfs-x11ls), rsm (anfs-esvxe).

### The target (the person's decision)

| Step | Who | With |
| --- | --- | --- |
| 1. File | the reporter | `anfs bug new`, into the space's docs store (its item; recommendation 10) |
| 2. Ship, render | anfsd (the bus) | the shipper; the sink hands the event to `anfs bug __sink`, which renders and commits itself |
| 3. Wake | anfsd's delivery (today `wsm wait` from the files) | the space's coordinator: the person's session at the space's root, or the resident `anfs/coordinator` (`agm up`) |
| 4. Triage | the coordinator | `anfs bug show <id>`, `dsm show <item>`; what is the person's goes to them (a dsm question, the inbox) |
| 5. Fix | a subagent the coordinator dispatches, in `agm work new fix-<id> <repos>` | the brief of a skill (recommendation 4); it reports back its verdict to the coordinator, in its context: nobody parses a line |
| 6. Check | the coordinator | `agm work run <job> <repo> -- <the package's suite>` |
| 7. Record | the coordinator | dsm (the item's state and notes, `Dsm-Item:` on every commit) |
| 8. Approve and land | the person through `agm inbox` (policy `person`), or the coordinator (policy `auto`) | `agm work merge <job>` (asks when the policy says so), `ppm install` of what `ppm` says changed, `git push` by the person |
| 9. Close | the coordinator | `anfs bug close <id> --commit <sha> --source <source>` (or `--reason`) |
| 10. Suite | the builder's handler on `source.updated`, or the coordinator | the full suite; a failure files a report (back to 1) |
| 11. Account | rsm, later | its reports read dsm and the commits |

## 3. Each job: the bus's, or a tool's

The line: anfsd keeps a job when it must hold a subscription, a listener, a timer or a process's
life, and does no more than move an event or call a declared command; it never decides what an
event means for the work (no prompt, verdict, merge, install or close).

| # | Job | Kind | Verdict | Where / what anfsd keeps |
| --- | --- | --- | --- | --- |
| 1 | Shipper | the bus | keep | all |
| 2 | Recorder | the bus | keep | all |
| 3 | Hosts on one bus | the bus | keep | all (anfs-ip65w's items 1, 2, 7, 8) |
| 4 | Dispatcher: matching | the bus, half | keep matching and waking; remove what starts a run | rules keep `on:`, `wake:`, `notify:`; `wake:` delivers to a role that runs (a resident or a lease holder), never starts one; `job:`, `prompt`, `prompt_file`, `args`, `harness`, `tools`, `timeout`, `rate`, `stale`, `retries`, `overflow`, `hold`, `land`, `verify` go; roles are read from agm (`agm status --json`, or a resolved roles list), not parsed here |
| 5 | Run supervisor | work | remove | the coordinator's subagent replaces event runs; the harness knowledge is agm's adapters' already (anfs-6g8un debt 13 paid by deleting `internal/harness`); a fenced headless run, if the person wants one, is agm's (question 2) |
| 6 | Outcomes | work | remove | the verdict is the subagent's report to the coordinator; closing is `anfs bug close` by the coordinator |
| 7 | Landing | work | move | merge: `agm work merge <job>` (land/perform.go's checks: origin on main, clean tree, branch at the head, fast-forward; `source.updated`); install: `ppm changed` then `ppm install`; push: the person's `git push`; verify: the coordinator's `agm work run` |
| 8 | Approvals, the inbox path | work | move to agm | `agm inbox` (anfs-1msga decision 1), its requests made by the command that needs one, performed by the answering CLI in the person's process (its SSH agent for a push, no `SSH_AUTH_SOCK` in anfsd's environment), the policy read through `lib/anfs/policies` (anfs-30w1u fixed there, not in runtime), `summary.json` written by agm |
| 9 | Report sink | the bus, half | keep the delivery; move the commit | `anfs bug __sink --commit` through `commit.sh`, as cxm and rsm commit; anfsd keeps the consumer and the rule that only the hub writes into a docs store |
| 10 | Full suite after a merge | work | move | the builder package's (anfs/dev) handler on `source.updated`: the scratch clone, the runner, the package of a failing file, the report or the note; anfsd delivers the event (recommendation 6) |
| 11 | Notify sink | the bus | keep | delivery to the person; `anfs notify` delivers |
| 12 | The clock | the bus | keep | it calls a package's declared command and nothing else; folded into recommendation 6's contract |
| 13 | Resident agents | the bus (the receiver's life) | keep | start, restart, adopt, stop; agm owns what an agent is; the budget numbers are agm's (`spend.jsonl`, `budget_usd`) |
| 14 | Session watch | the bus (agm's delivery) | keep | the process's life; agm's logic |
| 15 | Podman follower | the bus (ingress) | keep | could become `pcm events` as the child, as the session watch is agm's: not now |
| 16 | Webhook receiver | the bus (ingress) | keep | all |
| 17 | The toolkit API | the bus (transport) | keep | the model of the rule: the method table and every refusal are the CLI's |

So 12 kept (two of them, 4 and 9, lose their work half), 5 leave (5, 6, 7, 8, 10). What is left of
anfsd: the stream in and out, delivery (to roles, tools' handlers, the person) and the life of the
processes that receive it.

### What the coordinator needs to do the report flow itself

1. The wake: `report.created` in its space. Its data has `package`, `source`, `title`, `to`,
   `summary`; add the item (`item`, the dsm id) when the report is a docs store's item, and file
   reports into a space (recommendation 10).
2. Its definition (extensions `agents/coordinator`): today `toolkit: read` and read-only tools,
   and instructions that say "work that needs more than reading is a dispatched run's". It needs
   the harness's subagent tool, `agm work new|run|path`, git commit in a job, `dsm` writes,
   `anfs bug close`, `agm inbox ask`, `agm work merge` under the policy; its instructions say how.
3. A skill with the subagent's brief: what `prompts/report-created.md` says today (reproduce in
   the job with a temp HOME and every `XDG_*` path in the job's TMPDIR; a fix with a test; the
   test file, then the package's suite once; commit with the id; a summary with every test's time
   and the suite's last line; end with fixed, already-fixed, not-a-bug or needs-decision and one
   line), plus what the coordinator does with each answer.
4. Approvals and landing through the tools: `agm work merge`, `ppm changed`, `ppm install`,
   `anfs bug close`, and `agm inbox` for what is the person's. Push stays the person's.
5. Its budget: the resident's `budget_usd` (5 in the definition) covers the subagents it starts;
   event runs had $10 a report (the anfs space's `maintainer`).
6. Live: on this Mac the pause flag stops residents too, so through the migration the coordinator
   is the person's session at the space's root (anfs/claude's hooks hold the lease); a resident
   only once the person resumes.

### What happens in space.yml

| Key | Today (reader) | Target |
| --- | --- | --- |
| `rules:` | anfsd | stays anfsd's (anfs-hgiui decision 12): `on:` with `wake:` (deliver) or `notify: person`; the run keys go: warned for one release, then invalid |
| `prompt_file:` and `prompts/` | anfsd | gone; the text is the skill's |
| `agents:` roles | anfsd parses; agm declares | agm's only; `maintainer: {harness: claude, concurrency, budget_usd}` (an event role) goes; `coordinator: {agent: anfs/coordinator}` |
| `coordinator: claude` | wsm, the claude adapter | the `agents:` entry above (anfs-1msga's open point: the organisation's coordinator by policy) |
| `approvals:` | anfsd (each space's own) | agm's commands, through the policies cascade (tighten only) |
| `access:` | anfsd (a run's reach) | gone with event runs; kept only if agm runs fenced headless work (question 2) |
| `dispatcher:` | anfsd | gone: there is nothing to stand down (principle 9's acceptance test is met by construction) |
| `post_merge:` | anfsd | the builder handler's setting (recommendation 7) |
| `agents.hooks` | agm | unchanged |
| resident agents (`run: always`) | agm declares, anfsd keeps running | unchanged |

## 4. What anfsd reads from a space, and where each should live

| Content | Today | Where it should live |
| --- | --- | --- |
| The bug-fix prompt (`prompts/report-created.md`, `prompt_file:`) | the anfs source's `spaces/prompts/`, linked into the space, rendered with `{{subject}}`, `{{job}}`, `{{data.*}}` | a skill, `anfs/anfs-bug-fix` in the kernel beside anfs-bug-report (generic: it names no space, harness or role), listed in `anfs/coordinator`'s `skills:` |
| The verdict protocol | twice: anfsd's footer (`supervise.Footer`) and the space's prompt | once, in that skill's text; anfsd's footer goes with runs |
| The footer (who you are, what you may not do) | anfsd's built-in | gone; a coordinator's subagent works under its harness's permissions and the guard (`agm guard`) |
| `rules:` | space.yml, anfsd | space.yml, anfsd: what wakes whom, what tells the person |
| Roles (`agents:`) and agent definitions | space.yml parsed by anfsd; definitions `agents/<name>/agent.yml` in a source, agm's | space.yml and the catalog, agm's; anfsd asks agm |
| `approvals:` and the accepted policy (`~/.local/state/anfsd/policy/`) | space.yml; anfsd's state | space.yml and its ancestors through `lib/anfs/policies`; the accepted copy in agm's state (`~/.local/state/agm/`) |
| `access:` | space.yml | gone, or agm's for fenced work |
| Notifications (`notify: person` rules) | space.yml `rules:` | unchanged |
| `post_merge:` | space.yml, anfsd | space.yml, read by the builder handler (the tool that owns the key, anfs-hgiui decision 11) |
| `dispatcher:` | space.yml | gone |
| The verify argv (`verify:`) | space.yml | the skill says "the package's suite"; the kernel's `packages/core/tests/all --changed main` and the extensions' per-package bats are each source's AGENTS.md "Testing" (already) |
| Machine limits (`ANFSD_MAX_RUNS`, `ANFSD_DAILY_USD`, `ANFSD_BREAKER`) | `anfsd.env` | `ANFSD_MAX_RUNS` and the breaker go; the daily ceiling counts residents only, and becomes a machine policy (machine.yml, the fleet node's entry: anfs-c1d9b's pattern) when the node settings land |

None of it needs an `.anfs/anfsd/` folder in a space: what stays anfsd's is `rules:`, one key.

## 5. Recommendations

**Needs the person:** take, change or drop each; questions 1 and 2 are choices with a default.

1. Write the line into runtime's README ("anfsd") and a dated line under AGENT-NATIVE.md principle
   9: anfsd keeps a job only when it holds a subscription, a listener, a timer or a process's
   life, and only moves an event or calls a declared command; it never decides what an event
   means for the work.
2. Keep jobs 1 to 4 and 9 to 17 of section 1 less their work halves (section 3); remove 5 and 6;
   move 7, 8 and 10 as below.
3. The coordinator does the report flow: `anfs/coordinator`'s definition gets the tools of
   section 3's list (item 2) and instructions for a report; its wake is unchanged.
4. A kernel skill `anfs-bug-fix` holds the subagent's brief and the four answers, taken from
   `prompts/report-created.md`; the prompt file and anfsd's footer then go.
5. Landing through the tools: `agm work merge <job>` (land/perform.go's checks and
   `source.updated`, moved from Go to agm), `ppm changed <repo> <base>..<head>` (the installed
   packages a change touches, anfsd and nats flagged by hand), `anfs bug close`; push stays the
   person's.
6. One contract for what anfsd delivers to a tool: a package declares, in its `meta:`, the events
   or the clock it takes and the command (`meta.schedule` extended, an event on stdin); the
   report sink and the clock move onto it, and `anfs bug __sink` commits what it renders.
7. The full suite after a merge leaves anfsd for the builder package (anfs/dev) as a handler on
   `source.updated`, `post_merge:` its key.
8. The inbox and approvals move to agm as anfs-1msga decided: `agm inbox`, a request made by the
   command that needs it, performed by the answering CLI, the policy through `lib/anfs/policies`
   (anfs-30w1u's runtime half is dropped, its fix goes there).
9. In space.yml, the run keys of `rules:` are warned for one release and then invalid; `dispatcher:`
   and `access:` go; `coordinator:` becomes an `agents:` entry; the anfs space's `maintainer` role,
   `fix-core-report`, `fix-stack-report` and `spaces/prompts/` are deleted (by `wsm migrate`, the
   person's command, where it can write them).
10. Reports reach a space: `report.created` carries `item` when the report is an item, and this
    Mac's `ANFS_REPORT_TO` points at the anfs docs store (or a report is routed to the space that
    owns its package), so the coordinator is woken.
11. The migration, in this order, dispatch staying paused throughout:
    1. Now: `enabled: false` on the anfs space's two fix rules, so a bare `agm resume` (anfs-ne9ln)
       starts no run.
    2. The skill and the coordinator's definition; the person proves one real report end to end in
       their session at the space's root, with today's tools (`agm work`, `anfs inbox ask merge
       --job`, which anfsd already performs for a job worked by hand, `anfs bug close`).
    3. The tools: `agm work merge`, `ppm changed`, `agm inbox`, the sink's commit, the report's
       data and routing.
    4. The handler contract; the sink, the clock and the post-merge suite on it.
    5. A runtime release without event runs (5, 6, 7, 8, 10; `internal/harness`, `land`,
       `postmerge`, `render`, `inbox`); agm's `run`, `unhandled` and `redispatch` commands retire,
       `rules` and `match` stay for wake and notify rules; the kernel's "Dispatch" section,
       COMMANDS.md, AGENT-NATIVE-OVERVIEW.md §2.2 rewritten. The pause flag then holds residents
       only.
    6. The person's `agm resume` and `agm up anfs`, when they want a resident coordinator.
12. Tell anfs-ip65w's author: its item 10 (runs/ pruning) shrinks and its recommendation 5's
    anfs-i7wc (sandboxed runs) becomes question 2's; anfs-x11ls's step 7 (`anfs inbox` into agm)
    is recommendation 8.

Questions:

1. Delivery of wakes: keep `wsm wait` reading the files (it works, one host), or have anfsd
   deliver a role's events over the bus (a consumer per role, any host; anfs-xfuc's lead)?
   Default: keep `wsm wait` now, the bus later with anfs-xfuc.
2. The subagent's fence: the coordinator's harness subagent works with the coordinator's
   permissions (the guard on main, the harness's own sandbox); event runs had 02d's fence (an
   environment allow-list, no network, the credential files unreadable). Accept that, or have agm
   offer fenced headless work (`agm` runs a job's agent through the adapter's `turn` with that
   fence) for the coordinator to call? Default: accept, and file the agm option as an idea.

### Follow-up items (not filed)

| Kind | Unit | Title |
| --- | --- | --- |
| task | agents | The coordinator fixes bug reports: its tools, its instructions, the anfs-bug-fix skill's brief |
| task | agents | agm work merge: fast-forward a job into its sources' main, checked, with source.updated |
| task | ppm | ppm changed: the installed packages a commit range touches, for the install after a merge |
| plan | agents | The inbox and approvals in agm: requests by the tools, performed by the CLI that answers |
| plan | agents | Handlers on the bus: a package declares the events or clock it takes; anfsd runs its command |
| task | report | anfs bug __sink commits what it renders (commit.sh), so anfsd's report sink only delivers |
| task | dev-source | The full suite after a merge: the builder package's handler on source.updated, out of anfsd |
| task | report | report.created carries its item, and a report filed in no space reaches the owning space |
| plan | agents | anfsd without event runs: the run supervisor, outcomes, landing and harnesses removed |
| task | agents | The anfs space's report flow on the coordinator: its fix rules, maintainer and prompts removed |
| idea | agents | Fenced headless work through agm: a job's agent in the adapter's turn, the 02d fence kept |

The first is the person's proof (recommendation 11.2); the plan "anfsd without event runs" is
`after:` the first eight.
