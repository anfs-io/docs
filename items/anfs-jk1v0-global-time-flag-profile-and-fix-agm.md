---
type: item
id: anfs-jk1v0
title: "Global --time flag; profile and fix agm sync and anfs ls; partitia MCP merge failure"
kind: task
state: done
created_at: "2026-12-23T09:11:06+08:00"
generated: {by: claude-code, at: "2026-12-23T09:11:00+08:00"}
---

# Global --time flag; profile and fix agm sync and anfs ls; partitia MCP merge failure

From the person's e2e run (2026-12-23): a global `--time`; `agm sync` (14 s) and `anfs ls` (a few
seconds) profiled and made faster, outputs unchanged; the MCP failure in that sync explained.

## Findings

1. `--time` (cli.sh, beside `--trace`; `ANFS_TIME=1` in anfs.local.env): each `anfs_item` step's
   time and the command's total in ms (EPOCHREALTIME), on stderr; on a terminal a step's time ends
   its line. `anfs_summary` unchanged. Documented in docs/reference, the anfs-tool skill, AGENTS.md.
2. `agm sync` 13.0 s → 4.4–4.6 s: sync ran the whole check (guard, hooks, `psm ls`, `wsm skill ls
   --all`, `wsm mcp list`) only to discard it. `agm sync -n`/`check` 6.7 s → 4.5 s: skills folders
   read once a process (psm ls and wsm skill ls forked per skill, re-reading every package.yml and
   source list: 16 yq per skill), wsm skill ls's `npx skills list` side by side, the guard cache
   no longer stale whenever git touches a watched `.git`, the two `ppm list --meta` side by side,
   `wsm ls --all` once. `stm list` (was `anfs ls`) 4.1 s → 1.7–2.3 s: only the kinds the installed
   stacks hold (no `pmm list`), the tools' lists side by side. What is left is mostly `npx skills
   list` (0.37 s a space) and each tool's own startup.
3. The MCP failure: cnfs's `spaces/partitia/space.yml` (source cnfs/anfs) is two YAML documents:
   `id: uxc72qkjtt` on line 1, then `---` on line 2 (an old `wsm id --new`, before anfs-a14pw, put
   the id above the document marker). wsm's `_mcp_list` printed one `[]` per document, so the
   adapter got `[]\n[]`, not JSON. wsm now reads every document as one list and warns. The
   person's fix in cnfs: delete line 2 (`---`) of spaces/partitia/space.yml, and of
   spaces/apps/space.yml, which has the same shape.

## Log

### 2026-12-23

- --time, the faster agm sync / check / stm list, wsm mcp's two-document space.yml, merged (kernel 5848963, 8372671, 5131b3a) (claude-code)
