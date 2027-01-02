---
type: item
id: anfs-5biq8
title: "Retire roles: one coordinator per space (definitions, agm.agents, per-role leases and commands)"
kind: task
state: done
unit_id: 4oxn1ouk65
refs: [anfs-wro23]
created_at: "2026-12-24T15:09:35+08:00"
closed_at: "2026-12-24T16:18:27+08:00"
generated: {by: claude-code, at: "2026-12-24T15:09:10+08:00"}
---

# Retire roles: one coordinator per space (definitions, agm.agents, per-role leases and commands)

The person (2026-12-25, anfs-wro23's last **Decided:** entries, Q3, Q5, Q6, the role discussion
and "agm's commands"): a space has one standing position, its coordinator, and "role" as a
general concept goes. An agent is a model in a harness; an agent session one run of it. One
session holds a space's coordinator through the space's lease; every other session is the
person's (interactive) or headless work a coordinator or a rule started with a brief (a run).
Subagents are invisible to anfs. A second standing duty is a subspace with its own coordinator;
specialisation comes from the space (its skills, instructions, docs). agm ships the coordinator's
instructions; a space adds its own. "role" stays only as hrm's word for a person's seat.

## Inventory

Each role mechanic, what it did, and whether it fits (coordinator; a run with a brief; a subspace).

