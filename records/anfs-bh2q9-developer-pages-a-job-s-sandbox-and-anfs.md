---
type: item
id: anfs-bh2q9
title: "Developer pages: a job's sandbox, and anfs on one machine, each with a diagram"
kind: task
state: done
unit_id: 65cb1y2n5d
name: bamboo
created_at: "2026-12-29T09:26:09+08:00"
closed_at: "2026-12-29T09:58:50+08:00"
generated: {by: claude, at: "2026-12-29T09:26:01+08:00"}
---

# Developer pages: a job's sandbox, and anfs on one machine, each with a diagram

Two developer pages the person asked for (2026-12-29), each with a Mermaid diagram:

1. **A job's sandbox, for developers**: what agm's sandbox (dowel, anfs-1v8a2) isolates and what
   it does not, how to use it, the guards (core's `anfs_host_ok`, `anfs_host_command_ok`,
   `anfs_bus_ok`), its limits today, and what doorway (anfs-dvzsb) will change, marked planned.
   In the document store's `notes/`, beside "Notifications, for developers": kernel's `docs/` is
   for consumers, this store for developers (kernel AGENTS.md, "Documentation").
2. **anfs on one machine**: what runs on a host (sources, packages' links, the tools, the services
   under launchd or systemd, the bus, spaces, jobs, the document stores, the updater, the
   sandbox) as one picture. Kernel's `docs/architecture/overview.md` is that page already (the
   main pieces and how they connect) but its diagram is where things come from; it gets a second
   diagram and a section for what runs on the machine, in a kernel job (`sandbox-docs`), for the
   person's review.

The developers' glossary gets `- See:` lines to them from its terms that exist (agm, core).

## Where they went

- **A job's sandbox, for developers**: [records/b9jp836k47-job-sandbox-for-developers.md](b9jp836k47-job-sandbox-for-developers.md)
  (811cd71). Its diagram: the host's zone (the live XDG homes, HOME outside XDG, the services,
  podman/tart/the tailnet) and the sandbox's zone inside it, each edge allowed, refused by a
  named guard, or crossing (doorway's planned refusals marked).
- **anfs on one machine**: kernel `docs/architecture/overview.md`, a new section "On one machine"
  with two diagrams (what is in HOME; what runs), job `rebel-sandbox-docs`, e4c98bfc, not merged.
  Both rendered offline with the cached mermaid-cli 12.2 (mermaid 12.4; the ui ships 13.0).
- The developers' glossary: `See:` on `agm` (the note) and `core` (the overview). Sandbox, job,
  anfsd, the bus and host are consumers' terms; "sandbox" is in neither glossary (Q2).

**Decided:** (the person, 2026-12-29) Q1 yes, Q2 yes: kernel main 3186cd30 (the overview's "On one machine" and the consumers' term "job sandbox", Avoid: sandbox alone), the job removed.

## Log

### 2026-12-29

- state: draft → done (claude)
- Both pages written and their diagrams rendered offline; the note committed (811cd71) with doorway Q1-Q4 as decided; kernel overview on job rebel-sandbox-docs (e4c98bfc), not merged: Q1, Q2 asked (claude-code, 2026-12-29)
