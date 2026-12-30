---
type: item
id: anfs-ftkl4
title: "vsm redesigned for three actors: a fleet owner, an individual with a laptop and a phone, an end user"
kind: plan
state: draft
unit_id: secrets
blocked_by_ids: [anfs-mrzy0]
needs: person
tags: [fleet, security, opening-night]
name: sardine
created_at: "2026-12-28T10:26:22+08:00"
generated: {by: claude-code, at: "2026-12-28T10:26:08+08:00"}
---

# vsm redesigned for three actors: a fleet owner, an individual with a laptop and a phone, an end user

**Needs the person:** 

## Spec

vsm, anfs's credentials tool, redesigned within the fleet epic (the person, 2026-12-28). It came
from the days when the end user and the machine were mixed; the redesign starts from the three
actors who would use one credentials layer:

- **a fleet owner**: an organisation, or a person, owning several machines (fleet's actor);
- **an individual**: a laptop and a phone;
- **an end user**: someone who only uses the package manager.

Its backends today: Bitwarden, 1Password and fnox (a package). silver (anfs-t11yo) names one
secrets contract for core as its third plug-first candidate (three shapes today; anfs-6g8un item
10; silo, anfs-4tfzx, Q4); that candidate is this item's, not silver's to build. Related: crocus
(anfs-c3tc, agent credentials by proxy), sailor (anfs-qopfp, agents' own ssh keys), orbit
(anfs-uue6h, the push keys).

From silver (anfs-t11yo), the person's amendments of 2026-12-28: silver's Q14 third (one secrets
contract for every core tool: a command with `get NAME` and `exec -- CMD`, exit codes for not found
and locked) and Q16's choice (a: a discovered adapter, `ANFS_SECRETS_CMD` the machine's override;
b: `ANFS_SECRETS_CMD` alone for every tool; the review's Rec a, core discovers, never names) are
now this item's own, kept in view here.

To do: the review and its questions, when the fleet epic is laid out.

## Log

### 2026-12-30

- Next after the GitHub App credential helper (the person, 2026-12-30): the organisations' GitHub Apps wait for this store; each app's private key is created straight into its organisation's store; rws's nodes the first consumer (coast anfs-s4i38, yoga anfs-0mi2s).

### 2026-12-28

- Keeps its alias sardine; the closed anfs-qqh1n, which had it first, is now buzzard (pasture Q13's note, walnut anfs-wzp7s: aliases never reused).
