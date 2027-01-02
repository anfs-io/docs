---
type: item
id: anfs-w6ker
title: "Every item gets a one-word alias, said by voice and taken wherever an id is"
kind: plan
state: done
name: hedgehog
created_at: "2026-12-24T17:49:03+08:00"
closed_at: "2026-12-24T22:38:35+08:00"
generated: {by: claude-code, at: "2026-12-24T17:49:03+08:00"}
---

# Every item gets a one-word alias, said by voice and taken wherever an id is

The person (2026-12-24): every item gets an alias, one word (Docker names its containers with two), so a conversation can name an item by voice ("on falcon, question 3, yes") instead of spelling five odd characters. The coordinator and agents refer to items by their alias when talking to the person.

Today: `aka:` (146 items) holds the names an item is also found by, its old paths (`agents/06b2`); nothing short or sayable.

Asked (answered below):

1. A field of its own, `alias:` in the front matter, given by dsm when the item is made: one word from a list dsm ships (common words, at most two syllables, easy to say and to hear, no homophones of another, nothing offensive), never reused, unique among the organisation's stores so a spoken name finds one item: yes?
2. Every existing item gets one now, in one commit per store: yes?
3. It is taken wherever an id is (`dsm show falcon`, set, state, the ui's URLs, the RPC), and shown beside the id in lists, show and the ui; `Dsm-Item:` trailers, links and `after:` keep the id: yes?
4. The asking protocol (the person's AGENTS.md) addresses asks as `<alias> Q<n>` (`falcon Q7 y`), the id once beside it when an item is first named: yes?
5. `aka:` (the old paths an item is also found by) becomes `old_names:`, so "alias" means only the sayable name: yes?
6. "alias" goes in the consumers' glossary (a person meets it in lists, the ui and the asks), and is never again a command's other name (those are short forms, anfs-gptfs Q2): yes?

**Decided:** (the person, 2026-12-24) the word is "alias", not "nickname".

**Decided:** (the person, 2026-12-24) Q1, changed: an alias is unique only among the active items (draft and ready, not done or dropped), and is reused once its item is closed; it is not unique for ever, nor across stores.

**Decided:** (the person, 2026-12-24) yes to all but Q5, as recommended: every active item gets an alias now (Q2); it is taken wherever an id is, an alias matching no active item showing the most recently closed one with its id (Q3); asks are addressed `<alias> Q<n>` (Q4); "alias" in the consumers' glossary, never a command's other name (Q6). Q5, changed: no `old_names:`; `aka:` is ported to `alias:` and that is the one field: an item's aliases are its names, the generated sayable word among them and the old paths kept, each unique among the active items.

## Log

### 2026-12-24

- state: ready → done (claude-code): merged: kernel cbd6dd36, sdk 6668870, extensions 7bcb67d, docs 6c44858
- Built and merged: every active item has an alias (489), aka: is alias: (format 2.6)
  kernel cbd6dd36 (merged to main): alias: in dsm (format 2.6), lib/dsm/words (1168 words), create gives
  one, resolution (closed: the most recently closed, its id said), list's ALIAS column, --json alias and
  aliases, index schema 13, update alias=, reopen, validate's rule alias, dsm migrate --to 2.6; the ui's
  item page shows it beside the id and /items/<alias> goes to it; cli.sh says "short form" for a
  command's other name; the glossary's alias; FORMAT.md, README, guide, the dsm skill.
  sdk 6668870 (merged): regenerated; ui and fleet-ui re-vendored in cbd6dd36. extensions 7bcb67d
  (merged): "short form" in obsidian's test, ventoy's README.
  Tests: dsm's package suite 145/145 (aliases.bats new); dsm ui plugin 131 runs, 0 fails, RuboCop
  clean; fleet-ui 24 ok; ui 396 runs, 8 fails, all host-only (LiveTest, as on main); core
  registry.bats 41-43, 77-78 (as on main); ownership, layering, calls ok; sdk 85 runs (its two
  RuboCop offences as on main); obsidian vaults.bats 16 ok. Headless shell on a trial ui
  (127.0.0.1:19297, fixtures): every page 200 with no errors, 1440 and 390, light and dark;
  /items/falcon redirects to the item, the heading shows its alias.
  Docs store 6c44858: dsm migrate --to 2.6: 489 active items given a word, 146 aka: made alias:,
  format 2.6; 8850bfb took anfs-c1d9b (an item's own id) out of anfs-x3638's aliases. validate:
  0 fails. Not pushed. The live ui and anfsd need a restart for the new dsm and SDK (not done).
- state: draft → ready (claude-code)
