---
type: item
id: anfs-1v8a2
title: "Job sandboxes: one mise.toml at the jobs' root isolates a job that opted in"
kind: plan
state: done
unit_id: 65cb1y2n5d
name: gamma
created_at: "2026-12-27T11:11:05+08:00"
closed_at: "2026-12-27T11:49:46+08:00"
generated: {by: claude-code, at: "2026-12-27T11:10:58+08:00"}
---

# Job sandboxes: one mise.toml at the jobs' root isolates a job that opted in

**Needs the person:** 

The person (2026-12-27), on the workflow spike: rather than a script to source or a `mise.toml`
in each job, one `mise.toml` at the jobs' root, which every job inherits, sets the environment from
the job the shell is in, so `cd` into a job isolates the person's tools from the real ones.

## Verified (the coordinator, mise 2026.12.15, in a scratch tree)

- mise reads every `mise.toml` from the current directory up and merges them, so one at
  `~/.local/share/anfs/jobs/` applies in a job and any depth below it, and a repo's own
  `mise.toml` in a worktree (the kernel's) merges with it rather than replacing it.
- The job is derived in the template, not by a script: `{{cwd}}` less `{{config_root}}`, its
  first segment; `exec()` tests whether the job has opted in. `_.source` scripts did not see the
  shell's directory and exported nothing, so templates it is.

## The design proposed

- **Opt-in per job**: a job is sandboxed only when it has a sandbox (`agm job new --sandbox`, a
  `sandbox/` in its scratch); every other job, and every agent working in one, sees the real
  environment. Its XDG homes (and `ANFS_*`) point into the sandbox, and the worktrees' tool
  directories go first on PATH (mise's `_.path`); HOME is never changed.
- **Two roots**: the worktrees are `~/.local/share/anfs/jobs/<job>`, the scratch
  `~/.cache/anfs/jobs/<job>/scratch` (the paths register), so the same file sits at both roots,
  their places taken from the register (`anfs path show`), which machine.yml's `paths:` may move.
- **Declared, not by hand**: agm's package ships the file (it owns jobs), so it is shown in the
  plan and removed with agm; `mise trust` of it is part of the install.
- To check in the build: what agm's guard and the session hooks do when a shell in a sandboxed
  job runs them; the prompt's marker; a sandboxed job's `agm job env` variables included.

Asked (answered below):

1. agm ships one `mise.toml` at the jobs' root and the scratch root, which sandboxes a job that
   opted in (`agm job new --sandbox`): its XDG and ANFS homes in the sandbox, its worktrees' tools
   first on PATH, HOME unchanged; other jobs untouched. The workflow spike moves onto it once it
   lands. Rec: yes.

**Decided:** (the person, 2026-12-27) Q1 no: no `mise.toml` at any root and none made with a job,
so no agent meets an unexpected environment. Instead the person turns a sandbox on in a job by a
command, run from inside it, which writes the job's `mise.toml`; and off again, which removes it,
named by the CLI's grammar (standard verbs, never enable/disable).

Asked (answered below):

2. `agm job sandbox create|show|remove [job]`, the job the current directory's when not given:
   create makes the sandbox in the job's scratch and writes a `mise.toml` in the job's directory
   and its scratch (the XDG and ANFS homes in the sandbox, the worktrees' tools first on PATH, a
   visible marker, HOME unchanged), then trusts them; show says whether it is on and where it
   points; remove deletes the two files and leaves the sandbox's data to `agm job remove` (or
   `--purge`). Rec: yes.

**Decided:** (the person, 2026-12-27) Q2 replaced: better still, entering the job turns the
sandbox on and leaving turns it off, with no command each time; when an agent is working in the
job, it says so and does not turn it on.

The coordinator's refinement: not a file written on entering and removed on leaving (two shells
in one job, or a shell that dies before it leaves, would leave the file for agents to meet), but
the environment itself, in the person's shell alone: an interactive zsh's directory hook (anfs's
shell package) exports the sandbox's variables on entering and restores the old ones on leaving.
Nothing is written, nothing goes stale, other shells and agents never see it. mise stays for the
tools it pins.

