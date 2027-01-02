---
type: item
id: anfs-40k7
title: "wsm repo push: accept a space spec (cnfs/) like repo list; hint for a bare id with no repositories"
kind: bug
state: done
unit_id: rrj1q1u17g
created_at: "2026-10-23T14:00:00+08:00"
closed_at: "2026-10-23T14:00:00+08:00"
---

Status: fixed in core 589bacf (2026-10-23)

Package: `core/wsm`

Feature request (wsm 0.10.0): `wsm repo push` should take a space spec, as `wsm repo list` already does.

**Today:**
- `wsm repo list cnfs/` lists every repository under the cnfs spaces.
- `wsm repo push -n cnfs/` fails with `wsm: no repository 'cnfs/' (wsm repo ls)`. push accepts only exact repository names (`cnfs/partitia/partitia`) or `--all`.
- `--all` spans every space: on this machine `wsm repo push -n --all` would also push 80 commits in anfs-dev's `docs`. Pushing "everything in this project" has no safe scoped form.

**Requested:**
1. `wsm repo push [--all] [-n] [spec|repository]...`. Each argument is an exact repository name (as `repo list` prints it) or a space spec resolved exactly as `repo list` resolves it: an id like `cnfs/partitia` (that space), or a prefix ending in `/` like `cnfs/` (every space below it). Push the repositories that are ahead of their upstream; `-n` shows what would be pushed, as today.
2. Keep the existing spec semantics (bare id = that space, trailing `/` = the subtree), consistent with `install` and `list`. Add a hint for the common mistake: a bare id naming a space with no repositories of its own, whose children have some (`wsm repo list cnfs` prints nothing today), should say `no repositories in space 'cnfs'; did you mean cnfs/?` rather than nothing or an error.

Use case: after a working session across cnfs/partitia, cnfs/appwork and cnfs/apps (testbed, showcase), `wsm repo push cnfs/` pushes exactly that project's repositories.

## What was expected

wsm repo push -n cnfs/ pushes the repositories under the cnfs spaces that are ahead of upstream

## What happened

wsm: no repository 'cnfs/' (push accepts only exact repository names or --all, which spans every space)

## Steps to reproduce

wsm repo list cnfs/   # works; wsm repo push -n cnfs/   # fails

## Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 076e5b0 | dirty |
| rws | 43a125f | dirty |
| user | 710b294 | dirty |
| stack | 4cdcf1b | clean |
| core | f54fb97 | clean |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.2 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.4.0 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.1 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

Recent failures in the log (~/.local/state/anfs/anfs.log):

```
2026-10-23T00:13:11-0400 wsm[74868] error: no repository 'cnfs/' (wsm repo ls) (exit 1)
2026-10-23T00:13:11-0400 wsm[74868] start: 74868-1792728791 repo push -n cnfs/
2026-10-23T00:13:11-0400 wsm[74868] end: 74868-1792728791 1
```

- core `packages/anfs/tests/rpc.bats` line 193: a bare `! grep -q '"tool":"anfs"'` can never fail
  a bats test, so that watch assertion checks nothing (found in records/anfs-7mfd-watch-loop.md; the
  new test there counts instead). Grep the suites for other bare `! cmd` lines.

