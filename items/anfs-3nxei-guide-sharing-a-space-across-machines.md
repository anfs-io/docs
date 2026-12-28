---
type: item
id: anfs-3nxei
title: "Guide: sharing a space across machines and organisations (on, off, uses, limits, security)"
kind: task
state: draft
unit: remote-agents
after: [anfs-74cd8, anfs-lm4ae]
alias: [mason]
created: 2026-12-29
generated: {by: claude-code, at: "2026-12-29T05:37:45+08:00"}
---

# Guide: sharing a space across machines and organisations (on, off, uses, limits, security)

A user guide in `kernel/docs/guides/` (listed in `docs/README.md`, so the ui's Help shows it) for sharing a space across machines and between organisations: what dresser (anfs-74cd8) builds, for the person who turns it on.

Sections:

1. **What it is**: a join links two hosts' buses for one space and its child spaces; the words from the glossary section.
2. **When you'd want it**: one person's machines (work from either, one view of the events); a consultancy working inside a customer's space; a customer watching its own work done elsewhere. When you wouldn't: sharing a whole organisation by habit, or a space whose children you don't control.
3. **Turning it on and off**: the commands, from each end; what either end can do alone (leave); what stays after leaving (what crossed stays, dresser Q7).
4. **What it enables and what it doesn't**: events and items in the shared subtree; acting on another host's events only where the space opts in and the hub stamped the writer (Q6); never the machine scope, never a sibling space, never secrets.
5. **Security**: what the other side can read and write; the tailnet and its ACL (`tag:lgat`, the leaf port only); the nkey; no TLS while on the tailnet (Q15) and when that changes; the push access to the customer's source (Q10); test data until a paid plan or Headscale (Q9); how to audit what crossed and how to revoke.

Written with the CLI, checked by the person's walk-through (its own item) before the ui plugin starts.
