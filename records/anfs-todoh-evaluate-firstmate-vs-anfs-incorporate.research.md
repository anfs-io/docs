---
type: document
kind: research
created_at: "2026-12-24T13:15:22+08:00"
description: "FirstMate fills the layer agm, dsm and the coordinator now fill: run it beside anfs as a package, lift two ideas, adopt none of it"
generated: {by: claude-code, at: "2026-12-24T13:13:19+08:00"}
---

# Research: Evaluate: FirstMate vs anfs (incorporate, partial adoption): beside anfs, not part of it

For [anfs-todoh](anfs-todoh-evaluate-firstmate-vs-anfs-incorporate.md).

Written 2026-12-24 by claude-code with the project-eval skill. Read, nothing installed or run:
FirstMate's repository (`kunchenguid/firstmate` at `ed7ea46a`, 2026-12-17, a scratch clone),
its README, VISION.md, AGENTS.md, docs/configuration.md, docs/hc-backend.md,
docs/herdr-backend.md, docs/extension-bindings.md, `bin/fm-bootstrap.sh`, `bin/fm-spawn.sh`;
GitHub's API; tasks-axi's README and npm entry. Our side: the baseline
`records/op6dkcqdek-orchestrators-eval.md` (2026-10-04), anfs-6g8un (its question 4), anfs-t1eky,
anfs-1e99h, anfs-k61py, anfs-hgiui, the units firstmate-foundation, factory-e2e and factory-vm,
`agm help harnesses`, `agm help hosts`, agm's herdr session host, extensions'
`packages/firstmate` and `packages/herdr-tui`, `ppm show|deps|validate`, the kernel's guide
"Just the package manager" and both glossaries.

## 1. What FirstMate is today

- **What**: "Talk to one agent. Ship with a crew." An "agent distro": a folder of instructions
  (AGENTS.md, 7,478 words, under a stated ceiling of 9,000), skills and bash scripts that any
  verified harness inhabits. You clone it and run your harness in it; that session is the
  *first mate*. It never edits a project: it writes a brief and spawns *crewmates*, each in its
  own treehouse worktree and terminal, supervises them with a script that spends no tokens, and
  brings back pull requests, local merges or written reports. Merges and anything destructive
  wait for the *captain*'s word (per project `+yolo` grants standing autonomy).
- **Its own scope** (VISION.md): it "owns exactly one thing: the layer between the captain's
  intent and the agents that carry it out"; "empowers exactly one individual; collaboration
  between humans belongs to other systems"; "not a general agent framework, not a hosted
  service"; "a template one person clones, owns, deeply customizes".
- **Harnesses**: Claude Code, Grok, Pi, Oh My Pi, Codex, OpenCode, Cursor, Antigravity, each a
  launch template in `bin/fm-spawn.sh`; workers start with approvals bypassed
  (`--dangerously-skip-permissions`, `--yolo`), isolated by their worktree only, as the user.
- **Session backends** (`bin/backends/`): tmux (the verified reference), herdr (the classic
  `herdr` line, its own CI lane, verified 0.7.1 to 0.8.0, protocol 14 or newer), and
  experimentally zellij, orca, cmux, paseo, rex, t3code, tern and **hc** (herdr-core 0.1.14 or
  newer: new since our baseline). The hc backend polls (no event stream), refuses secondmates,
  and its workers inherit `HC_*` (the same reach anfs-97sld closes for our runs). The accepted
  list is closed: "any other value is rejected until another adapter is implemented and
  verified" upstream.
- **Backlog**: through tasks-axi only (`bin/fm-tasks-axi.sh`); the default markdown backend
  (`data/backlog.md`: Queued, In flight, Done). FirstMate's docs name a Beads adapter;
  tasks-axi's own README (0.2.6, 2026-09-22, MIT) lists markdown as the only shipped backend
  behind a compiled-in `Store` interface, sqlite and github/jira/linear planned (*unsure* which
  is current). A dsm backend would be a TypeScript change in tasks-axi, not a plug-in.
- **State**: `FM_HOME` (config/, data/, state/, projects/), the fleet ledger
  (`fleet-ledger.jsonl`, versioned), status files, reports; worktrees in treehouse's pool
  (`~/.treehouse`).
- **One extension seam**: trusted external packages bound per home
  (`config/extensions.d/`, a `firstmate-extension.json` manifest, content-addressed copies,
  digests checked at each call) for one capability, `process-event-adapter` version 1, "not a
  general plugin system"; each new capability "requires a separately reviewed contract rather
  than interpreting an unknown manifest field optimistically".
