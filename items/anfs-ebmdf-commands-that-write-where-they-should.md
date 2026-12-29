---
type: item
id: anfs-ebmdf
title: "Commands that write where they should print: a writes audit of kernel and extensions (2026-12-25)"
kind: task
state: draft
unit_id: toolkit-api
needs: person
name: smith
created_at: "2026-12-24T08:53:04+08:00"
generated: {by: claude-code, at: "2026-12-24T08:51:37+08:00"}
---

# Commands that write where they should print: a writes audit of kernel and extensions (2026-12-25)

The person's question (2026-12-25): which commands write files as a side effect where a Unix
command would print and let the caller redirect, as `anfs tool bench` now does. A read-only
audit of every tool in kernel and extensions (kernel `99e8c4ec`, extensions `df90104`). The table,
the classes and what is fine: [the research](anfs-ebmdf-commands-that-write-where-they-should.research.md).

About 140 commands write. 20 are flagged. Products are already right: only dsm's dev script
`bench/profile` appends its rows to a file. The faults are elsewhere:

- Reads that write: `cim plan` records applies though its help says "Changes nothing". cim's
  list, show and status re-render run dirs without the site lock. `pcm logs`, vsm's lists,
  `cim host list` and `firstmate doctor` repair or start things.
- Writes into another tool's place: `firstmate up` sets a key in `~/.claude.json`, and
  `wsm install` adds lines to `.git/info/exclude` without saying so.
- Fixed paths: `pmm image push/pull` leave full-disk exports in `exports/`, never pruned.
  `pmm validate` uses fixed scratch names. The claude settings adapter ignores `CLAUDE_CONFIG_DIR`.
- Mixed stdout, all from `anfs_info` or `anfs_summary` in a read: `anfs bug new`,
  `anfs source/organization list` when empty, `dsm lint`, `dsm feature`, `dsm question`,
  `agm run logs`, `cxm gather -n --json`, `iso catalog update`.

Apart from the commands, three install.sh files (pmm-network, tsm, podman) and surfpool's
shell-start snippet change the machine without declaring it or undoing it.

**Needs the person:**

1. `cim plan` (and host and cluster plan): report "would record as applied" and record it only
   on apply (or `plan --record`). Or keep the write and change the help.
2. cim's list, show and status: compute fingerprints without writing the run dirs. Render them
   only under the site lock.
3. `anfs bug new`: print only the id (and url) on stdout and the sentence and duplicates on
   stderr. Agents and the anfs-bug-report skill parse it.
4. The mixed-stdout rule: a read command's messages go through `anfs_note`. Fix the eight, and
   have `anfs tool validate` flag `anfs_info`/`anfs_summary`/bare `echo` in a read-grant command.
   Should the rule go into the anfs-tool standard?
5. `firstmate up`'s write to `~/.claude.json`: move it into install.sh with a post_remove undo,
   shown in the plan.
6. `pmm image push/pull`: export to a temp dir removed after a good transfer, or have
   `image prune`/`remove` take exports.
7. Read commands that repair (`pcm logs`, vsm's lists and status, `cim host list/show`,
   `firstmate doctor`): report what is stale with a NEXT and leave the write to the action.
8. Small ones, one change each: dsm `bench/profile` prints rows and appends only with `-o`.
   `pmm validate` uses mktemp. The claude settings adapter honours `CLAUDE_CONFIG_DIR`.
   `wsm install` says its exclude lines.
9. The undeclared install-time writes (pmm-network, tsm, podman, surfpool's completion): a
   separate item under the changes-shown-and-reversible rule?

## Log

### 2026-12-24

- (claude-code) Findings 1 and 2 (cim plan writes; cim's reads rewrite run directories unlocked) fixed as anfs-s8v6a and anfs-hjbae (extensions eab8af8). Finding 3 (anfs bug's stdout) skipped: anfs bug is being retired. Finding 11 (cim's reads start the site's agent; accept-new adds host keys to cim's known_hosts) stays open: only site.pub's rewrite was stopped.
