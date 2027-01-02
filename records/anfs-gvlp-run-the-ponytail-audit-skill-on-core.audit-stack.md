---
type: document
kind: review
created_at: "2026-12-17T15:12:45+08:00"
---

# ponytail-audit: stack (6f34edd)

The report ponytail-audit asks for, written here instead of in stack: the audit was read-only,
nothing in stack was edited or run. Each finding was checked again against the code afterwards.

**What this repo does:** stack is the layer of packages above core: shells, editor, git and ssh,
the agent harnesses (claude, pi, opencode) with chorus's guard, secrets tools (fnox, vsm,
1password, bitwarden), cim, utilities. Each is a ppm package with optional `install.sh` hooks.
Load assumed: one person, a few machines, several agent sessions at once.

## Must fix

1. **The ssh `Include config.d/*.conf` line is appended, so it can stop applying to most hosts**
   (`packages/ssh/install.sh`, via core's `add_to_file`, which appends; `packages/ssh/tests/include.bats`) [new]
   - **What this is:** stack/ssh adds the Include to `~/.ssh/config`; it is how cim's `05-cim.conf`,
     pmm's `05-pmm.conf` and 1password's `99-op.conf` get read.
   - **Problem:** a config ending in `Host a` / `User me` puts the Include inside that block: ssh
     reads config.d only for host `a`, and cim's hosts and 1Password's `IdentityAgent` silently do
     nothing. Even without a trailing block, ssh keeps the first value it reads, so the person's
     earlier `Host *` lines beat config.d (`05-cim.conf` itself expects to come first). The bats test
     asserts the broken case: `Host a` first, the line last.
   - **Fix:** prepend the line when it is missing; the test asserts it is first. Removal already
     takes it wherever it is.
   - **If we skip it:** an existing ssh config ending in a Host block makes cim's, pmm's and
     1Password's ssh config do nothing, with no error.
   - Checked: real. anfs-dlnu and anfs-51ww (decision 14) cover removing and accepting the line,
     not where it goes.

2. **stack/nfs overwrites `/etc/exports`, prompts for sudo mid-install, and undoes nothing**
   (`packages/nfs/install.sh`) [new]
   - **Problem:** `sudo cp exports.local /etc/exports` with no backup of the host's exports; bare
     `sudo` (core AGENTS.md: `_system_sudo`, then `sudo -n`), so an unattended install blocks; no
     remove hook, so `/etc/exports`, `/etc/auto_nfs`, the `auto_master` line and the enabled service
     outlive `ppm remove`. Its messages name `exports.local.example` and `mounts.local.example`; the
     package ships `exports.example` and `mounts.example`.
   - **Fix:** `_system_sudo` + `sudo -n`; keep the original `/etc/exports` before the first
     overwrite; `remove_linux`/`remove_macos`; the two file names.
   - Checked: real (in no stack, so only a direct `ppm install stack/nfs` reaches it).

## Should fix

3. **gh's token, two ways: git onboarding and `git account` ignore the per-command name**
   (`packages/git/install.sh` `_git_gh_env`, `packages/git/home/.local/bin/git-account` `_gh_env`,
   against `packages/fnox/home/.config/sh/20-tools/fnox.sh`'s wrapper) [new; `_gh_env` from anfs-1ha4]
   - **Problem:** the shell's `gh` gets `GH__GH_TOKEN` when declared (the prefixed name wins); the
     two helpers ask fnox for `GH_TOKEN` only. A token declared for gh only (`--for gh`): `gh` works,
     onboarding's github step and `git account` say "not signed in". The two helpers are copies.
   - **Fix:** resolve through the wrapper's rule, one copy (a git ppm.d extension).
   - Checked: real (the helpers are identical bodies; the wrapper's prefix rule is as described).

## Nice to have

4. **stack/bash's post_remove restores `.pre-ppm`, not the newest `.pre-ppm.N`** (`packages/bash/install.sh`)
   - A person's own rc moved aside on a reinstall goes to `.pre-ppm.1`; remove brings back the
     distro's. Restore the newest, or correct the comment ("the most recent backup").
5. **`_omz_checkout` and `_omb_checkout` are the same ~25 lines** (`packages/oh-my-zsh/install.sh`,
   `packages/oh-my-bash/install.sh`): one in a stack ppm.d extension.
6. **tmux's tpm is cloned at upstream HEAD, unquoted paths** (`packages/tmux/install.sh`): a `pins`
   file as oh-my-zsh has; quote the variables.

Three smaller ones were left out for want of a concrete case (ovm's 60 s stale-lock break, the
bitwarden macOS boot id from `kern.boottime`, gam's `$force`).

**Verdict:** healthy; the secrets, guard and settings code is careful and tested. Fix 1 first, then 2.

**Lean:** about -35 lines, no dependencies.

**Not checked:** chorus's `format.sh` lint in depth, `migrate.sh`, the chorus ui (Ruby), cim beyond
key.sh and tofu.sh, obsidian/ovm beyond its lock, herdr, solana, pikvm, ventoy, rpi-imager, the
TypeScript adapters beyond what they guard; the chorus hook's timing against its 5 s limit. Nothing
was run.

## Left out as deliberate (AGENTS.md, units, items)

- The chorus hook does not check shell commands (`git commit` on main): units/chorus.
- The Pi and OpenCode adapters let an edit through when chorus fails, and say so.
- `ssh` carries `OP_SERVICE_ACCOUNT_TOKEN` only when a per-directory fnox config declares it.
- One `fnox list --sources` per wrapped command call.
- tailscale's Linux vendor installer by `curl | sh`.
- The one accepted edit of `~/.ssh/config` (anfs-51ww decision 14); only its position is finding 1.
- gam's `gam.cfg` and firstmate's `.claude.json` edits (anfs-51ww's table).
