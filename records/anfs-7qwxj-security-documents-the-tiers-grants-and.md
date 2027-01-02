---
type: item
id: anfs-7qwxj
title: "Security documents: the tiers, grants and trust, a consumers' page and a developers' standard"
kind: plan
state: draft
unit_id: 4oxn1ouk65
tags: [security, opening-night]
name: eclipse
created_at: "2026-12-27T12:08:05+08:00"
generated: {by: claude-code, at: "2026-12-27T12:07:57+08:00"}
---

# Security documents: the tiers, grants and trust, a consumers' page and a developers' standard

**Needs the person:** 

The person (2026-12-27): anfs needs its security documents, one for end users and one for
developers, outlining what is tier 1, 2 and 3 (what an agent may do alone, what needs the person,
what is damaging), and the trust between hosts (mayfly, anfs-nxnc8).

## What exists today (checked 2026-12-27)

- **No security page**: none in the kernel's `docs/guides` or `docs/concepts` (`maturity-tiers.md`
  is about something else), none in the store's standards; the consumers' glossary has `grant` and
  nothing for tiers, trust, the guard or approvals.
- **The three tiers live only in the person's private agent instructions**
  (`~/.config/agents/AGENTS.md`: 1 routine, 2 mine, 3 damaging, "unsure: one tier up"), so no other
  user, organisation or agent of another harness gets them from anfs.
- **The mechanisms exist, scattered**: the API's grants (read, write), agm's guard on default
  branches, `anfsd.approvals` (merge: person), forced-command keys (pocket), the sandbox (dowel),
  the secrets rules (never printed, a secrets manager, `ANFS_SECRETS_CMD`), the tailnet as the
  boundary. Open designs: anfs-ca45b (a small trusted core, ring 0), anfs-bjxsp (automation never
  acts as the person), anfs-zzmqe (a second human), anfs-tb0df (trust across organisations).

## Spec

- **The consumers' page** (kernel `docs/concepts/security.md`, in the user docs and the ui's Help):
  in plain words for a non-technical user: what agents may do alone, what they ask you first, what
  they never do without your explicit go, where your secrets are and who sees them, what other
  machines in your fleet may do, how to see what happened (events) and how to stop an agent.
- **The developers' page** (the store's `standards/security.md`): the tiers as anfs's contract
  (each tool's commands classed, the guard and approvals that enforce them, tests that check it),
  grants, the sandbox, keys, secrets, the trust model between hosts and organisations, and how a
  harness is told (AGENTS.md, skills), with each rule's enforcement named.
- **The tiers become anfs's own**, configurable per organisation (as approvals are), the person's
  private file then a user's settings over anfs's defaults; their words into both glossaries
  (domain-modeling): tier, routine, damaging, grant, guard, approval, trust.

Asked (answered below):

1. The tiers move from the person's private instructions into anfs as its default policy, each
   organisation able to tighten them, with a consumers' page and a developers' standard as above.
   Rec: yes.

**Decided:** (the person, 2026-12-27) Q1 yes: the tiers become anfs's default policy, each
organisation able to tighten them, with a consumers' page and a developers' standard; the four open
security designs are still reviewed with it (bowling, anfs-gdrxe).

## Log

### 2026-12-27

- Q1 kiv (the person, 2026-12-27, away from the keyboard): read with the four open security designs, anfs-gdrxe.
