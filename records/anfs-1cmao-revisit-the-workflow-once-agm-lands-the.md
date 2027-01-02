---
type: item
id: anfs-1cmao
title: "Revisit the workflow once agm lands: the guard, skip, reports, the skill"
kind: idea
state: done
unit_id: mwuwe6que9
tags: [christmas-2026]
created_at: "2026-12-23T04:45:40+08:00"
closed_at: "2026-12-24T02:43:10+08:00"
generated: {by: claude-code, at: "2026-12-23T04:45:40+08:00"}
---

# Revisit the workflow once agm lands: the guard, skip, reports, the skill

The person (2026-12-23): with agm (anfs-1msga) taking the harness layer and the agent tooling,
and "chorus" reserved for future use, what is left of chorus is the workflow: the guard on
governed repos' default branches, `chorus skip`, the session brief, the reports and their timer,
the chorus skill, the trailer method. Revisit it once agm lands: it will be clearer where each
piece goes; perhaps into the reports, into dsm, into agm's hooks, or simply configurable
policies; hopefully spread into existing tools rather than a package of its own.
Related: records/mwuwe6que9-chorus.md (decisions 14, 16, 20), anfs-hgiui (the split of 2026-12-20).

## The space page's Agents section (2026-12-23)

The person, looking at anfs/marketing's page (old paths): is the Guard section (chorus's ui plugin,
extensions/packages/chorus/ui/views/guard_section.rb) being ported to agm? Should it rather be an
"Agents" section, with Guard under it, so agents' related assets have a place in the ui as agents
grow?
Claude: not ported by agm (agm took `anfs agent`: runs, rules, dispatch); the guard is this item's.
Proposed, not decided:
1. A space page's Agents section with subsections: Coordinator (own, inherited from an ancestor,
   or none, with its layer: the cascade library), Running (agm's agents here: up/down, budget,
   spend), Guard (level, repos covered, skips: a policy on what agents may do), Rules (what
   dispatches here).
2. The ui's plugin contract grows: a plugin contributes a subsection into a named section (agm and
   chorus into Agents; later cxm under Records), instead of each adding a top-level section.
3. The guard says "inherited from anfs" as plainly as the docs store row does.

**Decided:** (the person, 2026-12-23) chorus is split up:
1. The guard goes to agm: an agent policy in each space's space.yml, in the same cascade as the
   coordinator (organisation, ancestors, space); `chorus skip` becomes an agm command, still the
   person's alone.
2. Reports go to rsm, beside cxm.
3. The brief goes to cxm's CONTEXT.md (anfs-rcld0).
4. The chorus skill's content goes to the agm and dsm skills.
5. chorus is left empty, its name reserved.
Started at once, on agm as merged.

## Migration plan (Claude, 2026-12-23)

Proposed, not decided where it goes past the person's decision above. Read against extensions
main 25e0397 (chorus 0.37.3, installed), kernel main f155b0c, the `agm` branches (kernel d0ba18d,
extensions 7ee1624: not merged yet), `layers` (35480a2: lib/anfs/layers.sh, not merged), runtime,
sdk, anfs/anfs and this store (`rg -L` from ~/spaces/anfs).

