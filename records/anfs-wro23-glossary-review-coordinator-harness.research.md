---
type: document
kind: research
created_at: "2026-12-24T12:11:57+08:00"
description: "Twenty-two agents' words read: coordinator carries five meanings and two inheritances; agent, role, capability and message three or more each"
generated: {by: claude-code, at: "2026-12-24T12:09:09+08:00"}
---

# Research: Glossary review: coordinator, harness, agent, capability, role and the other agents' words

For [anfs-wro23](anfs-wro23-glossary-review-coordinator-harness.md).

How each word of the agents' cluster is used now, where it collides, and a proposed entry, for
the grilling at the person's desk (the person, 2026-12-25: "I've been jumbling a few terms
here... space coordinator, the agent's anfs capabilities, those kinds of things"). Nothing here
is written into either glossary: each entry waits on its question in the item (Q-numbers below).
Read: both glossaries, `records/ux1njp9s30-old-names.md`, `agm -h` and its topics (agents, harnesses, hosts,
jobs), `wsm -h`, `wsm role|lease|wait -h`, `anfsd help`, wsm's `space.schema.yml`, the anfs
space's `space.yml`, `anfs/coordinator`'s agent.yml and instructions, anfs/claude's README, kernel
docs (overview, agents guide, communication, signals-events-work, security), and the items
anfs-6g8un, anfs-1msga, anfs-860hm, anfs-iwpr3, anfs-tu6kr, anfs-k3ehi, anfs-b5z1z, anfs-98gdy,
anfs-604g, anfs-zx2g6. Counts are `rg -L -i` over kernel, extensions, runtime, anfs and docs,
items and changelogs left out.

## Summary

