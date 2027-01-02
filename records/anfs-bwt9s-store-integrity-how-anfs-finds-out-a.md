---
type: item
id: anfs-bwt9s
title: "Store integrity: how anfs finds out a document store is losing integrity, in the wild"
kind: idea
state: draft
unit_id: 1y234rcrkc
needs: person
name: swamp
created_at: "2026-12-29T15:45:06+08:00"
generated: {by: claude, at: "2026-12-29T15:45:06+08:00"}
---

# Store integrity: how anfs finds out a document store is losing integrity, in the wild

**Needs the person:** 

The person, 2026-12-29: once anfs is in the wild, an inconsistency in a document store is a big
deal, and any inconsistency is one we did not plan for: we should know about it, so we can fix it
or account for it. This item settles how anfs finds out that a store is not working as expected:
losing integrity.

What counts (to settle): a record its schema refuses (today's example: three items failed the
quire-orm spike's schema after FORMAT 3's migration and passed `wim validate`, anfs-6fkkq); an
index that disagrees with the files (`dsm index` against a fresh read); a record a migration left
behind (no `created_at`); links to records that are gone; ids or names twice; a store at a format
its tools refuse; history the index cannot map.

Questions:
1. Detect: which checks run, and when: at every write (a tool's own check, the hooks), on a
   schedule (anfsd, as rsm's reports run), at upgrade and migrate, at `anfs validate`.
2. Record: an integrity finding as an event on the bus (`store.integrity` or so), in the host's
   log, and as a local report (`anfs report`, its file backend).
3. Tell us: what leaves the host and with whose consent: an opt-in report to anfs (GitHub, as
   `anfs report` files bugs, or a telemetry endpoint), never the records' content, only the shape
   of the fault and the versions; what an organisation's own operator sees (the ui, a notice).
4. Respond: a finding names its fix (a command, as validate's rows do), or files a bug against the
   tool that wrote it.
5. Prove it: a test store with each kind of fault, each found.
