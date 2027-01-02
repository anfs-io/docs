---
type: item
id: anfs-khyn
title: "Test implode and onboarding loops on a VM: install, implode, reinstall, upgrade from old"
kind: task
state: done
unit_id: 1pu9rakntj
created_at: "2026-12-16T17:23:51+08:00"
closed_at: "2026-12-17T14:21:36+08:00"
generated: {by: claude-code, at: "2026-12-16T17:23:51+08:00"}
---

# Test implode and onboarding loops on a VM: install, implode, reinstall, upgrade from old

## Spec

The person, 2026-12-16, soon: prove the lifecycle on a throwaway VM before relying on it on real
hosts. Prompted by bp1's upgrade (anfs-jw4h): an implode there was ruled out (it would remove
Claude Code, which the upgrading agent runs on, and maybe ssh access), and the in-place upgrade
from anfs 0.2.19 hit three snags (pre-psm skill dirs in the way; a stack record naming a renamed
package, anfs-9q1t; install.sh without `--repo` conflicting on a higher layer's anfs.env,
anfs-d7ro's class).

Loops, each on a fresh pmm VM (debian-13 arm64; a macOS guest for the Mac path, anfs-test-macos),
non-interactive end to end, scripted so they rerun:
1. **Onboard**: `curl … | bash` / `install.sh --repo <a user source>` on a bare guest; then the
   source's stacks; everything resolves (`ppm check`, anfs-f1sx, once it exists).
2. **Implode and reinstall**: `ppm implode -y`, then check what is left (files, links, services,
   brew/apt software, ~/.ssh untouched), then onboard again: same result as 1.
3. **Upgrade from old**: install an old core/stack (e.g. tags around 2026-11-29, bp1's), install a
   user source and a stack, then upgrade to main the way bp1 does: pull, `install.sh --repo`,
   `ppm upgrade`; record every snag as an item.
4. **Remote, hands-off**: the same over ssh with the agent inside the guest, the person absent;
   sudo-needing steps reported, not prompted.
Report: a pass/fail table per loop, with times. Related: records/1pu9rakntj-audit.md lenses 1, 2 and 7;
anfs-dev's machines and roundtrip-macos.

Was needed from the person: the go to push anfs-dev main (bf0addb) and to run the loops on Sapphire
(commands in the Log below and in anfs-dev's `packages/dev/tests/LIFECYCLE.md`).

## Log

### 2026-12-17

- state: ready → done (claude-code)

- 2026-12-16, **the loops written, statically checked, not run** (no VM booted, no image built:
  this Mac is short on disk, Sapphire busy). anfs-dev bf0addb (dev 0.1.26, local main, not
  pushed): `packages/dev/tests/lifecycle [--local] [--all] [--keep] [--out DIR] [loop...]`, loops
  `onboard`, `reinstall`, `upgrade`, `remote`, each runnable alone, each on a fresh `debian-13`
  arm64 guest (`pmm run`, machines `anfs-lc-<loop>`), ending in a table (a row per step with its
  time, a TOTAL per loop) and `snags.txt` (a line per failed or timed-out step, warning printed,
  and thing implode left or deleted: to file). Host-side logic `lifecycle.bash`, tested with no VM
  by `lifecycle.bats` (20 tests; the dev suite 74/74, shellcheck clean); user source
  `fixtures/lifecycle` (lcuser, old shape `user.list`/`anfs.conf`/`stack/op`, new `user.yml`/
  `anfs.env`/`stack/1password`/a skill); `LIFECYCLE.md` has the commands, the durations (estimates)
  and what a run leaves. Upgrade pins GitHub's core 00c99a7 and stack c5669d7 through git's
  environment config (the clones keep GitHub's URLs, so the later `git pull` is bp1's). Remote runs
  as `agent` (no sudo) over pmm's ssh_config with BatchMode: an exit 77 names the need, root does
  it, the round repeats. `ppm check` (anfs-f1sx) is a `skip` row until it exists.
  **On Sapphire**, once anfs-dev main is pushed (the person's go) and pulled there (sapphire-main):

  ```bash
  anfs src update anfs-dev
  pmm image build debian-13                  # once, ~5 min
  cd ~/.local/share/anfs/sources/anfs-dev
  out=~/lifecycle-$(date +%Y%m%d-%H%M)
  packages/dev/tests/lifecycle --out "$out" 2>&1 | tee "$out.log"   # all four, ~2-3 h (estimate)
  packages/dev/tests/lifecycle upgrade       # one loop: onboard ~30, reinstall ~50 alone, upgrade ~60, remote ~45 min
  ```

  Needs ~15 GB free per machine at once. Then each line of `$out/snags.txt` becomes an item.
- 2026-12-16, **first run on Sapphire: all four failed; causes found and fixed** (not rerun).
  onboard, reinstall (`anfs install lc-base`: stack not found): the loop's bug: `--repo` got the
  bare repo's path, which anfs links as a local source with no files (it fell back to alias `user`,
  no stacks/). The fixture and `--repo` now use `file:///var/tmp/anfs-lifecycle/lcuser.git`; core
  now refuses a bare repo as a local source, naming its file:// URL. upgrade (old install.sh exit
  69, pcm not installed): old core's own bug, fixed since (core 0f664be): the loop installs
  core/pcm and reruns install.sh, an info row. remote (prefix asked every round): core's bug:
  install.sh's `brew_prefix` wants `bin/brew`, so the prefix a person made never counted; on Linux
  a writable empty prefix now counts, and the exit-77 message says what makes it done; with an older
  install.sh the loop has the person run Homebrew's installer as agent and records a snag.
  core f84ad45 (core/anfs 0.38.4; tests install-brew.bats 3/3, sources.bats 41/41), anfs-dev cec0045
  (dev 0.1.29; lifecycle.bats 20/20). Neither pushed: the default run installs GitHub's main, so
  until core is pushed run with `--local` to test 0.38.4 (remote then needs no second prefix round).
- 2026-12-16, **run 3's findings fixed** (core f84ad45, anfs-dev cec0045 on Sapphire; not rerun).
  stack (local main, not pushed): stack/ssh 0.3.1 takes back the `Include config.d/*.conf` line
  and the `~/.ssh/config` it created (anfs-dlnu, 4cb6b0c); stack/fnox 0.4.8 removes what it wrote
  in `~/.local/state/fnox` (anfs-eobx, 34b6797); found on the way: core's `remove_from_file` breaks
  on a `/` under GNU sed (anfs-2tjw). anfs-dev 81efdb9 (dev 0.1.30, lifecycle.bats 21/21):
  apt-listchanges's timer link gone is `review (gone)`, `session-N.scope` and curl are ignored,
  catatonit, dbus-daemon, netavark's units and podman's apt deps' user units (dbus, gpg-agent,
  keyboxd, dirmngr, podman-*) are `review`, Homebrew's trust.json.lock `kept`; the old fixture
  lists lcuser as `user` (`user/anfs`, `user/hello`), as old core's install.sh registers `--repo`,
  so the rerun finds `user/anfs`. Core's own findings (anfs.env layering, list cache, exit 77,
  podman.socket, empty dirs) are another session's; the loops still check them.