- **Its own toolchain**: treehouse, no-mistakes, gh-axi, tasks-axi, quota-axi,
  chrome-devtools-axi, lavish-axi (optional), all the author's; the axi floors are "the current
  latest published" version and drift upward on purpose.
- **Maturity** (GitHub API, 2026-12-24): MIT (the LICENSE file, Kun Chen); created 2026-06-12;
  9,783 stars, 2,932 forks, 2,985 open issues and pull requests; 212 contributors (anon);
  588 commits since 2026-09-25, of which the author 86 (15%; 47% over its life); last push
  2026-12-17; **no releases and no tags**: a pin is a commit. 460 commits since the commit our
  package pins. About 154k lines of bash in `bin/`, 387 test files. No telemetry found.
- **Who**: one developer's open project, no company, no pricing (unchanged from the baseline).

## 2. What changed on our side since 2026-10-04

The baseline made FirstMate "the default interactive front end" against an orchestrator
contract whose work in and out was chorus's `plan.md` and `log.md`. Since then:

- chorus is retired (anfs-hgiui, done): records are dsm's, the docs store the system of record;
  contract items 3 to 5 have nothing to point at.
- agm owns agents: definitions, sessions on a session host, the lifecycle hooks every harness
  runs, the guard on default branches, jobs in `~/work/<job>` landed by `agm work merge` under
  the space's `approvals:` (anfs-1msga, anfs-1cmao).
- A space names its coordinator's harness, explicit and inherited; harness packages declare
  capabilities toward anfs, `coordinate` first; their shape is open (anfs-6g8un, Q4, decided
  2026-12-25). Not built yet: no harness package declares a capability today.
- Runs: anfsd runs a declared command; agm pairs the harness package's adapter with the session
  host, herdr-core's or a plain process of agm's own (anfs-t1eky); services depend on
  infrastructure only and learn state over the bus (anfs-1e99h).
