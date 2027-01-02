---
type: item
id: anfs-0zvi6
title: "One rule for the active space in every tool: --space, then ANFS_SPACE, then the directory"
kind: plan
state: draft
unit_id: 88snwjneq8
needs: person
name: pigeon
created_at: "2026-12-28T10:22:20+08:00"
generated: {by: claude-code, at: "2026-12-28T10:21:00+08:00"}
---

# One rule for the active space in every tool: --space, then ANFS_SPACE, then the directory

## Spec

The person (2026-12-28, through the coordinator): to run `wim update` on the technical docs an
agent first had to `cd` into the space's directory. Needing the directory to name a space leaks the
layout. A space should be selectable by name, the same way in every tool: the person's idea is the
environment (an organisation, a space within it, and the full path as a third), so a person sets
the organisation, or the organisation and the space, in one go. "Space-aware" would be a
developers' term: a tool is space-aware or not, and if not, why not.

This item is the inventory of every installed tool and the rule proposed. Nothing is built.

Builds on nozzle (anfs-pdmzq: wsm's active space, `--space SPACES`, merged) and ridge (anfs-xt1ee:
lists scoped by the directory, `ANFS_SCOPE`); the paths register (navy, anfs-61j5z) says where an
organisation's jobs, machines and containers live; goat (anfs-4s9vo) scopes containers and VMs.

## What is there today

The inventory, each tool's commands, tests and the code they resolve through:
[the research](anfs-0zvi6-one-rule-for-the-active-space-in-every.research.md).

- **118 commands act on a space, its organisation's things or its store** (wsm 22, dsm 28, wim
  15, agm 21, cxm 9, rsm 5, vrm 4, mx 5, hrm 3, dvm 2, ovm 2, pim 2). **110 take the space by
  name** (a `--space`, `--repo` or `--store` flag, or a SPACE argument) and work from outside
  every space. **One reads the environment** (`agm interaction create`, a copy of the event log's
  rule); **none follows all three** (flag, environment, directory). `ANFS_SPACE` is set by `wsm
  exec` and read only by core's event log and that copy.
- **The directory is read four ways**: dsm and wim by the repository's git (a governed repo is its
  store's: they work in a job's worktree); wsm's lists through core's scope.sh, and only with
  `ANFS_SCOPE=directory` (the default is `all`); wsm's `path` and `exec`, agm's hooks and cxm by
  the canonical path (a source link inside a space is in no space); agm's coordinator and messages
  by the nearest `space.yml` above. Tested today in `technical/kernel` (a source link): `wsm ls`
  and `agm coordinator show` say anfs/technical, `wsm path` and `cxm context show` say "not inside
  a space". In a job's worktree: `wsm ls` scopes to the organisation, `agm coordinator show` fails,
  an event goes to the machine scope.
- **About fifteen copies of the resolution**: three in core (events.sh's `anfs_event_space_at` and
  `anfs_event_space_named`, paths.sh's `anfs_space_path`, scope.sh's `anfs_scope_at`,
  `anfs_scope_name`, `anfs_scope_org`), twelve in tools (wsm 2, dsm 2, agm 4, cxm, vrm, pmm, mx).
