---
objective: The workflow package is anfs-dev's way of working, installable globally or for a space: units, plans and logs, the roadmap and backlog, findings written down, work off the default branch, jobs, and reports of what was done; skills plus rules as data, with no hook code and no bus
status: placeholder 2026-12-15 (chorus decision 20): holds the report plan moved from chorus/09; its own design is chorus plan 04 (04-workflow); its name is chorus open question 6
---

# workflow (name open)

The second of the two things the chorus revision of 2026-12-15 separated (`units/chorus.md`,
decisions 14 and 20): chorus is the agent layer (the harnesses, the gate, the bus's view of every
session); **the workflow package** is a way of working a scope installs. Until the person names it
(chorus open question 6), its plans live here.

- **Installs light**: skills, rules as data, and commands that read files. It needs the base only
  (`core/system`), never the `chorus` stack: no bus, no daemon. What runs on a schedule runs from a
  user timer (launchd, systemd).
- **Its design** is chorus plan `04-workflow` (the skills, the rules, the gate enforcing them per
  scope, jobs from anfs-dev's `anfs work`); when it is written it moves here.

## Plans

1. `01-report` (built 2026-12-15: stack 95f45f6, chorus 0.5.0, as `chorus report`; was `chorus/09-report`) — what was done over a stated period,
   for the person, a manager and the CEO (DELIVERABLE.md); reads git, the docs and the event log
   files, run by hand or a timer. Can come before chorus 03-08.
