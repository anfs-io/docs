---
type: item
id: anfs-61j5z
title: "The paths register: where every activity's files go, read by tools, agents and the ui"
kind: plan
state: done
unit_id: v2w88ouq21
name: navy
created_at: "2026-12-27T02:31:25+08:00"
closed_at: "2026-12-27T03:55:41+08:00"
generated: {by: claude-code, at: "2026-12-27T02:31:17+08:00"}
---

# The paths register: where every activity's files go, read by tools, agents and the ui

Asked (answered below): a go on the cleanup (below, "Cleanup (proposed)"): remove the 37 merged worktrees and the empty dirs; for each "ask" row, keep, land or drop.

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

## Cleanup (proposed)

Read-only inventory (2026-12-27): nothing was deleted or moved. Each row's "Proposed" waits on the person's go; "remove" means nothing is lost, "ask" means something would be.

Totals. work/: 48 git entries = 47 worktrees (milestone/{kernel,sdk} included) + 1 clone; 37 merged and clean, 8 unmerged (one orphaned), 2 in use (other agent), 1 clone with 5 unpushed commits; dirty: only milestone/sdk (1 untracked). Plus 22 non-git dirs (15 empty) and 2 loose files. work/ is 859M (9s6kb-website's node_modules is 402M of it). scratch/ (after the coordinator's removals): 14 projects (4 with pmm.yml); 1 machine (vm-mac/mac, running) + 1 orphan (`happy`); tart 42G + 116G of snapshots.

Repo paths are relative to `~/.local/share/anfs/`. "Unmerged" is against the repo's local `main`; `git cherry` gives `+` for every unmerged commit (none landed as an equal patch); the notes say what was checked by file content. No unmerged branch has a remote-tracking ref (`branch -r --contains`: none), so a removed branch is gone for good.

### Worktrees (`~/.local/share/anfs/work/`)

