---
type: item
id: anfs-d955c
title: "Every machine-changing command takes -n: add it where missing, a tool check rule"
kind: task
state: draft
unit_id: toolkit-api
name: bugle
created_at: "2026-12-24T10:26:07+08:00"
generated: {by: claude-code, at: "2026-12-24T10:25:58+08:00"}
---

# Every machine-changing command takes -n: add it where missing, a tool check rule

Every command that changes the machine shows its plan with `-n` (the person, 2026-12-25: every
change is shown and reversible). anfs-zcfzt gave `ppm remove -n` the shape: links, hooks, each
formula and cask and why, backups, what brew's autoremove would take; `stm remove -n` and `pcm
remove -n` include ppm's plan.

1. `-n` (and `--dry-run`) on what lacks it: `pmm remove` (the networks it deletes named), `psm
   remove`, `wsm remove`, `ppm implode`, `anfs implode` (main's), then every other changing command
   in kernel's and extensions' tools; without `-y` at a terminal, the plan before the question.
2. A rule in `anfs tool validate`: a command marked as changing the machine with no `-n` fails.
3. Tests: each new `-n` changes nothing (fakes on PATH record calls) and lists the plan; the rule
   fails a test package without it.

## Log

- 2026-12-24: kernel c491d6ca, 943be35d (merged). **The mark:** `cli_cmd ... --changes` (cli.sh;
  `__changes` names them). **The rule:** `anfs tool validate`'s `dry-run` row (`_tc_dry_run`,
  self-contained, to move with the check to `anfs tool validate`, anfs-g2buy): a `--changes`
  command with no `-n, --dry-run` fails; one named as a change (install, remove, upgrade, up,
  down, apply, prune, implode...) declared neither `--changes` nor `--grant read` warns. In
  AGENTS.md ("Every change to the machine is shown and reversible") and the anfs-tool skill; the
  template's install and remove (`--records`) have it. Tests: tool.bats (a package without -n
  fails), and a bats test per new -n that it changes nothing and lists the plan.
- **-n added** (the plan; without -y the plan before the question): pmm remove (its machines'
  stop, tart VMs or reservations, directories; the project networks that go), psm remove, wsm
  remove, stm install (each tool's install -n), every tool's config set and unset, iso rm, prune
  and catalog rm, anfs ui start/stop/restart; ppm implode -n and anfs implode -n on main's old
  implode (then the person's scope change: the implode branches replace it; left in, nothing more
  spent there, so no tool's own implode -n).
- Marked `--changes`, with -n already: ppm install/upgrade/remove/prune, anfs upgrade/setup,
  wsm install/repo install/skill install/mcp sync/migrate, psm prune, pcm remove/upgrade, pmm
  image import/pull, fleet join/leave, tsm join/set/serve apply, agm sync; extensions 6633173:
  opm create/rotate/remove/link, vsm init/vault create/vault add/secret add/item add/item move,
  ventoy plugin sync.
- **Left: marked, no -n yet (the rule's fails, each bigger than a line):**
  - anfs: source add/remove/set/update/install; organization add/remove/set/migrate (anfs, ppm,
    stm have no home/.local/bin: tool check does not reach them until "tool check via ppm")
  - ppm: file add/claim/reset/protect/unprotect
  - psm: install, sync, update, agent remove, implode
  - wsm: implode, skill remove
  - pcm: install, up, build, down, bind, unbind, snapshot create/remove, reset, machine resize,
    implode
  - pmm: run, up, down, provision, reset, snapshot create/remove, image build/remove/prune,
    network create/install/remove, install, implode
  - iso: pull, catalog add, catalog update
  - agm: up, down, session new/stop, work new/add/remove/merge
  - extensions: ventoy disk prepare/disk prune/copy/remove; remotefs add/remove/mount/umount;
    git-account add/remove; ssh-key add; ovm sync/update/space apply/link/unlink; pim apply
  - not marked: cim (never run here), pikvm (a remote device), bitwarden (a session), gem-local,
    and the record tools (dsm, dvm, hrm, vrm, rsm, cxm: they write sources, not the machine).
- Failing on main before this, unchanged: system.bats "anfs setup: the last step", config.bats
  "anfs config list ... ANFS_WORK", tool.bats "kinds", registry.bats 41-43, ppm move.bats 3,
  psm skills "the CLI is the skills program" and scope "ls inside an organisation", pmm
  network.bats "a host that is not set up", pcm packages.bats "validate: a missing allowed mount
  under the service's own volumes", tsm.bats "the toolkit API may run tsm".
- 2026-12-24 (dry-run-2): **-n on the rest**, one commit per tool, each with a bats test that -n
  changes nothing (fakes on PATH record the calls; HOME the same before and after) and lists the
  plan; without -y at a terminal the plan comes before the question:
  - kernel: psm bef28b56 (install, sync, update, agent remove; agent remove now asks, after its
    plan); ppm 1ff9ea76 (file add, claim, reset, protect, unprotect); anfs c2dc5803 (source add,
    remove, set, update, install; organization add, remove, set, migrate: rename.sh's dry run);
    pcm f15e9dde (install, up, build, down, bind, unbind, snapshot create/remove, reset, machine
    resize; lib/pcm/plan.sh); pmm 9cedee69 (run, up, down, provision, reset, snapshot
    create/remove, image build/remove/prune, network create/install/remove, install;
    lib/pmm/plan.sh); agm 2d73cb3c (up, down, session new/stop, work new/add/merge/remove: not
    moot under anfs-1e99h, the plan stays whatever carries the wish).
  - extensions: ssh-key 346bbd1, git-account 622eb07, remotefs b4647f4, pim 3aa47c4, ovm 8534b60
    (and space remove, now marked), ventoy 16d74db.
  - The rule's findings: before, 11 tools fail (pcm 11, pmm 15, psm 5, agm 8, wsm 2, ventoy 4,
    remotefs 4, git-account 2, ssh-key 1, ovm 5, pim 1); after, agm and the six extensions ok;
    pcm, pmm, psm fail on implode only, wsm on implode and skill remove. anfs and ppm (no
    home/.local/bin) checked by their -h.
  - **Left:** pcm, pmm, psm and wsm implode (the implode branches replace them); wsm skill remove
    (wsm's space.yml format is being changed); iso pull, catalog add, catalog update (not in this
    run). Failing on main as well, not this work's: pcm bind/box/project/run's up tests, pmm
    network.bats 2, ventoy 2, agm upgrade.bats "a run that ends while waiting".
