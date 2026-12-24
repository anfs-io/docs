---
type: item
id: anfs-w6ker
title: "Every item gets a one-word nickname, said by voice and taken wherever an id is"
kind: plan
state: draft
needs: person
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T17:49:03+08:00"}
---

# Every item gets a one-word nickname, said by voice and taken wherever an id is

The person (2026-12-24): every item gets a nickname, one word (Docker names its containers with two), so a conversation can name an item by voice ("on falcon, question 3, yes") instead of spelling five odd characters. The coordinator and agents refer to items by it when talking to the person.

Today: `aka:` (146 items) holds the names an item is also found by, its old paths (`agents/06b2`); nothing short or sayable.

**Needs the person:**

1. A field of its own, `nick:` in the front matter, given by dsm when the item is made: one word from a list dsm ships (common words, at most two syllables, easy to say and to hear, no homophones of another, nothing offensive), never reused, unique among the organisation's stores so a spoken name finds one item: yes?
2. Every existing item gets one now, in one commit per store: yes?
3. It is taken wherever an id is (`dsm show falcon`, set, state, the ui's URLs, the RPC), and shown beside the id in lists, show and the ui; `Dsm-Item:` trailers, links and `after:` keep the id: yes?
4. The asking protocol (the person's AGENTS.md) addresses asks as `<nick> Q<n>` (`falcon Q7 y`), the id once beside it when an item is first named: yes?
