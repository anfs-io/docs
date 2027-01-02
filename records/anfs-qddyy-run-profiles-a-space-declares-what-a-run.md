---
type: item
id: anfs-qddyy
title: "Run profiles: a space declares what a run may use; a run starts with one, picked never invented"
kind: plan
state: draft
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-t1eky]
tags: [security]
name: monkey
refs: [anfs-wro23, anfs-5biq8]
created_at: "2026-12-24T15:09:35+08:00"
generated: {by: claude-code, at: "2026-12-24T15:09:06+08:00"}
---

# Run profiles: a space declares what a run may use; a run starts with one, picked never invented

The person (2026-12-25, anfs-wro23's last **Decided:**): least privilege, the one thing roles did
that nothing else does, moves to run profiles. Kept in view for later (the person, 2026-12-25):
not for now.

What: a space declares run profiles, each a named set of what a run may use: its harness's tools
and the paths it may reach (for example `readonly`, `developer`, `deployer`). A run starts with one
profile. The coordinator picks one for the work it starts, never invents one; a rule names one. A
run with none gets the read-only default (today's `harness.DefaultTools`).

Why: roles carried the tool sets (`tools:`, `disallowed_tools:` on an `agm.agents` entry, and an
agent definition's `tools:` and `toolkit:`, the read or write grant of the toolkit API). Roles are
retired (anfs-5biq8), so a run's limits need a home of their own, declared once
per space and chosen by name, not rewritten per rule.

What roles' `tools:` did, and where it is until this lands:

- `agm.agents.<role>.tools` / `disallowed_tools`: the default tool set of every run of a rule that
  woke the role (anfsd's `internal/space` parseRule: the rule's `tools:`, else the role's, else the
  default; `ToolsFrom`). Now the rule's own `tools:` or the coordinator's (`agm.coordinator.tools`),
  else the default.
- an agent definition's `tools:` (`agents/<name>/agent.yml`, e.g. anfs/coordinator's list: Read,
  Edit, Agent, `Bash(agm message:*)`, `Bash(agm work ...)`, `Bash(git commit:*)`) and `toolkit:
  read|write`: what a long-running agent could do without asking. Retired with the definitions
  (revert the extensions commit the retirement item names to read anfs/coordinator's list again).
- `anfsd.access` (paths a dispatched run may reach) is the space's already, not a role's: a profile
  takes its paths from there or replaces it (a question for the plan).

Steps (a sketch, sized when it starts):

1. `anfsd.profiles: {<name>: {tools, disallowed_tools, access, toolkit}}` in space.yml (anfsd's
   section schema; cascades and tightens like a policy?).
2. A rule's `profile:` replaces its `tools:` and `disallowed_tools:`; `agm.coordinator.tools` goes.
3. The coordinator's run of work it starts (anfs-t1eky's declared work) names a profile; an unknown
   one is refused.
4. `agm rules` and `anfsd rules` show each rule's profile; `agm run show` the run's.

After anfs-t1eky (runs on any harness: the run's command is declared there).

Off deferred (the person, 2026-12-25): a headless session's permissions come from its run profile (anfs-1yo3j).
