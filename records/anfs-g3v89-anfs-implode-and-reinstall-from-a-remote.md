---
type: item
id: anfs-g3v89
title: "anfs implode and reinstall from a remote agent, without losing the agent doing it"
kind: plan
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [fleet]
name: shrike
created_at: "2026-12-22T19:28:15+08:00"
generated: {by: claude-code, at: "2026-12-22T19:28:06+08:00"}
---

# anfs implode and reinstall from a remote agent, without losing the agent doing it

The person, 2026-12-22: the other hosts get a clean install (anfs-3q9b4), but `anfs implode` removes the harness too (anfs/claude and its links, the shell setup it runs in), so a remote session (Remote Control) cannot implode its own host and carry on. Hosts reached only through their agent: node2 (throwaway), then sg-main (the backplane, an RPi 500, remote in the US).

Options to weigh (not decided):
1. Implode keeps what the running agent needs: `anfs implode --keep-harness` (or a claim the harness holds, so implode leaves it, as ppm leaves what someone still asks for); then a fresh install adopts it.
2. A handover: the agent starts a detached job (tmux or a systemd user unit) that implodes, installs fresh from get.anfs.io / the tap, reinstalls the harness and restarts the session; the agent reconnects in the new install.
3. A bootstrap harness outside anfs (Claude Code from its own installer) used only for the reinstall.
What must survive: the harness's binary and login, its Remote Control registration, the session's working folder, ssh access, the tailnet. Proven with a dry run (`-n`) that lists what implode would take and keeps.

4. (the person, 2026-12-22) Drive it from outside: the tailnet stays up, and an agent on another machine connects over ssh, runs `anfs implode`, installs fresh and verifies, then the host's own session is restarted. The person's lean: likely the easiest.

## Evaluation (Claude, 2026-12-22)

