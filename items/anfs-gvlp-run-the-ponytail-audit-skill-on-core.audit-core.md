---
type: document
kind: review
created_at: "2026-12-17T15:12:45+08:00"
---

# ponytail-audit: core (c737635)

The report ponytail-audit asks for (its SKILL.md, DietrichGebert/ponytail c018488), written here
instead of in core: the audit was read-only, nothing in core was edited or run. Each finding was
checked again against the code afterwards (the "Checked" line).

**What this repo does:** core is the anfs toolkit: the installer (`install.sh`), `anfs` and its
shared bash libraries, `ppm`, `pcm`, `pmm`, `psm`, `wsm`, and the client side of anfsd (`anfs bus`,
`anfs agents`, `anfs inbox`). Load assumed: one person per machine, a few dispatched agent runs
at once under anfsd, machines that are dev boxes holding unpushed work.

## Must fix

1. **`anfs implode` deletes source clones that hold unpushed commits and uncommitted work**
   (`packages/anfs/home/.local/bin/anfs`, `cmd_implode`: the loop over `$ANFS_DATA_HOME`,
   `$ANFS_CONFIG_HOME`, ... that runs `rm -rf`) [new]
   - **What this is:** implode removes the toolkit, then `rm -rf`s `~/.local/share/anfs`, where
     every source clone lives.
   - **Problem:** nothing checks the clones first. The prompt says "implode removes the whole
     toolkit"; `-y` skips even that. core with 3 unpushed commits and a dirty tree, `anfs implode
     -y` (or the lifecycle reinstall loop): the commits are gone, and the job worktrees under
     `~/work` lose their `.git` with them. AGENTS.md's "never drop a commit" covers update and
     reset only.
   - **Fix:** before the delete, `anfs_repo_state` on each clone (as `_gitsrc_unpushed` does);
     refuse when one is dirty or ahead, naming them; a flag to mean it, not implied by `-y`.
   - **If we skip it:** one implode on a dev machine throws away work only that machine had (the
     incident behind anfs-ox8c, with no reflog to recover from).
   - Checked: real. The deletion of the sources is documented (AGENTS.md, implode); the missing
     guard is not.

## Should fix

2. **`anfs work new`'s own lock races where `anfs_lock` does not**
   (`packages/anfs/home/.local/bin/anfs-work`, `_lock_numbers`; `lib/anfs/files.sh`, `anfs_lock`) [new]
   - **What this is:** a mkdir lock so two `anfs work new` never take the same job number (which
     sets `PMM_SSH_PORT_BASE` and `TMPDIR`).
   - **Problem:** holder dead, two waiters both see the dead pid: A removes the lock and takes it,
     B then `rm -rf`s A's live lock and takes it too; both get the same number, ports and TMPDIR.
     `anfs_lock` guards the break with `$lock.break` and re-reads the pid; lease.sh, record.sh and
     report.sh already use it.
   - **Fix:** `_lock_numbers` becomes `anfs_lock "$lock" 100 || anfs_fail 75 ...` (about -15 lines).
   - **If we skip it:** after a crashed `new`, two dispatched jobs started together can share ports
     and temp dirs.
   - Checked: real (the loop's `rm -rf "$lock"` has no guard).

3. **The skills CLI runs unpinned (`skills@latest`), telemetry on**
   (`packages/anfs/home/.local/lib/anfs/skill.sh`, `anfs_skill_cli`; `anfs.env`) [dup anfs-rrmp, its questions 1 and 2]
   - Checked: real, already open in anfs-rrmp.

## Nice to have

4. **A source update or clone can stop at a password prompt**
   (`packages/anfs/home/.local/lib/anfs/repo.sh`: `anfs_repo_clone`'s `git clone`, `anfs_repo_update`'s
   `git fetch`) [new]
   - **Problem:** `anfs_repo_fetch` sets `GIT_TERMINAL_PROMPT=0`; these two do not. A private source
     by an https URL with no credential helper: the automatic update before `ppm install` waits at
     "Username for https://github.com:".
   - **Fix:** `GIT_TERMINAL_PROMPT=0` on both.
   - Checked: real.

**Verdict:** careful code overall (sync, linking, pins, the tunnel token). Fix 1 first.

**Lean:** -15 lines possible (2), no dependencies.

**Not checked:** wsm beyond the shared skill.sh, psm, pmm's libraries, onboard.sh, report.sh,
iso.sh beyond adopt, events.sh, lease.sh, cli.sh, ppm's installer.sh, the tests; anfsd itself (Go,
in anfs-io/runtime). Nothing was run.

## Left out as deliberate (AGENTS.md)

- `implode --all` deletes tool homes that were not there before the first install, even with the
  person's files in them since (the bootstrap record).
- `src update` skips a source with untracked files; `--auto` says so only under debug.
- `anfs inbox`'s refusal under `ANFS_RUN` is a first check; anfsd enforces it.
- `packages/pcm/legacy/` (923 lines, unused) is reference material, per its README.
- Homebrew installed and uninstalled from `HEAD` by `curl | bash`: the documented bootstrap.
