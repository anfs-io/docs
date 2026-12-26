---
type: item
id: anfs-61j5z
title: "The paths register: where every activity's files go, read by tools, agents and the ui"
kind: plan
state: draft
unit: config
alias: [navy]
created: 2026-12-27
generated: {by: claude-code, at: "2026-12-27T02:31:17+08:00"}
---

# The paths register: where every activity's files go, read by tools, agents and the ui

**Needs the person:** 

Where every activity's files go, written once and read by tools, agents and the ui: no tool or
agent chooses a directory. From the person, 2026-12-27, after marvel (anfs-vssaf) put each tool's
directories under `<base>/anfs/tools/<tool>`. Agents had invented `~/.local/share/anfs/work/` (71
old worktrees), `~/scratch/` (18 pmm projects for test VMs) and `jobs/`.

**Decided:** (the person, 2026-12-27) one register of where things go (Q1).

## The rule (proposed)

```yaml
# core's register, a data file like the kinds register: activity -> base and template
tool:    {base: [config, data, state, cache], path: tools/<tool>}
source:  {base: data,  path: sources/<org>/<label>}
space:   {base: data,  path: spaces/<space>}
job:     {base: data,  path: jobs/<job>}               # its worktrees
scratch: {base: cache, path: jobs/<job>/scratch}       # what a job throws away; no job: scratch/<name>
vm:      {base: data,  path: jobs/<job>/vms/<name>}    # a test VM's pmm project
```

## Questions

Asked (answered below):

1. One register in core, read by `paths.sh`; `<TOOL>_*_HOME` stay only as test overrides.
   Decided: yes.
2. **Asked through the interface the person uses too:** a register entry that is a resource is a
   noun of the tool that keeps it, with the REST verbs (anfs-gptfs): a job is agm's
   (`agm job ls|show|create|remove|path`, which exists today as `agm job new|add|list|show|path|
   cd|env|run|merge|remove`: `new` becomes `create` under cowbell's grammar); a job's scratch and
   VMs are the job's (`agm job path <job> scratch`, `agm job show` lists its VMs), not nouns of
   their own; the ui lists jobs through `agm.job.list`. Rec: yes.
3. **A path command for what isn't a resource:** `anfs path <activity> [--job J] [--tool T
   --data|--state|--cache|--config]` prints (and with `-p` makes) the directory, for a tool's own
   files and for anything without a noun. Rec: yes.
4. **Lifetime orders the path:** whatever ends a thing comes first: a job's files are
   `jobs/<job>/<tool>/...` (ending the job removes one directory), a tool's lasting files
   `tools/<tool>/...` (removing a package removes one per base). Rec: yes.
5. **What the person owns lives in their repos,** not in tools' directories: a cim site, the lab,
   a space's docs are a space's repositories; a tool's directories keep only what it manages
   (cim's site keys, its agent socket). Rec: yes.
6. **Config keeps today's layout:** `~/.config/anfs/tools/<tool>/<tool>.env` and
   `<tool>.local.env` beside its other files, one directory per tool (a package links and removes
   one), rather than every `<tool>.env` at the top. Rec: yes.
7. **Agents' rule:** never choose a directory; `agm job` or `anfs path`. In AGENTS.md and the agm
   skill. Rec: yes.

8. **This host's roots:** `~/.config/anfs/machine.yml` gets `paths:`, overriding the register's
   roots only (spaces, sources, jobs, scratch, a base's tools; the templates under them fixed);
   precedence `ANFS_*` environment, then machine.yml, then the register; changed only by
   `anfs path update <root>=<dir>`, which moves the content, relinks the spaces and refuses a
   non-empty target; `anfs path` says which layer each path came from. Rec: yes.

**Decided:** (the person, 2026-12-27) Q2-7 yes, Q8 yes.

## Steps

1. The register and `anfs path`; `paths.sh` and `anfs_tool_paths` read it.
2. agm job's verbs under the grammar; scratch and VMs under the job; the ui's jobs list.
3. The cleanup: `work/`'s worktrees (merged: removed; unmerged: listed for the person's go) and
   `~/scratch`'s projects (finished: removed; the three machines still down after marvel, their
   manifests' `core/debian-13` fixed or dropped), each under the new rule.
4. pmm: agents never set `gui: window` on a test VM (`vnc` at most).