| Mechanic | Where | What it did | Fits? |
|---|---|---|---|
| Agent definitions (`agents/<name>/agent.yml`, the `agents` catalog kind, `agent.schema.yml`, `agm list/show/validate agent`) | kernel agm; extensions `agents/coordinator` | A role's harness, model, instructions, tools, `run:`/`session:` | No: agm ships the coordinator's instructions (`coordinator.md`); removed |
| `agm.agents:` in space.yml (a map of roles: coordinator, maintainer, ...) | kernel agm schema, wsm policy/migrate/validate; runtime space | Each role's harness, wake, model, tools, budget | Only its coordinator: now `agm.coordinator`; the rest removed (refused by both schemas) |
| Per-role leases (`leases/<sid>/<role>.json`, `role` in the lease JSON) | kernel lib/anfs/lease.sh | One holder per role per space | Yes, keyed by space: `leases/<sid>/coordinator.json` |
| `wsm lease ls/holder/claim/renew/release <role>`, `wsm wait <role>` | kernel wsm | The lease's commands | Moved to agm: `agm session take/release/show`, plumbing `agm __listen` |
| Long-running agents (`run: always`, `session: interactive/headless`, `agm up/down/status`, `agm __exec`, anfsd's `internal/resident`, ANFSD_AGENTS/_TICK, AGM_POLL/AGM_RETRY, the bus `agents` row) | kernel agm, anfsd; runtime | A role kept running by anfsd, restarted on exit | No: anfsd starts a headless coordinator for a message instead (anfs-t1eky); removed |
| `agm attach` (a space's role), `agm send <space>/<role>` | kernel agm | Reach a role's session | Yes: `agm session attach <session|space>`, `agm session send` (a space: its coordinator) |
| `agm host ls` | kernel agm | The session hosts | Goes (Q12): HOST column on `agm session ls`; `agm validate installed` reports each session host |
| Session labels `agent`, `role`; `agm session new --role`; friendly `<space>/<role>` | kernel agm, extensions herdr | Which role a session plays | No: labels are org, space, harness, model; friendly names `<space>/<n>`; COORDINATOR from the live lease |
| anfsd rules `wake: <role>`, `as`, `tools_from: role`, per-role pools and spend | runtime dispatch, supervise; kernel agm runs | A rule woke a named role, with its tools and budget | Yes: `wake: coordinator` only (a headless run of the coordinator with the rule's prompt); a rule's `model:`/`budget_usd:` over the coordinator's; pools per space |
| `agm run list` ROLE, `agm rules` AS | kernel agm | Shown per role | Removed |
| The claude hook's `HOOK_ROLE` and per-role brief/status line | extensions claude | A session claims a role | Yes: claims the coordinator; status line `space: <p> coordinator: yes|no` |
| The claude adapter's `interactive`/`turn`/`attach`/agent_json | extensions claude | Started a long-running role | No: removed with long-running agents |
| The anfs space's `maintainer` role | anfs/anfs spaces/space.yml | A second standing duty | No: a subspace's (not made; the person's, by command) |
| `capability` | anfs-wro23 Q8 | What a harness can do | Goes: a harness package declares the contracts it implements (`meta.harness.contracts`); code a follow-up |

Didn't fit, kept, for the person:

1. extensions `agents/context-keeper`: inert (nothing loads agent definitions now). Delete it, or make it a rule with a prompt under `wake: coordinator`?
2. The event profile's `actorrole` and `ANFS_AS=<space>/<role>` (anfs-io/events' spec; agm message, interaction): always `coordinator` or a run's now. Retire the field in the profile?
3. runtime: `anfsd inbox --as SPACEID/ROLE` and run.json's `role` field (always `coordinator`).
4. hrm's `role`: a person's seat, stays.
5. The vendored SDK (`wsm.lease.*`, `agm.status`, `agm.host.*` methods) and ui-kit's fake_tools `agents` kind: other repos, regenerated from them.
6. The anfs space's `space.yml` was edited in the commit (agm.agents to agm.coordinator, maintainer dropped), not by a wsm command: `wsm migrate` does the same.

## Commits

`git revert <id>` restores each.

- kernel `2515632b` (67 files): lease.sh keyed by space (`ANFS_LEASE_OF=coordinator`, no role field);
  agm: `coordinator.sh` (`session take|release|show`, `__listen`, from wsm), `session ls`
  HOST/COORDINATOR, `session attach|send`, `coordinator.md`, `agm.coordinator` in its section
  schema; removed agent definitions (`agent.schema.yml`, the agents kind, `ls|show|validate
  agent`), long-running agents (`up|down|status|__exec`, anfsd's agent files, the bus agents row,
  AGM_POLL/AGM_RETRY/ANFSD_AGENTS*), `agm host`, top-level `attach|send`, the ROLE and AS
  columns; wsm: `lease` and `wait` removed, the policy reads `agm.coordinator`, migrate moves
  `agents:`/`agm.agents`' coordinator and drops other roles, saying so; the agm ui plugin's agents
  page; the lease and listen tests moved to agm; docs, the agm skill, the consumers' glossary.
- extensions `bb462454` (16 files): the claude hook claims the coordinator (no role; session
  `agm:<name>/<id>` under agm's session host), listens with `agm __listen`, status line
  `coordinator: yes|no`; the claude adapter's `interactive|turn|attach`; `agents/coordinator` and
  `agents/tests`; herdr's role label; docs.
- runtime `f32bff37` (36 files): `agm.agents` and `agents:` refused, `agm.coordinator` read; rules
  `wake: coordinator` only with `model:`/`budget_usd:`; per-space pools; `internal/resident`,
  ANFSD_AGENTS/_TICK; `anfsd rules`' AS.
- anfs/anfs `95c8c812` (2 files): the anfs space's `agm.coordinator`; the maintainer role.

## Use cases

- A second standing duty: a run (headless, with a brief, from a rule or the coordinator) when it is
  event-driven; a subspace with its own coordinator when it is standing.
- A model per duty: a run names its agent (a rule's `model:`, `budget_usd:`).
- Rules to different agents: wake the coordinator, or a declared handler (anfs-1e99h).
- Cross-space addressing: by space (`agm session send <space>` reaches its coordinator).
- People's seats: hrm.
- Least privilege: run profiles (anfs-qddyy).

## Follow-ups

- take from a headless holder is a handover (it finishes its turn, then stops): not built; take
  refuses any live holder (75), naming it.
- anfsd starts a headless coordinator for a message when none is active: anfs-t1eky.
- Q8: one harness adapter, agm's (`agm.d/<package>/adapter`), and `meta.harness.contracts`.
- Q5: `harness: none` (a space with no coordinator) is still accepted.
- A ui Sessions page (the CLI first: `agm session ls|show|take|release|attach|send`).
- The SDK and ui-kit regenerated (item 5 above).
- `anfs service ls|show|restart` on the REST grammar list (Q12).
- Plugin tests of `packages/agm/ui` were not run (podman); `ruby -c` and RuboCop only.

## Log

### 2026-12-24

- Done: kernel 2515632b, extensions bb46245, runtime f32bff3, anfs/anfs 95c8c81 (merged, not pushed); docs: COMMANDS.md's coordinator guide and agm rows, GLOSSARY.md's lease. anfsd needs a rebuild and restart for the runtime change.
- state: draft → done (claude-code)

**Decided:** (the person, 2026-12-25) yes to all: (1) extensions `agents/context-keeper` is deleted; (2) the event profile's `actorrole` and `ANFS_AS=<space>/<role>` are retired, the actor being the space and the session; (3) anfsd's `inbox --as SPACEID/ROLE` and run.json's `role` are retired, `anfsd inbox` with them (`agm message` replaced it); (4) the anfs space's `maintainer` role is dropped, a subspace made by command only if a second standing duty appears; (5) the person runs `wsm install anfs` to re-record the coordinator policy (desk list).

### 2026-12-24 (the leftovers, (1)–(3))

- Done (merged ff, not pushed): (1) extensions 77cd107 deletes `agents/context-keeper`; kernel
  deba0d1 drops its mentions (cxm README, the cxm skill) and records a summary's `by` as
  `agent:<actor>`. (2) events 8c71422 retires `actorrole` (writers never write it; reserved, readers
  ignore it, so every line stays valid, `anfsv` 1; `actorspace` alone, rule `actorspace.role`
  retired; `actorclaimed` `<actor>[ as <space id>]`; REGISTRY's long-running `agent.*` types gone);
  kernel 89df855 (the emitter, lease events, agm message, interaction, session send, the ui's BY,
  the spec vendored) and 6fca78f (the tests' unsets); runtime 7966982 (the stamp, cloudevent,
  answers). (3) runtime 7966982 drops `ANFS_AS`, `run.json`'s `role` and `address`, `run.submitted`'s
  `role` and `anfsd inbox answer --as`; kernel 2468250 stops reading them (`agm run show`'s
  `Harness:` line). SDK 51c46bd regenerated, vendored in kernel 7c22d07 (ui, fleet-ui).
- `actorspace` is now written only by anfsd's stamp (a run's space); the bash emitter writes none.
- Not done, the person's: `anfsd inbox` itself stays. `agm message answer` and `send --ask` run
  `anfsd inbox answer|ask` as their transport (answer.json written exclusively, then SIGUSR1), so
  retiring the command needs its replacement first (anfs-1e99h's bus, or agm writing answer.json).
- Needs: anfsd rebuilt and restarted (runtime 7966982); the ui restarted (the vendored SDK, its BY).

**Decided:** (the person, 2026-12-25) Q1 (keep `anfsd inbox` as plumbing): no, "we are not going backwards". `anfsd inbox` goes; its removal waits on anfs-1e99h (the bus delivers answers), which blocks it.
