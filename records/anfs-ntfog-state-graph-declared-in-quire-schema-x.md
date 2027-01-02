---
type: item
id: anfs-ntfog
title: "State graph declared in Quire schema (x-quire-states); the SDK builds AASM from it"
kind: task
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-7dl17, anfs-2ie2u]
name: leapfrog
created_at: "2026-12-29T17:09:01+08:00"
generated: {by: claude, at: "2026-12-29T17:09:02+08:00"}
---

# State graph declared in Quire schema (x-quire-states); the SDK builds AASM from it

## Goal

An item's state graph declared once, in Quire's schema, as associations are (seaside anfs-2ie2u; the person, 2026-12-29): `x-quire-states` names the states, the events and each event's from and to. The tool enforces it from the schema; the SDK builds AASM's interface from it (`item.may_close?`, `item.close!`, `Item.aasm.events`; the AASM gem underneath, it works on plain Ruby objects, or a small one of our own).

## Rules

1. One definition: never a hand-written state machine in a model's extension file (it would be a second copy of the tool's rules).
2. Guards that need more than the record (done needs a commit naming the item; no start while something blocks it) stay in the tool, which has the final say; the model's `may_<event>?` answers from the graph only.
3. The tool's show returns the transitions allowed with the item, so a page shows its buttons with no call of its own.
4. Performance is not the reason (a transition is a write, one call either way); the reasons are one definition, a form that answers at once, and Rails' interface.

## When

After cloud (anfs-7dl17): when the ui has transition buttons. wim's states today are a small set with few rules (closed_at on done and dropped, aliases freed when an item closes).