| Term | Glossary now | Tangled | Proposed glossary | Q |
|---|---|---|---|---|
| harness | consumers' | 4 words, 2 package keys | consumers' | Q1, Q2 |
| agent | consumers' | 3 meanings | consumers' | Q3 |
| agent definition | none | (agm's "agent") | consumers' | Q3 |
| coordinator | developers' | 5 meanings, 2 mechanisms | consumers' | Q4, Q5, Q6 |
| capability | none | 5 meanings | developers' | Q7, Q8 |
| adapter | developers' | 3 adapters per harness | developers' | Q8 |
| role | none | 3 meanings | consumers' | Q9 |
| lease | consumers' | its commands are wsm's | consumers' | Q10 |
| session | none | 2 meanings, a key | consumers' | Q11 |
| session host | none | "host" twice | consumers' | Q12 |
| long-running agent | none | 4 words | consumers' | Q13 |
| run | developers' | a noun, a key | consumers' | Q14 |
| job | none (overview uses it) | the command is `agm work` | consumers' | Q15 |
| dispatch | consumers' | does it cover delivery? | consumers' | Q16 |
| wake | none | 2 keys, 2 objects | consumers' | Q17 |
| message | none (draft in anfs-iwpr3) | 5 meanings | consumers' | Q18 |
| inbox | none (avoided by anfs-iwpr3) | 9 places still use it | Avoid | Q19 |
| report | none | 2 meanings | consumers' | Q20 |
| the person | none | the person, you, user | developers' | Q21 |
| owner | consumers' Avoid | 3 uses left | Avoid | Q22 |
| tenant | developers' | 2 meanings | developers' (bus participant) | Q23 |
| task | consumers' | 2 meanings in one glossary | consumers' | Q24 |

## harness

- **Used now**: consumers' glossary, "The program an agent runs in and acts through, such as
  Claude Code, OpenCode or Pi"; `agm help harnesses`, "software a package installs. The package
  says it is one in its package.yml (`meta.harness`), and ships its adapter"; kernel AGENTS.md:5
  "Coding agents" and `tests/layering.sh:25` "Harnesses (coding agents)"; overview.md:193 "starts
  an agent CLI (claude, opencode, pi, antigravity)".
- **Collisions**: four words, one meaning: harness, coding agent (31 uses, e.g. the schema's
  `coordinator:` "a coding agent's session"), agent CLI (14), agent harness (22, the agents guide).
  Two package keys, one concept: `meta.harness` (name, command, instructions, hooks) and
  `meta.agent` (the skills CLI's id to its display name; `actor_env` goes there by anfs-6g8un Q3).
- **Proposed**: The program an agent runs in and acts through, such as Claude Code, OpenCode or
  Pi: a package that says it is one and ships its adapter.
- **Avoid**: coding agent, agent CLI, agent harness
- **Glossary**: consumers' (reworded in place).
- **Rests on**: anfs-1msga (2026-12-23, D1: "Harness" the software); anfs-6g8un Q3.

## agent

- **Used now**: consumers' glossary, "An AI model working on your behalf in a harness: in a
  session with you, or by itself when an event starts it"; `agm help agents`, "An agent is a role
  run on a harness. Its definition is a source's agents/<name>/agent.yml"; `agm ls`, "The agents
  the sources define"; kernel AGENTS.md:5 "core knows no specific agent" (meaning a harness).
- **Collisions**: one word, three meanings: the worker (consumers'), the definition (agm's `ls`,
  `show`, the catalog kind `agents/`), the harness (AGENTS.md:5, "coding agent"). Also the package
  key `meta.agent`, which is a harness's (above), and `AGM_AGENT`, set in an agent's shell.
- **Proposed**: An AI model working for you in a harness, holding one of a space's roles or in a
  session you started. (agent definition: What an agent is told and may do, a resource of the
  kind `agents` (`agents/<name>/agent.yml`): its role, instructions, harness, skills and tools.)
- **Avoid**: (for the definition) agent; (for the harness) agent, coding agent
- **Glossary**: consumers' (agent reworded, agent definition new).
- **Rests on**: anfs-1msga D1 (2026-12-23: "agent (a role run on a harness)"), which Q3 rewords.

## coordinator

- **Used now**: developers' glossary, "The agent session that holds a space's coordinator role
  and is woken by its events; a space without one inherits its nearest ancestor's, or has none";
  `anfs/coordinator`'s agent.yml, "The space's coordinator, the person's first point of contact;
  handles what arrives on the bus" (`run: always`, anfsd keeps it in a session host); the anfs
  space's space.yml:89-96, "The interactive coordinator: the first Claude Code session started at
  this space's root holds the space's coordinator role" (`coordinator: claude`); wsm's schema
  `coordinator:` "Whether a coding agent's session coordinates the space", `enum: [claude, none]`;
  anfs-iwpr3, `agm message ls` "the messages for the coordinator of the space at `.`".
- **Collisions**: one word, five meanings: the role (`coordinator`, the lease's key, `wsm lease
  holder coordinator`), the holder (the developers' entry: a session), the definition
  (`anfs/coordinator`), the space.yml key (a harness and a wake policy, wsm's: anfs-98gdy calls
  it "wsm's though it is a role"), and anfs/claude's "coordinator hooks" / "coordinator adapter"
  (its wsm.d hook). Two mechanisms hold the one lease: the person's first Claude Code session
  (wsm.d hook, `wsm wait --hook`) and agm's long-running agent (`agm up`, delivered batches). Two
  words, one meaning: "owner agents per space" (anfs-b5z1z's title), "space coordinator",
  "the coordinator of anfs" (the person's phrase: the anfs space's, or the organisation's? An
  organisation has no coordinator but its root space's). Two inheritances: anfs-1msga (2026-12-23)
  decided `coordinator: own | inherit | none`, a space that inherits covered by its nearest
  ancestor's coordinator; anfs-6g8un Q4 (2026-12-25) decided the coordinating *harness* is named
  or inherited, none anywhere meaning no coordinator. Read together, "inherit" says two things.
- **Proposed**: The role in a space that handles what arrives for it, its events and its
  messages, and is the person's first point of contact; one agent holds it at a time (its lease),
  and a space with none of its own is covered by its nearest ancestor's.
- **Avoid**: owner agent, interactive coordinator, the coordinator of `<organisation>` (say the
  `<space>` space's coordinator)
- **Glossary**: consumers' (moved from the developers': the ui's Spaces column, `agm message ls`
  and the overview's Leases name it).
- **Rests on**: anfs-1msga (2026-12-23, coordinators per space, points 1-5), anfs-6g8un Q4
  (2026-12-25), anfs-860hm Q6 (roles are agm's), anfs-98gdy Q5 (open: `agm.agents.coordinator`).

## capability

- **Used now**: anfs-6g8un Q4 (2026-12-25), "a harness package declares its capabilities toward
  anfs, 'coordinate' (it can coordinate a space) the first"; anfs-6g8un item 13, the anfsd harness
  adapter's `capabilities` (tools, budget, sandbox, bare); kernel AGENTS.md:3874 and anfs-zx2g6,
  a session host's "optional capabilities" (`read`, `wait`, `watch`, events); extensions vsm
  README:217, `vsm_<t>_capabilities` (a vault backend's); anfs-6g8un item 9, "the ui asks the
  toolkit API for a declared capability (`meta.rpc.provides`)".
- **Collisions**: one word, five meanings: a harness's toward anfs (decided), what anfsd may pass
  a harness's command line (proposed, item 13), a session host's optional commands, a vault
  backend's, an rpc method a package provides. Two words, one meaning: today the harness's
  abilities are spread over `meta.harness.hooks.events` (which lifecycle events it runs), the
  adapter's exit 69 ("one it does not have"), `adapter guard check`, and anfs/claude's wsm.d hook
  (which is what makes Claude Code the only harness that coordinates now). The person's phrase
  "the agent's anfs capabilities": the decision gives them to the harness, not the agent (an
  agent's limits are its definition's `tools:` and `toolkit:` grant). Also wsm's `anfs:` key,
  "Whether anfs acts for coding-agent sessions in the space (claims, listening, the status and
  inbox lines)": a per-space switch over what the coordinate capability does.
- **Proposed**: Something a harness can do for anfs, declared in its package and read by the
  tools that need it, such as coordinate (hold a space's coordinator role); a harness without it
  is never asked to.
- **Avoid**: feature, support (as a noun), the agent's capabilities
- **Glossary**: developers' (package authors declare them); into the consumers' when `agm
  harness show` lists them.
- **Rests on**: anfs-6g8un Q4 (2026-12-25; open: the shape, a list of words or a map, and the
  key's name).

## adapter

- **Used now**: developers' glossary, "A stack package's side of a contract, which core discovers
  and never names"; `agm help harnesses`, `~/.local/lib/agm.d/<package>/adapter` (interactive,
  turn, attach, mcp, hooks, guard); anfs/claude README:26-34, "The coordinator adapter",
  `~/.local/lib/wsm.d/claude/hook`; anfs-6g8un item 13, a third, `~/.local/lib/anfsd.d/<package>/harness`.
- **Collisions**: one word, one meaning, but a harness would have three adapters (agm's, wsm's
  coordinator one, anfsd's proposed): the word holds; the count is the tangle, and it decides where
  capabilities are declared.
- **Proposed**: unchanged.
- **Glossary**: developers' (there).
- **Rests on**: anfs-6g8un items 8 and 13; anfs-1e99h (agm and anfsd over the bus).

## role

- **Used now**: overview.md:192 "A space's `space.yml` declares roles (`agents:`)" and :198 "A
  role in a space (such as `coordinator`)"; agent.yml `role: coordinator # the role it holds (its
  lease)`; rules' `wake: <role>`; `wsm role -h` "The old shape's roles: what each repository is to
  its space" (docs, register, reference, code); wsm's schema `people:` "each a role (the space's
  own word: CEO, EA)" (hrm's seats); anfs/claude README:47, the status line `role: coordinator`.
- **Collisions**: one word, three meanings: an agent's part in a space, a repository's part
  (the old shape; `wsm role list|show` is deleted, anfs-860hm Q6), a person's seat (hrm's
  `role: CEO`).
- **Proposed**: A named part an agent plays in a space, such as coordinator or maintainer: the
  space declares it under `agents:`, rules wake it, and one agent holds it at a time.
- **Avoid**: (for a repository) role (say store: `stores:`); (for a seat) role
- **Glossary**: consumers' (new).
- **Rests on**: anfs-860hm Q6 (2026-12-25: agents' roles are agm's, `wsm role` deleted).

## lease

- **Used now**: consumers' glossary, "The hold one process has on a role in a space, so that two
  of them never act as it at once"; `wsm lease -h` (list, holder, claim, renew, release);
  developers' glossary "state" (leases are state); anfs-6g8un, kernel@b4ae04ed "a lease's kind is
  its adapter's word".
- **Collisions**: none in meaning; its commands are wsm's while roles are agm's (anfs-860hm Q6),
  and so is `wsm wait ROLE`.
- **Proposed**: unchanged.
- **Glossary**: consumers' (there).
- **Rests on**: anfs-860hm Q6.

## session

- **Used now**: guides/agents.md:10 "Every agent session in the space starts with the space's
  context"; developers' "lifecycle hook", "A point of an agent session"; `agm session -h` "The
  sessions on the session host: agm's, by friendly name"; agent.yml `session: interactive # in a
  session you can join (a session host), or headless`.
- **Collisions**: one word, two near meanings: a harness's conversation (the hooks', the actor
  `claude:<session id>`) and the session host's named terminal that runs one (`agm session`);
  the key `session: interactive|headless` says whether there is a terminal, not whether there is
  a session (a headless agent keeps one too: `AGM_AGENT_DIR/session`).
- **Proposed**: One conversation of an agent in its harness, from its start to its stop: the
  lifecycle hooks run at its points, and a session host can keep it for you to join.
- **Avoid**: harness session, agent session (just session), terminal (for the session)
- **Glossary**: consumers' (new).
- **Rests on**: anfs-1msga (2026-12-23, herdr-core the session host).

## session host

- **Used now**: `agm help hosts` "An interactive long-running agent runs in a named session on a
  session host" (herdr-core, tmux); `agm host -h` "The session hosts"; consumers' glossary "host:
  A computer running anfs, as the bus sees it"; agent.yml `where: host # host only for now`.
- **Collisions**: "host" means a computer (the bus's) and a program (`agm host`, the session host),
  and `where: host` means this computer.
- **Proposed**: The program that keeps agents' sessions running for you to join, such as
  herdr-core or tmux: a package that says it is one and ships its adapter.
- **Avoid**: host (alone, for it)
- **Glossary**: consumers' (new).
- **Rests on**: anfs-1msga (2026-12-23, herdr first).

## long-running agent

- **Used now**: `agm up -h` "Start a space's long-running agents (anfsd keeps them running)"
  (51 uses); runtime README:108 and `go/internal/resident` (the package); kernel AGENTS.md:2174
  "Resident: anfsd serves it" (the RPC server, another meaning); anfs-1msga "always-on agents".
- **Collisions**: four words, one meaning: long-running agent, `run: always`, always-on agent,
  resident (runtime's package); "resident" also means anfsd serving the toolkit API.
- **Proposed**: An agent anfsd keeps running for a space's role (`agm up`), each batch of its
  events delivered to it, instead of a run started for each event.
- **Avoid**: always-on agent, resident agent
- **Glossary**: consumers' (new).
- **Rests on**: anfs-1msga (2026-12-23).

## run

- **Used now**: developers' glossary, "One agent execution that dispatch started, with a record
  under anfsd's state and `run.*` events"; `agm run -h` "The runs anfsd's dispatch started" (and
  `agm run logs <space>/<role>`, "or a long-running agent's session"); overview.md:199 "a
  dispatched run"; agent.yml `run: always # always: anfsd keeps it running; event: dispatch`.
- **Collisions**: the key `run: always|event` names an agent that is never a run (always) or
  starts runs (event); `agm run logs` takes a long-running agent too. (`anfsd run`, `wsm run`,
  `agm work run` are the verb: fine.)
- **Proposed**: One execution of an agent that anfsd started for an event, in a job of its own,
  with its record and its `run.*` events.
- **Avoid**: dispatched run (just run)
- **Glossary**: consumers' (moved: `agm run ls` and the overview use it).
- **Rests on**: none beyond the developers' entry.

## job

- **Used now**: `agm help jobs` "A job is <work home>/<job>/: a git worktree per repo, all on the
  branch <job>, and .job.yml"; overview.md:193 "in a job of its own"; rules' `job: {name:
  "fix-{{subject}}", repos: [kernel]}`; this space's AGENTS.md "a job's worktrees".
- **Collisions**: none in meaning; the command is `agm work` and the variable `ANFS_WORK`, while
  the thing is a job (anfs-gptfs: a resource's noun names its commands).
- **Proposed**: One piece of work in its own git worktrees, all on one branch: a run works in one,
  and so can you (`agm work new`).
- **Avoid**: workspace, work (as a noun for it)
- **Glossary**: consumers' (new).
- **Rests on**: anfs-591ku (agm work merge); anfs-gptfs (the REST grammar).

## dispatch

- **Used now**: consumers' glossary, "An event starting an agent by itself, as a space's rules
  say, with what it changes waiting for your approval"; `agm help agents` "While dispatch is
  paused (agm pause) none runs" (long-running agents too); wsm's schema `dispatcher: anfsd|none`
  and the old shape's `dispatch:` (now `rules:`); the bus consumer `anfsd-dispatch`.
- **Collisions**: does dispatch cover delivering a batch to a long-running agent? `agm pause`
  says yes, the glossary's "starting an agent" says no.
- **Proposed**: anfsd starting a run for an event, as a space's rules say; what the run changes
  waits for your approval, unless the space's approvals say auto.
- **Avoid**: (for delivery to a running agent) dispatch: say wake
- **Glossary**: consumers' (reworded in place).
- **Rests on**: none.

## wake

- **Used now**: rules' `wake: <role>` (schema, `rules:`); agent.yml `wake: [report.created,
  "run.*"] # what wakes it`; wsm's `coordinator: {wake: [...]}`; `wsm wait` "Wait for the events
  that wake ROLE's holder"; consumers' anfsd entry "wakes the agent a space's rules say an event is
  for"; communication.md:100 "An agent wakes where its event happened".
- **Collisions**: the key `wake:` takes a role in a rule and event types in an agent's
  definition and in wsm's `coordinator:`.
- **Proposed**: An event reaching the agent of a role: delivered to it when it is running, else a
  run started for it (dispatch).
- **Avoid**: (none new)
- **Glossary**: consumers' (new).
- **Rests on**: anfs-1msga (2026-12-23).

## message

- **Used now**: anfs-iwpr3 (Decided 2026-12-25), `agm message ls|show|answer|send --to SPACE`,
  "One entry is a message (an approval to give, work nobody handled, a report, a note between
  coordinators)", its draft entry for the consumers' glossary; `agm send -h` "A message to a
  session: on the bus, in when it is idle" (`agent.message`, queued in `$AGM_STATE_HOME/outbox/`,
  kernel AGENTS.md:3875); the developers' "stream", "A named, bounded store of messages in NATS
  JetStream"; consumers' "notification", "A message telling you of something"; `anfs/coordinator`'s
  instructions, "The space's events reach you as messages".