- 2026-12-16, **run 3's core findings: four fixed, one open** (core main 3b39a7d, 4 ahead of
  origin, not pushed). anfs-ymo3 (ppm 0.13.3): an installed higher layer's live link is never
  dropped by a lower layer's install, though its tracker lost it, and goes back into that tracker
  (the takeover half was right; how the run's tracker lost anfs.env not reproduced off-VM).
  anfs-d29d (anfs 0.38.5): ppm's 77 stops `anfs install` with 77 and the sudo ask, install.sh
  passes it on (no more "psm is still not installed"). anfs-ii85 (ppm 0.13.2, podman 0.3.1):
  remove and implode prune the empty dirs ppm made (recorded in `$PPM_STATE_HOME/dirs`), podman's
  remove disables podman.socket. anfs-2tjw (ppm 0.13.1): remove_from_file without sed. anfs-9zu7
  (`anfs list` missing lcuser rows) open: core has no cache `anfs list` reads; needs that step's
  output from the run.
- 2026-12-16, **run 4's findings in the script fixed** (anfs-dev 7d5c16e, dev 0.1.31, local main,
  not pushed; lifecycle.bats 22/22, shellcheck clean; not rerun). anfs-9zu7 was the script's: under
  the guest PREAMBLE's `set -o pipefail`, `anfs list | grep -Eq '^lcuser/lc-base…'` exits 141 (grep
  -q quits at the match, anfs list gets SIGPIPE), so the check failed on a match. Every early-exit
  reader fed by a pipe (`| grep -q`, `| head`, four guest scripts, three host functions) now reads
  a captured string; a bats test asserts none is left. Leftovers: the system's
  `default.target.wants` and `firewalld.service.wants` (netavark's) are `review`; Homebrew's
  `~/.config/homebrew/trust.json` is `kept`; remote's "claude is gone after implode" is info, not a
  snag (implode removes stack/claude). **For core:** the empty `~/.config/systemd/user/*.target.wants`
  stay `left`, they are anfs's to prune: `anfs_service_remove` (service.sh, `WantedBy=default.target`)
  and `anfs_rpc_listener_remove` (listener.sh, `sockets.target`) disable, then `rmdir` the unit dir
  and its parent, which fails because `systemctl --user enable` made `default.target.wants`/
  `sockets.target.wants` inside it and disable leaves them empty; rmdir the wants dir first.
  The anfs.env layering and pcm validation checks stay (another session's).
- 2026-12-16, **run 4's core findings fixed** (core main 1b2dae6, not pushed). anfs.env with
  no link after a fresh onboard (anfs-ymo3, ppm 0.13.4, 884e3c9): reproduced off-VM with the real
  install.sh --repo + anfs install system; the root cause was ppm's shared skip list when the
  system stack installs core/anfs before lcuser/anfs in one run (core/podman's bare `anfs` adds
  the higher layer after): the lower layer's skip of lcuser's link made lcuser skip its own file,
  its tracker lost it and the stale-link cleanup removed it. Upgrade's pcm validation of core/ui
  before core/nats (anfs-cs1r, pcm 0.16.2, 7c70278): a missing allowed mount is a warning while a
  package of depends: is not installed. Empty `~/.config/systemd/user/*.target.wants` left after
  implode (anfs 0.39.2, 3576381): unit removal prunes empty .wants/.requires dirs, then the unit
  dir (anfs_unit_dir_prune; listener.bats, service.bats). Linger's line (anfs-bfq9, 1e0730f,
  1b2dae6). Tests: install-repo-layer.bats (new), layered-deps, backup, manifest, move, plan,
  check, records, dirs, install-sources, pcm packages/validate/up, listener, service, messages,
  upgrade, nats. Pre-existing on main, not touched: settings.bats (ANFS_LOCK_WHY, PMM_REMOTE_*
  undocumented), anfsd.bats 1-6 on this Mac.
- 2026-12-16, **run 5's findings fixed** (Sapphire: core 1b2dae6, anfs-dev 7d5c16e; onboard PASS,
  75 pass, 3 fail; not rerun). core 58cbeec (anfs 0.39.3, podman 0.3.2; local main, not pushed):
  the empty `~/.config/systemd/user` and `~/.config/systemd` after implode: anfs implode removes the
  listener first, so its prune met a unit dir still holding nats's unit and podman.socket's wants
  dir; podman's remove, last, pruned only the dirs ppm recorded it made, and anfs's listener had
  made the unit dir before. `anfs_unit_dir_prune` now removes each empty parent up to, never,
  `$XDG_CONFIG_HOME` (a unit dir outside it: only itself), and podman's `remove_linux` calls it
  (service.bats 11/11, podman.bats 10/10, listener.bats 12/12). anfs-dev 91743d8 (dev 0.1.32;
  lifecycle.bats 24/24, shellcheck clean): "old: install.sh --repo lcuser (again)" exit 1 was old
  core's pcm 0.4.2 validating core/ui, whose allowed mount is core/nats's reader, with no core/nats
  in old core's system stack: the upgrade loop now runs old install.sh until it passes, each known
  old-core failure (`lc_old_core_known`: pcm-first, ui-reader) an info row and the person's
  workaround (ui-reader: the bus's passwords made with old core's own `anfs_bus_nats_users`, as
  core/nats's post_install would); another failure, or one twice, fails the loop. The first old
  install.sh's 10:00 (exit 69, info) was **not** the script's timeout: lc_timeout always records
  a `timeout` row (124), and T_INSTALL is 3600; no 600 s timer in old core's install path nor in
  pmm exec. The step's log was not read (on Sapphire); likely Homebrew's install plus stack/cli's
  formulas on a fresh arm64 guest. lc_run now notes `quiet for its last Ns` when a step's log was
  silent for its last minute (`LC_QUIET_MIN`), so the next run tells a wait from work. Rerun:
  `packages/dev/tests/lifecycle --local upgrade reinstall` (core unpushed).
- 2026-12-16, **run 6** (sapphire-main, core 58cbeec, dev 0.1.32): 100 pass, 5 fail, 13 info, ~11 min.
  onboard, reinstall, remote **PASS**; implode leaves nothing. upgrade: every old and upgrade step
  passes; the 5 fails are post-upgrade checks on the old shape left behind: the source still
  aliased `user` (old install.sh) so `user/*` records are orphaned (`ppm check`: 8 gone, incl.
  user/anfs's anfs.conf and user.list, user/hello), stack/op gone with dangling zsh links and
  opm.env, pre-psm skill dirs (~/.claude/skills/{pcm-containers,pmm-images,chorus-hello}).
  Same as Sapphire's anfs-xe2c/3p0x. **Needs the person:** migrate automatically on upgrade
  (rename the old alias, clear gone records whose files nobody else owns, move pre-psm skill
  dirs), or keep them as the person's manual steps that the test performs (recommended:
  automatic, since bp1-style upgrades run unattended). anfs-lc-upgrade kept, stopped.
- 2026-12-16, **Decided:** (the person) there is no magic `user` alias. A user source's alias is its
  name (e.g. `rjayroach`), at onboarding and going forward, so a second source in user.yml stays
  unique. An upgrade from the old shape renames `user` to the source's name by itself.
- 2026-12-16, **the decision implemented** (anfs-xyil; core c9f94a5, stack 6f34edd, anfs-dev
  9c57050, not pushed): no `user` alias anywhere; install.sh --repo (and `--as`) and `anfs src
  update` rename an old host's `user` source to its name through `anfs src rename`, one line,
  unattended. That clears run 6's orphaned user/* (user/anfs's anfs.conf and user.list, user/hello:
  install.sh's reinstall of lcuser/anfs drops the stale links). stack/op and the pre-psm skill dirs
  are still open (anfs-xyil's log says what would clean each). Rerun:
  `packages/dev/tests/lifecycle --local upgrade` (sources unpushed).
- 2026-12-17, **run 7** (onboard and reinstall PASS; the `user` alias rename works on upgrade):
  what was left of it fixed, not rerun, not pushed. The old host's leftovers (anfs-k1hm, core
  7cc425a): `ppm upgrade` and install.sh's rerun clear a gone package's links into its old path
  and its tracker (stack/op), and link a pre-psm skill dir that is a copy of a source's skill
  (any version in its history), naming one that is not. The remote loop's person step: apt-get
  install exit 100, the guest's unattended-upgrades held the dpkg lock; every root apt-get step of
  the script is `LC_APT_GET` (`apt-get -o DPkg::Lock::Timeout=600`; the script has no other apt or
  dpkg call but a read-only dpkg-query), lifecycle.bats 25/25 with a test that none is left
  (anfs-dev 90cb50a, dev 0.1.34). **For core:** ppm's own apt-get (platform.sh's system
  packages, upgrade.sh's --system) does not wait for the lock either: a fresh Debian host running
  install.sh meets the same exit 100. Rerun: `packages/dev/tests/lifecycle --local upgrade remote`.
- 2026-12-17, **run 8 fixed** (core 7cc425a, dev 0.1.34; reinstall and remote PASS, the rename and
  k1hm's cleanups work), not rerun, not pushed. (1) onboard's install.sh exit 69 "psm is still not
  installed": no regression of k1hm, ppm's batched apt-get met a fresh guest's dpkg lock and failed
  the whole run; anfs-hwm1 (core ec145fe: ppm waits 600 s for the lock, anfs names the failed
  package). (2) upgrade's "lc-base installed" exit 1: no pipe race (nothing early-exits on a pipe),
  lcuser/lc-base partial: its record kept stack/op, which k1hm's tidy now clears; a package a
  stack dropped leaves the record once not installed (core d589071, anfs 0.41.2, stacks.bats
  46/46); the check prints anfs list's exit and lc-base's row. (3) "no dangling link" flagged
  ~/.local/state/mise/tracked-configs/<hash>: mise's own state, now an info row (lc_dangling,
  anfs-dev d4aa6e6, dev 0.2.1, lifecycle.bats 26/26). Rerun:
  `packages/dev/tests/lifecycle --local onboard upgrade`.
- 2026-12-17, **run 9** (sapphire-main, core d589071, dev 0.2.1): 112 pass, **1 fail**, 14 info, ~11 min.
  onboard, reinstall, remote **PASS**; upgrade: every anfs check passes, the rename too. The one
  fail was the script's: its backup (`cp -a ~/.config/anfs`) kept the old links, which the
  upgrade left dangling. Fixed: `cp -aL` (anfs-dev 0c6aee6, dev 0.2.2). Next: run 10 should be
  the first fully green one.
- 2026-12-17, **run 10: fully green** (sapphire-main, core ceecac1, anfs-dev 0c6aee6, ppm 0.15.2,
  dev 0.2.2): 113 pass, 0 fail, 14 info, 0 snags, ~10 min. onboard 3:04, reinstall 0:47, upgrade
  3:34, remote 2:54, all PASS; no step over 5 min; the `user` → `lcuser` rename still runs. All
  four machines removed. From run 1 (8 fails) to green in ten runs: the bugs found were core's and
  stack's (anfs.env layering, implode leftovers, exit 77, the dpkg lock, gone packages, the magic
  `user` alias, a stack record's stale entries, ppm's link deleted through BIN_DIR) and the
  script's own (pipefail races, classifications, the backup copying links).
- state: done (the loops pass; rerun them before a release)