Two facts shape the order:
- The installed tools run from the source clones: ~/.local/bin/chorus and ~/.local/lib/chorus are
  links into the extensions clone, and ~/.claude/settings.json runs
  ~/.local/lib/chorus/claude/hook. A merge into extensions main changes the live guard at once; a
  new tool (agm's) is live only after `ppm install`. So every step adds beside chorus, and the steps
  that take chorus's pieces away wait for the person's cutover (the guard) and for cxm (the brief).
- Reports already left chorus (anfs-esvxe: `chorus report` and `chorus timer` are gone, rsm runs
  them). What is left of them is cleanup, below; nothing is built in rsm.

### What chorus does, and where each piece goes

| Piece (chorus today) | Callers | New home | Step |
| --- | --- | --- | --- |
| `chorus check <path>` (`--json`: verdict not governed, allowed, warn, block; exit 1 on block) | the three harness adapters' pre-edit; the skill; extensions AGENTS.md's table | `agm guard check <path>` (read grant), the same verdicts and JSON | 1 |
| `chorus brief [dir]` (the store, how work is written, the trailer, the branch's item, here and its verdict, the repos covered, the stores above or the register, unresolved names, the rules, a live skip) | session-start of the three adapters; check's `brief` field (a deny's reason); the skill; the project-eval skill | last: chorus's brief runs untouched until cxm merges, then goes straight into cxm's CONTEXT.md (below) | 10 |
| `chorus store list\|show` (dsm's stores, plus LEVEL, level_from, the repos covered) | the ui's Guard section (`chorus.store.show`); post_install's message; the skill | `agm guard list\|show [space]`: each space's guard, layered, each value with its layer (layers.sh); the store itself stays `dsm store` | 1 |
| `chorus skip new\|list\|end`, `chorus skip <reason>` (default 1h, at most 24h; refused under CHORUS_AGENT, 77; its grant is write today) | the person; check reads live skips | `agm skip new\|list\|end`, `agm skip <reason>`: `--grant terminal` (refused over the API and without a tty), and refused under AGM_AGENT or DSM_AGENT (77); a skip names a space | 2 |
| `chorus hook status\|install\|remove` (`--probe`; tested ranges) | install.sh's post_install and post_remove; opencode's and pi's mise comments | `agm sync` (each adapter's `hooks sync`), `agm check` (a guard row per harness: its hooks in place), `agm harness list` (versions, tested) | 3, 4 |
| `chorus lint` (dsm lint, then the guard's settings: wrong or deprecated keys) | the skill; this store's habit | `dsm lint` for the records; the guard's settings in `agm check` rows and `wsm validate` (the schema); the old shapes are not read | 1 |
| The records verbs (`chorus list`, show, new, state, ... exec dsm "for a while") | old docs and comments (lifecycle tests, extensions AGENTS.md `chorus list`); rpc-declared.bats uses chorus only as sample data | deleted: dsm | 7 |
| `chorus project`, `chorus report`, `chorus timer` (pointers to what replaced them) | none | deleted | 7 |
| CHORUS_LEVEL (this machine's level: a bare level or `<store>=<level>`) | the person (`chorus config set`) | AGM_GUARD_LEVEL in agm.env, `<space>=<level>` or a bare level, the cascade's top layer; chorus's last install copies the value once | 1, 7 |
| CHORUS_UI_URL (deprecated: dsm's DSM_UI_URL) | install.sh copies it | dropped; the copy stays in chorus's last install | 7 |
| CHORUS_AGENT, CHORUS_SESSION, CHORUS_NOW (internal) | the adapters; tests | AGM_AGENT (with DSM_AGENT, DSM_SESSION, as today), AGM_NOW | 2, 3 |
| guard.sh: space.yml `guard: {level, except}`; read for a while: policy.guard, a chorus.yml's level:, policy.governs, guard.also, report.repos (warnings) | bin/chorus; chorus lint | agm's guard library (kernel packages/agm, `.local/lib/agm/guard.sh`) on lib/anfs/layers.sh: only `guard:` read; the old shapes are wsm migrate's (none is live: anfs and rws state guard: today) | 1 |
| What the guard covers: a store's space's tree, each repo by the nearest store up it, but except | everything above | each space's own repositories (wsm's, a source among them by its clone) under the space's effective guard: organisation (the root space.yml) → ancestors → the space → AGM_GUARD_LEVEL, the coordinator's cascade (anfs-1msga); `except` a union down the tree, by name as today | 1 |
| space.yml's `guard:` in wsm's schema (x-anfs-owner: stack) | wsm validate, the ui's space page | x-anfs-owner: agm | 1 |
| $XDG_CACHE_HOME/chorus/projects.tsv (the guard's cache; the Claude hook reads it before running chorus) | check, brief, the hook's pre-filter | $XDG_CACHE_HOME/agm/guard.tsv: each covered repo's git common directory, its space and level; watched files as today | 1 |
| $XDG_STATE_HOME/chorus/skips.jsonl | skip, check | $XDG_STATE_HOME/agm/skips.jsonl; the old file left as history (a skip lasts at most 24 h: none is carried) | 2 |
| Claude Code: SessionStart and PreToolUse (Edit, Write, MultiEdit, NotebookEdit) handlers running ~/.local/lib/chorus/claude/hook; CLAUDE_ENV_FILE gets CHORUS_AGENT, DSM_AGENT, DSM_SESSION | every session on the machine | anfs/claude (extensions): a guard hook (pre-edit) beside its coordinator hook, written by its settings writer, which agm's adapter runs (`hooks sync`); it calls `agm guard check` and writes AGM_AGENT. chorus's SessionStart handler (the brief, CHORUS_AGENT, DSM_AGENT, DSM_SESSION) stays until cxm | 3 |
| OpenCode's plugin (~/.config/opencode/plugins/chorus.ts) and Pi's extension (~/.pi/agent/extensions/chorus.ts) | those harnesses | anfs/opencode and anfs/pi: an agm adapter each (today they declare meta.harness only) with `hooks check\|sync`, linking their guard plugin, which calls agm | 4 |
| ui plugin: the space page's Guard section (level, where it is set, the repos covered) | the person's space pages | agm's ui plugin (kernel packages/agm/ui), from `agm.guard.show`; the Agents section above stays a proposal (question 8) | 5 |
| The chorus skill: Before changing anything (brief; read the item, `dsm next`; check; the stores above, orient) | psm (the chorus stack links it); every brief ends "load the chorus skill" | the records half (the item first, `dsm next`, the stores above, the register) to the dsm skill; check and the guard to a new agm skill; the brief's mention stays chorus's until cxm (kernel skills/agm) | 6 |
| The skill's Guard, the skip rule, "never drop a commit when you sync" | agents | the agm skill | 6 |
| The skill's Working (the trailer, findings as items, lint), Reports (rsm's; only when the person asks), references/method.md | agents | the dsm skill (the trailer is there already; method.md moves to its references) | 6 |
| chorus-hello (a probe skill: harness discovery) | upgrade-leftovers.bats as sample data | unchanged, or renamed (question 10) | 7 |
| install.sh's migrations: the old chorus-notify service and CHORUS_NOTIFY*, the old report timer and CHORUS_REPORT*, CHORUS_UI_URL | machines that have not upgraded | kept in chorus's last package (the kernel may not name chorus) | 7 |
| guard.sh's report.repos warning, the README's and FORMAT.md's report keys | nobody | dropped | 7 |
| README.md (711 lines), FORMAT.md (chorus's keys on a store), CONVERTING.md (converting a project to the format), bin/bench-search (dsm search's benchmark) | readers; docs/reference/README.md links them | the guard's part to agm's README; CONVERTING.md and bench-search to dsm; the rest dropped | 7 |
| The stack `chorus` (extensions/stacks/chorus: nats, anfsd, anfs/chorus; skills anfs/chorus, dsm, anfs-ui-page, orient, project-eval) | `anfs install chorus`; kernel system.bats (its packages); READMEs, AGENTS.md | anfs/agm in place of anfs/chorus, the agm skill in place of chorus's; its name: question 9 | 7 |
| Tests: check, project, stores, hierarchy, org (the guard); skip; brief; claude, hooks (Claude's adapter); opencode, pi, adapter.mjs; chorus, help; ui/test/space_test.rb | the package | agm guard.bats, skip.bats; brief.bats stays with chorus until cxm; claude guard.bats; opencode and pi guard.bats (adapter.mjs with them); the ui test to agm's plugin; chorus.bats and help.bats go | 1-5 |
| Kernel docs: guides/chorus.md, docs/README.md, architecture/security.md ("Your default branches: chorus's guard"), overview.md, signals-events-work.md, README.md, reference/README.md; AGENTS.md (the space.yml keys table, "the chorus stack", hooks) | readers | the guard in agm's guide and security.md; the rest say the stack's new name | 7 |
| Elsewhere: anfs/anfs spaces/space.yml's comment and spaces/AGENTS.md ("the chorus skill", "chorus guards"); extensions AGENTS.md (stack, the tables of chorus's JSON, the adapters' paragraph), README, herdr-tui README, opencode's and pi's mise comments, the project-eval skill | readers, agents | agm | 7 |
| Kernel tests and data naming chorus as a sample (rpc-declared, pcm plugins and packages, the ui's tests, layering.sh's STACK_TOOLS, .layering-allow) | the kernel's suites | left: sample data; layering keeps chorus a stack name, so the kernel still names none | - |
| Runtime | none: harness.Denied names no chorus command; dispatched runs load no hooks (not guarded, as today) | `agm skip`'s terminal grant refuses it in a run; Denied derived from grants (anfs-x11ls decision 7) covers it | - |
| This store: records/mwuwe6que9-chorus.md, records/cqcsqv8hpd-workflow.md, CHORUS.md, the chorus unit's open items | readers | question 13 | - |

Layering: the guard's rules live once, in agm (kernel), and name no harness; what a harness's
events look like (Claude's PreToolUse JSON, OpenCode's plugin, Pi's extension) stays in
extensions, in each harness's agm adapter. The contract gains one line in `agm help harnesses`:
an adapter's hooks run `agm guard check --json <path>` before an edit and set AGM_AGENT in the
agent's shell (a session's start: cxm's CONTEXT.md, step 9).

### The brief: last, into cxm

The person (2026-12-23, through the coordinator): cxm is being designed and built now
(anfs-rcld0), so the brief moves last, straight into cxm's CONTEXT.md once cxm is merged; no
interim carrier. Until then chorus's brief keeps running untouched: `chorus brief`, its library
and dsm's it reads, and the session-start half of its three adapters (Claude Code's SessionStart
handler, the session part of OpenCode's and Pi's plugins). That is the one thing the other four
moves would otherwise leave homeless, so chorus is not emptied until cxm lands. It keeps reading
space.yml's `guard:` (the same key, question 1), so its lines about the guard stay right; only
its line "Only the person runs chorus skip" goes stale at the cutover (question 7).

### The steps

Each its own branch and worktree, tested, rebased and fast-forwarded into the clone's main.
Steps 1 to 6 add beside chorus and need no cxm; step 7 is the cutover of the guard; steps 9 and
10 wait for cxm.

0. Before: agm merged (kernel, extensions) and layers merged. The guard's cascade uses
   layers.sh, and the same ancestor walk the coordinator's cascade will use (built after agm's
   live proof, anfs-1msga): step 1 builds it as agm's policy resolver, which the coordinator
   then shares.
1. kernel, agm: the guard. `agm guard list|show|check`, the cache, AGM_GUARD_LEVEL, `agm check`'s
   guard rows (settings that are wrong, a harness without the guard's hooks), wsm's schema owner.
   Breaks nothing (no hook calls it; chorus still guards). Tests: agm guard.bats (from chorus's
   check, project, stores, hierarchy and org bats: verdicts, worktrees, a source from both paths,
   except, the cascade from organisation to space, AGM_GUARD_LEVEL, a check under 50 ms with a
   generous bound, anfs-gc63c), agm.bats, wsm's schema test, layering.
2. kernel, agm: skips. `agm skip new|list|end`, terminal grant, refused under AGM_AGENT or
   DSM_AGENT; check honours a live skip. Breaks nothing. Tests: agm skip.bats (from chorus's),
   the API's refusal (77) in an rpc test.
3. extensions, anfs/claude: the guard hook, pre-edit only (`agm guard check`: deny on block,
   context on warn and on a skip), its PreToolUse handler in the settings writer, AGM_AGENT in
   CLAUDE_ENV_FILE. A hook that finds no agm exits 0, so until the person installs agm, chorus's
   handlers are what guard. Breaks nothing live: settings.json is rewritten only when the person
   runs `agm sync` (or reinstalls anfs/claude); the coordinator hook is not touched. Tests: claude
   guard.bats (from chorus's claude and hooks bats): deny on a governed main, allowed on a branch,
   chorus's and agm's handlers together in one settings.json, each writer keeping the other's,
   and chorus's own hook still denying (the live guard, proven at every merged step).
4. extensions, anfs/opencode and anfs/pi: agm adapters with a guard plugin (chorus.ts's pre-edit
   part, calling agm). Tests: their guard.bats with adapter.mjs.
5. kernel, agm's ui plugin: the Guard section; the SDK regenerated (agm.guard.*, agm.skip.list)
   and vendored. Chorus's section shows beside it until step 7. Tests: plugin-test, RuboCop, the
   SDK's rake.
6. kernel skills: agm (new: the guard, skips, never drop a commit when you sync) and dsm (the
   records half, Reports, method.md); the chorus skill still describes the live tools, so it
   stays until step 7. Tests: psm's skill checks, `anfs tool check agm`.
7. The cutover of the guard, the person's: `ppm install anfs/agm anfs/claude anfs/opencode
   anfs/pi`, `agm sync`, `agm check` (guard rows ok), a live deny (below). Then the branch
   `chorus-brief-only` (extensions, made and tested in Phase B, merged only after this): chorus
   keeps `brief` and its session-start adapters, nothing else (check, skip, lint, store, hook
   status, the records verbs, the ui plugin go); its post_install refuses (ppm_fail, next `agm
   sync`) unless agm's guard hooks are in place, then takes its own pre-edit handler and plugin
   part out, copies CHORUS_LEVEL to AGM_GUARD_LEVEL, and keeps the old migrations; the stack gets
   agm; the chorus skill goes (its content is in agm's and dsm's); the docs and AGENTS.md lines.
   Merged before the cutover it would break the live guard: settings.json's pre-edit handler
   would run a command that no longer checks.
8. Reports' leftovers, at the same merge as 7: guard.sh's report.repos warning and the README's
   report keys go; nothing in rsm changes.
9. cxm merged (anfs-rcld0): CONTEXT.md carries what chorus's brief says; the adapters' session
   start prints it (agm's hooks: a line in `agm help harnesses`).
10. chorus emptied: no tool, no adapters; its last post_install takes its session-start handlers
    out once the CONTEXT.md hooks are in place; `ppm remove anfs/chorus`; the package deleted,
    `chorus` in reserved-names (r569a's format); the store's chorus unit settled (question 13).

What the person checks live, at every step: in a Claude Code session started anywhere, an edit
to a governed repo on main (e.g. ~/spaces/anfs/kernel/README.md) is denied with the guard's
reason; at a terminal, `chorus check ~/spaces/anfs/kernel/README.md` (until step 7) or `agm guard
check ~/spaces/anfs/kernel/README.md` (once agm is installed) says block and exits 1.

### Questions for the person

1. The space.yml shape: keep the top-level `guard: {level, except}`, now agm's (no space.yml
   changes), or move it under an agents' policy key?
2. When no layer states a guard: off (today's set kept: only anfs and rws state one, and
   marketing inherits anfs's) or block everywhere?
3. A space is guarded without a docs store of its own (the guard is an agent policy now, not the
   store's): agreed?
4. A skip names a space and lets through its repos and its descendants' that inherit its guard:
   agreed? And a `guard.skipped` event in the registry?
5. `agm skip` takes the terminal grant: refused over the API and without a terminal (chorus's
   skip has the write grant today, so the API's write grant could run it). Agreed?
6. AGM_GUARD_LEVEL as the machine's override, copied once from CHORUS_LEVEL?
7. chorus's brief, kept untouched until cxm, says "Only the person runs chorus skip" after the
   cutover: may that one line say `agm skip`, or does it stay as it is?
8. The space page: the Guard section moved as it is into agm's plugin now, the Agents section
   (proposed above) later; or the Agents section now?
9. The stack is called `chorus`: rename it now the name is reserved (e.g. `bus`), or keep it?
10. chorus-hello: keep, or rename (`skills-hello`)?
11. The empty anfs/chorus 1.0.0 that cleans up after itself once agm guards (then deleted, its
    name reserved), or delete the package at once and clean up by hand?
12. The old shapes (policy.guard, a chorus.yml's level:, governs, also) are not read by agm
    (wsm migrate moves them; none is live): agreed?
13. This store: records/mwuwe6que9-chorus.md and records/cqcsqv8hpd-workflow.md (superseded by agm and dsm, or kept as
    history), CHORUS.md (the chorus as a community: kept for the reserved name?), and the chorus
    unit's open items (to units agm and dsm?).
14. OpenCode and Pi: their guard moves into anfs/opencode and anfs/pi now (step 5), or the guard
    covers Claude Code only until they get full adapters?

**Decided:** (the person, 2026-12-23, the migration plan's 14 questions) agreed with Claude's
leans on all, except:
- 9. The chorus stack still has a purpose (nats, anfsd, the ui, the skills: agents at scale), so it
  is renamed, not deleted; its name is the person's choice (Claude proposed fleet, crew or ops).
  Its dependency on anfs/system, which no source has, is fixed with the rename.
- 10. chorus-hello is deleted.
The leans agreed: 1 keep top-level guard:; 2 off when no layer states one; 3 yes; 4 yes, and a
guard.skipped event; 5 yes (the terminal grant); 6 yes; 7 yes (the one line says agm skip); 8 the
Guard section moves as it is now, the Agents section later; 11 the empty 1.0.0; 12 yes; 13 yes to
all three; 14 move OpenCode's and Pi's guard now.
The person: Claude is the only agent on this machine; agents need not be so guarded in their
process, just do the work.

**Decided:** (the person, 2026-12-23) the stack is named `agents` (for now): nats, anfsd, agm, and the skills agm, dsm and orient; the ui container and the skills anfs-ui-page and project-eval leave it.

## Phase B: built (Claude, 2026-12-23)

Built as lifecycle hooks (anfs-1msga): the guard is the before-edit hook's `guard`, the brief is
the start hook reading cxm's CONTEXT.md and `cxm show`. Merged to the clones' main:

- kernel: agm guard, skip, hook (list, show, run), its ui's Guard and Hooks sections; the skills
  agm (new) and dsm (the records half of chorus's, Reports, references/method.md); the `agents`
  stack (nats, anfsd, agm; the skills agm, dsm, orient) and the `ui` stack (`stacks: [anfs/agents]`,
  anfs/ui running), both core's, so the anfs/system dependency resolves; guides/agents.md in
  place of guides/chorus.md.
- extensions: claude 0.6.0, opencode 0.5.0, pi 0.4.0 (agm's hooks through `agm hook run`).
- runtime: `hooks` under `agents:` is no role. sdk: the guard, skip and hook methods.
- anfs/anfs: the anfs space declares anfs-ui-page and project-eval.
- events: `guard.skipped`.

The ui is a stack of its own, not standalone: one command installs it with the bus it needs, and
`anfs remove ui` leaves the agents stack.

Not merged: extensions' branch `chorus-1.0` (worktree ~/work/chorus-1). It holds chorus 1.0.0
(install.sh only), takes out the chorus and chorus-hello skills and the chorus stack, and has the
coordinator load the agm skill. Merging it deletes chorus 0.x's hook from the live tree, so it is
merged after the cutover.

The cutover, the person's, in this order:

1. `ppm install anfs/agm anfs/claude anfs/opencode anfs/pi`, then `agm sync`. agm's handlers go in
   beside chorus's. agm allows every edit until a space states its guard in the new place, so
   chorus still guards.
2. `wsm migrate anfs` and `wsm migrate rws`: guard: moves to agents.hooks.before-edit.guard. agm
   guards from then on, and chorus stops (it reads only the old key). Check `wsm migrate -n
   anfs` first: it also turns the space's dispatch: into rules:, and anfs's space.yml says to keep
   dispatch: while anfsd is older than v0.9.0.
3. `agm check`: the hooks and guard rows are ok. Then `agm hook run before-edit --json --
   ~/spaces/anfs/kernel/README.md` gives decision deny and exits 1.
4. Merge chorus-1.0, then `ppm upgrade anfs/chorus` (its post_install refuses until 3 holds),
   then `ppm remove anfs/chorus`.
5. `anfs install agents ui`, then `anfs remove chorus`. remove keeps whatever the new stacks hold.

## Log

### 2026-12-24

- state: draft → done (claude-code): chorus emptied and removed: anfs-ov2uo