| Worktree | Repo | Branch | State | Would be lost | Proposed |
|---|---|---|---|---|---|
| milestone/kernel | sources/anfs/kernel | milestone | unmerged 4, clean | in use (other agent) | leave |
| milestone/sdk | spaces/anfs/sdk | milestone | unmerged 4, 1 untracked (ruby/vendor) | in use (other agent) | leave |
| 9s6kb-website | spaces/anfs/marketing/website | 9s6kb | orphaned: its .git points at spaces/anfs/website (moved); unmerged 1, clean | a719519 Astro 7 + Starlight docs site (21 files, 14 not on main) | ask: Starlight docs site commit; 418M (node_modules 402M) |
| dsm-store-cnfs-anfs | sources/cnfs/anfs | dsm-store | unmerged 1, clean | a4b147a spaces/partitia space.yml (file gone from main after "consolidate spaces") | ask: likely superseded commit |
| g00vb-extensions | sources/anfs/extensions | g00vb | unmerged 1, clean | adf74a8 firstmate: chrome-devtools-axi on pinned Chrome for Testing (not on main) | ask: firstmate pinned-Chrome commit |
| g00vb-kernel | sources/anfs/kernel | g00vb | unmerged 1, clean | e6259412 anfs-ui-page: Playwright headless shell (not on main) | ask: anfs-ui-page skill commit |
| mku3m-homebrew-tap | spaces/anfs/homebrew-tap | mku3m | unmerged 1, clean | 144767d anfs-agents/anfs-fleet formula renames (not on main) | ask: formula rename commit |
| openshell-spike | sources/anfs/extensions | openshell-spike | unmerged 1, clean | aaa5d02 openshell pcm container + spike (17 files, none on main) | ask: OpenShell spike container |
| speech | sources/anfs/extensions | speech | unmerged 1, clean | 2f5bf5e speech 0.1.0 package (16 of 17 files not on main) | ask: speech package |
| x11ls-stm-tap | spaces/anfs/homebrew-tap | x11ls-stm | unmerged 1, clean | 971c9a3 stm in Formula/anfs.rb; same change landed as 1336444, since reworked | ask (likely nothing: superseded) |
| cnfs-testbed | own clone (cnfs-io/testbed) | main | not a worktree; 5 commits ahead of origin/main, clean | 5 unpushed anfs-console commits (223978f..94dd827); 45M | ask: push or keep; never remove as is |
| k0ski-extensions | sources/anfs/extensions | k0ski | merged, clean | nothing | remove |
| k0ski-rjayroach | sources/rjayroach/anfs | k0ski | merged, clean | nothing | remove |
| k61py-anfs | sources/anfs/anfs | k61py | merged, clean | nothing | remove |
| k61py-extensions | sources/anfs/extensions | k61py | merged, clean | nothing | remove |
| k61py-homebrew-tap | spaces/anfs/homebrew-tap | k61py | merged, clean | nothing | remove |
| k61py-kernel | sources/anfs/kernel | k61py | merged, clean | nothing | remove |
| k61py-sdk | spaces/anfs/sdk | k61py | merged, clean | nothing | remove |
| mszto-anfs | sources/anfs/anfs | mszto | merged, clean | nothing | remove |
| mszto-events | spaces/anfs/events | mszto | merged, clean | nothing | remove |
| mszto-extensions | sources/anfs/extensions | mszto | merged, clean | nothing | remove |
| mszto-kernel | sources/anfs/kernel | mszto | merged, clean | nothing | remove |
| mszto-runtime | spaces/anfs/runtime | mszto | merged, clean | nothing | remove |
| x11ls-agmwork-extensions | sources/anfs/extensions | x11ls-agmwork | merged, clean | nothing | remove |
| x11ls-agmwork-runtime | spaces/anfs/runtime | x11ls-agmwork | merged, clean | nothing | remove |
| x11ls-agmwork | sources/anfs/kernel | x11ls-agmwork | merged, clean | nothing | remove |
| x11ls-bug-anfs | sources/anfs/anfs | x11ls-bug | merged, clean | nothing | remove |
| x11ls-bug-ext | sources/anfs/extensions | x11ls-bug | merged, clean | nothing | remove |
| x11ls-bug-runtime | spaces/anfs/runtime | x11ls-bug | merged, clean | nothing | remove |
| x11ls-bug | sources/anfs/kernel | x11ls-bug | merged, clean | nothing | remove |
| x11ls-denied-runtime | spaces/anfs/runtime | x11ls-denied | merged, clean | nothing | remove |
| x11ls-denied | sources/anfs/kernel | x11ls-denied | merged, clean | nothing | remove |
| x11ls-dev-anfs | sources/anfs/anfs | x11ls-dev | merged, clean | nothing | remove |
| x11ls-dev-ext | sources/anfs/extensions | x11ls-dev | merged, clean | nothing | remove |
| x11ls-dev | sources/anfs/kernel | x11ls-dev | merged, clean | nothing | remove |
| x11ls-grants-ext | sources/anfs/extensions | x11ls-grants | merged, clean | nothing | remove |
| x11ls-grants | sources/anfs/kernel | x11ls-grants | merged, clean | nothing | remove |
| x11ls-iso | sources/anfs/kernel | x11ls-iso | merged, clean | nothing | remove |
| x11ls-kinds-ext | sources/anfs/extensions | x11ls-kinds | merged, clean | nothing | remove |
| x11ls-kinds-fix | sources/anfs/kernel | x11ls-kinds-fix | merged, clean | nothing | remove |
| x11ls-kinds | sources/anfs/kernel | x11ls-kinds | merged, clean | nothing | remove |
| x11ls-sdk2 | spaces/anfs/sdk | x11ls-sdk2 | merged, clean | nothing | remove |
| x11ls-stm-ext | sources/anfs/extensions | x11ls-stm | merged, clean | nothing | remove |
| x11ls-stm-sdk | spaces/anfs/sdk | x11ls-stm | merged, clean | nothing | remove |
| x11ls-stm | sources/anfs/kernel | x11ls-stm | merged, clean | nothing | remove |
| x11ls-tools-ext | sources/anfs/extensions | x11ls-tools | merged, clean | nothing | remove |
| x11ls-tools | sources/anfs/kernel | x11ls-tools | merged, clean | nothing | remove |
| x11ls-ui | sources/anfs/kernel | x11ls-ui | merged, clean | nothing | remove |
| (15 empty dirs) anfsd-v0.6.1 avante fresh-install herdr leaf-test-wait machines marvel ppm-layered-deps repo-alias repo-alias-git rpc-sigpipe ruby-default-gems stack-tools-order w6ker wsm-active-space | — | — | not git, empty | nothing | remove |
| 0ha10-shots, 0ha10-state | — | — | not git; screenshots 5.7M, state notes 72K | screenshots/notes | move to ~/.cache/anfs/jobs/0ha10/scratch |
| ky0g6-shots | — | — | not git; screenshots 7.4M | screenshots | move to ~/.cache/anfs/jobs/ky0g6/scratch |
| mszto-shots | — | — | not git; screenshots 528K | screenshots | move to ~/.cache/anfs/jobs/mszto/scratch |
| r569a-shots, r569a-shots2 | — | — | not git; screenshots 5.1M + 8.8M | screenshots | move to ~/.cache/anfs/jobs/r569a/scratch |
| ui-counts-shots | — | — | not git; screenshots 708K | screenshots | move to ~/.cache/anfs/scratch/ui-counts-shots |
| runtest.sh (file) | — | — | temp-HOME bats runner, 623B | script | move to ~/.cache/anfs/scratch/ |
| wim-cnfs.patch (file) | — | — | 36K diff of a docs store (docs/AGENTS.md ...), 2026-12-26 | a patch; not checked whether applied | ask: applied? |

