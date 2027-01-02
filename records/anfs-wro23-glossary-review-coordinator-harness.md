---
type: item
id: anfs-wro23
title: "Glossary review: coordinator, harness, agent, capability, role and the other agents' words"
kind: task
state: draft
unit_id: 4oxn1ouk65
name: stardust
created_at: "2026-12-24T12:11:57+08:00"
refs: [anfs-6g8un, anfs-1msga, anfs-860hm, anfs-iwpr3, anfs-tu6kr, anfs-98gdy, anfs-b5z1z]
generated: {by: claude-code, at: "2026-12-24T12:09:03+08:00"}
---

# Glossary review: coordinator, harness, agent, capability, role and the other agents' words

The person (2026-12-25): "I've been jumbling a few terms here... we need to review the glossary:
space coordinator, the agent's anfs capabilities, those kinds of things." This is the term list
for that grilling at the person's desk, from anfs-6g8un's last Decided (Q4: "the words
(coordinator, harness, capability, agent, role) through a glossary review").

What: settle the agents' words, one per concept, each in its audience's glossary (the
`domain-modeling` skill): consumers' kernel `docs/concepts/glossary.md`, developers'
`GLOSSARY.md`. [The research](anfs-wro23-glossary-review-coordinator-harness.research.md) has, for
22 words, where each is used now (with citations), its collisions, a proposed entry, its Avoid
words, its glossary and the decision it rests on. Nothing is written into either glossary until
its question is answered; a rename of a command, key or file is an item of its own (domain-modeling,
"Do not rename files, keys or commands in the session").

Why: the coordinator alone is a role, a session, a definition, a space.yml key and a hook, held
two ways, inherited two ways; agents' words drift into each other's (agent for harness, role for
a repository, message for an event batch), and the next designs (anfs-98gdy's space.yml review,
anfs-gptfs's grammar, anfs-iwpr3's `agm message`) name keys and commands after them.

Asked (answered below): the questions below, a round at a time, frontier first: round 1's answers
reshape rounds 2 and 3. Each is worded so "yes" takes the recommendation; "A yes changes" names
what moves (each its own item, after the glossary entry).

Round 1, the frontier (harness, agent, coordinator, capability):

1. Q1, harness: one word for the program an agent runs in: "The program an agent runs in and acts
   through, such as Claude Code, OpenCode or Pi: a package that says it is one and ships its
   adapter", consumers', Avoid coding agent, agent CLI, agent harness? Recommended: yes. A yes
   changes: kernel AGENTS.md:5 and `tests/layering.sh:25` ("coding agents"), overview.md:193
   ("agent CLI"), the agents guide ("agent harness"), wsm's schema `coordinator:` and `anfs:`
   descriptions ("a coding agent's session").
2. Q2, one package key for a harness: everything a harness package declares goes under
   `meta.harness` (the skills CLI's id map, `actor_env`, capabilities), and `meta.agent` goes?
   Recommended: yes: agent is the worker (Q3), not the program. A yes changes:
   anfs-6g8un Q3's key (`meta.agent.actor_env` becomes `meta.harness.actor_env`; the decision
   stands, the key moves), core's skills library reader, the five harness packages in extensions.
3. Q3, agent and agent definition: "agent" is the worker, "An AI model working for you in a
   harness, holding one of a space's roles or in a session you started"; what `agents/<name>/agent.yml`
   holds is an "agent definition" (a new consumers' term); both consumers'? Recommended: yes; it
   rewords anfs-1msga's D1 ("agent (a role run on a harness)") to: an agent runs a definition, in a
   role, on a harness. A yes changes: `agm help agents`'s first line, `agm ls` ("The agent
   definitions the sources hold"), `agm show`, kernel AGENTS.md:5 ("knows no specific harness").
4. Q4, coordinator: the role, "The role in a space that handles what arrives for it, its events
   and its messages, and is the person's first point of contact; one agent holds it at a time (its
   lease), and a space with none of its own is covered by its nearest ancestor's", moved to the
   consumers' glossary, Avoid owner agent, interactive coordinator, "the coordinator of
   `<organisation>`" (say "the anfs space's coordinator"; an organisation's is its root space's)?
   Recommended: yes. A yes changes: the developers' entry goes (it was "the agent session that
   holds..."), anfs-b5z1z's title, `anfs/coordinator`'s agent.yml and instructions, anfs/claude's
   README ("coordinator hooks"), the anfs space's space.yml comment.
5. Q5, coordinator inheritance, two decisions in one word: anfs-1msga (2026-12-23) has a space
   inherit its ancestor's coordinator (one agent covers the subtree, `own | inherit | none`);
   anfs-6g8un Q4 (2026-12-25) has a space inherit the coordinating harness (each space that names
   or inherits one runs its own). Are they two settings: whether a space has its own coordinator
   (`own | inherit | none`, inherit the default below the root), and which harness runs one it
   owns (6g8un's, inherited, the machine's at the top)? Recommended: yes. A yes changes: anfs-98gdy
   Q5's `agm.agents.coordinator` gains both keys; the coordinator's entry keeps "covered by its
   nearest ancestor's"; wsm's schema `coordinator: claude|none` goes with anfs-6g8un item 8.
6. Q6, one coordinator, two ways to hold it: the person's first session at a space's root
   (anfs/claude's wsm.d hook, `wsm wait --hook`) and the long-running agent anfsd keeps
   (`anfs/coordinator`, `agm up`) hold the same lease; no word for either way ("interactive
   coordinator", "resident" avoided), the coordinator being whoever holds the role? Recommended:
   yes. A yes changes: the anfs space's space.yml comment ("The interactive coordinator"),
   anfs-604g's leftovers in live docs.
7. Q7, capability: "Something a harness can do for anfs, declared in its package and read by the
   tools that need it, such as coordinate (hold a space's coordinator role); a harness without it is
   never asked to", developers' for now, Avoid feature, support (as a noun), and "the agent's
   capabilities" (they are its harness's; an agent's limits are its definition's `tools:` and
   `toolkit:`)? Recommended: yes. A yes changes: anfs-6g8un item 13's adapter `capabilities`
   (tools, budget, sandbox, bare) is renamed (what anfsd may pass its command line: "options"),
   the session hosts' optional commands become their capabilities (the same sense), vsm's
   `<type>_capabilities` stays vsm's own (a vault backend's, outside the agents' words).

Round 2, after round 1 (the words that hang off role and capability):

8. Q8, where capabilities live: one harness adapter, agm's (`agm.d/<package>/adapter`), and its
   capabilities a list of words in `meta.harness.capabilities` (`[coordinate]` first; the
   lifecycle events, the guard and headless turns join as they move), instead of anfs/claude's
   wsm.d coordinator adapter and anfs-6g8un item 13's anfsd.d one? Recommended: yes (anfs-1e99h:
   anfsd asks agm over the bus). A yes changes: anfs-6g8un item 13's design, anfs/claude's wsm.d
   hook (into its agm adapter), `meta.harness.hooks.events` (later a capability), `agm harness
   show` (lists them; capability then moves to the consumers' glossary).
9. Q9, role: "A named part an agent plays in a space, such as coordinator or maintainer: the space
   declares it under `agents:`, rules wake it, and one agent holds it at a time", consumers', the
   word no longer used for a repository (say store) nor a person's seat? Recommended: yes. A yes
   changes: `wsm role list|show` deleted (anfs-860hm Q6, already), the old shape's `role:`
   reader (anfs-98gdy), hrm's seat key `role: CEO` renamed `title: CEO` (hrm, wsm's schema
   `people:`, its fixtures).
10. Q10, lease: the consumers' entry kept as it is, and its commands follow roles to agm (`agm
    lease`, `agm wait <role>`)? Recommended: yes (anfs-860hm Q6). A yes changes: `wsm lease`,
    `wsm wait` (into agm), the ui's coordinators.rb, anfs/claude's hook, the coordinator's tools
    (`Bash(wsm lease holder:*)`).
11. Q11, session: "One conversation of an agent in its harness, from its start to its stop: the
    lifecycle hooks run at its points, and a session host can keep it for you to join", consumers',
    Avoid harness session, terminal (for it)? Recommended: yes. A yes changes: the agents guide's
    "agent session"; agent.yml's `session: interactive|headless` keeps its name, its help saying
    it is whether a session host keeps the session (a headless agent has one too).
12. Q12, session host: "The program that keeps agents' sessions running for you to join, such as
    herdr-core or tmux", consumers', always both words (host alone is a computer, the bus's)?
    Recommended: yes, `agm host` keeping its name (inside agm, host is the session host; its help
    says so). A yes changes: `agm host -h` and `agm help hosts`' first lines, agent.yml's `where:
    host` (this computer) renamed `where: local`.
13. Q13, long-running agent: "An agent anfsd keeps running for a space's role (`agm up`), each
    batch of its events delivered to it, instead of a run started for each event", consumers',
    Avoid always-on agent, resident agent? Recommended: yes. A yes changes: runtime's
    `internal/resident` (renamed `internal/longrun` when touched), anfs-1msga's prose.
14. Q14, run: "One execution of an agent that anfsd started for an event, in a job of its own,
    with its record and its `run.*` events", moved to the consumers' glossary, and the key `run:
    always|event` renamed so a long-running agent is not called a run (`start: always|event`)?
    Recommended: yes. A yes changes: agent.yml and `agents:` entries' `run:`, agm's agent.schema.yml,
    anfsd's `internal/space`, `agm run logs <space>/<role>` (a long-running agent's session is
    `agm session read`).
15. Q15, job: "One piece of work in its own git worktrees, all on one branch: a run works in one,
    and so can you", consumers', and its command named for it, `agm job` (anfs-gptfs: a resource's
    noun names its commands)? Recommended: yes. A yes changes: `agm work` to `agm job` (new, add,
    ls, show, path, cd, env, run, merge, rm), `ANFS_WORK` to `ANFS_JOB`, the bug-fix skill, this
    space's AGENTS.md, anfs-591ku's prose.
16. Q16, dispatch: "anfsd starting a run for an event, as a space's rules say; what the run
    changes waits for your approval, unless the space's approvals say auto", consumers' reworded,
    delivering events to a running agent not being dispatch (that is waking it)? Recommended: yes.
    A yes changes: `agm help agents` ("While dispatch is paused none runs" says what pause stops:
    runs, and the long-running agents' deliveries), `agm pause -h`.
17. Q17, wake: "An event reaching the agent of a role: delivered to it when it is running, else a
    run started for it (dispatch)", consumers', and the definition's list of event types renamed
    `wake_on:` so `wake:` always names a role (as in rules)? Recommended: yes. A yes changes:
    agent.yml's `wake:`, wsm's `coordinator: {wake:}` (going with Q5), agm's agent.schema.yml.

Round 3, after rounds 1 and 2 (the coordinator's mail, and the words around it):

18. Q18, message: anfs-iwpr3's draft kept, "Something sent to a space's coordinator or to you that
    may ask for an answer: an approval to give, work nobody handled, a bug report, a note from
    another space", Avoid inbox, queue, outbox; and what `agm send` puts into a session is "input",
    not a message? Recommended: yes. A yes changes: `agm send` to `agm session send` and its event
    `agent.message` to `session.input`, the outbox to a delivery queue in agm's state, the
    coordinator's instructions ("events reach you as messages" to "as a batch of events"), the
    consumers' notification entry reworded (anfs-iwpr3), "messages" in the developers' stream entry
    left as NATS's own (a bus internal).
19. Q19, inbox: no entry anywhere, Avoid under message, and every live use renamed when `agm
    message` lands? Recommended: yes (anfs-iwpr3). A yes changes: `anfs inbox`, `anfsd inbox
    answer|ask`, the InboxSummary, anfs/claude's inbox line, wsm's `anfs:` description, overview.md,
    signals-events-work.md and security.md.
20. Q20, report: "report" is rsm's, "What was done over a time, written by rsm when you ask", and
    the bug one is "bug report", "A message asking a space's coordinator to fix a bug, with its
    diagnostics", both consumers'? Recommended: yes. A yes changes: `report.created` to a message
    event of type bug when `agm message` lands, the unit `report`'s name, this space's AGENTS.md
    ("A bug report (`report.created`...)"), the bug-fix skill.
21. Q21, the person: a developers' term, "The human a space's agents work for and answer to: the
    one who approves, merges and pushes; the consumers' pages say you", Avoid the user, the human?
    Recommended: yes. A yes changes: nothing renamed (the keys `person` already say it); the
    domain-modeling skill's "anfs's users".
22. Q22, owner: no entry, the consumers' Avoid widened to agents (say coordinator) and tools (say
    a kind's tool, anfs-860hm Q2), hrm's accountable seat kept as `owner: true`? Recommended: yes,
    and `x-anfs-owner` renamed `x-anfs-tool`. A yes changes: anfs-b5z1z's title, wsm's schema (14
    keys) and its readers.
23. Q23, tenant: the developers' bus entry renamed "bus participant" (same definition), so tenant
    means a product's customer (RWS's tenants) only? Recommended: yes. A yes changes: the
    developers' glossary entry, the runtime's README where it says tenant.
24. Q24, task: the consumers' "task" entry (the dashboard's followed streaming call) goes,
    "streaming call" covering it, so task means only dsm's kind of item? Recommended: yes. A yes
    changes: the ui's words for a followed call, communication.md.

**Decided:** (the person, 2026-12-25) Q25, service and tool, in the consumers' glossary: service "A program that runs in the background on a host and is kept running, such as anfsd and nats", Avoid daemon; tool "A command a package puts on your path, for you or an agent to run, such as ppm, wsm or agm". Written in kernel fdccf914 with container ("a program that pcm runs"), anfsd ("the anfs service") and telemetry reworded so "service" keeps one meaning, and daemon renamed in the live docs. "Depends only on core and the bus, never a tool" joins service's entry when anfs-1e99h lands (the glossary says only what is true now).

Added 2026-12-25 (today's concepts, no glossary has them), recommendations to come one at a time:

26. Q26, block: a package's top-level key in space.yml (anfs-98gdy), against "section" (the code's `sections:`).
27. Q27, provision: anfs-un9dt's question (or install and remove a space, no new word).
28. Q28, prune and sweep: an owner's removal of what it provisioned for what no longer asks; sweep, debris no owner knows (anfs-lgdqk).
29. Q29, framework package, content, reference config (anfs-k0ski).
30. Q30, pause, drain and stand-down (anfs-x3638, anfs-ewjz8).
31. Q31, rule and check: a validate row; check only a verdict on an action about to happen (anfs-g2buy).
32. Q32, handler and callback: declared work anfsd runs for an event (anfs-1e99h, anfs-9h15d) against the consumers' callback.

**Decided:** (the person, 2026-12-25) Q1: yes, harness as proposed (consumers'), Avoid coding agent, agent CLI, agent harness; the five wordings changed.

## Log

### 2026-12-24

- Roles retired in code (anfs-5biq8): kernel 2515632b, extensions bb46245, runtime f32bff3, anfs/anfs 95c8c81; agm's commands as decided (session ls HOST and COORDINATOR, session take|release|attach|send; agm host, top-level attach/up/down/status/send gone). Run profiles kept for later: anfs-qddyy (deferred). Follow-ups on anfs-5biq8.
- Q14-Q32 written: kernel 78eeb244 job, 90f0985c message (Avoid outbox), 2b2df8b4 report and bug report, 15f15b9d owner (a tool's Avoid), 538f4920 task goes, 130e1b1b block, 1517d1f2 prune, b42fd4d9 framework package and reference config, 8997484c pause and drain, e71f052d rule and check; docs 83ba3eb the person, 3533bc4 bus participant (was tenant).
  Written as true now: job names `agm work` and "an agent session anfsd started" (not "a headless session": runs still exist); bug report is `agm message send --kind report` (no bug kind yet); prune names ppm prune (psm prune too); pause and drain as agm pause and agm's upgrade hook do them (runs, not sessions); rule and check with the validate family; block's page retitled Space blocks (its file keeps its name). owner: the organisation's Avoid stays, the tool's gains it, the coordinator's owner agent covers agents.
  Collision for the person: "rule" is now the consumers' word for a validate row, and the glossary still says "a space's rules" (space.yml's `rules:`: dispatch, wake, anfsd); one of the two needs another word.
  Follow-ups, not true yet: sweep (`anfs sweep` does not exist; consumers' when it lands); handler (Q32, when anfs-1e99h builds it); Q14's run folded into session (`agm session ls --headless`, `session read`, `session stop`, `agm run` gone, "run" avoided as a noun for it: then agent session, job, pause and drain lose "run"); pause's "messages wait" when dispatch no longer starts runs; bug report's own kind (`--kind report` to bug, `report.created` fixtures, the unit report renamed, the AGENTS.md line, the bug-fix skill); stand-down with anfs-ewjz8.
  Follow-ups, code: Q15 `agm work` to `agm job`, `ANFS_WORK` to `ANFS_JOB`, `$XDG_DATA_HOME/anfs/work` to `.../anfs/jobs` (after the role retirement); Q18 `agm send` to `agm session send`, `agent.message` to `session.input`, the coordinator's instructions ("as a batch of events"); Q19 anfsd's `inbox answer|ask` with anfs-1e99h; Q26 `meta.section` to `meta.block`, `<tool> section` to `<tool> block`, `sections:` to `blocks:` (and space-sections.md's file name, `wsm sections`, sections.sh); Q24 the ui's words for a followed call.
  Follow-ups, words in other repos: runtime's README "tenant" (Q23); extensions' docs/pde.md "content package" (Q29: content is not a term).
- Roles retired, Q7-Q17 written: kernel 2267e322 (role goes; agent and coordinator reworded), c512fe9f (long-running agent, resident agent, always-on agent avoided), 10933cc7 session host, d62d4ef5 wake (as true now).
  Written as true now: the coordinator "the one standing position in each space, held by one agent session at a time" (no lease in the consumers' words); agent "as the space's coordinator, or in an agent session of its own"; wake as it works today (delivered when running, otherwise a run anfsd starts: dispatch); dispatch's entry unchanged (still true). No capability anywhere; no role entry (hrm's docs keep role for a seat).
  Follow-ups, decided wording not true yet: dispatch "anfsd doing what a space's rules name for an event: waking its coordinator, or running a handler a package declares; while dispatch is paused it does neither, and messages wait" (when anfsd starts no runs of its own and handlers land); wake "An event reaching a space's coordinator: delivered if one is active, otherwise anfsd starts one in that space" (anfs-t1eky); the developers' contract gains "a harness package declares the contracts it implements, such as coordinate" when `meta.harness.contracts` is built (Q8); the developers' lease keyed by space, not role, when the retirement lands.
  Follow-ups, code (not this job): the role retirement (retire-roles: the roles list, its priority, roles/<name>/role.yml, runtime's internal/resident, agm up/down/status); Q8 one adapter, agm's (agm.d/<package>/adapter) replacing anfs/claude's wsm.d hook, `meta.harness.contracts`, anfsd asking agm over the bus, `agm harness show` listing them; Q12 `agm host` goes (`agm session ls` gains HOST, `agm validate installed` reports each session host), `anfs service ls|show|restart` on the grammar's list; agm's commands: `agm session ls|show|attach|take|release|send` (the coordinator a field), top-level attach, up, down, status and send go, `agm coordinator` never built; Q17 `wake:` stays in agm's block; run profiles (anfs-qddyy).
  Left (retire-roles is changing the code they describe): "long-running agent(s)" in kernel AGENTS.md (3959, 4015, 4352), packages/agm/README.md:4, packages/anfsd/README.md:67, docs/reference/README.md's agm row, `agm help hosts`' first line; and in items whose subject it is (anfs-xfuc, anfs-t1eky, anfs-1msga, anfs-f03d, anfs-qddyy, anfs-aq89, anfs-mwz3, units agents and operations): validate's info rows.
- Q6 written: kernel 1b308cb3 (the consumers' lease goes; coordinator avoids resident coordinator too), docs a0d2f42 (lease in the developers' glossary, the mechanism a session holds a role by).
  Follow-ups, not true yet (no glossary text until built): a headless agent session must hold a role (none free: it may not start), an interactive one may hold one or none; a second interactive session starts with no role unless asked for one; `agm role ls|take|release` (release never ends the session) and `agm attach <space>` (step into the coordinator's holder); `agm role take` from a headless holder is a handover (it finishes its turn, then stops), from an interactive one refused naming the holder; `wsm lease` and `wsm wait` move into agm under role (Q10 settled); the anfs space's space.yml:84 "The interactive coordinator" comment (space-format's, now landed as kernel 2064d9f2: the anfs space's space.yml is in anfs/anfs, waiting on wsm migrate). No slash commands in harnesses: the CLI is the one interface, run with ! or by asking the agent.
  dsm validate could not read this store at the time: since kernel 2064d9f2 the anfs space's space.yml is the old shape (wsm show anfs: invalid, "skills: is the old shape: psm.skills now"), so no store resolves (88 xref fails, no glossary rows); `wsm migrate anfs` is the person's.
- Q5 written: kernel 2ecba48b coordinator (the role every space has; no default role, no cover by an ancestor), 5764af2e tool deterministic and skill not, the rule in resources.md and the anfs-tool skill, f4fb33aa the catalog, callback, event and the event log say host.
  kernel AGENTS.md has no tool-or-skill guidance, so the rule went into resources.md ("A tool or a skill") and the anfs-tool skill's section 0.
  Follow-ups (code, not this job): agm ships roles/coordinator (the role defined once, the same on every host; a space adds to it in its own instructions); anfsd delivers a message to its space's coordinator and starts one there, headless, by agm's declared command, when none is active (anfs-t1eky; the coordinator's entry gains it when built); anfs-1msga's cover by the nearest ancestor and the coordinator's `none` removed in code (wsm's coordinator: claude|none, its schema and readers); where agm is installed the host must provide a default agent (a model in a harness), and the cascade (space, parent, root, host) is configuration only.
- Q2-Q4 written: kernel 459b04b0 agent (agm's help and agent.schema.yml: agent.yml is a role's definition), 25b7dd8b agent session (d4c23e3e its Avoid one phrase), 4e1628eb role, 3c3fec7b coordinator (docs e6ea694 the developers' entry gone; fbd860b owner agent and interactive coordinator out of open items, anfs-b5z1z retitled), dd416949 inherit (this host's settings); 17f923e5 Q1's wordings agm-message held.
  Written as true now: role's definition leaves out the rules not built (agents: is a map, so no order; no session is refused; the host ships no role); coordinator's "one agent session holds it at a time" stays, role's does not (a role's concurrency lets several runs hold it).
  Follow-ups, code (not this job): Q2, meta.agent and meta.actor into meta.harness (core's skills reader, actors.sh, the five harness packages in extensions). Q3, agents/<name>/agent.yml to roles/<name>/role.yml (the catalog kind roles/), with agm ls/show's "The agents the sources define", agm's ui, the SDK's generated agm.rb, runtime's space.go messages ("is an agent definition"), extensions' agents tests.
  Follow-ups, rules not built (each joins its entry when it lands): every agent session holds a role (a host policy, required by default, tightened only); a space's roles in order, the priority a session naming none is given one by; no free role, the session denied (agm's start hook refuses, naming the roles and who holds them); the host ships only the default role, coordinator; a space defining no role takes its parent's, up to the host's default; ANFS_COORDINATOR=off goes.
  Follow-ups, words in other sources: Q4's anfs/coordinator agent.yml and instructions, anfs/claude's README ("coordinator hooks"), the anfs space's space.yml:84 ("The interactive coordinator"), runtime's dispatch_test.go:28. Left in kernel for space-format: agm's sections comment ("no agent definition's"), and Q1's still held there (space.schema.yml's coordinator: and anfs: descriptions, wsm's README coordinator row, anfsd's README:7, README.md:278, overview.md:191, AGENTS.md's anfs: and Claude Code settings entries).
  Noticed, not changed: the consumers' glossary says machine for host in the catalog ("this machine"), callback ("the same machine"), event and the event log ("this machine's"); machine is pmm's VM.
- Q1 harness written: kernel c8f22271 (the consumers' entry reworded, Avoid coding agent, agent CLI, agent harness; AGENTS.md:5, tests/layering.sh:25, the agents guide, overview.md, security.md, resources.md, the comments); docs b4518c7 (open items, units, COMMANDS.md).
  Left, mid-change in another job (each conflicted with its working tree; the job carries the word): agm-message and space-format: kernel space.schema.yml's `coordinator:` and `anfs:` descriptions ("a coding agent's session", "The coding agent that coordinates", "coding-agent sessions"), packages/wsm/README.md's coordinator row, packages/anfsd/README.md:7 and README.md:278 ("agent CLI"), overview.md:191's dispatch line, AGENTS.md's `anfs:` and "Claude Code settings" entries (and its "a coding agent's hooks" beside them); agm-message: wsm.env:10, communication.md:15 ("an agent harness's hooks"), docs/reference/README.md's firstmate and herdr rows.
  Follow-ups, other sources (not in this job): extensions' AGENTS.md:122, packages/claude/README.md:28 ("any one coding agent"), docs/ai.md:42, the package.yml descriptions of firstmate, opencode, pi and herdr (and herdr's README), 1password's README:244; anfs/anfs tests/LIFECYCLE.md:86. "Pi Coding Agent" (Pi's own name) and PI_CODING_AGENT (Pi's variable) stay.

**Decided:** (the person, 2026-12-25) Q2: yes, everything a harness package declares goes under `meta.harness` (the skills CLI's id map from `meta.agent`, the actor from `meta.actor`, landed today as kernel 845fe695, capabilities when they come); `meta.agent` and `meta.actor` go. A code rename: a follow-up after the grilling.

**Decided:** (the person, 2026-12-25) Q3: an agent is an AI model working in a harness, and it assumes a role. What `agents/<name>/agent.yml` holds is a role's definition: it becomes `roles/<name>/role.yml` (the catalog kind `roles/`); "agent definition" is not a term. The host MUST provide at least one agent, its default; a root space or a child space that defines no agent inherits it ("Covers R1 to R4", the person). The default role is coordinator. Open, asked next: what a session is, one session per role, the inheritance path.

**Decided:** (the person, 2026-12-25) Q3 (the rest): "agent session", consumers': "One run of an agent, from its start to its stop: a conversation you started, or a run anfsd started", Avoid bare session outside agm's own help (session is tmux's, herdr's, ssh's and the ui's too). Inheritance walks up: a space that defines no agent takes its parent's, and so on to the root space, then the host's default. Open: roles required as a policy (asked next).

**Decided:** (the person, 2026-12-25) Q3 (the policy): "an agent session must hold a role" is a policy, required by default on the host; inheritance goes one way and policy means one thing: a space may tighten, never loosen; no exception, the root space included. A space may define roles beyond the default; their order in its list is the priority by which a session that names no role is given one. When no role is free, the session is denied: it may not start. The host ships only the default role (coordinator), never others. Follow-ups: agm's start hook refuses a session with no free role, saying which roles the space has and who holds them; a second session of the person's needs a role the space defines (today's `ANFS_COORDINATOR=off` goes).

**Decided:** (the person, 2026-12-25) Q4: yes, coordinator (consumers'): "The default role: the one every space has, which handles what arrives for it, its events and its messages, and is your first point of contact; one agent session holds it at a time (its lease)", Avoid owner agent, interactive coordinator, "the coordinator of <organisation>"; the developers' entry goes. Whether a child space has its own coordinator session or is covered by its parent's: Q5.

**Decided:** (the person, 2026-12-25) Q5: (1) no host coordinator: anfsd delivers each message to its space's coordinator, and if none is active there it starts one in that space, headless, by agm's declared command (anfs-t1eky); the space is the message's address; the space's wake set says which messages start one. (2) The coordinator role is defined once by anfs (agm ships `roles/coordinator`), the same on every host; a space adds to it in its own instructions; "default role" is not a second term. (3) The host provides only the default agent (a model in a harness); configuration cascades space, parent, root, host. (4) The cascade is configuration only: every space's coordinator is its own, running only when there is work (reverses anfs-1msga's cover by the nearest ancestor and its `none`). (5) Where agm is installed the host must provide a default agent; without agm, no agents. Also: tool is deterministic (the same input gives the same result), skill non-deterministic (instructions an agent follows with judgment); the rule: what must always happen the same way is a tool or a service's declared work, what needs judgment a skill.

**Decided:** (the person, 2026-12-25) Q6 (revised), yes to all: (1) a headless agent session must hold a role (none free: it may not start); an interactive one may hold a role or none, the person directing it (revises Q3's policy line); (2) a second interactive session starts with no role unless asked for one; (3) the person's commands are on role: `agm role ls|take|release` and `agm attach <space>` (step into whoever holds the coordinator role); release never ends the session; "lease" becomes the developers' word for the mechanism (settles Q10: `wsm lease`/`wsm wait` move into agm under role); (4) `agm role take` from a headless holder is a handover (it finishes its turn, then stops); from another interactive session it is refused, naming the holder; (5) no word for either way of holding the coordinator role (Avoid interactive coordinator, resident coordinator). Also: no slash commands in harnesses: the CLI is the one interface, run with `!` or by asking the agent (a second, per-harness surface would drift).

**Decided:** (the person, 2026-12-25, a discussion revising Q3, Q6, Q7 and Q9) one standing position per space, the coordinator; "role" as a general concept goes (the roles list, its priority, one session per role, `roles/<name>/role.yml`, the host shipping only the default role: all retired). A session is the space's coordinator (it holds the lease, keyed by space) or not; one that is not is interactive (the person's: OpenCode beside Claude, a second session) or headless work a coordinator started with a brief. Subagents are invisible to anfs. A second standing duty becomes a child space with its own coordinator; specialisation comes from the space (its skills, instructions, docs). agm ships the coordinator's instructions; a space adds its own. The person's commands: `agm coordinator show|take|release` and `agm attach <space>` (Q6's handover rules kept). Q7: "capability" goes: a harness package declares the contracts it implements (`coordinate` among them; contract is a developers' word already). Q9: no entry; "role" stays hrm's word for a person's seat. Least privilege, the one thing roles did that nothing else does, moves to run profiles (a space declares them; a run starts with one; the coordinator picks, never invents): its own item. The mechanics are retired in one commit per repo, an item listing each commit so it can be reverted.

**Decided:** (the person, 2026-12-25) Q8: yes, one harness adapter, agm's (`agm.d/<package>/adapter`), replacing anfs/claude's wsm.d coordinator hook and the planned anfsd.d adapter; a harness package lists the contracts it implements in `meta.harness.contracts` (`[coordinate]` first); anfsd asks agm over the bus, never the package; `agm harness show` lists them. Code: a follow-up.

**Decided:** (the person, 2026-12-25) Q12, yes to all: session host (consumers'): "The program that keeps agent sessions running for you to join, such as herdr-core", always both words; `agm host` goes entirely: `agm session ls` gains a HOST column and `agm validate installed` reports each session host; `anfs service ls|show|restart` (every package's services, systemctl-like) goes on the REST grammar's list.

**Decided:** (the person, 2026-12-25) agm's commands: the coordinator is a field of a session, not a noun: `agm session ls` (SESSION SPACE HARNESS HOST COORDINATOR STATUS AGE; `--space anfs --coordinator yes`), `agm session show|attach <session|space>|take|release` (a space name means its coordinator; Q6's handover and refusal rules; release never ends the session), `agm session send` (the top-level `send` moves in); `agm coordinator` is never built; top-level `attach`, `up`, `down`, `status` and `send` go. agm's nouns: harness, session, message, run, work, dispatch, guard, hook, and the standard ones.

**Decided:** (the person, 2026-12-25) Q13: no entry for long-running agent (it no longer exists: roles retired, `agm up/down` gone, the coordinator started on a message); Avoid long-running agent, resident agent, always-on agent: say "the coordinator" or "a headless agent session". runtime's `internal/resident` goes with the role retirement.

**Decided:** (the person, 2026-12-25) Q16: dispatch (consumers'): "anfsd doing what a space's rules name for an event: waking its coordinator, or running a handler a package declares; while dispatch is paused it does neither, and messages wait". anfsd starts no agent runs of its own: one is the coordinator's choice or a handler's command. Q17: wake (consumers'): "An event reaching a space's coordinator: delivered if one is active, otherwise anfsd starts one in that space"; the space's wake set stays `wake:` in agm's block (no `wake_on:`).

**Decided:** (the person, 2026-12-25) Q14: (b) run folds into session: a headless agent session started with a brief (by the coordinator or a handler's command), its brief, job and outcome fields of the session; `agm session ls --headless`, `run logs` becomes `session read`, `run stop` becomes `session stop`; `agm run` goes; "run" avoided as a noun for it. Q15: yes, job (consumers'): "One piece of work in its own git worktrees, all on one branch: a headless session works in one, and so can you"; `agm work` becomes `agm job`, `ANFS_WORK` becomes `ANFS_JOB`, the directory `$XDG_DATA_HOME/anfs/work` becomes `.../anfs/jobs`. Code: after the role retirement.

**Decided:** (the person, 2026-12-25) Q18: yes, message as written (landed with `agm message`), Avoid inbox, queue, outbox; what `agm session send` puts into a session is input, its event `agent.message` becomes `session.input`; the coordinator's instructions say events reach it as a batch of events. Q19: yes, inbox has no entry, in message's Avoid; `anfs inbox` is gone; anfsd's own `inbox answer|ask` go with anfs-1e99h.

**Decided:** (the person, 2026-12-25) Q20: yes, report (rsm's, consumers') and bug report (a kind of message, consumers'); the unit `report` renamed, the AGENTS.md line, the bug-fix skill and the leftover `report.created` fixtures. Q21: yes, the person (developers'), Avoid the user, the human; consumers' pages say you.

**Decided:** (the person, 2026-12-25) Q22–Q32, yes to all: Q22 owner: no entry, the consumers' Avoid widened to agents (say coordinator) and tools (say a kind's tool), hrm's `owner: true` kept (`x-anfs-owner` already gone). Q23: the developers' bus entry "tenant" renamed "bus participant"; tenant is a product's customer only. Q24: the consumers' "task" entry goes ("streaming call" covers it); task is dsm's kind only. Q26: block, a package's top-level key in space.yml; `meta.section` becomes `meta.block`, `<tool> section` becomes `<tool> block`, `sections:` becomes `blocks:`; Avoid section. Q27: no new word: install and remove a space (anfs-un9dt's question answered). Q28: prune (a tool's standard action removing what it put in place for what no longer asks) and sweep (`anfs sweep`, debris no tool knows), consumers'. Q29: framework package ("installs a program and its plugin manager with stock behaviour, and loads a drop-in folder") and reference config ("anfs's reference-* packages: a working setup to start from and change"), consumers'; "content" not a term. Q30: pause (dispatch does nothing, messages wait) and drain (pause, then wait for working sessions to finish, before an upgrade); stand-down kept in view with anfs-ewjz8. Q31: rule ("one thing a validate checks, a row's RULE") and check ("a verdict on an action about to happen"), consumers'. Q32: handler ("work a package declares for an event or a clock, which anfsd runs"), written when anfs-1e99h builds it; callback unchanged. All 32 answered.
