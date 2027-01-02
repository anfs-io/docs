---
type: item
id: anfs-rbv2c
title: "The derived ready queue: blocked from after:, chorus next, graph view, cycle lint, cross-store after"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T20:50:10+08:00"
closed_at: "2026-12-19T21:17:52+08:00"
generated: {by: claude-code, at: "2026-12-19T20:50:08+08:00"}
---

# The derived ready queue: blocked from after:, chorus next, graph view, cycle lint, cross-store after

From anfs-ha6fp, decided by the person 2026-12-19 (questions 1-5): its ideas 1-6 and the FORMAT 6 update. Spec: anfs-ha6fp's body and research attachment.

## What was built

stack 25e7340 (chorus 0.31.0) and 27edadb (0.31.1); FORMAT 2.4 (its 7.1, 6 and 11).

1. **Blocked, derived**: `blocked`, `blocked_by`, `depth`, `unblocks` on every list and `show
   --json`, derived at each read by one awk pass (`format/graph.sh`) that the index's and the
   files' reads share, never stored; `list --unblocked`. An entry that names nothing, a bare id in
   several stores, or a store not on this machine is never satisfied.
2. **`chorus next`**: ready and not blocked, by priority, then unblocks (most first), then the
   oldest.
3. **Lint**: `[lint: cycle]` is an **error** (none today); `chorus set ... after` and `new item
   --after` refuse a loop. `[lint: after]` is a **warning**: a done item with an open after.
   Another store's entry: store not here or ambiguous is a `[lint: ref]` warning; nothing
   anywhere, an error.
4. **`chorus graph [<id>|--unit u] [--format mermaid]`**: layers by depth (layer 0 can start)
   with unblocks N; an id both ways, closed items last. No duration-weighted critical path.
   ui: the item page's Dependencies (Mermaid, then the layers, each linked), the unit page's
   (`graph --unit`), properties After / Blocked by / Blocks / Depth / Unblocks.
5. **Search note**: one quoted multi-word argument that finds nothing says it was one phrase and
   gives the words unquoted.
6. **Cross-store `after:`** through 2.11's resolution (`<store id>:<id>` or another store's
   prefix); `set after` writes it bare when the prefix is that store's alone.
7. **FORMAT 6**: Backlog.md 2.0, beads 1.4, Spec Kit 1.5, GitHub issue dependencies (6.1: to
   `after` on import), OKF `x-<producer>-<name>`; the decision recorded: no adapter until a project
   adopts a tool, beads export first, Linear watched only.

ui: List (a blocked state icon, a "blocked" mark on a draft, a Blocked filter), Board (a Blocked
column between Ready and Draft, read only, each card saying what it waits on; hidden when empty).

## For the person

Ready but blocked, 18 (the evaluation's 18 of 123; 124 ready today): anfs-0pj3 (after
anfs-dnae), anfs-2ee4 (anfs-0pj3), anfs-80xr (anfs-ty6n), anfs-ak26 (anfs-xd44, anfs-vkl9),
anfs-ernu (anfs-yctw), anfs-f03d (anfs-6gjf), anfs-g0fl (anfs-hky9), anfs-hky9 (anfs-772j,
anfs-il4q), anfs-il4q (anfs-ty6n), anfs-maim (anfs-4wig), anfs-mu2l (anfs-yctw), anfs-ru5z
(anfs-g0fl), anfs-sizg (anfs-gw0g), anfs-ty6n (anfs-xwuo), anfs-ug4q (anfs-whxu), anfs-vkl9
(anfs-xd44), anfs-xwuo (anfs-maim, anfs-xd44), anfs-z9ih (anfs-0pj3). Should any be `draft`
instead, or is its after stale?

Done with an open after, 3 (`[lint: after]` warnings; not changed): anfs-3n6zd (after
anfs-dnae, ready), anfs-n5llj (after anfs-6uzof, ready), anfs-r353 (after anfs-vkaq, draft).
Either the after is wrong (take it out: `chorus set <id> after -`) or the open item is really
done.

The longest chain is 9 items, ending at anfs-1wpy (depth 8). `chorus next`'s head: anfs-dnae
(P1, unblocks 5), anfs-wvhe (P1), anfs-xd44 (unblocks 16).

## Log

### 2026-12-19

- state: ready → done (claude-code)

- 2026-12-19 claude-code: built and merged (stack 25e7340, 27edadb; chorus 0.31.1 installed, ui
  restarted). Tests: tests/graph.bats 8/8 (a temp tree of two stores), index, write, refs,
  hierarchy, help, chorus, stores, org, docs bats; ui `bin/plugin-spec` 118 examples, 0 failures,
  RuboCop clean. Live on anfs-dev/docs: `chorus next`, `chorus graph`, 18 of 124 ready blocked,
  lint 0 errors (3 new after warnings). Headless Chrome at 1440x900 and 390x844, light and dark:
  Board's Blocked column (18 cards, a tab on the phone), List `?blocked=yes` (40), item and unit
  Dependencies render as SVG, no console errors, no horizontal overflow. A governed main still
  blocks (`chorus check` on stack main: exit 1). `list --json` went from about 0.25 s to 0.42 s
  with the derivation.