- Space ids (agents/01): only anfs-dev has one. To do by hand: `wsm id --new` for anfs-admin,
  lgat/*, roteoh, rws, user/evals (each commits in its own source repo; user and rws are the
  person's); cnfs/* asked of the cnfs session.
  **Needs the person:** `wsm id --new` in user and rws (their own sources).

- If beads + firstmate + herdr are adopted (a big if, 2026-10-23): compare and contrast them with
  the agents unit (beads vs work items/records, firstmate vs dispatch/supervision/approvals,
  treehouse worktrees vs `anfs work` jobs), as a learning exercise first. Not before the original
  agents plan is done.

- core `rpc.bats` "a group's list is a read" failed once in the full suite during agents/03 (passed
  12 reruns, 8 in parallel): flaky, not tracked down.
- ppm, pmm, wsm and psm emit no events yet, so anfs-ui shows their changes made in a terminal
  only at its 5-minute reconcile (agents/03). A follow-up plan: emitters in those tools.

- anfsd, smaller findings from `../AGENT-NATIVE-REVIEW.md` (F8, 2026-10-24), to fix when they bite:
  per-scope token buckets don't isolate scopes (`limiter.Wait` runs inside one batch, so a
  flooding scope stalls shipping for all); the report sink's `MaxAckPending: 1` with nak delays
  up to 5 minutes lets one failing event hold up all rendering for about 12 minutes; a consumer
  deleted and recreated with `DeliverNewPolicy` skips the gap (deliver from the last-known time
  instead, the `stale` guard makes it safe); `runs/`, the supervisor's in-memory indexes and the
  month files grow without limit (retention, AGENT-NATIVE's open question 1).
- An event catalog, `anfs events types [space]` (review §4.5): the types packages declare plus
  those seen in the log, each with its last-seen time and an example, so an agent landing in a
  space knows what is on the bus.
- Harness definitions as package YAML (review §4.6: argv template, permission mapping, summary
  extraction), so a new harness is a ppm package, not an anfsd release. Revisit when a harness
  changes its command line.
- The flexibility acceptance test (review §4.1, AGENT-NATIVE principle 9): a second, non-anfsd
  consumer (Pi Durable or Firstmate) handling one space end to end, with 02d's dispatcher-off
  switch and no core change. Roadmap, not the next slice.

- [ ] **A package.yml that is not valid YAML passes its package tests** (2026-12-12): stack/herdr-app shipped `description:` with an unquoted `: ` and its 8 bats passed; ppm then refused it at install. Same as op's description earlier. A check in the package tests helper (or a stack-wide `yq` lint of every package.yml) would catch it.

- **Done** (stack `42f2d43`, cim 0.4.1): **cim's bats tests leak ssh-agents** (found 2026-12-14): tests 17–20 and 48 (`sites/<site>/agent.sock`
  under the bats temp dir) start `ssh-agent -a` and never kill it; three runs left 15 orphans
  (reparented to launchd) and kept the cli/03 agent's task looking alive for 2 h after it finished.
  Cause: the teardown globbed `$CIM_RUNTIME_DIR/*/agent.pid`, one level short of
  `sites/<site>/agent.pid`, so it never matched. Fixed: `tests/helper.bash`'s
  `cim_test_reap_agents` (teardown) stops every `ssh-agent -a` under the test's temp dir and the
  test's `SSH_AGENT_PID`; a last guard test fails if any is left under the run's dir. cim:
  `cim site agent --stop` finds the agent by its socket (not only `agent.pid`), and a stale
  agent is stopped before another starts. Before: 7 left a run and bats hung to its timeout;
  after: none, and the suite exits in about 70 s. macOS failures unchanged (81 of 115).

- **Done** (core `a03c420`, ppm 0.11.1): **ppm restores stale backups on remove** (found 2026-12-14, `ppm remove stack/op`): it "restored
  your original" `~/.config/zsh/op.zsh` and `~/.config/zsh/ssh/op.zsh`, which were dangling links
  into the pre-anfs `~/.local/share/ppm/pde-ppm/` (backed up 2026-09-23). A backup that is a
  dangling link (or a link into a source that no longer exists) should be dropped, not restored,
  with a note. Removed by hand. Fixed: remove and implode drop (`_backup_stale`) a backup that is
  a link pointing nowhere from where it was, or a link into the sources (ppm's own), with the note
  `Dropped the backup of ~/<path>, not restored: <why>`; the restore notes say `~` again (bash 5
  expanded `${p/#$HOME/~}`). Tests: `packages/ppm/tests/backup.bats`.
- **Done** (core `a03c420`, psm 0.5.2): **psm's removal callback notes every gone package** (same run): `core/psm: stack/op is gone, so
  its agent is unknown; unlink its skills with: psm agents rm <agent>`, though op never declared
  `meta.agent`. When the package.yml is gone, psm should compare its recorded agents with the
  installed packages that still declare them, and say something only when an agent is left
  without a package. Fixed: the callback records the installed packages' agent ids
  (`$PSM_STATE_HOME/agents`: each install run with an agent package, every remove run) and, for a
  gone package.yml, notes only a recorded id no installed package declares now (`<id>: no
  installed package declares this agent now (<pkg> is gone); unlink its skills with: psm agents
  rm <id>`). Until the first such callback on a host there is no record, so nothing is said.
  Tests: `packages/psm/tests/skills.bats` (callback).
- **wsm → psm `--by space:<id>` waits for the person** (found 2026-12-15, ROADMAP Now step 3).
  Decided 2026-12-15: part of chorus's revision, with psm's space scope (`../units/chorus.md`
  decision 14). Was:
  wsm never calls psm. A space's source skills are linked by wsm itself through
  `lib/anfs/skill.sh` and its npx skills go to the skills CLI in the space's directory; psm is
  user-scope only. records/anfs-h33f-records.md decided "a space's skills stay out of psm's record (wsm's
  links are its state)" (plan, decision 5), and records/anfs-6jk9-skills.md' open question 2 ("keep it as
  built, or change that?") is unanswered. The log's "wsm may call `psm install --by space:<id>`"
  needs psm to gain a project scope (a space's directory) and a record per scope first: the
  person's call. `anfs tool check wsm` already passes `calls` (ok) and `claims` (skip: no
  record.sh).

- **Review the ISO decision later** (the person, 2026-12-15: "good enough for now"):
  `../units/catalog.md` decided 3 keeps the ISO catalog as data in sources, `iso` in core/anfs
  (pmm, ventoy and cim use its store), the local catalog in `~/.config/iso/`. Revisit whether ISOs
  should be a kind after all (a lifecycle: pull, prune, claims by image), and where `iso` belongs.

- **Done** (stack `990fac5`, cim 0.5.0: each member's own saved `-target` plan, applied as saved,
  refused when it holds what the confirmed plan did not; `../notes/cim-eval.md` "Done"): **cim: a multi-member apply runs other than the confirmed plan** (found 2026-12-15,
  `../notes/cim-eval.md`): `sh/cmd/layered.sh:247-262` runs `-target` applies with `-auto-approve`,
  then a full apply with `-auto-approve`, not the saved `tfplan`, so a destroy can pass that the
  person never saw. Not yet hit (no network/services entry applied for real); fix before the first
  real network apply (e.g. the vyos pair): apply exactly the confirmed plan, or confirm per member.
- **Done** (stack `990fac5`, cim 0.5.0: entry, group_vars of all/role/os, host_vars, cim's version
  and plays): **cim: a host's fingerprint is its `hosts.yml` block alone** (same eval): a change to its roles,
  group_vars or cim's version never marks the host `changed`.

- **What the 2026-12-15 cleanup (core 3fc21a7, stack 2f0d62b, anfs-dev d76ad41, events
  52d7319) left**:
  - pmm `image-build.bats` 9 never ran (bats: "Executed 10 instead of expected 11", the same on
    main): a bare `cmd_image_build` in the test's own shell ended bats' run of it, unreported; under
    `run` it showed prune asks now (`-y`). Fixed in the test. Other tests that call a command bare
    (not under `run`) may hide the same; not surveyed.
  - `pmm run -h` is still 27 lines (H1's 25): `--size` replaced `--profile`, no line added.
  - anfs-io/events' REGISTRY.md says "The types are core's `ANFS_EVENT_TYPES`
    (`lib/anfs/events.sh`)": core has no such list now (anfs_publish takes any short type). Fix
    the sentence with the next registry change.
  - ~~anfs `settings.bats` 3 fails at main (pcm reads `PCM_FILE`, pcm.env does not document it; from
    machines/07): pcm's.~~ Done (core 73fe8e0, pcm 0.12.1: `PCM_FILE` under pcm.env's Internal).
  - The person: `~/scratch/vm-mac/pmm.yml`'s `profile: medium` is now a validate error: make it
    `size: medium`. A `~/.config/pmm/machines/profiles.yml` of their own would be `sizes.yml` (none
    exists on this Mac).

- **cim: what 0.5.0 left** (2026-12-15, `../notes/cim-eval.md` "Done"):
  - ~~register `io.anfs.site.applied`, `site.failed`, `site.blocked` in `events/REGISTRY.md`~~
    (done, anfs-io/events 52d7319, v1.2.0, untagged: a Sites section, three examples, the
    manifest, SPEC.md's version, CHANGELOG; `tools/check --no-schema` passes, the schema half not
    run: check-jsonschema is not on this Mac. Not pushed. core vendors 1.0.0 in
    `packages/anfs/tests/fixtures/events-spec/`: copy the newer examples once the person tags);
  - ~~`anfs tool check`'s `claims` row fails cim~~ (done, core 3fc21a7, anfs 0.25.3: the row
    looks at the use of claims in the tool's own code: record.sh's `by:` functions or its
    claim-word check, `CLI_OPT[by]`, a declared `--by`; sourcing record.sh for the lock is `skip`.
    tool.bats has the lock-only case. Not rerun on cim itself: no cim on macOS);
  - ~~`record.sh` needs files.sh but does not source it~~ (done, core 3fc21a7: it sources
    files.sh when `anfs_lock` is not defined; record.bats has the record.sh-alone case);
  - cim still prints its `$ cmd` lines and the toolchain line itself (not `anfs_run`);
  - drift in `verify` (`tofu plan -detailed-exitcode`) and the eval's other risks (status renders
    run directories as a side effect) are untouched;
  - the out-of-scope items wait for the person: tenant layer, kinds' output contracts, sites on
    the lookup library, deploy/metal/ctm, the node and cluster plays.

- **Done** (core `c4f4e69`, pcm 0.12.0), each finding: (1) validate refuses a variable in
  another's default, naming the line (podman-compose half-expands it anywhere, not only in
  volumes: `E: ${A:-${B}/y}` becomes `${B/y}` silently); up and run validate, so they refuse it
  too. (2) run builds a missing `build:` image first through `anfs_run` (the run's log, `-v`
  shows it), and starts siblings the same way. (3) podman compose's `Error: executing ...: exit
  status N` is dropped from run's stderr; the exit stays the command's. (4) `pcm build
  [service...]` added: a passthrough to compose build, resolved as up. (5) Compose's semantics
  keep a built image that `image:` names, so the behaviour was right and the message wrong: remove
  now names each built image, deleted or kept (with the `podman rmi` for it); it also deletes the
  unnamed ones when the service is already down, which it did not. (6) the 77 was not a bug: the
  log's two 77 runs were `remove cim-tests/cim` without `-y` (cli.sh logs `-y` as given; the next
  run, with it, ended 0). All checked against a throwaway project with real podman. Left: on a
  project's first `pcm run`, podman-compose prints the new pod's id on stdout (its `pod create`),
  mixed with the command's output. Was:
  ~~**pcm, found running cim's tests as a project**~~ (2026-12-15, pcm 0.10.0 then 0.11.0, macOS,
  podman-compose 1.5.0; not filed: `anfs report` goes to GitHub and asks):
  - `pcm validate` passes a volume source with a nested default (`${A:-${HOME}/x}`) that
    podman-compose cannot parse; `pcm run` then prints podman-compose's Python traceback
    ("volume [...] not defined in top level");
  - `pcm run` streams the whole image build (podman build) at default verbosity;
  - `pcm run` of a command that exits non-zero adds `Error: executing .../podman-compose -p ...
    run ...: exit status 1` (the whole command line) to a normal failure; the exit is passed on;
  - no `pcm build`: a project's `build:` is built only by `run`/`up`;
  - `pcm rm -y <project>/<service>` says it removes "the ones compose built" but leaves the image
    built from `build:` when the service also names `image:` (`localhost/cim-tests:latest`); once
    it exited 77 with `-y` (seen in pcm's log), not reproduced.

- **Done** (cnfs `f71ab31`, rails 0.1.8; `../notes/cnfs-review.md` "Done"): ~~**cnfs: the
  tool-check fixes and a help polish**~~ (`../notes/cnfs-review.md`, 2026-12-15; after
  machines/08 merges, which updates cnfs for `pcm bind`): the help test (cli/03's group form),
  `package.yml` description, `CNFS_CD_FILE` declared, help width; then the help polish (one-line
  summaries, sections with the app's steps, settings out to a topic, topics, examples, `next:`).
  Done from anfs-dev's side; the agent that uses cnfs never changes it.
- **cnfs later** (same review): an app's services as a pcm project file; secrets through vsm;
  `--json`/detail views; cnfs in `anfs tool check`'s survey.

- **Push the sources and docs** (2026-12-15, `../notes/multi-machine.md`): core, stack, anfs-dev,
  docs and cnfs are far ahead of their remotes. cnfs 0.1.9 calls `pcm bind` (core's pcm 0.11), so
  core, stack and cnfs go together; the other machine then runs `anfs src update`. Waits for the
  person (an unlocked ssh agent, and their go).

- **Push credentials: options to discuss** (`../notes/push-credentials.md`, 2026-12-15, not
  decided): 1Password's agent loosened, a token, a token through fnox, or a machine user with a
  key per machine (keychain, Secret Service, a file or the TPM on headless Linux).