- **Collisions**: one word, five meanings: agm's message (decided), a session's input (`agm send`),
  a NATS message, a notification, an event batch. anfs-tu6kr folds `agm interaction` in (an
  interaction is a type of message) and a bug report is one.
- **Proposed**: anfs-iwpr3's draft, kept: Something sent to a space's coordinator or to you that
  may ask for an answer: an approval to give, work nobody handled, a bug report, a note from
  another space.
- **Avoid**: inbox, queue (anfs-iwpr3), outbox
- **Glossary**: consumers', when `agm message` lands (anfs-iwpr3: that glossary says only what is
  true now).
- **Rests on**: anfs-iwpr3, anfs-tu6kr.

## inbox

- **Used now**: `anfs inbox` (overview.md:194, signals-events-work.md:79,116,169, security.md:27,30);
  `anfsd help` "anfsd inbox answer|ask"; anfs/claude README:34 "prints the inbox line"; wsm's
  schema `anfs:` "the status and inbox lines"; `anfs/coordinator`'s `Bash(anfs inbox:*)`.
- **Collisions**: decided an avoided word (anfs-iwpr3: "a place, not the thing in it"); still the
  name of two commands, a ui summary, a status line and four consumers' pages.
- **Proposed**: no entry; Avoid under message.
- **Rests on**: anfs-iwpr3.

