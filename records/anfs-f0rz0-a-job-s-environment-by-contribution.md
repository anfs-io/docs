---
type: item
id: anfs-f0rz0
title: "A job's environment by contribution: packages and spaces declare job variables; pcm's job instances"
kind: plan
state: draft
unit_id: 65cb1y2n5d
blocked_by_ids: [anfs-1v8a2]
name: tailor
created_at: "2026-12-27T11:27:35+08:00"
generated: {by: claude-code, at: "2026-12-27T11:27:28+08:00"}
---

# A job's environment by contribution: packages and spaces declare job variables; pcm's job instances

Decided on dowel (anfs-1v8a2) Q4 (the person, 2026-12-27): a job's environment is contributed, as
space.yml's blocks are, so any organisation's stack works in a job without anfs knowing it.

## Spec

- **Packages declare their job variables** in `package.yml` (a `meta:` key, as `section:` and
  `kinds:` are), each a value that may use the job's name, number and directories: pmm's sockets
  and ssh ports (moved out of agm's hard-coded `_aj_job_env`), the round trips' root, gem-local's
  gems directory (`RUBY_LOCAL_GEMS_HOME`, its links to the job's worktrees, so Bundler loads the
  branch's gems), pcm's.
- **A space adds its own** in agm's block of its `space.yml` (cnfs's service endpoints, a port by
  the job's number).
- **`agm job env` prints the sum, `agm job run` and the sandbox hook (dowel) set it.**
- **pcm runs a job's own instance** of a container in a sandboxed shell: its name suffixed by the
  job's number, its ports offset (as pmm's 2222 + 100n), its volumes in the sandbox, its seed by
  the container's own hook; `pcm down` in the job takes it away; the live instance is never
  touched.

## Plan

A spike first, in cnfs: partitia and appwork on a job's branch, `RUBY_LOCAL_GEMS_HOME` pointing
at the job's gems, a job's own authentik seeded with test data, cnfs's endpoint variable; the
person tries it in the sandbox. Then the contract (the declaration's shape, checked by `ppm
validate`), pmm's variables moved, pcm's job instances, gem-local's directory.

## Log

### 2026-12-28

- Keeps its alias tailor; the closed anfs-71xty, which had it first, is now myrtle (pasture Q13's note, walnut anfs-wzp7s: aliases never reused).

### 2026-12-27

- anfs-xdfw1: a sandbox refuses the host's services, pointing here for a job's own instances (kernel dea77021)
  The refusal's message names tailor: "a job's own instances come with tailor (anfs-f0rz0: a job's environment by contribution, ports by the job's number)". What tailor needs to give for the ui: a job's ui on a port of its own with its plugins and data (from a sandbox, __serve today loads no plugins: the sandbox has no packages installed), and its own state, since a foreground __serve outside a sandbox shares the live ui's tailwind.css (anfs/ui's README, "A job's ui, in the foreground").
- The person (2026-12-27): the ui too. A job's ui is a contributor like pcm's containers: ANFS_UI_PORT by the job's number (9292 + 100n), ANFS_UI_APP the job's worktree, run in the foreground or as a job-named service (never the live io.anfs.ui label); and two of a container (two authentiks), each job's on its own ports and names. Until then the host's services refuse in a sandbox (a guard, being fixed).
