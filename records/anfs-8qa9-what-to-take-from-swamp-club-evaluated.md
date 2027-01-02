---
type: item
id: anfs-8qa9
title: "What to take from swamp-club (evaluated 2026-12-16)"
kind: idea
state: draft
unit_id: 4oxn1ouk65
name: inlet
created_at: "2026-12-16T02:36:56+08:00"
generated: {by: claude-code, at: "2026-12-16T02:36:56+08:00"}
---

# What to take from swamp-club (evaluated 2026-12-16)

## Spec

**Evaluated 2026-12-16** at the person's request (an agent read swamp-club.com, its manual and its
source at git.swamp-club.com/swamp-club/swamp @ 4de172d; ran nothing). Swamp: a Deno CLI that an
agent drives to turn chores into typed behaviors, YAML workflows with approval gates, and
versioned run data, across hosts (`serve`/`worker`); ops automation, not project management. Source
AGPLv3 plus an extension exception; the binary is commercial; **every command needs a
swamp-club.com account** (24 h grace when their service fails); no outside contributions.

**Decision proposed: learn from it, don't package it** (revisit `stack/swamp` only if a space wants
infrastructure automation and accepts the account gate). Ideas, most valuable first:

1. **Find where agents go around our tools:** read Claude Code/Codex transcripts (no hooks) and
   label each tool call as anfs's, a bypass, or neutral; mine repeated chores. A `sessions` fact
   for `rsm facts`: measures "use anfs's tools first" and turns bypasses into items.
2. **Approvals that carry an answer:** an inbox item waits for a typed value (one of the options
   the agent offered, schema-checked, with a deadline), and the redispatch branches on it
   (anfsd's inbox, `go/internal/land`), instead of a free-text `--note`.
3. **Gated state transitions:** declared transitions, refused from the wrong state, recorded; e.g.
   a plan can't go `ready` with open critical findings in its review (FORMAT.md 2.3, `dsm lint`;
   anfsd `land:` preconditions).
4. **`verified` tied to a commit:** `verified[]` gets a `commit`, so rsm's report flags a doc
   whose governed code changed since (FORMAT.md 2.1).
5. **Review checklists as files, checks as a workflow:** each check in a fresh worktree at the
   commit, an agent review one step, the results an attestation (agm skill references; anfsd
   `verify:`); plus evals of whether skills trigger (psm).
6. **Clean text before a terminal or an agent:** strip ANSI, control, bidi and zero-width
   characters from other hosts' text (report titles) before notifications and the prompt hook
   (anfsd notify, inbox `summary.json`). Matters now that the bus spans hosts.
7. **Scrub secrets from saved output:** anfsd keeps secrets out of a run's environment but
   doesn't redact run output or report bodies after the fact.
8. **Host labels and fan-out** for dispatch (`dispatch:` with a host/label selector, or once on
   every matching host): builds on chorus-net (anfs-dd5r).
9. Minor: check psm shares `~/.agents/skills/` across harnesses as swamp does.
