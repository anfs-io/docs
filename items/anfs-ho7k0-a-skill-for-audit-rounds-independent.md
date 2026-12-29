---
type: item
id: anfs-ho7k0
title: "A skill for audit rounds: independent audits, fix, blind re-audit, compare"
kind: idea
state: draft
name: rover
created_at: "2026-12-23T03:20:44+08:00"
generated: {by: claude-code, at: "2026-12-23T03:20:44+08:00"}
---

# A skill for audit rounds: independent audits, fix, blind re-audit, compare

The person (2026-12-23): anfs-m1y4f's branch failed (not enforceable), but the process it went
through was good; make it repeatable. The process, as it ran:

1. Scope: a branch's diff against its base, and the rules it is judged by (the person's decisions,
   written as a threat model or a spec: e.g. "the default as tight as can be; agents untrusted").
2. Audit, round one: several independent audit skills (there: ponytail-audit, Cloudflare's
   security-audit, Trail of Bits' sharp-edges, installed through space.yml), each in its own agent,
   each blind to the others, on its own read-only checkout, writing probes that prove each finding
   in its own folder, and a ranked report (severity, file:line, the failure scenario, the fix).
3. Compare and group: the coordinator groups the findings by cause (there: A to I) and sorts them
   into choices for the person (configuration, defaults) and bugs whatever the choice.
4. The person decides the choices; a developer fixes, with a regression test per finding drawn from
   the probes.
5. Audit, round two: the same skills, blind to round one's reports and to what was fixed.
6. Compare the rounds: counts by severity per auditor, each cause's state (fixed, partly fixed,
   still open, new), and a reading: what patching fixed, and what it cannot (a design limit).
7. Outcome: merge, lift the good part (there: a lift branch, merged), or drop; the person decides.

What it gave: real bugs found and proved; a measure of whether fixes worked; and a stopping rule:
when round two's findings are design limits, more patching will not help.

Proposed: a skill (e.g. `audit-rounds`) the coordinator follows: which audit skills to pick for a
kind of change, the briefs (blind, read-only, probes, report format), the grouping and the
comparison table's format, the item sections it writes. Perhaps a Workflow script for the
fan-out. Open: where it lives (the anfs space's skills, or shipped with anfs); the audit skills it
assumes are installed (psm); how many rounds at most.
Related: anfs-m1y4f (the worked example, dropped), anfs-ccw7p (the skill evaluation).
