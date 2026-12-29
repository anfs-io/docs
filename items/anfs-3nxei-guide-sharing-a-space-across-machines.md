---
type: item
id: anfs-3nxei
title: "Guide: sharing a space across machines and organisations (on, off, uses, limits, security)"
kind: task
state: draft
unit_id: remote-agents
blocked_by_ids: [anfs-74cd8, anfs-lm4ae]
tags: [security]
name: mason
created_at: "2026-12-29T05:37:53+08:00"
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

**The diagram** (the person, 2026-12-29): a Mermaid network diagram near the top, of the trust zones and what crosses them: the tailnet as the outer zone (its ACL: `tag:lgat` reaches the leaf port only); each Mac a zone inside it, held by its organisation; on each, the NATS accounts (HOST, the hub's `DEVICE_<leaf>`, the leaf's `HUB_<hub>`); and the shared space's subtree drawn as the one overlap, Venn-like, with what never crosses (the machine scope, sibling spaces, secrets, the KV buckets) shown outside it. A second, smaller one for one person's two machines. dresser's section 1 is the starting point; a sketch:

```mermaid
flowchart LR
  subgraph TN["Trust zone: the tailnet (ACL: tag:lgat to tcp 7422 only)"]
    subgraph R["Roteoh's Mac (held by roteoh): the hub"]
      subgraph RH["NATS account HOST"]
        RP["not shared: machine scope, other orgs' spaces, KV, secrets"]
        RS["shared: lgat's subtree, staged and filtered"]
      end
      RD["NATS account DEVICE_lgat-mac: the leaf's nkey only"]
    end
    subgraph L["LGAT's Mac (held by lgat): a leaf"]
      subgraph LH["NATS account HOST"]
        LP["not shared: machine scope, KV, secrets"]
        LS["shared: the joined space and its children"]
      end
      LG["NATS account HUB_mbp2: the export"]
    end
  end
  LS --> LG ==>|"leaf link, LGAT dials, nkey"| RD --> RS
```

Written with the CLI, checked by the person's walk-through (its own item) before the ui plugin starts.