Not under work/ but asked: `jobs/grammar/{kernel,sdk}` (branch grammar): in use (other agent), leave. 

### Outside anfs (`~/work/`)

| Entry | What | Would be lost | Proposed |
|---|---|---|---|
| ~/work/cnfs-testbed/anfs-console | not git; 5 files, 120K: a built `app/assets/builds/tailwind.css` and 4 bootsnap cache files under `tmp/` (a run's leftovers beside work/cnfs-testbed, the clone) | nothing (built and cache files) | remove, then `~/work/` itself |

### Scratch projects (`~/scratch/`)

Already done by the coordinator (the person's go, 2026-12-27), so not listed: machines split-deb, tapstep-deb, vm-ui and implode-bed removed; the projects split-deb, tapstep-deb and vm-ui removed; implode-bed's project moved to the coordinator's scratchpad (its test tap has 1 unpushed commit).

Machines' disks: `~/.local/share/anfs/tools/pmm/machines/<project>/<machine>/disk.qcow2` (qemu; on-disk size); vm-mac's are tart VMs in `~/.tart/vms`. "Item" is the item the pmm.yml comment names; the jobs dir is named by it for want of a job name.

| Project | Image | Machine | Runs | Disk | Proposed |
|---|---|---|---|---|---|
| vm-mac | anfs-test-macos, gui: window | mac (exists) | yes (192.168.64.27) | 42G + snapshots anfs-base-27 40G, clean-27 36G, used-27-20261216 40G | ask: machine vm-mac/mac, disk 42G (+116G snapshots); running; no item → ~/.cache/anfs/scratch/vm-mac |
| distro-deb | core/debian-13 | deb (none) | — | — | remove (anfs-vlxf0; logs only; its mounts sources/core, sources/stack are gone); else jobs/vlxf0/vms/distro-deb |
| extroot-deb | core/debian-13 | deb (none) | — | — | remove (anfs-vlxf0; 103M; core/ clone clean, 0 ahead, its origin ~/work/extroot-core gone); else jobs/vlxf0/vms/extroot-deb |
| vm-bugs | core/debian-13 | bugs (none) | — | — | remove (anfs-xvox; provisions chorus, retired); else jobs/xvox/vms/vm-bugs |
| distro-proof | no pmm.yml | — | — | — | remove (vlxf0; 56M; src/anfs-dev clone clean, origin sources/anfs-dev gone); else ~/.cache/anfs/jobs/vlxf0/scratch |
| distro-rehearse | no pmm.yml | — | — | — | remove (vlxf0; 41M; repo/ 1-commit local, clean); else ~/.cache/anfs/jobs/vlxf0/scratch |
| distro-tap, extroot-tap, split-tap | no pmm.yml (generated taps, 1 commit each, clean) | — | — | — | remove (made again by mktap); else ~/.cache/anfs/jobs/vlxf0/scratch |
| distro-tools, extroot-tools, split-tools | no pmm.yml (scripts, logs) | — | — | — | move to ~/.cache/anfs/jobs/vlxf0/scratch |
| tapstep-tap | no pmm.yml (generated tap, 1 commit, clean) | — | — | — | remove; else ~/.cache/anfs/jobs/bj4pp/scratch |
| tapstep-tools | no pmm.yml (mktap) | — | — | — | move to ~/.cache/anfs/jobs/bj4pp/scratch |
| (orphan) pmm machines/happy | anfs/debian-13 (qemu, 2026-10-17) | happy, no project | no | 190M | ask: machine happy, disk 190M, no pmm.yml anywhere |

No uncommitted or unpushed work in any git repo left under scratch/ (7 repos: 4 taps, distro-rehearse/repo, extroot-deb/core, distro-proof/src/anfs-dev).

**Decided:** (the person, 2026-12-27) the cleanup: Q9-Q12 go (x11ls-stm-tap, dsm-store-cnfs-anfs,
the cnfs-testbed clone and the machine happy removed); the rest as the log says.

## Log

### 2026-12-27

- state: draft → done (claude-code)
- Cleanup done (the person's go, Q9-Q11): 37 merged worktrees and their branches removed, 15 empty dirs; screenshots and scripts moved to ~/.cache/anfs/jobs/<job>/scratch; x11ls-stm-tap and dsm-store-cnfs-anfs removed (patches in the coordinator's scratchpad); g00vb landed (kernel 8b40d308, extensions e961fe2); mku3m, g5i69, lkb23 and 9s6kb's branches moved to jobs/<item>/; the cnfs-testbed clone removed (its 5 commits are in cnfs/technical's testbed); ~/work removed; ~/scratch is vm-mac only (gui: vnc now). Left: milestone's worktrees (its landing), the machine happy.
- Landed the register, anfs path, agm job path scratch|vms and the ui's Jobs; the cleanup inventory written
  Steps 1, 2 (navy's part), 4 and the rule landed (ff-only on each main; nothing pushed):

  - kernel efb74f0a: the register (`distro/lib/anfs/paths`, read by `roots.sh` with bash 3.2), `paths.sh`, `anfs_tool_paths` and `job.sh` read it; machine.yml `paths:` (precedence environment, machine, register); `anfs path list|show|update` (RPC methods, grants, help, completion; `update` moves through rename.sh's engine, now `anfs_dir_relocate`, repairs git worktrees, runs `wsm install` per space, refuses a non-empty target); `paths` is a core state kind; core tests `path.bats` (11).
  - kernel 9b2ac06e: `agm job path <job> scratch|vms [-p]`, `agm job show` lists the job's VMs, `remove` takes the scratch and refuses while VM projects exist; show's status printed created's time (also on main): fixed; job.bats +3.
  - kernel 557f448a: the ui's Jobs (`/admin/jobs`, `/admin/jobs/<job>`) in agm's ui plugin, through `agm.job.list` and `agm.job.show`; the `jobs top` reserved word and the ui's `/jobs` redirect removed (they blocked the plugin's branch).
  - kernel 9bad22ce, anfs 3cc5db4: the agents' rule in the agm, anfs-tool and pmm-images skills (a test VM is never `gui: window`) and the anfs space's AGENTS.md.
  - sdk 7eebb64 (regenerated from the branch tools), kernel 00c9b830 and cfef8dfc (vendored into ui and fleet-ui).

  Tests: path.bats 11/11, agm job.bats 39/39 (50/50 rerun after the last edit); ownership, layering, calls pass; `anfs tool validate` agm's grammar row fails as on main (job verbs, the grammar agent's); anfs's grammar row fails as on main (notify); the SDK's rake: 85 runs, 0 failures, RuboCop's 2 offenses also on main. Other core suites' fails match main (xdg 2, job 13-14, settings 1, rpc-declared 13, config 17, isolation 9-10, bash 7, registry 41-42, resolve 31, sources 22). The plugin's Minitest was not run: no bundle with its test gems on the host (the ui's is runtime only), the dev image needs podman. The live ui restarted; headless shell at 1440x900 and 390x844, light and dark: `/admin/jobs` and `/admin/jobs/navy` 200, rows and facets right, no page errors.

  Known limit: `anfs path update` does not rebase qemu overlay disks; move a root holding machines' disks only with the machines down. Files the grammar branch also changes: agm's `job.sh` (the `job path` and `job show` declarations), `tests/job.bats`, `README.md`, `skills/agm/SKILL.md`, the kernel AGENTS.md and the vendored SDK in ui and fleet-ui. Job navy removed. Cleanup inventory below; it waits on the person's go.