## report

- **Used now**: this space's AGENTS.md, "A bug report (`report.created`, a report filed into this
  space's docs store)"; the bug-fix skill, "A report reaches you ... as an event (`report.created`)";
  the dsm skill, "Reports of what was done are rsm's (anfs/rsm)"; `docs/reports/` (rsm's release
  notes); the unit `report` (the bug flow); anfs-iwpr3 "a report" as a type of message.
- **Collisions**: one word, two meanings: a bug report (`anfs bug`, being deleted: anfs-860hm Q4,
  anfs-k3ehi) and rsm's report of what was done.
- **Proposed**: report: What was done over a time, written by rsm when you ask: a release's notes,
  a week's work. (bug report: A message asking a space's coordinator to fix a bug, with its
  diagnostics; one type of message.)
- **Avoid**: (for the bug one) report alone
- **Glossary**: consumers' (both new; bug report when `agm message` lands).
- **Rests on**: anfs-860hm Q4, anfs-k3ehi (2026-12-25), anfs-tu6kr.

## the person

- **Used now**: the developers' docs and items throughout ("the person, 2026-12-25"); keys
  `--to person` (anfs-iwpr3), `notify: person`, `approvals: {merge: person}`; the consumers'
  pages say "you"; hrm's `people:` (a handle in a seat).
