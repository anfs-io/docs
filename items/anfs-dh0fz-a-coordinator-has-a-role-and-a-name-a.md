---
type: item
id: anfs-dh0fz
title: "A coordinator has a role and a name: a seat held by an agent, messages addressed by role"
kind: plan
state: draft
unit_id: agents
name: oak
created_at: "2026-12-31T13:47:51+08:00"
generated: {by: claude, at: "2026-12-31T13:47:52+08:00"}
---

# A coordinator has a role and a name: a seat held by an agent, messages addressed by role

## Why

The person (2026-12-31): a space's coordinator is an agent, and work is passed to an agent, not to a space: "I'm passing this to the Head of Engineering", not "to rws/technical". So every coordinator has a **role** (anfs/technical's: Head of Engineering) and a **name** it picks for itself (Fred, Jane, Sleepy Pete), besides being the coordinator. A child space for collaborators (rubber Q6) has its own role and name too.

## What exists

- space.yml's `hrm.people`: a space's seats, each a role and the person in it (`hrm seat list|create|remove|validate`). People only today.
- The coordinator is a session holding the space's coordinator role (agm), shown as "claude (live)"; messages are addressed by space (`agm message send --to anfs/technical`).

## Proposal

1. **The coordinator is a seat**, in the same `hrm.people` list as the people's, held by an agent: `{role: head-of-engineering, title: "Head of Engineering", agent: true, name: Fred}`. One place for "who does what here", for people and agents alike; `hrm seat list` shows both.
2. **The role and the name are both the person's**: asked when they add the space or launch its agent (the ui's Add a space and Launch agent: "What role does this agent play?" and "A name for it, if you like"), or set by `hrm seat`; a blank name is `coordinator`. The agent never picks its own. Kept in the seat; whichever session holds the coordinator answers to it. So a person personalises their agent (Melissa: her marketing agent's role and name).
3. **Addressing by role**: `agm message send --to "Head of Engineering"` resolves within the sender's organisation; another org's as `rws:head-of-engineering` (roles repeat across orgs); a space's id still works. The ui and messages show "Fred, Head of Engineering (anfs/technical)".
4. The SessionStart hook tells the coordinator its role and name; the space page shows them beside Coordinator.

## Questions

1. The coordinator as a seat in space.yml's `hrm.people`, held by an agent (rather than a new `agm.coordinator` block). Rec: yes.
2. (decided, see below)
3. Messages addressed by role (`--to "Head of Engineering"`, another org's `rws:head-of-engineering`), the space's id still accepted. Rec: yes.
4. The first roles: anfs/technical Head of Engineering, anfs/marketing Head of Marketing, rws/technical and cnfs/technical and roteoh/technical each Head of Engineering, rjayroach/technical Chief of Staff. Rec: yes, the person corrects any.

**Decided:** (the person, 2026-12-31) Q2, reworded: the role and the name are the person's, asked in the ui when they add a space or launch its agent (Add a space, Launch agent), a friendly name optional; a blank name defaults to `coordinator`; the agent never picks its own name.

