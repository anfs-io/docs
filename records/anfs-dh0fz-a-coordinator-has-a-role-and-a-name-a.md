---
type: item
id: anfs-dh0fz
title: "A coordinator has a role and a name: a seat held by an agent, messages addressed by role"
kind: plan
state: draft
unit_id: 4oxn1ouk65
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
2. **Three things, kept apart.** The **agent role** is agm's, agent to agent: *coordinator* (it coordinates the space's agents), unchanged. The **organisation role** is the person's: Head of Engineering, Head of Marketing (asked in Add a space and Launch agent, prefilled from the space, or set by `hrm seat`). The **name** is the person's if they give one ("A name for it, if you like"); left blank, the agent picks its own on first taking the seat. Both kept in the seat; whichever session holds the coordinator answers to them. So a person personalises their agent (Melissa: her marketing agent).
3. **Addressing by role**: `agm message send --to "Head of Engineering"` resolves within the sender's organisation; another org's as `rws:head-of-engineering` (roles repeat across orgs); a space's id still works. The ui and messages show "Fred, Head of Engineering (anfs/technical)".
4. The SessionStart hook tells the coordinator its role and name; the space page shows them beside Coordinator.

## Questions

1. (decided, see below)
2. (decided, see below)
3. Messages addressed by role (`--to "Head of Engineering"`, another org's `rws:head-of-engineering`), the space's id still accepted. Rec: yes.
4. The first roles: anfs/technical Head of Engineering, anfs/marketing Head of Marketing, rws/technical and cnfs/technical and roteoh/technical each Head of Engineering, rjayroach/technical Chief of Staff. Rec: yes, the person corrects any.

**Decided:** (the person, 2026-12-31) Q2, as the person settled it (their earlier "blank means coordinator" withdrawn the same afternoon): three distinct things. The agent role, *coordinator*, is agm's, agent to agent. The organisation role (Head of Engineering, Head of Marketing) is the person's, asked in the ui's Add a space and Launch agent. The name is the person's if given there; left blank, the agent picks one. Glossary round owed: agent role, organisation role, name.

**Decided:** (the person, 2026-12-31) Q1: the organisation role and the name come from hrm's seats (space.yml's `hrm.people`), the coordinator's seat held by an agent. The three terms go to the consumers' glossary (agent role, the seat's role, name).

**Decided:** (the person, 2026-12-31) Q5: the consumers' glossary keeps **coordinator** (an agent's role among agents) and adds **seat**, **role** (avoid: organisation role, space role, title) and **agent name** (avoid: friendly name, nickname); written in kernel 8a5cdb9e.