- The doors: core alone, agents (the default) and fleet (anfs-k61py; the kernel guide "Just the
  package manager"); herdr (herdr-core) is the agents door's, herdr-tui is "optional, untried".

## 3. The package today (extensions `packages/firstmate`, read only)

- `anfs/firstmate` 0.1.7, layer agents-extensions; `ppm validate package` passes (one warn: an
  unquoted description). Depends on mise, herdr-tui (brew `herdr`, the classic TUI), claude,
  node, git, python; brew jq; perl on Linux. `ppm deps` installs 18 packages: through
  `anfs/claude` it brings `anfs/agm`, `anfs/wsm` and `anfs/psm`, so FirstMate from the core door
  alone pulls in the agents door's tools.
- `install.sh` clones upstream into `~/.local/share/firstmate/repo`, detached at
  `42dd906d` (2026-10-04, the evaluated commit; it still exists upstream); removing runs
  `firstmate down` and deletes `~/.local/share/firstmate`. mise pins treehouse 3.1.2,
  no-mistakes 1.84.0 and the axi tools (FirstMate's floors at head are above some of them:
  *unsure* which, not checked against the registries).
- The `firstmate` launcher (up, attach, status, prompt, note, project add, doctor, down) starts
  one herdr (classic) session with an allowlisted environment and writes Claude Code's trust
  entry for the repo in `~/.claude.json`. `project add` clones the project into
  `FM_HOME/projects`: the crew never works in the space's checkouts.
- **It should still install** on its pin (nothing it fetches is gone), but its test is broken:
  `tests/roundtrip` copies `$ANFS_SOURCES_HOME/anfs/{core,stack}`, which are now `kernel` and
  `extensions` (`cp` fails before the box starts), and installs `herdr` (now herdr-core) where
  the package needs `herdr-tui`. Not run (it needs podman and a box).
- Named elsewhere: wsm's lease holder kinds (`firstmate`), kernel AGENTS.md's leases and
  `~/.claude.json` lines, extensions AGENTS.md ("not yet" on the standard library), herdr-tui's
  README, runtime's space test (`dispatcher: firstmate` is refused), anfs-pi1lb
  (chrome-devtools-axi, lifted from its toolchain).

## 4. Overlap and gaps, feature by feature

| FirstMate | anfs | Gap |
|---|---|---|
| the first mate: one conversational supervisor that never edits | the space's coordinator under agm, its role lease (wsm), woken by its events; the ui talks to it over the bus (anfs-b5z1z) | none: the same role |
| crewmates in treehouse worktrees, ship or scout | jobs (`agm work`, `~/work/<job>`), a subagent per fix (bug-fix skill) | small |
| ten session backends | agm session hosts: herdr-core's; plain process planned (anfs-t1eky) | medium in breadth, not needed |
| eight harness launch templates | harness packages with agm adapters (claude, opencode, pi) | small |
| token-free supervision (watcher, Stop hooks, wedge alarms) | anfsd, the bus, agm's lifecycle hooks (idle, waiting, stop), the host's status and events | none |
| backlog in tasks-axi | dsm: items, units, questions, the `Dsm-Item:` trailer | not a goal (two systems of record) |
| the captain's word for merges, `+yolo` grants | the guard, `approvals: merge: person`, `needs: person`, `dsm verify` | none |
| workers with approvals bypassed, worktree isolation | dispatched runs confined (settings, sandbox, `Denied`, `Secrets`) | ours ahead |
| fleet ledger, status files | events on the bus (anfs-io/events), the event log | none |
| remote secondmates over herdr | remote-agents unit; `hc run --on` later (anfs-t1eky step 6) | small |
| process-event-adapter/1 extension binding | packages' declarations; capabilities decided, shape open | lift the shape |
| a 9,000-word ceiling on the always-loaded contract | kernel AGENTS.md, loaded through CLAUDE.md's `@AGENTS.md`, 77,419 words | large: ours behind |
| Herdr.app labels (`herdr.space`, `herdr.tab`) | agm's herdr host labels org, space, harness, agent, role only | *unsure*: check |
| skills `/ahoy`, `/bearings`, `/afk`, `/stow` | `dsm next`, the ui, the coordinator's start brief | none |
| one person, one home | organisations, spaces, more people (anfs-zzmqe) | not their goal |

The philosophy differs in one place that decides the rest: FirstMate's records are its home's
(`FM_HOME`, tasks-axi), private to one captain; anfs's are a docs store in git, shared by a
space's people and agents, and its supervision is a service on a bus. Each is a complete answer
for the same layer.

## 5. The options

| Option | What it takes | Cost | Partial anfs? | Verdict |
|---|---|---|---|---|
| A harness package with `coordinate` | an agm adapter (interactive, turn, attach, hooks, guard) running a harness inside FirstMate's folder | large, and a claim it cannot keep: its first mate follows its own 7.5k-word contract, not agm's hooks, dsm or the bus; it is not a harness but runs in one | no: it needs agm | no |
| A session host | none: FirstMate consumes session hosts; the reverse (an `agm` backend in FirstMate) is an upstream change to a closed list | medium upstream, then churn | no | no |
| A front end over agm | its first mate taught (skill or fork) to use `agm work` and `dsm` in place of treehouse and tasks-axi | large: its scripts require both; 588 commits a quarter to rebase on | no | no |
| Its backlog on dsm | a dsm backend in tasks-axi (TypeScript, upstream) | medium, someone else's project | yes: core, wsm, dsm | not now; only on demand |
| Beside anfs, no integration | nothing in anfs; the person installs it (git clone, or our package) | none, or one refresh per pin | yes: any door | yes |
| Drop the package | `git rm`, a release note | small; loses the easy install | yes (git clone) | second choice |

What works beside anfs with no integration, per part of anfs a person takes:
- **core alone** (ppm): installs FirstMate and its toolchain, pinned, removed cleanly (the
  package's purpose); today the package pulls the agents door's agm, wsm and psm through
  `anfs/claude`.
- **psm skills**: FirstMate's crew found and invoked a psm skill natively (the 2026-10-04 spike).
- **dsm** in the project: documents and items readable by any agent; FirstMate's backlog stays
  its own.
- **agm and anfsd** in the same space: two coordinating layers. They do not break each other
  (FirstMate's crew edit clones under `FM_HOME`, so the guard never sees them: *unsure*, not
  exercised), but each has its own idea of what is in flight. One per space.

## 6. Sources (read 2026-12-24)

- https://github.com/kunchenguid/firstmate (README.md, VISION.md, AGENTS.md, LICENSE,
  docs/configuration.md, docs/hc-backend.md, docs/herdr-backend.md,
  docs/extension-bindings.md, bin/fm-bootstrap.sh, bin/fm-spawn.sh at `ed7ea46a`)
- https://api.github.com/repos/kunchenguid/firstmate (and `/releases`, `/contributors?anon=1`,
  `/commits?since=2026-09-25T00:00:00Z`)
- https://github.com/kunchenguid/tasks-axi (README.md, main);
  https://registry.npmjs.org/tasks-axi
- Baseline: [records/op6dkcqdek-orchestrators-eval.md](op6dkcqdek-orchestrators-eval.md)
