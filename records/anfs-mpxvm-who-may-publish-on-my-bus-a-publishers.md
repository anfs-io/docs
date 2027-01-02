---
type: item
id: anfs-mpxvm
title: "Who may publish on my bus: a publishers list, declared event types, consent by default deny"
kind: plan
state: draft
unit_id: ov6mkzcl1q
name: flurry
created_at: "2026-12-30T20:06:37+08:00"
tags: [security, opening-night]
generated: {by: claude, at: "2026-12-30T20:06:38+08:00"}
---

# Who may publish on my bus: a publishers list, declared event types, consent by default deny

## Why

The person (2026-12-30): turret (anfs-lhj86, kernel a1376bd1) lets an organisation's tools log events in their own namespace (`io.cnfs.*`), so third parties now publish on a machine's bus. The person wants to see who may ("list who's registered to operate on my bus") and to consent, as a Mac asks before an app reaches the camera: "certain things the user has to click allow so that a rogue package can't just get on the bus."

**Decided:** (the person, 2026-12-30) filed as below, built after the first onboarding (confetti anfs-11wbv), tagged security and opening-night.

## What

1. **`anfs event publisher list`** (the command first): each organisation that can publish on this machine, its sources here, the event types its tools declare, what it has published lately (counts, last), and the bus links that let another host's organisation in (dresser anfs-74cd8, tango anfs-ceeb).
2. **Event types declared per source**; an undeclared type is refused.
3. **Consent, default deny** for any organisation but anfs (the system's): asked when it matters (a package install's plan: "cnfs's tools want to send `io.cnfs.ci.*`: allow?"; a publish without a grant is refused and the request lands in Waiting on you), through anfsd's approvals; recorded per organisation and its declared types in the machine's settings; asked again for newly declared types; revocable, at once. Agents never approve one (the person's tier 2/3).
4. **The ui page**, the machine's Privacy & Security pane: who is allowed, what they may send, what they sent, revoke (the CLI's methods through RPC).
5. **The same grants for bus links** across hosts.

merlin (anfs-n5phd) reviews it.
