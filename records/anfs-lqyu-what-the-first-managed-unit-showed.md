---
type: item
id: anfs-lqyu
title: "What the first managed unit showed"
kind: idea
state: draft
unit_id: 65cb1y2n5d
name: goblet
created_at: "2026-12-12T14:00:00+08:00"
---

# What the first managed unit showed

**What the first managed unit showed** (shell-frameworks/01's log, 2026-12-12), for the `chorus` unit's plans 03 and
04:
- **The guard sees Edit and Write only.** A write through Bash (heredocs, small scripts, `git mv`)
  on a governed repo's default branch is not checked. That argues for 03's git check, which
  covers the change, not the tool.
- **The brief names the main source, not the job's worktree of it.** In `~/work/<job>/stack` it
  pointed at `~/spaces/anfs-dev/docs`. The plan, log and status the job changes are in
  `~/work/<job>/docs`, so the main copy kept saying `ready`. The brief should name the job's
  copy when there is one (06 jobs).
- **Where findings go conflicts.** The skill says the backlog; a job that may touch only its
  log and status can't. Pick one: the log's open questions, moved to the backlog at merge (what
  happened here), or the job may append to the backlog.
