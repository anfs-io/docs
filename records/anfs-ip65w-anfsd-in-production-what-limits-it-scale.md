---
type: item
id: anfs-ip65w
title: "anfsd in production: what limits it (scale, security, operations) and the items to make it ready"
kind: task
state: draft
unit_id: 4oxn1ouk65
tags: [fleet, security]
name: candy
created_at: "2026-12-24T00:51:57+08:00"
generated: {by: claude-code, at: "2026-12-24T00:51:56+08:00"}
---

# anfsd in production: what limits it (scale, security, operations) and the items to make it ready

The person, 2026-12-24: AGENT-NATIVE-OVERVIEW.md §1 says "`anfsd` never goes to production: it
is a dev-environment tool" (and §2.4, AGENT-NATIVE-REVIEW.md §7: the products implement the
contract on their own infrastructure, an outbox, a relay, Solid Queue). But anfs now relies on it
completely (dispatch, the bus, fleet's nodes, the hub and its leaves), so why would it not run in
production? Is there a limitation: scaling (then pencil in the ceiling) or security (then the
items to secure it, beside the ones that exist)?

Two meanings of production to keep apart: anfsd running an organisation's own machines and
agents for real (the fleet, Sapphire, the hub), and anfsd inside a product's production serving
its tenants (cnfs, LGAT, RWS).

The evaluation, with its recommendations: [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md).

**Decided:** (the person, 2026-12-24) no organisation is in production: anfs, cnfs, LGAT and RWS
are all in heavy development, a proving ground, with no backports and no legacy compatibility.
Fix the hub's default-limits bug now (anfs-ytxbm); file the rest as a "move to production"
milestone (anfs-djez2). The research's recommendations taken:

1. AGENT-NATIVE-OVERVIEW.md §1's paragraph rewritten as proposed, saying no product is in
   production yet; the products' decision (B) stays the target design.
2. B kept as it is.
3. The thirteen items filed, listed on anfs-djez2 in the research's order: anfs-ytxbm,
   anfs-5g2cf, anfs-2aubg, anfs-dwzba, anfs-fa11x, anfs-mxs1l, anfs-1ny19, anfs-5khaa,
   anfs-hau7f, anfs-nbnay, anfs-1pu8y, anfs-n6t6q, anfs-3djxi.
4. anfs-ceeb re-scoped after anfs-u8krt (a line in its log).
5. anfs-qu9s8 and anfs-i7wc before any host not the person's joins a hub: a line on anfs-djez2.

## Log

- From anfs-3x19l (its recommendation 12, the person's Decided of 2026-12-24): anfsd loses event runs (anfs-0y7yr), so item 10 (anfs-nbnay, event log retention) shrinks: no runs/ to prune, only the log and what anfsd keeps; recommendation 5's anfs-i7wc (boxed dispatched runs) becomes the fenced-work idea, anfs-rbutu (fenced headless work through agm) (claude-code)
