---
type: item
id: anfs-wcj6
title: "CHORUS.md: the structure of a chorus (chorus id, identity, several choruses on a tailnet)"
kind: task
state: dropped
unit_id: mwuwe6que9
created_at: "2026-12-17T14:19:33+08:00"
generated: {by: claude-code, at: "2026-12-17T14:16:28+08:00"}
---

# CHORUS.md: the structure of a chorus (chorus id, identity, several choruses on a tailnet)

## Spec

The person, 2026-12-17: "Let's start using the nomenclature. The chorus has an operating id, a
unique UUID or something, so you could have multiple choruses running over a tailnet between them,
but basically the chorus makes the community. We need a structure for that. Write it up in Mermaid
in Markdown in the ANFS root repository: a chorus.md where we start documenting the details." Also
decided: an agent's identity is (agent, host, space), in chorus terms (voice, section, space),
separate from its connection (anfs-aq89, anfs-s148 T001).

Docs only. [CHORUS.md](https://github.com/anfs-io/docs/blob/40ccd2307c184aace1a2d10b3d4b764b9da33461/CHORUS.md): the words (anfs-yrz1), the chorus as the unit of community
(its id, what belongs to it, several choruses on a tailnet, relating anfs-ceeb's owners), identity
mapped onto today's event fields, subjects and accounts, roles (section leader, lead, crew,
dispatched runs), joining and leaving, three Mermaid diagrams (rendered with mermaid-cli).

**Decided:** (the person, 2026-12-17: yes to all six; see the log) decide CHORUS.md's open questions (reply with the numbers you change; the
rest go as recommended):
1. A voice is the named agent in a space on a section; a session or run is one sitting of it
   (anfs-yrz1's "one agent session" changes). Rec: yes.
2. The chorus id: the space id's format (10 of `a-z0-9`) plus a name, not UUIDv7. Rec: yes.
3. Minted on the hub into the owner's `nats.env`, stamped into the hub's `ANFS` stream metadata,
   read by a leaf's anfsd into `link.env`. Rec: yes.
4. One chorus holds several owners (anfs-ceeb's accounts inside it), not a chorus per owner.
   Rec: yes.
5. A chorus is a hub; a second chorus is a second hub on the same tailnet; no traffic between
   them until a bridge of the `agents` accounts is needed, the chorus id added only there. Rec: yes.
6. A section is in one chorus at a time, guest sections included. Rec: yes.

Then: anfs-yrz1's table and the follow-ups (the id in core/nats and anfsd) land when anfs-ceeb or
anfs-xfuc starts; no new subsystem.

## Log

### 2026-12-17

- (claude-code) Wrote CHORUS.md from anfs-yrz1, anfs-s148, anfs-aq89, anfs-ceeb, anfs-m2a6,
  anfs-xfuc, anfs-f03d and core AGENTS.md (Events, The bus, Dispatch, Leases). Linked from
  anfs-yrz1 and anfs-s148 T001.
- 2026-12-17, **Decided:** (the person: "That sounds perfect") yes to all six: (1) a voice is the
  named agent (role in a space, on a section); each session or run is one sitting of it; (2) the
  chorus id uses the space-id format (10 chars of a-z0-9) plus a name; (3) the hub mints it, leaves
  learn it from the ANFS stream's metadata; (4) one chorus holds several owners (anfs-ceeb's
  accounts inside it); (5) a chorus is one hub, bridged to another only when needed, with no
  chorus field on every event; (6) a section belongs to one chorus at a time.

## Dropped (the person, 2026-12-18)

The ensemble metaphor (chorus, sections, voices) is dropped entirely. anfs already names those parts
technically (`anfs machine`, `anfs agents`, `anfs bus`, `anfs inbox`, `anfs work`), and the command
line keeps technical terms. "chorus" stays the name of the work-and-documents tool and format;
nothing else changes.