- **An item's id does not find its store**: `dsm show anfs-pdmzq` and `wim show nozzle` from `~`
  fail ("not a document store") though the prefix names the store. So `agm job create --item
  anfs-todoh --name x anfs/kernel` from `~` fails: agm's `_aj_item` runs `wim show` in the current
  directory, though its repo argument names the organisation (the coordinator's case, 2026-12-28).
- **Rightly not space-aware**: what is the machine's or the person's (ppm's installs, stm, tsm,
  vsm, iso, ventoy, pikvm, rpi-imager, bitwarden, opm, ssh-key, git-account, `anfs source`, `anfs
  path`, `anfs organization`). **Organisation-aware**: ppm, psm and pcm's lists (scope.sh), pmm's
  machines (the project's directory, else `PMM_ORG`, else the person's organisation), agm's jobs,
  fleet's nodes.
- **The ui's RPC passes the space**: its plugins call `dsm.store.show(space:)`, `wsm.space.list`
  with `space`; anfsd runs a method in no space's directory, so a method only the directory can
  aim (`agm coordinator claim|release`, `agm session create`) cannot be aimed over RPC.

## The rule proposed

One resolver in core gives every tool the **active space** (the consumers' glossary's term,
nozzle's): **the space named on the command line, else `ANFS_SPACE`, else the directory, else
none**; its organisation is the path's first segment. Every tool that acts on a space uses it;
the tools' copies go. Its parts are the questions below (Q1 to Q14), worded so yes takes them.

- `--space` (or the command's SPACE argument) takes a space as wsm names one (a path, a bare name
  from the directory, a space id); wsm's lists keep their comma list and `all` (nozzle).
- `ANFS_SPACE` holds one space path: `anfs` (the organisation, its root space and below) or
  `anfs/technical`. Set it with `wsm space use <space>` (a shell function, as `wsm cd` is; `use` is
  in core's verbs already).
- The directory is one walk, the logical path first, then the canonical; a job's worktree is its
  job's space.
- A record id with a store's prefix is read from that store from anywhere.
- Organisation-level commands take the active space's organisation, `--organization ORG` to name
  one.
- A job records its space and exports `ANFS_SPACE` (its env, its sandbox, a headless session).
- RPC never resolves from anfsd's directory or environment: a method takes `space` as a param.
- Each package declares whether it is space-, organisation- or machine-scoped, with a why for the
  last; `anfs tool validate` holds it to that.

## Found on the way (not this item's)

- **agm's guard covers nothing on this machine now**: `~/.cache/anfs/tools/agm/guard.tsv` (written
  09:49 today) lists no spaces, so `agm guard ls` is empty and `agm guard check` lets every path
  through. A fresh discovery (`AGM_CACHE_HOME` elsewhere) gives `anfs/technical block`. The
  discovery caches a failed `wsm ls` (`_agm_wsm_spaces_json`'s `|| '[]'`) until a watched path
  changes. Handed to the coordinator; cache left as found.
- **`dsm notice list` in anfs/technical**: "no register: its tree's top has no document store":
  the root space `anfs` declares no `dsm.stores` since the restructure.

**Needs the person:** answer Q1 to Q14 (beside this item). Q1 to Q4 settle the rule; Q14 is for a
domain-modeling session, settled there.

1. One resolver in core (scope.sh's, grown) for the active space, used by every tool that acts on
   a space; the twelve copies in tools go, and dsm keeps only its mapping of a space or a governed
   repository to its store. Rec: yes.
2. The order: the command line (`--space`, or the command's SPACE argument), then `ANFS_SPACE`,
   then the directory, then none, and no configured default: a person who wants one exports
   `ANFS_SPACE` in their shell profile. With none, the command says what it needs (`which space?
   --space, ANFS_SPACE, or run it in one`). Rec: yes.
3. The environment wins over the directory: an agent pinned to its space stays there whatever
   directory it reads; when the two differ the command says so in one line on stderr
   (`anfs/technical (from ANFS_SPACE; the directory is rws/technical's)`). No: the directory wins,
   the environment applies only outside every space. Rec: yes.
4. The variables (a choice): (a) one, `ANFS_SPACE`, a space path (`anfs` or `anfs/technical`), the
   organisation its first segment, so setting the organisation alone is `ANFS_SPACE=anfs`; (b)
   three, as the person sketched: `ANFS_ORGANIZATION`, `ANFS_SPACE` within it (`technical`) and a
   third with the full path, derived; (c) two: `ANFS_ORGANIZATION` and `ANFS_SPACE` (the full
   path), the organisation derived from the space when both are set and a mismatch refused. Rec:
   a: one value cannot disagree with itself, and it is the variable `wsm exec` and the event log
   already use.
5. `ANFS_SPACE` holds a space path, never a bare name (a bare name is the flag's, resolved from
   the directory once); a space id (the ten characters) is accepted too and resolved to its path.
   Rec: yes.
6. `wsm space use <space>` sets it in the shell (a shell function, as `wsm cd`; `use` is core's
   verb "make a site the one the commands act on"); `wsm space use` alone prints the active space
   and where it came from; `wsm space use -` clears it. Rec: yes.
7. Lists: a space named (flag or `ANFS_SPACE`) narrows the typed command's lists whatever
   `ANFS_SCOPE` says; `ANFS_SCOPE` keeps governing the directory alone; a tool another tool runs
   is never narrowed by the environment (scope.sh's "only the command typed"), while a command
   acting on one space follows it in any process (as an event does today). Rec: yes.
8. The directory is one walk in every tool: the logical path first (a source link inside a space
   is in that space), then the canonical; dsm's repository lookup (a governed repo is its store's)
   stays as the store step. Today wsm `path`, `exec`, agm's hooks and cxm take the canonical path
   and fail in `technical/kernel`. Rec: yes.
9. A record id with a store's prefix is read from that store from anywhere (`dsm show
   anfs-pdmzq`, `wim show anfs-pdmzq`, `agm job create --item anfs-todoh` from `~`), before an
   active space is needed; an alias still needs one. Rec: yes.
10. Organisation-level commands (what lives in an organisation's directory: jobs, machines,
    containers; ppm's, psm's and pcm's lists; fleet's nodes) take the active space's organisation
    by the same resolver, and `--organization ORG` where one must be named; pmm's `PMM_ORG` goes.
    Rec: yes.
11. A job pins its space: `agm job create` writes `space:` in `.job.yml` (the active space, or with
    `--item` the item's store's space), and `agm job env`, `agm job run`, the sandbox and a
    headless session export `ANFS_SPACE`, so every command in a job's worktree acts in it. Rec:
    yes.
12. RPC: the rpc runner clears `ANFS_SPACE` and no method resolves from anfsd's directory; every
    method that acts on one space takes `space` as a param, and those that lack it gain it (`agm
    coordinator claim|release`, `agm session create`). Rec: yes.
13. Each package declares its scope in `package.yml` (space, organisation or machine, with a why
    for machine) and every space-scoped command takes `--space` through one cli.sh option; `anfs
    tool validate` gains a row for it. Rec: yes.
14. The words, for a domain-modeling session with the person: "space-aware" for a tool or command
    that takes the active space by this rule, and the word for one that is rightly not
    (organisation- or machine-scoped); and the word for `anfs/technical`, which the code calls a
    space's path (`wsm path`, events' `spacepath`), dsm's and wim's help an "id" (`--space id`),
    while the developers' glossary's space id is the ten-character one. Rec: yes.

## Plan

pigeon, pug (anfs-5q0ek) and weasel (anfs-3bcqh) in one job, `renames` (kernel, extensions,
anfs/anfs, runtime, sdk), on the decided answers (pigeon Q13 b; pug Q3 a, Q5 a, Q11 b, Q18 a). No
shims. Not merged: it changes the person's live shell, settings and links, so the merge waits for
their go.

1. **pug, the rename.** One map (old, new) from pug's inventory, corrected (its
   `ANFS_NATS_ANFS_NATS_*` rows stay as they are; Q11 b: every internal and test hook becomes
   `_<OWNER>_<NAME>`), applied in one substitution per repository, so swaps hold (`ANFS_BIN` to
   `ANFS_BIN_DIR` while paths.sh's `ANFS_BIN_DIR` becomes `_ANFS_BIN_DIR`). By rule: a tool's
   directories `ANFS_<TOOL>_<BASE>_HOME` (`anfs_tool_paths`) and its settings' prefix `ANFS_<TOOL>_`
   (config.sh, validate.sh, the generator's template). By hand: `ANFS_ACTOR` for `DSM_AGENT`,
   `AGM_AGENT` and `DSM_SESSION` (the claude adapter's start hook sets it once); `ANFS_IMAGE_*`,
   `ANFS_MACHINE_*`, `ANFS_SHELL`, `ANFS_GRAFANA_RUN` to their owners'; the ISO cache a register
   root (`cache.isos`); `ANFS_PCM_VOLUMES_DIR` set fresh for each child, never read back; the
   runtime's `ANFS_ANFSD_*` and the seven `ANFS_NATS_*` declared in `nats.env`; the SDK's
   `ANFS_BIN_DIR`.
2. **pug, the declarations and the check.** A `# --- Context ---` heading in each `<tool>.env`
   (core's in anfs.env); validate.sh's runtime list and suffix exemptions go; `anfs tool validate`
   gains a `variables` row (an undeclared `ANFS_` name, a name breaking the grammar, an internal
   read from the environment); `anfs validate` warns on an old or undeclared name in the
   environment; `anfs config list --all` lists every public variable with its CLASS; `anfs path
   list` shows each root's variable.
3. **weasel.** The register gains the base `lib` (`ANFS_LIB_HOME`, `~/.local/lib/anfs`) and the
   root `lib.tools`; `anfs_lib_dir` and `anfs_lib_ext` read them; every package's
   `home/.local/lib/<tool>` moves to `home/.local/lib/anfs/tools/<tool>` and an adapter to
   `<tool>/<contract>/<package>` (`<tool>.d` goes); `ANFS_LIB_ROOT` goes; tests/calls.sh,
   ownership's drop-in rule, kernel AGENTS.md and `concepts/files-and-settings.md` follow; the
   `layout` finding reports anything of anfs's left flat in `~/.local/lib`.
4. **`anfs migrate`.** A step that rewrites the old names in the person's `*.local.env` files and
   one that relinks the libraries (old links out, new in), each shown with `-n` and reversed by
   its remove; old names in the shell, tmux and the person's own sources reported, never edited.
5. **pigeon.** `anfs_active_space` in scope.sh: the command line, then `ANFS_SPACE` (a path or a
   space id), then the directory (the logical path, then the canonical; a job's worktree is its
   job's space), then none, with one stderr line when the environment and the directory differ;
   cli.sh's shared `--space` and `--organization` options, declared on the command; the tools'
   copies go (wsm, dsm, agm, cxm, vrm, pmm, mx); `wsm space use`; a record id's prefix finds its
   store from anywhere (dsm, and so wim and `agm job create --item`); a job records `space:` and
   exports `ANFS_SPACE`; the RPC runner clears it, and agm's `coordinator claim|release` and
   `session create` take `space`; pmm's `PMM_ORG` goes.

**Needs the person:** a job's sandbox (agm.sh's, the person's interactive shell in a job) unsets
`ANFS_SPACE` instead of exporting the job's space: its data home is the sandbox's, which holds no
spaces, so the job's space would name none there and every tool would refuse it. `agm job env`
and `agm job run` (and so anfsd's headless sessions) export it. Rec: keep it so.

**Tests:** in a temp HOME under the job's scratch, by `/opt/homebrew/bin/bats` under `timeout`:
core's paths, config, conf, settings, validate, scope, events, job, link, migrate, migrate-host,
xdg, registry and isolation files; each touched package's own suite (ppm, wsm, dsm, wim, agm, cxm,
vrm, pmm, pcm, iso, tsm, nats, anfsd, the claude adapter, and the extensions' touched packages);
the runtime's `go test ./...`; the SDK's own tests; `tests/ownership.sh`, `tests/layering.sh`,
`tests/calls.sh`; `anfs tool validate` for every changed tool. Never the full kernel suite, pmm's
e2e or cim on macOS.

**Done when:** no old name of the map is left in the five repositories (an `rg` of them finds
only history: changelogs, released notes), every touched package's suite passes or fails only as
on main, the checks pass, and `anfs migrate -n` in a temp HOME that mimics an installed machine
shows the plan; the branches are left unmerged, with what the person must do at the merge.

## Log

### 2026-12-29

- Landed 2026-12-29 by ~/anfs-updater (run 20261228T221125Z-95608, done and verified): job renames ff-merged, kernel 40061af3, extensions d1f35dd, anfs 619449f, runtime 6b54c97, sdk e35bfb4; anfsd rebuilt; anfs migrate relinked 16 packages and rewrote 3 local.env files. Two runs before rolled back cleanly: macOS chmod refused -- after the mode (fixed in 40061af3 with a test), then the ui check ran 1 s after its start (the plan now waits 60 s). Open: the person's questions on this item, the old names in cnfs, lgat and rws files (11 said), the SDK schema re-export.
- renames job rebased onto main; main's new code on the decided names; migrate's relink order fixed; not merged: needs the person's go
  Job `renames` rebased onto main (alpha's service save, magma's updater, the dsm attachment, the ui's kinds); not merged, not pushed.

  - Heads: kernel fdd86203 (was f3d6f72d), sdk e35bfb4 (was 75c5feb); extensions d1f35dd, anfs 619449f, runtime 6b54c97 unchanged (their mains had not moved). Each is a fast-forward of its main.
  - Conflicts (kernel): upgrade.sh, upgrade.bats, dsm README (pug's pass taken again on main's text: the map re-applied); anfs.env (main's service and upgrade settings beside the Context heading, its internals under Internal); agm's bin (save.sh sourced from lib/anfs/tools/agm); agm.env (AGM_SAVE_WAIT a setting, not Context). sdk: none.
  - New on main, by the rules: ANFS_UPDATER -> ANFS_UPDATER_BIN; AGM_SAVE_WAIT -> ANFS_AGM_SAVE_WAIT; DSM_ATTACHMENT_MAX -> ANFS_DSM_ATTACHMENT_MAX; _ANFS_SERVICE_STATE/_HOOKS/_AFTER/_DEPS, _ANFS_SVC_PID, _ANFS_SVS_ARGV, _AGM_SAVE_POLL, _AGM_SAVE_AGM; ANFS_UPDATER_FAILED a context value; renames.tsv has the settable ones. save.sh under lib/anfs/tools/agm. dsm attachment show takes the shared --space; agm __save restore names each session's saved space. ~/anfs-updater reads no renamed variable anfs sets: unchanged (its self-test 31/31 with a TMPDIR without a trailing slash; 30/31 with macOS's default TMPDIR, as on main: a path compare of "T//x" with "T/x").
  - Found and fixed: after the merge, anfs migrate's checks ran pmm's and pcm's new code before the relink, whose libraries were not yet at ~/.local/lib/anfs/tools/<tool>: migrate refused (75), so the plan's apply would have rolled back. Each library still flat is now given its package's (ANFS_<TOOL>_LIB_HOME) for the checks and steps (fdd86203, with a migrate-host test, red without it).
  - Suites (temp HOME, fakes first, bats by file): core service-save, upgrade, settings, config, validate, migrate, migrate-host, bash, scope, service, service-path, path, events, job, upgrade-leftovers; every agm, dsm, updater and updates file; pcm, pmm, wsm and agm migrate: pass or fail as on main (job 13, config 17, upgrade-leftovers 1-3, wsm migrate 1 and 4), but agm listen-idle 2, a timing test whose listener must reach its lease check within 0.6 s: both trees take about 0.6 s (measured within 10 ms of each other), main passes it narrowly, the branch fails it. ownership, layering, calls pass; anfs tool validate agm, dsm, core: no row worse than main. Not run: the SDK's tests (its bundle's gems are not installed here).
  - anfs migrate -n in a temp HOME mimicking this machine (its links, its local.env names, the environment's old names, the tools on PATH): 16 libraries relinked (ppm install -r -c -s -y of 16 packages), 3 local.env files rewritten (anfsd, dsm, vsm), 11 old names in the environment said, nothing to move; wsm's, agm's, pmm's and pcm's steps ran.
  - upgrade.plan: [record] checks each renames is a fast-forward of its main; apply and rollback as before (the same 16-package reinstall). ~/anfs-updater run upgrade.plan -n: 15 record, 8 apply, 4 verify, 10 rollback steps, in order.
  - After the merge: the SDK's schema exported again from the merged kernel (bin/export-schema).

### 2026-12-28

- renames job built (pigeon, pug, weasel), suites pass or fail as on main; not merged: needs the person's go
  Job `renames` (pigeon, pug, weasel), on its branches, not merged, not pushed.

  - Commits: kernel 16 (pug 126f3f0e c4b56617 152b44e9 6e8afb74 5144307c f3d6f72d; weasel 1e795847 d6f22365 bb3d4a70; pigeon 9c8cff77 f9a3f1aa 9de81a2a 357790df 139c0d96 8ad4bce6 5c51dc04), extensions 5 (eedd04d ec3b119 6fd1882 d1f35dd; pigeon a8daeb9), anfs 619449f, runtime 6b54c97, sdk a58dad6 75c5feb.
  - Suites (temp HOME, fakes first, bats by file): every kernel package's file and every extensions package's but cim's e2e: pass, or fail only as on main (registry 41-43/52/77/78, job 13, config 17, resolve 31, cd 1-2, xdg 2, isolation 9-10, socket 11-12, sources 22, pcm-local-env 2, system 6, setup-repo-layer, upgrade-leftovers, affected, runner 7/17, rpc-declared 13, callback 2, fleet, pcm and psm scope, ppm move, dvm 12, stm 49, skills 36; extensions fnox wraps, git gh-token, rpi-imager, ruby default-gems, tmux conf-d, claude hook 22). runtime go test ok; sdk 1 fail (drift against the installed anfs, until the merge). ownership, layering, calls pass (layering on extensions fails as on main). anfs tool validate: no row worse than main but psm's stack-blind (scope.sh:309).
  - Not run: the full kernel suite, pmm e2e, cim on macOS, ui-kit (its runner uses podman), the live ui/anfsd/nats.
  - migrate -n in a temp HOME mimicking this machine: 16 library links move (~/.local/lib/<tool> -> ~/.local/lib/anfs/tools/<tool>, then `ppm install -r -c -s -y` of 16 packages); 3 local.env files rewritten (anfsd, dsm, vsm); 11 old names set in the environment said.
  - At merge (the person's): stop anfsd, nats and the ui; merge; `anfs migrate` (it runs the ppm install -r); a new shell (zsrc); start them again.
  - Outside callers (names only): cnfs ANFS_TABLE, ANFS_LIB_DIR, PCM_VOLUMES_HOME, PCM_CONTAINERS_HOME, PCM_CONFIG_HOME, ANFS_TABLE_TONES; lgat PCM_VOLUMES_HOME, PCM_VALKEY_URL, PCM_POSTGRES_URL, PCM_INGRESS_DOMAIN, ANFS_SOURCES_HOME, ANFS_IMAGE_USER; rws CIM_*, VENTOY_DISK, PIKVM_MSD_IMAGE, ANFS_MACHINE_NAME; rjayroach: none.
  - Open: weasel's adapters' path (Needs the person), pug Q19 and pigeon Q14 (domain sessions), the sandbox's ANFS_SPACE (Needs the person), anfsd's `agm job new` without --space, RSM_REPORT/RSM_ENTRY/RSM_AUDIENCE not renamed.
- Plan written (job renames: kernel, extensions, anfs/anfs, runtime, sdk): pug's rename, its declarations and check, weasel's move, anfs migrate's steps, then pigeon's resolver; not merged without the person's go
- Built first (the person, 2026-12-28): pigeon, pug and weasel in one job once cowbell's step-9 helpers finish, before Quire's chain (hearth, anfs-vpwr0, waits on all three); the ui on anfs-model runs beside it.
- Reviewed again from the start (the person, 2026-12-28): Q1-Q14 answered; Q4 a and Q5 as pug (anfs-5q0ek) Q8 settled them; Q13 b (a command's scope on the command, nothing in package.yml; the rule that package.yml is for operations and configuration in kernel's AGENTS.md, 51e58e13). Build: with pug's rename and weasel, after cowbell's steps 8 and 9.
- The person (2026-12-28): when pigeon is taken up again, every question is reviewed again, answered ones included.
- The answers of 2026-12-28 to Q2, Q3, Q7, Q11 and Q12 settle the rule, not the name: where they say ANFS_SPACE, read 'the space variable', whose name and shape the environment-variable audit settles with Q4-Q6 (the person, correcting the coordinator).