Asked (answered below):

3. The sandbox follows the person's shell: entering a job that has a sandbox (made once by
   `agm job sandbox create`, removed with the job or by `agm job sandbox remove`) exports its
   XDG and ANFS homes and puts its worktrees' tools first on PATH, in that interactive shell only;
   leaving restores them; a session of agm's working in the job (its session records) makes it
   say so and stay off; a prompt marker shows when it is on; no file is written. Rec: yes.

**Decided:** (the person, 2026-12-27) Q3 yes, the sandbox following the person's shell, and
simpler: no `agm job sandbox create` step. The person enters a job only to try its commands
(reading diffs is the agents'), so every job is sandboxed when the person's interactive shell
enters it, the sandbox made on the first entry, unless an agent is working there.

## Other organisations' jobs: cnfs (the person's question, 2026-12-27)

The person: in cnfs a job spans partitia, appwork and the rest, and may need a container (authentik)
seeded with test data and variables of its own (a service's endpoint); does the sandbox serve that?
What holds today and what does not:
- **Repos**: yes. Jobs are the host's, for any space's repos (`agm job new <job> cnfs/partitia
  cnfs/appwork ...`), and the sandbox covers them.
- **Tools**: anfs's shell tools, yes (the worktrees' `packages/*/home/.local/bin` first on PATH).
  A gem's code, no: gem-local links `~/.local/share/gems/<gem>` to the main checkouts, so a Ruby
  command in a job runs main's code. partitia's Gemfiles already read `RUBY_LOCAL_GEMS_HOME`, so
  a job's own gems directory, its links to the job's worktrees, fixes it.
- **Containers**: no. pcm's containers are the host's (podman), fixed names and ports, so a job's
  authentik collides with the live one. agm's job number already gives pmm its own sockets and
  ports (`PMM_SSH_PORT_BASE`, 2222 + 100n); pcm has nothing alike. A job's instance needs its name
  suffixed by the job's number, its ports offset, its volumes in the sandbox, its seed as the
  container's own hook.
- **Variables of its own** (an endpoint): nothing declares them. agm's `_aj_job_env` hard-codes
  pmm's and the round trips'.

Asked (answered below):

4. A job's environment is contributed, as space.yml's blocks are: each package declares its job
   variables (pcm its containers' names and ports by the job's number, gem-local its gems
   directory, pmm what agm hard-codes today), a space adds its own in agm's block of space.yml
   (cnfs's endpoints), and `agm job env` and the sandbox hook print and set their sum; pcm runs a
   job's own instance of a container in a sandboxed shell. Filed as its own plan after dowel
   lands. Rec: yes.

**Decided:** (the person, 2026-12-27) Q4 yes: a job's environment by contribution, its own plan after dowel.

## Log

### 2026-12-27

- anfs-xdfw1: in a sandbox the host's services and host-wide resources are refused (core's anfs_host_ok; kernel dea77021)
  HOME stays the live one, so service.sh and rpc.sh refuse every write, load, stop, removal and signal, and ppm, pcm, tsm, anfs ui, anfs bus, anfs implode and service restart, pmm's networks and implode and tart's changes refuse their changes there; reads and -n go on. agm's README says it under "Trying a job's commands in its sandbox".
- state: draft → done (claude-code)
- Built and ff-merged into kernel main (e62e5479): agm.sh's directory hook (zsh chpwd, bash PROMPT_COMMAND, interactive only, never with AGM_AGENT) turns a job's sandbox on when the shell enters the job or its scratch and restores every variable on leaving; agm's lifecycle hooks note agents' edits and start in a job (lib/agm/presence.sh, AGM_JOB_AGENT_IDLE), which keep it off; agm job sandbox show (NAME BEFORE AFTER, --json) and remove. sandbox.bats 11/11; job, hooks, guard, headless, agm bats pass; ownership, layering, calls clean. The snippet and agm are links into the kernel clone, so new shells have it from the merge on, without a reinstall.

**Decided:** (the person, 2026-12-27) Q5 keep: the hook stays live as merged (e62e5479), though it
went live with the merge (agm's package is linked) before the go the coordinator had promised.
