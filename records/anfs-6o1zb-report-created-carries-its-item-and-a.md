---
type: item
id: anfs-6o1zb
title: "report.created carries its item, and a report filed in no space reaches the owning space"
kind: task
state: draft
unit_id: rrj1q1u17g
blocked_by_ids: [anfs-k3ehi]
name: shutter
created_at: "2026-12-24T02:38:11+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:09+08:00"}
---

# report.created carries its item, and a report filed in no space reaches the owning space

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 10 and the migration's step 11.3, following the person's
Decided of 2026-12-24 (recommendations 1-12 taken; messages the direction for reports).

What: `report.created` carries `item` when the report is an item, so the coordinator woken by it
reads the item. The routing half (this Mac's `ANFS_REPORT_TO`, or a report routed to the space
that owns its package) is superseded by the messages item (addressed messages, routed by
package): only what the coordinator needs until that lands is done here.

Why: the coordinator is woken by the report and needs its item to work on it.

Asked (answered below): this Mac's `ANFS_REPORT_TO` is `~/.local/state/anfs/reports/reports.md`, in no
space, so a report filed here wakes no coordinator and is no item. The decided stopgap
(anfs-3x19l's recommendation 10) is the machine's value pointing at the anfs document store until
messages (anfs-tu6kr) route reports by package. Recommended, once, at your terminal:
`anfs config set ANFS_REPORT_TO=~/.local/share/anfs/spaces/anfs/docs/BACKLOG.md` (`anfs bug
check` with it: report-to, file and skill ok). Not done by the agent: it changes where every
report on this Mac goes, on the real HOME. The two records under `reports/machine`
(r-20261218-1, r-20261219-1) stay readable (`anfs bug show`); `anfs bug list` then lists the
store's items.

## Log

### 2026-12-24

- Reversed (anfs-860hm Q4, kernel 398dd63b): new makes no item and report.created carries no item; until agm message lands (anfs-iwpr3) a report makes no item. The question above is moot: do not point ANFS_REPORT_TO at the store's BACKLOG.md (it would be written as a plain file)

- Built (claude-code, 2026-12-24), merged to main, not pushed: kernel c70167c8 (in a document store
  `anfs bug new` writes the report's item itself, anfsd up or not, on a host that writes the store,
  then logs `report.created` with `item=<dsm id>`; a leaf's event has none, the hub's sink makes
  its item), events 07d3750 (REGISTRY.md: `item` on `report.created`, since 0.52.0). The
  bug-fix skill already reads `item` (step 1). The routing half is the question above. Tests:
  `packages/core/tests/report.bats` 53/53 (the item named by the event with anfsd down and up,
  none on a leaf); events `tools/check --no-schema` ok (check-jsonschema is not installed here).

**Decided:** (the person, 2026-12-25) not applied: `ANFS_REPORT_TO` stays unset (the person skipped the proof through `anfs bug`, anfs-k3ehi), and a report makes no item until `agm message` lands (anfs-860hm Q4).
