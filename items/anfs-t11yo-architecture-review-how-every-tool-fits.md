---
type: item
id: anfs-t11yo
title: "Architecture review: how every tool fits, and where anfs wraps, plugs or owns what is under it"
kind: plan
state: draft
unit: design
after: [anfs-s6ld2]
needs: person
alias: [silver]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T09:59:34+08:00"}
---

# Architecture review: how every tool fits, and where anfs wraps, plugs or owns what is under it

**Needs the person:** 

## Spec

A review of anfs's architecture as a whole, now that its conventions have settled (the person,
2026-12-28): the tool layout and the anfs-tool convention, the directory layout (planet, anfs-384f5),
the language floor (shebang, anfs-s6ld2), the command grammar and the API's names (cowbell,
anfs-gptfs), the bus's subjects and buckets (haven, anfs-1e99h) and the events. One picture of how
every tool fits, and one rule for how anfs meets the software under it.

**The question at its heart: wrap, extend or plug.** For each thing anfs stands on, which of these:

- **wrap**: anfs is a thin, opinionated layer over one tool, and extends it a little (pcm over
  Podman, pmm over QEMU and tart, ppm over the system's packages);
- **plug**: anfs defines a contract and each tool behind it is a backend package (vsm's secrets
  backends, the task backends of lamb, anfs-gbdqc);
- **own**: anfs is the thing itself, no third party under it (wsm, agm, dsm).

**Candidates to place** (a seed, not the answer):

- the bus: NATS today; a production organisation may run another (Kafka, RabbitMQ, a cloud's
  queue). How anfsd and the agents would meet a mixed fleet; the KV buckets and the stream as the
  contract (haven Q13's state and projections).
- containers and machines: Podman and QEMU/tart wrapped today; Docker, Kubernetes, a cloud's VMs.
- harnesses: Claude Code, pi, opencode, bosun (anfs-y3c91): plugged already in part.
- the forge: GitHub today; GitLab (silo, anfs-4tfzx).
- the tailnet: Tailscale; Headscale as a second control server (sprinkle, anfs-xa748).
- secrets (vsm), task backends (lamb), telemetry, notifications and chat (diner, anfs-qhu8q).
- what stays one implementation on purpose, and why.

**The result**: a document of the architecture (layers, each tool's place, a Mermaid diagram of
the whole), the wrap/plug/own rule with its tests (when a second implementation is real, the cost
of a contract, what a backend package declares), and a table of every candidate: wrap, plug or own,
its priority (now, when a project asks, never), and the item it belongs to. Numbered questions for
the person, each with a Rec.

Not lamb's: lamb is one case of the rule; this item sets the rule.
