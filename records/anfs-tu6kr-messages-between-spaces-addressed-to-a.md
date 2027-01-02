---
type: item
id: anfs-tu6kr
title: "Messages between spaces: addressed to a space's coordinator, routed by package; a bug one type"
kind: plan
state: draft
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-9h15d]
name: baobab
created_at: "2026-12-24T02:38:12+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:33+08:00"}
---

# Messages between spaces: addressed to a space's coordinator, routed by package; a bug one type

From anfs-3x19l's second Decided (the person, 2026-12-24): messages are the direction for
reports, designed in their own item after the migration's steps. Supersedes [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s
recommendation 10's routing (`ANFS_REPORT_TO`, or routing a report to the owning space).

What: design messages between spaces: addressed to a space's coordinator, routed by package to
its organisation; a bug report is one type of message.

- A diagnostics command stays (what `anfs bug check` and `report diag` give today).
- `anfs bug`'s filing and `ANFS_REPORT_TO` retire.
- `agm interaction` folds in: an interaction is another type of message.
- After the handler contract (anfs-9h15d): delivery is a handler's.

Why: a bug report is one case of a space asking another's coordinator for work; one mechanism,
addressed and routed, replaces a report flow of its own.

**Decided:** (the person, 2026-12-25) the inbox is agm's, as `agm message`: `agm message ls` (the
messages for the coordinator of the space at `.`; a SPACE, or `--to person` for the person's,
across spaces), `agm message show <id>`, `agm message answer <id>` (approve, refuse), `agm message
send --to SPACE`; filters, `--json` and paging as every list. One entry is a message (an approval
to give, work nobody handled, a report, a note between coordinators); the space is its address,
the coordinator or the person its reader, NATS only carries it. `anfs inbox` goes. Not "queue"
(it implies order, and the word is the bus's), not "inbox" (a place, not the thing in it).

## Log

### 2026-12-24

- No anfs bug calls left (no-bug-calls): runtime 9e047a8 (post-merge files no report, the lander closes none, already-fixed and not-a-bug go to the inbox; outcome closed and an approval's report, close and closed gone), kernel e2518c0a (anfs inbox, anfs bus status, wsm wait: no report or noted; AGENTS.md), events 5472dd5 (REGISTRY.md: report.created, report.closed and approval.requested's report gone), anfs 2c605aa (the anfs space's fix rules and prompts/report-created.md gone)
  Left: the SDK's generated anfs.bug.* (containers/ui and fleet-ui vendor) for the regeneration; the spec's examples and the tests that use report.* as a sample type (released fixtures, generic); dsm's legacy report: field (20 items carry it); psm's record still has anfs/anfs-bug-report asked for by stack:anfs/system and stack:anfs/bus (~/.local/state/psm/skills.yml; no stack.yml lists it, re-applying the stacks clears it); the anfs space's maintainer role and post_merge: comment for wsm migrate (anfs-fz216). Other organisations' files that name it: none found.
- `anfs bug` deleted (claude-code, 2026-12-24): `agm message send` starts from nothing
  Merged to main, not pushed: kernel ca26d4ad (lib/anfs/report.sh, report.bats and its fixture,
  skills/anfs-bug-report and the system stack's claim on it, ANFS_REPORT_TO, report.created out of
  the lease's default wake set, the ui's report.* lines, docs and AGENTS.md), runtime 10c170d
  (anfsd-sink-report and internal/sink), extensions a340542 (bug-fix: a report arrives as a message
  and is answered there; anfs/coordinator without anfs-bug-report and the anfs bug grants),
  anfs/anfs 5e6de9e (AGENTS.md, the default wake comment). Not changed: the events spec's
  report.* (anfs-io/events REGISTRY.md and the vendored fixtures), anfsd's other calls of anfs bug
  (post-merge new/note/status, the lander's close, the footer, the harness's deny: anfs-fz216,
  anfs-l0jgc), the disabled fix rules, prompts/ and maintainer (wsm migrate, anfs-fz216), the
  SDK's generated anfs.bug.* methods (regenerated later). anfs-k3ehi's proof stays: it proves the
  bug-fix skill, kept for a report that arrives as a message. Tests: listen.bats 15/15,
  coordinator.bats 12/12, ownership.bats 11/11, dsm commands.bats 16/16, agm.bats 27/27,
  agents.bats 4/4, the claude hook.bats' wake test; config, events and registry fail as on main;
  anfs tool check core ok; tests/ownership.sh and tests/layering.sh 0. The old reports stay the
  person's: ~/.local/state/anfs/reports/ (machine/, 2 records; reports.md).
