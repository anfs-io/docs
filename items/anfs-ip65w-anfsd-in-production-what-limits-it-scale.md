---
type: item
id: anfs-ip65w
title: "anfsd in production: what limits it (scale, security, operations) and the items to make it ready"
kind: task
state: draft
unit: agents
created: 2026-12-24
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
