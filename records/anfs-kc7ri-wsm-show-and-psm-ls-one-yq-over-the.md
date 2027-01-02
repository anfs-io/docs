---
type: item
id: anfs-kc7ri
title: "wsm show and psm ls: one yq over the installed packages' package.yml, not one per package"
kind: task
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-23T07:17:13+08:00"
closed_at: "2026-12-24T17:42:25+08:00"
generated: {by: claude-code, at: "2026-12-23T07:17:03+08:00"}
---

# wsm show and psm ls: one yq over the installed packages' package.yml, not one per package

From anfs-z1jkv (Home waits ~7 s on wsm.show). Approved by the person 2026-12-23.

`wsm show anfs` took 5.3 s with 270 yq runs: `anfs_skill_folders` (lib/anfs/skill.sh) ran one
yq per installed package's package.yml (61 packages, 3 scopes: 183) and `anfs_skill_agents` one
more each (61), and resolved each package in two forked subshells. `psm ls` did the same ten
times (612 yq, 10.6 s).

Fix: the installed packages' package.yml found in one subshell (anfs_find streamed, no fork per
package), then one yq over all of them (a file that does not parse falls back to one run per
file, so it still gives nothing alone); `anfs_skill_agent_folders` likewise over a source's
packages.

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-23: wsm show anfs 5.28 s / 270 yq → 1.98 s / 30; psm ls 10.58 s / 612 → 1.95 s / 12;
  wsm ls and wsm repo ls unchanged (12 yq, no skill lookups). Text and --json output identical.

Closed done by the coordinator (2026-12-24, triage of the ready items): one yq over package.yml: Done: kernel ded0f810.
