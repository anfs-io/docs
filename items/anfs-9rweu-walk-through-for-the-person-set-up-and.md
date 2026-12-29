---
type: item
id: anfs-9rweu
title: "Walk-through for the person: set up and tear down the Roteoh-LGAT link from both Macs, by CLI"
kind: task
state: draft
unit_id: remote-agents
blocked_by_ids: [anfs-74cd8, anfs-3nxei]
needs: person
name: candor
created_at: "2026-12-29T05:38:13+08:00"
generated: {by: claude-code, at: "2026-12-29T05:38:05+08:00"}
---

# Walk-through for the person: set up and tear down the Roteoh-LGAT link from both Macs, by CLI

**Needs the person:** 

For the person, when dresser (anfs-74cd8) lands: set the Roteoh-LGAT link up and tear it down from both Macs, by the CLI only, so the person knows the commands before any ui.

The steps, each with the exact command and what to check (filled in from the built commands, not before):

**Set up**

1. On Roteoh's Mac: the hub ready, the space to share chosen (one space and its children), the invite made.
2. On LGAT's Mac: the released formulas installed (Q14), the tailnet joined, the join run with the invite.
3. Both: `anfs bus status` shows the link; an event written on each side seen on the other, inside the shared subtree; one in a sibling space not seen.

**Tear down**

4. From LGAT's end: leave; check the link is gone on both and what crossed is still there.
5. Set up again, then from Roteoh's end: end it; the same checks.
6. Both hosts back to their state before (the record in lgat-io/.anfs, the tailnet's ACL).

Notes from the walk-through go back on this item: what was unclear, what the guide or the commands should say. Those, with a review of the use cases and the security (the user guide), decide the ui plugin.
