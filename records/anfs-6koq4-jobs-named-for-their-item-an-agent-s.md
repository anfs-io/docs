---
type: item
id: anfs-6koq4
title: "Jobs named for their item; an agent's presence ends with its session"
kind: plan
state: done
unit_id: 65cb1y2n5d
name: banquet
created_at: "2026-12-27T12:11:20+08:00"
closed_at: "2026-12-27T13:07:33+08:00"
generated: {by: claude-code, at: "2026-12-27T12:11:12+08:00"}
---

# Jobs named for their item; an agent's presence ends with its session

The person (2026-12-27): a job's name should say which item it is for; `workflow-spike` says
nothing of venture (anfs-pfjaa), so its path is meaningless at a glance. Today a job's name is
whatever its maker typed (grammar, milestone, workflow-spike, dowel, sandbox-guard; the bug-fix
skill's fix-<id>), and nothing records its item.

And dowel's presence (anfs-1v8a2): an agent counts as working in a job for 30 minutes after its
last edit or start (`AGM_JOB_AGENT_IDLE`), so the person's sandbox stays off that long even when
the agent's session has ended; the session's end should clear it at once (agm's stop hook), the
30 minutes only a fallback for a session that died.

Asked (answered below):

1. A job is named for its item: `agm job new` takes `--item <id>` (or is run with one) and names
   the job `<alias>-<word>` (`venture-workflow`), records the item in `.job.yml`, puts its
   `Dsm-Item:` on the job's commits by default, and `agm job list` shows the item; an existing job
   is renamed by `agm job update <job> name=<new>` (worktrees, branch and scratch moved). Rec: yes.
2. An agent's presence in a job ends when its session ends (the stop hook), the 30 minutes kept
   only for a session that died without one. Rec: yes.

**Decided:** (the person, 2026-12-27) Q1 yes, Q2 yes.

## Log

### 2026-12-27

- state: draft → done (claude-code): built, merged (kernel d3d73c94, extensions 2558440)
- built and merged: kernel d3d73c94 (agm job new --item/--name, update name=/item=, the commit-msg check, presence ended at stop and session remove), extensions 2558440 (claude adapter stop at SessionEnd/SubagentStop, bug-fix --item)
  - Tests: agm job, sandbox, hooks, guard, headless and agm bats 127/127; claude guard and settings bats pass but guard.bats 1-4 and hook.bats "wsm.anfs beats WSM_ANFS", which fail on main too. calls, layering, ownership: 0. anfs tool validate agm: grammar fails as on main (job add, new, list, show); job update passes.
  - agm depends on wim now (--item reads wim show --json).
  - Live check: workflow-spike renamed venture-workflow (item anfs-pfjaa): worktree at 0e57b93e, clean; its scratch moved, paths inside it fixed.
  - The person's: `agm apply` writes the SessionEnd and SubagentStop stop handlers into ~/.claude/settings.json (claude settings status says outdated until then). Until it runs, a Claude Code session's presence still ends after AGM_JOB_AGENT_IDLE.
  - Not done: the ui's Jobs page does not show the item yet.
