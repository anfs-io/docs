---
type: item
id: anfs-pnvwt
title: "Several people on one host: each their own Claude subscription, agent and Remote Control"
kind: plan
state: draft
unit_id: 4oxn1ouk65
name: samba
created_at: "2026-12-31T08:59:28+08:00"
needs: person
generated: {by: claude, at: "2026-12-31T08:59:29+08:00"}
---

# Several people on one host: each their own Claude subscription, agent and Remote Control

**Needs the person:** answer Q1 to Q8 (below); Q2's test needs two Claude accounts at a terminal (yours, and Melissa's or a second of yours).

## Why

The person (2026-12-31): two people on one machine, each with their own Claude subscription and their own Remote Control from their phone, working on the same system: e.g. the person's Claude in roteoh/technical and Melissa's in anfs/marketing. The use case that matters: anfs deployed on one cloud instance (an EC2 VM) shared by several people, each with their own agent, subscription and phone. Distributed (fleet) works too, but the single shared host must as well.

## What

A design, researched first (an agent thinks it through), with questions for the person:
1. What Claude Code allows: separate config directories per session (`CLAUDE_CONFIG_DIR`, its credentials per directory; on macOS the Keychain entry, on Linux the credentials file), Remote Control per login, and the terms (a subscription is one person's; each person their own is fine).
2. The isolation options: (a) one OS user per person (their own HOME, subscription, keys, sessions; the cleanest boundary, as a shared Linux host does it); (b) one OS user, a config directory per person or per space (simpler, but each agent can read the other's files and tokens); (c) containers or VMs per person.
3. What anfs must know: a person (hrm's people record) owns a session; a space's seat says who may run its agent; agm session create runs as that person (their user or their config directory); the ui knows who is clicking (login, tailnet identity); approvals and messages go to the right person.
4. The smallest first step, and what fleet changes.

## Research (2026-12-31)

The research, [its attachment](anfs-pnvwt-several-people-on-one-host-each-their.research.md), every
fact cited to code.claude.com and Anthropic's terms. In short: it can work. Claude Code keeps a
claude.ai login per `CLAUDE_CONFIG_DIR` (a Keychain entry per directory on macOS, a 0600 file on
Linux), and Remote Control needs a claude.ai login and one process per remote session, so two
people's agents on one host can each have their own Remote Control; the docs do not state the
two-accounts case outright (Q2 tests it). The Consumer Terms forbid sharing one's login or making
one's account available to anyone else; each person on their own subscription is the documented
case. A config directory per person under one OS user leaves each person's login and transcripts
readable by the other's agents, so the boundary is an OS user per person, which anfs already
supports as one install per user (brew's owner model): two anfs nodes on one host, with ports,
the ui's loopback trust and seats made per person. Not Friday's: Melissa is on her own laptop,
and Remote Control at launch is rugby's (anfs-0pksx).

## Questions

1. The rule: a host several people share is supported, as (a) an OS user per person, each with
   their own anfs install, HOME, Claude login and Remote Control; this replaces candy
   (anfs-ip65w)'s "one person per host" for Debian hosts (EC2) first, macOS after. (b), a config
   directory per person under one user, is refused for two people. Rec: yes.
2. The test before building: on a throwaway Debian VM (pmm) with two OS users, each signs in to
   their own account and starts `claude --remote-control <space>`; both appear on their own
   phones, neither on the other's; then the same with two `CLAUDE_CONFIG_DIR`s under one user, to
   confirm the docs' per-directory login. Your hands (two accounts, the first-run prompts). Rec:
   yes, after Friday.
3. Where a person's anfs lives on a shared host: a) each OS user its own install (homes, spaces,
   anfsd, nats, ui), the installs joined by a bus link over loopback as two nodes are (dresser
   anfs-74cd8's leaf); b) one shared install as system services with a shared spaces root (sand
   anfs-ca45b's ring 0). Rec: a now; b with sand.
4. Who a person is on a host: hrm's record gains `identities.unix` (the person's OS login names,
   a list), never a secret and never their Claude account; `hrm show` with no person resolves the
   OS user first. Rec: yes.
5. Seats decide where a space is installed and who runs its agent: wsm refuses to create a space,
   and `agm session create --coordinator` to claim it, in an OS user whose person holds no seat
   in the space (a warning for a release, then a refusal); a space is installed in one person's
   install only, so its coordinator lease has one home. Rec: yes.
6. Ports and the ui on a shared host: each install's nats, anfsd, dsmd and ui ports are its
   settings already; `anfs validate` (the machine's check) compares them with the other users'
   installs and says a clash; the ui stops treating loopback as the person when the host has more than one person
   (a socket only its user can open, or the tailnet login against `ANFS_UI_WRITERS`). Rec: yes,
   the socket.
7. A person's own things on a shared node (spider anfs-0v0i6 says "a shared node does not"
   install them): they install into the person's own OS user there, never the node's admin.
   Rec: yes.
8. (b) for one person's several accounts (Roteoh's subscription in one space, their own in
   another): a config directory per space, `agm session create` setting `CLAUDE_CONFIG_DIR` and
   the claude package's settings writer and `agm apply` following it (today they write only
   `~/.claude`, so the guard would be missing there). Rec: kiv, until a second account is needed.

## Log

### 2026-12-31

- (claude-code) Researched: Claude Code's docs (CLAUDE_CONFIG_DIR, credentials per OS, Remote Control) and the terms, cited in the research attachment; anfs's hrm, agm, herdr, the claude package, the ui, candy, badger and spider read. It can work; Rec: an OS user per person (a), Debian first; Q1 to Q8 asked.
