---
type: item
id: anfs-yanr
title: "anfsd's report sink still writes BACKLOG.md (format 1) into the docs repo"
kind: bug
state: dropped
unit_id: remote-agents
needs: person
repo_names: [kernel, runtime]
created_at: "2026-12-15T21:07:53+08:00"
closed_at: "2026-12-24T17:45:48+08:00"
generated: {by: claude-code, at: "2026-12-15T21:07:53+08:00"}
---

# anfsd's report sink still writes BACKLOG.md (format 1) into the docs repo

## Spec

Found 2026-12-15 on Sapphire (asked over Remote Control by mbp2's session): its docs clone had 2
unpushed commits, both by anfsd's report sink (anfs-io/runtime `go/internal/sink`: "renders the
report records into the report file (BACKLOG.md as a view)", then commits):
`26faa91 BACKLOG: r-20261215-1 noted (anfsd)` (+185) and `3f304aa BACKLOG: r-20261215-3 filed: bus
test from sapphire (anfsd)` (+135). Since format 2 (2026-12-15) BACKLOG.md is a stub
pointing at `items/`; the sink rewrites it as the old view, on every host whose `ANFS_REPORT_TO`
is the docs repo's BACKLOG.md, and each host's commits then conflict with the others' and with
`items/`.

Fix (runtime + core): the sink writes a report as a format-2 item: `items/<prefix>-<id>-<slug>.md`
through dsm's format (kind bug, state ready, `aka: [r-YYYYMMDD-N]`, `issue:` when on GitHub,
the report's fields as its Spec), a status change as the item's `state:` and a log line; one
commit per change with `Dsm-Item: <id>`. The report file target stays for a person's own
markdown file outside a docs store. With the one bus (anfs-l00k), only the host that owns
the docs clone (the hub, or the project's home) should write and commit; the others' reports
arrive as `report.filed` events.

Interim: on hosts other than the hub, point `ANFS_REPORT_TO` at a file outside the docs repo.
Sapphire's two commits are redundant (r-20261215-1 is anfs-xx2m; r-20261215-3 was the bus test):
drop them there with `git reset --keep origin/main`. Also seen: `anfs config get ANFS_REPORT_TO`
says "not a anfs setting" although core's anfs.env declares `#ANFS_REPORT_TO=github` (a user
layer's anfs.env replacing core's?).

**Needs the person:** tag a runtime release (CHANGELOG's Unreleased: the sink's item commits and
the hub's forwarding of a leaf's report.*), then core/anfsd's pins; until then a hub's anfsd
v0.5.0 leaves the items core writes uncommitted (it ignores the `item` line) and acks a leaf's
reports. On Sapphire, drop its two stray BACKLOG commits (`git reset --keep origin/main` in its
docs clone) and update core there.

## Log

### 2026-12-24

- state: ready → dropped (claude-code)

### 2026-12-16

- core 6338d93 (anfs 0.33.0): when ANFS_REPORT_TO's file is in a format-2 source
  (README's `chorus-format: 2`, or `items/` and `units/`), `anfs report` writes an item, never the
  file: `items/<prefix>-<hash>-<slug>.md`, kind bug, state ready, `report:` and `aka:` the r-id,
  the record as its Spec (opened by "Filed with `anfs report` on <host> as <r-id>."); close:
  `state: done`, `closed:` and a `## Log` line; reopen: `state: ready` and a line; note: a line
  with the note's text. The id comes from `chorus new item --json` (now dsm's) when `chorus` is
  on PATH, else the same rule in core (FORMAT.md 2.4: the project file's `prefix:`, the items' common prefix,
  the name; 4/5/6 base36; no clash with items/ or MIGRATION.md). An existing item is found by
  `report:`/`aka:` (and the host in its Spec), else MIGRATION.md's row: a migrated report is
  updated, not filed twice. `__sink` prints `item<TAB>file<TAB>r-id<TAB>kind<TAB>text<TAB>item id`,
  again while the item is uncommitted. A plain file target is as before (this host's reports
  only). Tests: report.bats, 49 ok (4 new, a temp format-2 fixture; `chorus lint` of an item it
  made: clean).
- runtime 97d5662: the sink parses the `item` line, `git add`s a new item (that path only) and
  commits it path-limited as `<item id>: r-… filed: … (anfsd)` with `Chorus-Item: <id>` and
  `Generated-By: anfsd report sink`; `Sink.Role` from link.env: on a hub another host's
  `report.*` goes to `__sink` (which writes it into a docs store only), elsewhere it is acked;
  `__sink` gets `ANFS_HOST`. `go test ./internal/sink/...` ok (TestCommitChorusItem,
  TestForeignHostRenderedOnHub). CHANGELOG Unreleased; not released.
- **Decided:** who writes into the project is link.env's role, no new setting: the hub, or a host
  alone; a leaf never (its own render and `__sink` both skip a docs-store target). This amends
  anfs-l00k's decision 3 ("only the events of this host act") for the report sink into a docs
  store only. A leaf that is a project's home while the hub has no clone of it is not covered.
- Not done here: the `anfs config get ANFS_REPORT_TO` "not a anfs setting" oddity; `anfs report
  list` on a docs-store target is [anfs-2erw](anfs-2erw-anfs-report-list-shows-nothing-for-a.md).

Dropped by the person (2026-12-24, the triage of the ready items): The sink is deleted with anfs bug (runtime 10c170d, 9e047a8).
