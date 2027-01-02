---
type: item
id: anfs-0kplf
title: "Store upkeep as a chore: close what is done, propose drops, daily by default and configurable"
kind: plan
state: draft
needs: person
tags: [deferred]
name: headland
created_at: "2026-12-24T17:44:43+08:00"
generated: {by: claude-code, at: "2026-12-24T17:44:42+08:00"}
---

# Store upkeep as a chore: close what is done, propose drops, daily by default and configurable

The person (2026-12-24): the store's items need upkeep as a chore, daily by default and configurable: going through the items to retire what has been retired. The triage of the ready items that day found, of 113 ready and unblocked, 21 whose work was already on main and 12 built on retired concepts (chorus, `anfs inbox`, the pdm unit), all still `ready`.

What the chore does, split by the rule (what must always happen the same way is a tool; judgement is a skill):

- **Deterministic, a dsm command** (built into `dsm validate`'s family or its own action): items still open whose `Dsm-Item:` commits are merged and that the reconcile already calls done; `after:` naming a dropped or missing item; items naming a command, flag or tool that no longer exists (help and the glossaries' Avoid lists); a `needs: person` item whose questions are all answered.
- **Judgement, a skill the coordinator runs**: an item superseded by a decision or a newer item, read against the glossaries and the recent Decided entries.
- **What it may do alone:** close as done with its evidence (the commits) logged on the item; clear an answered `needs:` flag; fix a dangling `after:`. **What it only proposes:** dropping an item (the person's): a batch of drops with a recommendation each.
- **When:** a scheduled chore, daily by default, set per space (the time apart from the frequency, anfs-rthj0), woken by anfsd's clock like rsm's reports; its result a message to the coordinator, the proposals a message to the person.

**Needs the person:**

1. The deterministic part is a dsm action (`dsm prune -n` shows, `dsm prune` closes what is done; prune being a standard action, anfs-gptfs Q4), and its schedule is space.yml's dsm block (`dsm: {upkeep: {every: day, at: "06:00"}}`): yes?
2. It closes as done alone (with the evidence logged) and clears answered flags, but drops only on the person's answer: yes?
3. The judgement part is a skill (`store-upkeep`) the coordinator runs when the chore's event wakes it, after the dsm action: yes?