Read only: kernel `distro/bin/anfs` (cmd_implode, _implode_bootstrap), `distro/lib/ppm/implode.sh`, `installer.sh` (remover, _remove_installed_deps), `lib/ppm/file.sh` (protect), `distro/lib/anfs/cli.sh` (anfs_confirm), `install.sh`, `lib/anfs/setup.sh`; the packages anfs/claude, rjayroach/claude, rjayroach/agents, anfs/ssh, rjayroach/ssh, anfs/tsm, rjayroach/tsm, anfs/1password, anfs/tmux, anfs/zsh, the tools' implodes (wsm, psm, pcm, pmm); this Mac's ppm trackers. Hosts: node2 is Debian 13 (Ryzen, rws-lab's site host: pcm telemetry, pmm VMs); sg-main (bp1) is Debian 13 aarch64 on the RPi 500, sudo needs a password there, linger on (anfs-bfq9).

### What `anfs implode` (no `--all`) takes and keeps

Takes, in order: the rpc socket; the other stacks; `wsm implode` (space links and wsm state; space contents kept); `psm implode` (every skill link, npx skills); `pcm implode` (every pcm container with its volumes, `$PCM_DATA_HOME`: the services' data); `pmm implode` (every machine, snapshot, network and build); `anfs remove system`; `ppm implode` (every package's hooks and links, the brew formulas and casks ppm recorded installing, every leftover link into the sources, ppm's dirs); then `~/.local/share/anfs` (all sources), `~/.config/anfs`, `~/.cache/anfs`, and anfs's links in `~/.local/bin`.

Keeps: Homebrew, the anfs formula and its dependencies (yq, jq, mise, bash), system packages (apt), mise's installs (`~/.local/share/mise`: only `--all` deletes the tool homes), `~/.claude/` and `~/.claude.json` (login, credentials, transcripts, Remote Control's account), `~/.ssh` real files (keys, known_hosts), space contents, linger, and everything outside the home.

Per package, what matters to the agent:

| Piece | Package | After implode |
| --- | --- | --- |
| claude binary | anfs/claude (`.config/mise/conf.d/claude.toml`, `claude = "latest"`) | binary stays in `~/.local/share/mise/installs/claude/<ver>/`; the conf.d link goes, so a new shell no longer finds `claude` through mise. A running session is unaffected |
| hooks, status line | anfs/claude post_remove | taken out of `~/.claude/settings.json` (file deleted only if empty); the running session reloads it and carries on without them |
| CLAUDE.md, settings.local.json, AGENTS.md | rjayroach/claude, rjayroach/agents | links removed (their targets are deleted with the sources anyway) |
| login, Remote Control registration | none (Claude Code's own) | untouched |
| shell setup | anfs/anfs, anfs/zsh, anfs/cli (`~/.zshenv`, `~/.config/zsh`, `~/.config/sh`) | links removed; zsh itself is the distro's (`system: linux: [zsh]`), so the login shell still works, bare |
| tmux | anfs/tmux (`brew: [tmux, entr]`) | brew uninstalls what ppm recorded installing; a running tmux server survives, a new `tmux attach` does not until reinstalled |
| inbound ssh | rjayroach/ssh links `.ssh/authorized_keys` on macOS only (`platforms: [macos]`) | Debian: a real file, kept, unless a host still has the old link (before rjayroach 710b294): implode's link sweep deletes any link into the sources. This Mac: it is a link today, so implode would lock key logins out |
| outbound ssh | anfs/ssh | `Include config.d/*.conf` taken back, config.d links gone; default keys still work (GitHub over ssh still works) |
| tailnet | anfs/tsm, rjayroach/tsm | Debian: tailscaled (vendor apt repo), its systemd unit and `/var/lib/tailscale` stay; post_remove only says so; still logged in. This Mac: the tracker records `cask: tailscale-app`, so implode uninstalls the Tailscale app |
| 1Password | anfs/1password | Linux: op from mise stays on disk; Mac: the casks `1password` and `1password-cli` are uninstalled |
| bus, anfsd | anfs/nats, anfs/anfs | user services stopped and removed: sg-main's bus is down until the reinstall |

So on Debian, implode keeps what option 4 relies on (tailscaled logged in, sshd, authorized_keys as a file) and the session's process; it does not keep the session's cwd if that is under `~/.local/share/anfs` (deleted), nor a way to start `claude` from a fresh shell. On macOS it removes Tailscale, 1Password and authorized_keys: no host should be imploded like that from afar, and the Mac is not on this path.

The installer: a fresh run is `install.sh` (get.anfs.io) → prereqs (present: no sudo), Homebrew (present), `brew install anfs-io/tap/anfs`, then `anfs setup` (GitHub host keys, clone anfs/kernel at the formula's release over https, base packages, `--repo`, the other sources, the system stack: anfs, ppm, psm, wsm, dsm, node). Two findings: `install_anfs` returns early when the formula is installed, so a weeks-old formula is not upgraded and setup clones core at that old release: `brew update && brew upgrade anfs-io/tap/anfs` must come first. And the system stack has no harness, shell, ssh, tsm or tmux: the host's packages have to be named again (`install.sh ... <package...>`), so the list is taken before the implode. Network: GitHub and the tap, Homebrew's bottles, mise's downloads (Claude Code). Credentials: GitHub access for private sources (the host's ssh key, or `--sources` from local checkouts); 1Password only through rjayroach/tsm's dependency (fnox resolves TS_AUTHKEY, needed only if the node is not joined: it is, so tsm join just reconciles with `tailscale set`, which on sg-main needs sudo or the operator, and fails soft). No person needed if nothing asks for sudo.

The dry run: `anfs implode` has no `-n`, but every implode prints its plan and then asks through `anfs_confirm`, which with no terminal on stdin exits 77 before anything is touched. `ssh host 'anfs implode </dev/null'` (no `-t`) is therefore a safe preview of the top level, and `wsm|psm|pcm|pmm|ppm implode </dev/null` of each tool. It does not list the casks and formulas ppm will uninstall, the links the sweep removes, or what is kept: those are read from the trackers and `find` (the steps below), until a real `-n` exists.

### The options

1. `--keep-harness` (a claim implode leaves). Survives: what the claim names. Breaks: the claim cannot keep links, because implode deletes the sources they point to; what survives already (the binary in mise, the login) needs no claim, and what is lost (links) would have to become copies, which `ppm file protect` already does per file. Failure modes: a half-imploded host that the fresh install must adopt (trackers gone, files present: `ppm install -f` territory). Effort: medium to large (a keep set through ppm, anfs and every tool's implode, adoption on install, tests), for little the others need. Practice: package holds (`apt-mark hold`) keep a package through upgrades, not through a wipe of the manager itself. Not recommended.
2. Handover (a detached job on the host). Survives: everything, if the job finishes; the session itself is the risk. Breaks: the session's shell setup and tools mid-flight. Failure modes: install fails or the network drops: nobody is watching, the job's restart of the session never happens, and on sg-main the host is then reachable only over ssh, if at all. Effort: small (a `systemd-run --user` unit, linger is on). Practice: `ansible-pull`, cloud-init: the host converges itself; fine for fleets with a console, unsafe alone with none.
3. A bootstrap harness outside anfs. Survives: a way to start an agent on the host whatever anfs's state. In effect it exists: the mise install of Claude Code survives implode, at an absolute path; Claude Code's own installer (`~/.local/bin/claude`) would make it independent of mise too. Breaks: nothing; it is only a rescue path. Failure modes: two harnesses that update apart; a login shared through `~/.claude`. Effort: trivial. Practice: a rescue image, out-of-band management (IPMI, a serial console): sg-main has none, so this is the nearest.
4. Drive it from outside over ssh (the person's lean). Survives: on Debian, everything the driver needs (tailscaled, sshd, authorized_keys as a file); the host's session can be left running or stopped. Breaks: nothing the driver needs, if authorized_keys is a file and the session's cwd is outside the sources. Failure modes: the ssh connection drops mid-install and SIGHUP kills the run (the host is left imploded, half-installed); the driving Mac's session ends; authorized_keys was a link; tailscale logged out by someone else (implode does not). Effort: small; nothing to build for node2. Practice: push, as Ansible over ssh: the right default for a few hosts driven by one operator, with the known weakness that a push which reconfigures the transport it runs on must not depend on the connection staying up (the reason Ansible has `async`/`poll`).

### The recommendation

4 as the driver, with 2's detachment for the run and 3's rescue path as the safety net: the Mac's agent connects over ssh, checks and previews, then starts implode and install on the host as a transient systemd user unit (logs to a file, survives a dropped connection), polls it, verifies, and only then starts the host's own session again. Before sg-main, a dead-man timer on the host restarts a Remote Control session from the mise binary's absolute path if none is running, and a backup tarball makes a rollback a restore rather than a reinstall. Option 1 is dropped: the keep it asks for is either already kept or a `ppm file protect`.

### node2's trial (from the Mac, over ssh)

1. Preconditions (anfs-3q9b4): every repo under `~/.local/share/anfs/sources` and `~/spaces` on node2 clean and pushed; what lives outside them listed. node2 is the throwaway: its pcm services (telemetry data) and pmm machines (rws-lab VMs) are gone after implode; say whether that is fine (below).
2. Read-only facts: `ls -l ~/.ssh/authorized_keys` (a file, not a link); `tailscale status --json | jq .BackendState` (Running); `systemctl is-active tailscaled`; `loginctl show-user $USER -p Linger`; `command -v claude; ls ~/.local/share/mise/installs/claude`; `claude auth status` (anfs-umsto); the host session's cwd (`pwdx`/`/proc/<pid>/cwd`) is not under `~/.local/share/anfs`; `ppm list --json > ~/anfs-before/packages.json`; `anfs source list`, `wsm list`, `pcm list`, `pmm list` into the same folder; `anfs --version; brew outdated anfs-io/tap/anfs`.
3. The preview: `ssh node2 'anfs implode </dev/null'` and `ssh node2 '<tool> implode </dev/null'` for wsm, psm, pcm, pmm, ppm (each exits 77 at its confirm); plus `grep -A4 installed_deps ~/.local/state/ppm/installed/*/*.yml` (the formulas and casks that go) and `find ~ \( -name .git -o -name node_modules -o -path ~/.local/share/anfs \) -prune -o -type l -lname '*anfs/sources/*' -print` (the links that go). Check none of it is in the "must survive" list.
4. If authorized_keys is a link: `ppm file protect ~/.ssh/authorized_keys` first (turns it into a plain file ppm never touches).
5. A backup (cheap insurance, and the rehearsal of sg-main's rollback): `tar -C ~ -czf ~/anfs-before/home.tgz .local/share/anfs .local/state .config .ssh .claude .claude.json .zshenv` (add `$PCM_DATA_HOME` if its data is wanted); copy it to the Mac.
6. Upgrade the formula: `brew update && brew upgrade anfs-io/tap/anfs`.
7. Run detached: `systemd-run --user --unit anfs-reinstall --collect bash -lc 'anfs implode -y && curl -fsSL https://get.anfs.io | bash -s -- --repo <rjayroach repo> <packages from step 2> </dev/null' ` with output to `~/anfs-before/reinstall.log` (`--property=StandardOutput=append:...`). The Mac's agent polls `systemctl --user status anfs-reinstall` and the log; a dropped ssh does not stop it.
8. Verify (anfs-d95zx's list): `anfs check`, sources and organisations, `ppm list` against step 2, `wsm list` and spaces reinstalled, `anfs bus status` (anfsd, nats, linger ok), telemetry config, `tsm status`, `command -v claude` in a fresh login shell, `~/.claude/settings.json` hooks back (`~/.local/lib/wsm.d/claude/settings status`).
9. Restart the host's session: `systemd-run --user --unit claude-rc --working-directory ~/spaces/<space> <mise claude path> remote-control` (or in tmux), and confirm from the phone that it shows up.
10. Write back here and in anfs-d95zx what broke; turn the ad hoc pieces (the preview, the detached run) into commands before sg-main if they were awkward.

### sg-main: the same, plus a rollback

- Before: steps 1 to 6, and confirm what sg-main's pcm services hold (the backplane's data): back up `$PCM_DATA_HOME` or snapshot it, since `pcm implode` deletes volumes and data. Tell the other hosts the bus will be down for the run.
- A second way in that does not depend on authorized_keys: Tailscale SSH (`tailscale set --ssh`, with an ACL rule for the person's devices), which needs sudo there.
- A dead-man timer, set before the run, outside anfs: `systemd-run --user --on-active=90min --unit rc-rescue <mise claude path> remote-control` started in a known folder outside the sources (cancel it once step 9 succeeds). If the reinstall leaves no session, Remote Control comes back by itself from the binary implode kept.
- Rollback, in order of reach: (a) the run failed half-way but ssh works: read the log, re-run the install (setup is safe to rerun); (b) the install cannot complete (network, a broken release): `anfs implode -y` what was installed, untar `home.tgz` (its links are relative to the home, so the old layout comes back as it was), `brew` the old formula back if it was upgraded (`brew install` from the tap at the old tag), restart the session; (c) ssh lost but the tailnet up: Tailscale SSH; (d) all lost: the dead-man timer's Remote Control session; (e) nothing answers: someone in the US power-cycles the Pi (the session restarts only if a unit does at boot, so the rescue unit should be a timer that also fires on boot, `OnBootSec`).

### Recommendations

1. Adopt option 4 driven from the Mac, the run itself detached on the host (systemd-run --user), verified remotely; drop option 1.
2. Add `anfs implode -n`: the plan as now, plus the formulas and casks ppm will uninstall, the links the sweep will delete, and a "kept" section (mise installs, `~/.claude`, `~/.ssh` files, tailscaled, space contents). Until then, the preview in step 3.
3. Make `install.sh` upgrade an installed anfs formula (or say it is behind and stop), so a reinstall never sets up an old release.
4. Have implode warn when `~/.ssh/authorized_keys` is a link, when the caller's cwd is under the sources, and on macOS when it will uninstall tailscale-app or 1password.
5. Record the host's packages so a reinstall can name them: the package list from before the implode, as the install's argument (or an answers file, `anfs onboard --answers`).
6. node2 first with the 10 steps above; sg-main only after node2's write-back, with the dead-man timer and the backup in place.

**Needs the person:** (a) node2: losing its pcm telemetry data and its pmm machines (the rws-lab VMs) in the implode is acceptable, or they are backed up first; (b) sg-main: the sudo password, once, to enable Tailscale SSH there as the second way in; (c) the go for sg-main after node2's result; and someone in the US who could power-cycle the Pi if it all goes wrong.

**Decided:** (the person, 2026-12-22) build it: `anfs implode --host <host>` (option 4, driven over
ssh on the tailnet, with the evaluation's additions), and a package's `package.yml` meta can
declare it is kept by implode. Claude: keep applies to every implode, local and remote (the Mac's
own implode would take Tailscale and 1Password too); kept means its software stays and its
linked files become real copies before the sources go (authorized_keys, the tailnet config), the
fresh install's links taking them back. Keep can only make implode do less.

## Progress (Claude, 2026-12-22)

Built on branches, not merged, not pushed: anfs/kernel `implode` (`~/work/implode-kernel`), anfs/extensions `implode` (`~/work/implode-extensions`), rjayroach/anfs `implode` (`~/work/implode-rjayroach`, package.yml only).

- Keep: `meta: {implode: keep}` (`lib/ppm/keep.sh`). Any layer of a name keeps every layer. ppm implode (and the removes anfs implode runs, marked `PPM_IMPLODE`) leave the package's software and hooks; its links become real copies before anything is removed; its tracker moves to `~/.local/state/ppm/kept/<org>/<pkg>.yml` with each copy's cksum (`kept: {at, copies}`); `ppm list` says `kept`. A later install replaces unchanged copies with its links (no `-f`), a changed one is in the way, and the record's `installed_deps` go back into the tracker. Works under a package root too (the home's `home:` links become copies). Dependencies are not kept unless they say so.
- Marked keep: anfs/tsm (kernel); anfs/ssh, anfs/1password, anfs/claude (with `verify: claude --version`), anfs/tmux (extensions); rjayroach/agents. By name, that covers rjayroach/tsm, rjayroach/ssh, rws/ssh, rjayroach/claude.
- `meta: {verify: <command>}`, a new contract: `anfs implode --host` runs it in a fresh login shell after the reinstall, so the harness's binary is checked without core naming one.
- `-n` on anfs, ppm, pcm and pmm implode. anfs implode prints its plan and then each tool's `implode -n`, before anything is asked; with no terminal it exits 77 after that.
- pcm and pmm keep their data unless `--delete-data` (anfs implode passes it through). pcm: containers, pods and networks go; volumes, snapshots, `~/.local/share/pcm`, its state and config, and the podman machine on macOS stay; the cache goes. pmm: running machines are stopped (pre_remove refuses to remove anfs/pmm while they run); machines, disks, snapshots, builds, networks, state and config stay; the cache goes. A pcm or pmm older than `implode -n` stops anfs implode before anything changes, unless `--delete-data` is given.
- `anfs implode --host <host> [-n] [-y] [--delete-data] [--repo URL]` (`lib/anfs/implode-host.sh`), with settings `ANFS_IMPLODE_*` in anfs.env. Preflight: ssh in BatchMode; never this machine (its names, then a token written under this home and looked for under the home there); Linux, systemd-run, linger on (macOS refused, saying why); the host's anfs knows `implode -n` (an older one is refused, with the upgrade to run); the host's plan printed; authorized_keys a file, or a link that a kept package copies (anything else refused); free space; what to install again (the packages asked for by hand, the stacks, the spaces, the priority-1 repo's URL, machine.yml); a backup tarball of `.config .local/state .ssh` (`ANFS_IMPLODE_BACKUP`) fetched to `~/.local/state/anfs/implode/<host>/<stamp>/`. Run: one confirm, then `systemd-run --user --unit anfs-implode-<stamp>` of a script in `~/anfs-implode/<stamp>/` on the host: `anfs implode -y`, `brew update && brew upgrade anfs-io/tap/anfs`, machine.yml put back, the installer with `--repo` and the packages, the stacks, the spaces; the status and log are in that folder. The driver polls the status through dropped connections. Verification checklist: ssh (a fresh connection), sources, organisations, packages, spaces, anfsd and the bus, tailscale Running, each `meta.verify`. Then the log is fetched and the report printed (exit 1 when the run or a check failed).
- Tests (bats, temp HOME with XDG inside, `</dev/null`, timeout, PCM_* unset, ANFS_TEST_UNSET=CLAUDE): `packages/ppm/tests/keep.bats` (6), `packages/anfs/tests/implode-host.bats` (10: ssh, systemd-run, brew, curl and the installer stubbed, nothing real), `packages/pcm/tests/implode.bats` (4) and pmm's implode tests (3, updated), `system.bats` (4 new, 2 updated). pcm's and pmm's suites stay off by default; their implode tests were run by hand with `ANFS_TESTS_PMM_PCM=1`.
- Docs: core README "Removing It All", docs/architecture/overview.md, AGENTS.md (the package standard's meta, What This Is), packages/ppm/README.md "Kept by Implode", skills/anfs-tool (implode's plan and data), skills/pcm-containers.

Open:
1. pmm implode now stops running machines without deleting them, and nothing starts them again after a reinstall. Should `--host` restart the machines that were running (`pmm up`), or leave that to the person?
2. A kept package's hooks do not run, so anything they wire to anfs (a harness's hooks into `~/.local/lib/...`) points at nothing until the reinstall puts it back. The session keeps running; its hooks stay broken in between.
3. The host's own agent session is not restarted. That is harness-specific; the trial does it by hand (step 8).
4. The name `meta.verify` for the post-install check: fine, or fold it under `implode:`?

### node2's real trial (for the person to run with Claude)

1. Release: merge the three `implode` branches and cut a release, so the tap's formula and anfs/kernel carry keep, `implode -n` and `--delete-data`. `--host` refuses a host whose anfs is older.
2. Bring node2 up to it first: `ssh node2 'brew update && brew upgrade anfs-io/tap/anfs && ppm upgrade'`, then `ssh node2 anfs --version`.
3. On node2: every repo under `~/.local/share/anfs/sources` and `~/spaces` clean and pushed (`ssh node2 anfs source list`: clean, ahead 0); list what lives outside them.
4. The dry run from the Mac: `anfs implode --host node2 -n`. Read it: the kept packages (tsm, ssh, 1password, claude, agents, tmux), the copies (authorized_keys if it is still a link), pcm's and pmm's data kept, the reinstall line (repo, packages, stacks). Nothing is changed and no backup is taken.
5. If the harness keeps anything under the home that should be in the backup: `anfs config set 'ANFS_IMPLODE_BACKUP=.config .local/state .ssh .claude .claude.json'` on the Mac.
6. The run: `anfs implode --host node2` (preflight, backup fetched, one question), or `-y`. Leave out `--delete-data`: node2's pcm telemetry and the rws-lab machines are kept, but the machines are stopped.
7. While it runs: `ssh node2 systemctl --user status 'anfs-implode-*'` and `ssh node2 tail -f ~/anfs-implode/<stamp>/run.log`. If the Mac's session or ssh drops, the run goes on; run step 7's commands again once you are back in.
8. After the checklist: start node2's own session again from the kept binary, in a folder outside the sources (`ssh node2 'cd ~/spaces/<space> && systemd-run --user --unit claude-rc claude remote-control'`), and confirm it shows up on the phone. Start the rws-lab machines again if wanted (`ssh node2 pmm up <machine>`).
9. If the install failed: read `~/.local/state/anfs/implode/node2/<stamp>/run.log`. The install is safe to run again there (`ssh node2 'curl -fsSL https://get.anfs.io | bash'`). The backup gives back the files of before (`scp backup.tgz node2: && ssh node2 'tar -C ~ -xzf ~/backup.tgz <paths>'`). It is not a return to the old install, because the sources are not in it. For that, add `.local/share/anfs` to `ANFS_IMPLODE_BACKUP` before step 6.
10. Write what broke here and in anfs-d95zx, before sg-main (anfs-z16l3). sg-main still needs its own additions: Tailscale SSH, the dead-man timer, and its pcm data backed up.

**Decided:** (the person, 2026-12-22) the trial is in two phases, before node2, sg-main or this Mac:
1. Local, on a pmm Debian VM, no Tailscale: install anfs, seed it with mess (uncommitted and
   unpushed work, stashes, a source clone with local edits, stray XDG folders no package owns,
   large random files), and an agent inside the VM runs the cleanup commands: the unsaved-work
   scan warns and implode refuses without `--force`; the XDG leftovers are found and reported;
   the kept packages survive; the reinstall comes back.
2. Remote: the same VM on the tailnet, `anfs implode --host` from this Mac: it tests only
   Tailscale, ssh and the detached job.
Focus first: executing the implode, keeping the running packages, scanning the garbage, warning
about anything unpushed. Whether VMs and containers survive comes later. The claude package is
not kept (the run is driven from elsewhere). After the remote teardown is proven, this Mac is
imploded and reinstalled with the same tool. Also in the VM: anfs-mszto's Open 5 (a container
reaching anfsd's receiver at host.containers.internal on Debian).

## Phase 1 (Claude, 2026-12-22)

On the same branches, rebased onto main (kernel a73ba94): kernel `implode` (7bfa0be..9e6cf79), extensions `implode` (4df5a16). Not merged, not pushed.

- Scans, first in `anfs implode`, `-n` and `--host`'s preflight (`lib/anfs/implode-scan.sh`), one report: unsaved work, then leftovers, then what implode removes. Unsaved work: every source clone, every repository under the spaces (links followed) and every worktree of them: uncommitted, untracked, unpushed (at the main checkout: HEAD and every local branch; at a worktree: its HEAD) and stashes. Any of it stops implode unless `--force`, which first tars each such repository (working tree and `.git`) into `~/anfs-implode/unsaved-<stamp>/`, with an `index.tsv`. Leftovers: the entries directly under `~/.config`, `~/.local/share`, `~/.local/state` and `~/.cache` that no package or tool owns, with sizes, the largest first. Owned means: a tool's dirs, the installer's tool homes, the trackers' files and links, a package's own folders by its name, and the shared places (PPM_HOME_PLACES). They are only reported. `--host` refuses on the host's unsaved work unless `--force`, which it passes on.
- Open 4: `verify` stays top-level under `meta`. The sources (`.local/share/anfs`) are now in the default `ANFS_IMPLODE_BACKUP`, so step 9's way back is the default. Open 1 (VMs and containers) is left for later.
- anfs/claude is no longer kept; its `verify: claude --version` stays.
- Fixed from the VM: (a) ppm implode's plan stopped after its formulas under errexit and pipefail, so `ppm implode -n` exited 1 with half a plan. (b) The package root `~/.local/share/anfs/extensions` sits inside `~/.local/share/anfs`, so the kept packages' copies were deleted with the sources. anfs implode now leaves the root when a kept record exists. (c) A tool older than `-n` (wsm, psm) printed its usage error before its plan.
- The test bed: `~/scratch/implode-bed/bed all|phase1|mszto5|destroy`. It makes a pmm machine `implode-bed/deb` (anfs/debian-13, 4 CPUs, 6G). The local tap is a `git archive` of the kernel's implode branch; the sources are fresh clones of the implode branches at `/src` (installer `--tap /tap --sources /src ssh tmux podman`). No Tailscale. `seed.sh` writes what it seeds to `seed.expected`, and `phase1.sh` checks the scan against it. The image stays cached.
- Seeded and found, every line: `~/spaces/mess/app` (1 uncommitted, 1 untracked, 1 stash); `~/spaces/mess/lib` (2 unpushed, main and a local branch); the worktree `~/work/lib-wt` (1 uncommitted); the source clone `sources/mess/anfs` (1 uncommitted). The clean repo was not listed. The leftovers `.cache/big-cache` (100M random), `.local/share/old-app` (50M random), `.local/state/junk` and `.config/stray-tool` were found, with no false positives after fix (b)'s run.
- The run, in the VM: `anfs implode -n` exit 0; `anfs implode -y` refused (exit 1, nothing changed); `anfs implode -y --force` ran. The sources were gone, the space contents and leftovers stayed, and the four repositories were in the backup (the app's stash and the lib's unpushed branch restored from their tarballs). The kept anfs/ssh stayed as real copies with its record. The reinstall (the same installer) took the copy back as a link and adopted the record.
- `anfs tool check anfs/anfs anfs/ppm anfs/psm anfs/wsm anfs/dsm` after the reinstall: anfs and ppm pass. Ten fails, none in implode's code: anfs-hook and anfs-work help widths, the anfs-work settings file, iso's libraries, and dsm's description, columns, stack-blind and help sizes.
- Found, not fixed: anfs/tmux fails to install on the package root layout, fresh or again (anfs-51cm0). So its keep was only seen as a plan (its copies listed), not proven.
- anfs-mszto Open 5, in the VM (podman 5.4.2, rootless, its default network): with anfs/podman's `50-anfs.conf`, a container resolves host.containers.internal to 169.254.1.3 and reaches a listener on the VM's 127.0.0.1:4319. Without it, the name is 169.254.1.2 and the connection is refused.

## Landed (Claude, 2026-12-24)

The three `implode` branches are rebased on today's main and fast-forwarded into it (the person's go): kernel at ce7c939 (5 branch commits, then ac0d446 and 8b8fa7a for today's main, ce7c939 for the layering ratchet), extensions at 99c0769, rjayroach/anfs at 8d9573e. Their worktrees and branches are removed. Nothing is pushed.

- Conflicts kept both intents: main's `stm` for the stacks (`stm remove system`, `stm install`, `stm list --json` in `--host`'s lists and run), the register's tool order for implode's plan and run, main's kept homes (the spaces' and work homes inside `~/.local/share/anfs`, anfs-46eb9) beside the branch's package root (both are now one list of what the delete leaves), linger, `anfs/anfs` renamed `anfs/core` (the tests moved to `packages/core/tests/`).
- Ported: `--host` upgrades the anfs formulas the host has (`brew list --full-name` under `anfs-io/tap`: anfs-core and its doors), else installs the agents door; the unsaved-work scan reads the spaces' home from `anfs_spaces_home` and the old `~/spaces` too.
- rjayroach/agents is agents-conf's stub since anfs-mku3m, so the keep moved to `agents-conf`. Kept on main: anfs/tsm, anfs/ssh, anfs/1password, anfs/tmux, rjayroach/agents-conf. anfs/claude is not kept (4df5a16); its `verify` stays.
- Tests run (named bats, temp HOME): `ppm/tests/keep.bats` 7/7, `core/tests/implode-host.bats` 11/11, `pcm/tests/implode.bats` 4/4 and pmm's implode tests 3/3 (`ANFS_TESTS_PMM_PCM=1`, stubbed), `ppm/tests/list.bats` 19/19, `core/tests/system.bats` 21/22. Its one failure, "anfs setup: the last step is stm install system", fails on main as it was too (`_setup_toolkit` no longer runs `stm install system` there): not this work's. `tests/layering.bats` 8 fails on main for stale `.layering-allow` lines; the implode files no longer add hits to it.

## Backed out (Claude, 2026-12-24)

The person had not meant these branches to be merged yet ("I'm not sure we need that feature"):
backed out of main (not pushed) and kept on the local branches `implode` in kernel (with
anfs-ignk0's sweep.sh on top), extensions and rjayroach/anfs, rebased on today's main. Whether
the feature is wanted is the person's.

**Decided:** (the person, 2026-12-25) the implode work on the `implode` branches is merged, rebased onto main, minus `anfs implode --host` (dropped: a tool works on the machine it runs on; a fleet runs it over ssh, as Ansible would, so no remote form). Kept: the keep list (meta.implode, so a session over ssh keeps its way in), `-n`, the unsaved-work scan first, pcm's and pmm's data kept unless asked. `implode` is a standard action: each tool implements its own, `anfs implode` composes them. The merge waits for the REST grammar's standard switches for actions, so implode lands in them once. sweep.sh is decided separately (anfs-ignk0).