- **Collisions**: two words, one meaning across the audiences (the person, you), and "user" in
  places (the domain-modeling skill's "anfs's users").
- **Proposed**: The human a space's agents work for and answer to: the one who approves, merges
  and pushes; the consumers' pages say "you".
- **Avoid**: the user, the human
- **Glossary**: developers' (new).
- **Rests on**: none.

## owner

- **Used now**: consumers' "organisation", Avoid owner; anfs-b5z1z's title "Owner agents per
  space"; hrm's seats `owner: true` ("the seat accountable for the space"); wsm's schema
  `x-anfs-owner: anfsd` (14 keys); anfs-860hm Q2 (decided: no new word, "a kind's tool").
- **Collisions**: an avoided word that names a coordinator (b5z1z), a seat and a key's tool.
- **Proposed**: no entry; Avoid also for agents (say coordinator) and tools (say a kind's tool).
- **Rests on**: anfs-860hm Q2.

## tenant

- **Used now**: developers' glossary, "Anything that acts on the bus by its public conventions
  alone, anfsd's own dispatcher included"; the user's AGENTS.md, "LGAT ... RWS's first tenant";
  consumers' glossary, "your product's users, your tenants".
- **Collisions**: one word, two meanings: a bus program, and a product's customer (RWS's).
- **Proposed**: rename the bus one: bus participant: Anything that acts on the bus by its public
  conventions alone, anfsd's own dispatcher included. (tenant then means a product's customer;
  not "bus client": client is the toolkit API's.)
- **Avoid**: (for the bus one) tenant
- **Glossary**: developers' (renamed in place).
- **Rests on**: none.

## task

- **Used now**: consumers' glossary, "task: On the dashboard, one streaming call followed from
  start to end"; the same glossary's "item", "such as a plan, a bug, an idea or a task"; `dsm new
  item --kind task` (this item is one).
- **Collisions**: one word, two meanings in one glossary.
- **Proposed**: the dashboard's becomes "streaming call" (already a term: what is followed is the
  call); "task" stays dsm's kind of item.
- **Glossary**: consumers' (the "task" entry goes).
- **Rests on**: none.
