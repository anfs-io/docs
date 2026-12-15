---
status: complete
summary: Every step built. lib/anfs/record.sh is shared. ppm records who asked (by:), removes from its tracker, writes trackers atomically under a run lock, and has prune and a dependents guard. psm's record names its stack, keeps the address asked for and follows a moved skill. anfs stacks claim packages and skills and let go of them. The docs are updated.
started_at: 2026-12-14
completed_at: 2026-12-14
deviations: before: is kept for spaces, containers and machines, because their tools take no claims ("else unchanged"). anfs's migration of a before: false package uses a new env var, PPM_MISSING_BY=none. ppm remove -f now also overrides claims. Status is done, not verified: questions are open below.
---

## In the repos

core was changed in the worktree `~/work/records` (branch `records`) and fast-forward merged into
`main` (`20647a0..78e3c64`). The worktree and the branch are removed. Nothing was pushed. The
docs went the same way (`~/work/records-docs`).

| Commit | Step | What |
| --- | --- | --- |
| `06e0a11` anfs 0.5.0 | 1 | `lib/anfs/record.sh` and `tests/record.bats` |
| `de167ab` ppm 0.3.0 | 2, 3, 4 | `lib/ppm/by.sh` (new); installer.sh, packages.sh, implode.sh, move.sh, core.sh and bin/ppm changed; `tests/records.bats`; README "Who Asked" |
| `c0ae345` psm 0.3.0 | 5 | the record (by, asked, ref/version, re-resolved dir), the lock and atomic writes; psm AGENTS.md |
| `63ba160` anfs 0.6.0, ppm 0.3.1 | 6 | stacks.sh claims and lets go, and migrates old records; `PPM_MISSING_BY` |
| `4959bf6` | 7, 8 | AGENTS.md: a new "Records" section, plus Stacks, psm and the list key tables |
| `78e3c64` | (fix) | two helpers returned 1 under `set -e`; records.bats now runs the real `bin/ppm` |

### Step 1: `lib/anfs/record.sh`

- `anfs_record_lock` / `anfs_record_unlock` sit over files.sh's `anfs_lock`:
  - 75 when another run holds the lock through all 100 tries (10 s).
  - A child process of the holder passes, through the exported `ANFS_RECORD_HELD` (lock dir =
    pid): a hook or callback that runs the same tool does not deadlock.
  - Unlock removes only a lock this process took.
- `anfs_record_write` sits over `anfs_write_atomic` and makes the directory first.
- The `by:` helpers work on any YAML node:
  - `anfs_record_by`, `_claim`, `_unclaim`, `_set_by` and `_unclaimed`.
  - A node is a yq path. It may use `strenv(ANFS_RECORD_KEY)`.
  - A node with no `by:` reads as nobody, or as a default the caller gives (ppm passes `hand`).
  - A claim is one word. Anything else is refused with 64.
- No schema is shared.

### Step 2: ppm removes from the record

- `remover` was rewritten around `_remove_layers` and `_remove_layer`. Its old body is now
  `_remove_layer`, unchanged for a layer whose source is there.
- A tracker whose source has no package any more (`gone`) is undone from the tracker alone:
  - its links that still point where the package was (`anfs_unlink`);
  - its `links:` out of the tree, its resources, its brew deps and its backups;
  - its tracker, its callback, and the `package.removed` event.
  - No hooks run.
- A bare name takes only the installed layers, and runs only their hooks. Nothing installed prints
  `Not installed: <name>` (exit 0).
- `<source>/<pkg>` with a source behaves as before: its hooks run even when it is not installed.
  The plan names only bare names.
- `ppm list` has a new status, `gone`.

### Step 3: ppm writes safely

- Every tracker writer goes through `_tracker_write` (record.sh's atomic write):
  `meta_mark_installed`, `meta_add_resource`, `_tracker_add_file` and `_tracker_remove_file`.
  None writes with `>` or `yq -i` any more.
- One run lock, `$PPM_STATE_HOME/run.lock`, is taken in `cli_before_command` by install and prune
  (not with `-n`), remove, implode, move and `file *`. Another run gets 75 and a message. The lock
  is released by core.sh's EXIT trap.

### Step 4: ppm records who asked (`by:`)

- **Install.** `_ppm_by_plan` runs after `resolve_deps` and before the satisfied dependencies are
  dropped:
  - each layer of what was asked for gets `PPM_CLAIM` (`hand`, or `stack:<id>` from
    `--stack`);
  - each layer a resolved layer depends on gets `dep:<layer>` (a bare dependency means every
    layer).
  - Layers this run left as they were get their claims afterwards (`_ppm_by_apply_kept`).
- **`--stack` installs.** A name the stack asks for whose every layer is installed, at any version,
  is left as it is and claimed. Without that, `anfs install` would reinstall what is there, or
  upgrade an outdated package, which it never did.
- **Migration.** A tracker with no `by:` reads as `hand` (when it has a `version`; a resource
  seed's is nobody's). Adding a claim to it keeps `hand`, so nothing existing is pruned unasked.
- **Remove** (`_ppm_remove_decide`) drops the caller's claim. Who still asks is:
  - the claims that are left;
  - `dep:` claims count only while the dependent is installed;
  - every installed layer whose package.yml depends on it, recorded or not (dependents installed
    before `by:` existed).

  The result is one of:
  - Nobody else asks: the layer is removed.
  - Someone else asks: `keep   <layer>: still asked for by <who>`, and the tracker is rewritten
    with who is left (exit 0, as psm does).
  - A hand remove where only dependents are left: refused with `Not removed: <layer> is needed by
    <dependents> (ppm remove -f <layer> removes it anyway)`. Nothing changes and the exit is 1. A
    refusal is retried once the rest of the run has gone, so `ppm remove base app` works in either
    order.
  - `-f` removes it anyway and says who asked and what it breaks.
- A layer removed drops `dep:<layer>` from every tracker. `ppm move` renames its `dep:` claims.
- **`ppm prune [-n] [-y]`** removes layers nobody asks for, dependents first, after asking.
- **`-c`** is recorded as `config_only: true`:
  - A `-c` install over a full one does not set it, and a full install clears it.
  - `ppm show` prints `config only (-c)` and `Asked for by: ...`.
- **`ppm list --json`** has a new key, `by` (a list).
- `implode` removes everything whoever asked (`ignore_by`). A reinstall (`-r`) keeps the tracker
  and its `by:`.

### Step 5: psm's record

- `--stack` now takes a value: `--stack <source>/<stack>` records `stack:<id>`. The first named
  claim replaces a bare `stack` (from psm 0.2).
- `asked:` lists the addresses an entry was asked for by. `remove` finds an entry by its canonical
  address, an asked one, or its name.
- `psm list --json` has two new keys, `asked` and `ref`. anfs counts a skill under every address
  it was asked for by, which fixes the BACKLOG item "an intercepted stack entry reads as not
  installed".
- A linked skill's directory is re-resolved, not trusted. psm tries its address, then its bare
  name (another source):
  - `psm ls` shows `moved`.
  - `psm sync` unlinks the old place, records the new address (keeping the old one in `asked` and
    every claim), and links it.
  - `prune` no longer drops a link entry. It says `missing src  <addr>: still asked for by ...
    (psm remove <addr>)` and leaves it there.
- `ref:` holds the source's short commit for a linked skill. For an npx skill, `version:` is read
  from `~/.agents/.skill-lock.json`: `skillFolderHash`, else `version` (unverified, see below).
- Writes are atomic. A run lock, `$PSM_STATE_HOME/run.lock`, covers install, remove, sync, update,
  prune, implode and agents remove (75 when held).

### Step 6: anfs stacks

- **Install.** Packages and skills are installed once per stack resolved:
  `ppm|psm install -y --stack <q>` with that stack's whole closure, whether already there or not.
  The record gets `claims: true`, and its packages and skills have no `before:`.
- **Remove.** `anfs remove <q>` runs `psm remove -y --stack <q> ...` and then `ppm remove -y
  --stack <q> ...` for what the record holds and is still there. `STACK_REMOVE_KEEP` (implode's)
  is never let go of. The plan prints `let go packages ppm ... (stack:<q>: each removed once
  nobody else asks)`.
- **Spaces, containers and machines are unchanged.** They keep `before:` and the
  held-by-another-record rule.
- **Migration** (`_stack_migrate`) runs once per record that lacks `claims: true`, at the next
  `anfs install` or `anfs remove`:
  - a `before: false` package becomes the stack's alone: `PPM_MISSING_BY=none ppm install -y
    --stack <q> ...`, so `anfs remove` still removes it;
  - a `before: true` package keeps `hand` (`ppm install -y --stack <q> ...`);
  - a `before: true` skill also gets `psm install -y` (hand).
  - The record is then rewritten. If a tool fails, the record is left as it was and tried again
    next time.
- **Reading what is there.** `ppm list` is read with `--status=installed,outdated,gone`, and psm's
  `asked` addresses count.

### Step 7: the word

- The asker list is `by:` everywhere, and the docs say "asked for by". `claims.yml` keeps its name.
- record.sh's header and AGENTS.md "Records" say which is which.

### Step 8: docs

- **Core AGENTS.md:**
  - a new section, "Records (lib/anfs/record.sh)": a table of each tool's record, the record.sh
    API, the `by` vocabulary, and ppm's behaviour;
  - Stacks: the record example, the remove rule and the migration;
  - "psm: skills";
  - the `ppm list` and `psm list` rows of the key table;
  - Key Files and Lib Structure.
- **ppm README:** a new section, "Who Asked: Removing and Pruning".
- **psm AGENTS.md:** the record and the list statuses.

## Tests

Each run was `timeout 300 bats <file> </dev/null`, in a temp HOME with every XDG directory inside
it.

| File | Result |
| --- | --- |
| `packages/anfs/tests/record.bats` (new) | 9/9 |
| `packages/ppm/tests/records.bats` (new) | 25/25, after the last commit |
| `packages/ppm/tests/list.bats` | 10/10: the gone row and the `by` key were updated |
| `packages/ppm/tests/layered-deps.bats` | 15/15, after the last commit |
| `packages/ppm/tests/events.bats` | 7/7, after the last commit |
| ppm's backup, brew, callbacks, categories, confirm, extensions, login-shell, manifest, messages, move, plan | all passed (18, 3, 8, 9, 3, 3, 12, 17, 2, 7, 4), run before the last commit, which changed only two `return 0`s |
| `packages/psm/tests/skills.bats` | 24/24 (5 new; 3 updated for `--stack <id>` and prune) |
| `packages/anfs/tests/stacks.bats` | 38/38 (3 new; the tool-call expectations updated; the stubs skip `--stack <id>`) |
| `packages/anfs/tests/system.bats` | 8/8 (implode's expected calls updated) |
| `packages/anfs/tests/registry.bats`, `report.bats`, `skill.bats` | 69/69, 43/43, 11/11 |

Also run:
- An end-to-end run of the real `bin/ppm` in a scratch HOME: install, a refused remove, a stack's
  keep, prune, and the lock (75, then released at exit).
- After the merge, the live `ppm prune -n` on this Mac: "Nothing to prune: every installed package
  is asked for".
- A copy of this Mac's trackers through by.sh:
  - `ppm remove core/node` would be refused (needed by core/psm and stack/solana);
  - `core/podman` is needed by core/pcm;
  - `stack/ruby` is needed by cnfs/rails and stack/rails;
  - `core/pvm`, which is gone, would be removed from its tracker.

Not run: the full suites, cim, pmm e2e.

## On this machine

The code is live already: `~/.local/lib/{anfs,ppm}` and the tools are links into the core
checkout. Nothing in the real HOME was installed, removed or written by this job.

- **ppm.** There is nothing to migrate by hand. Every tracker here has no `by:`, so each reads as
  `hand`, and `ppm prune` finds nothing. A tracker gets `by:` the next time ppm writes it.
- **The first `anfs install` or `anfs remove` migrates `core/system`'s record.** All its packages
  are `before: true`. That run executes `ppm install -y --stack core/system core/anfs core/ppm
  core/pcm core/psm core/wsm core/podman core/node core/varlock`. Then:
  - All eight are installed, so they are left as they are, and each gets `by: [hand,
    stack:core/system]`.
  - Their installed dependencies get `dep:` claims (podman: `dep:core/pcm`).
  - The record gets `claims: true`, and the packages lose `before:`. The `core/ui` container keeps
    `before: false`.
  - Like any `ppm install`, the run first pulls sources older than 24 h and may run `brew update`.
  - A dependency of those eight that is not named and is outdated would be reinstalled, as ppm
    always does for dependencies.
- **psm.** There is no `skills.yml` here, so nothing migrates.
- **What changes for the person:**
  - `ppm remove node` is now refused, naming core/psm and stack/solana (it was silent).
  - `ppm remove core/pvm` now works (it did nothing).
  - `anfs remove system` would keep all eight packages (hand), as before.

To apply: nothing more is needed. To see it, run `ppm show core/node` ("Asked for by: hand"),
`ppm prune -n`, and `anfs install system -y`, which migrates the record and installs the two
skills `core/system` 0.1.2 asks for (03-skills).

## Open questions

1. **`before:` for spaces, containers and machines.** The plan says "`before:` is migrated and
   retired", and also "pcm and wsm if they take claims; else unchanged". They take none, so
   `before:` stays for those kinds only. Is that right, or should those kinds lose it too (then
   `anfs remove` would remove a container the person had before the stack)?
2. **`PPM_MISSING_BY=none`** is a new environment interface on ppm, used only by anfs's one-time
   migration. It makes a `before: false` package the stack's alone. The alternative is to accept
   `[hand, stack:<id>]` for those, so an old stack's `anfs remove` keeps its packages. Keep the
   env var, or drop it once the migration has run everywhere?
3. **`anfs install` now runs ppm and psm once per stack, with everything the stack names.** This
   is needed to record the claim on what is already there. Two side effects:
   - A bare-name package with a layer not installed gets that layer, where anfs used to skip it.
   - A stack with dependency stacks makes one call per stack. That is more output, and more ppm
     start-ups.
4. **`ppm remove -f` now also overrides claims.** Before, it meant "even when pre_remove objects".
   A hand remove of what only a stack asks for keeps the package with exit 0, as psm does. Should
   that be 1?
5. **psm prune no longer removes a link whose skill is gone** (the review's recommendation). The
   entry stays until `psm remove`.
6. **The npx `version` key** (`skillFolderHash`) is unverified (BACKLOG).

Out of scope, added to BACKLOG.md:
- ppm test files that do not restore bats's EXIT trap hide their failures.
- A resource handler's seed counts as installed.
- psm's npx version key.

Removed from BACKLOG.md, because this plan fixed them:
- "ppm's install record gaps".
- "A stack entry that psm intercepts reads as not installed".

## 2026-12-14: `hand` renamed `manual`

The person's claim value is `manual` now (decided 2026-12-14), in core 74ffb7d (anfs 0.6.1, ppm
0.3.2, psm 0.3.1): ppm's trackers, psm's record, lib/anfs/record.sh, the messages and `--json`. A
`hand` written before the rename reads as `manual` and is written back as `manual` (tested in
record.bats, records.bats, skills.bats).

## 2026-12-14: open questions answered (the person)

- 4: a manual `ppm remove` that leaves a package other claims still ask for exits 0 (kept).
- 5: `psm prune` lists dead links and removes them after asking (BACKLOG).
  Built in core 31ee4b4 (psm 0.3.2): `dead` entries (no source has the skill by address or name;
  a moved one stays sync's) go whole with their claims and links; `-n` says, `-y` does not ask.

## 2026-12-14: tools stay stack-blind (the person)

"None of the tools should be aware that there's such a thing as a stack. The stack's job is to
iterate over all the resources and invoke the proper tool." So:

- `--stack <id>` (ppm, psm) becomes **`--by <claim>`**: an opaque label the tool stores and
  matches on remove, never parses (`stack:core/system`, `space:<id>`, `package:<pkg>`, `onboard`;
  default `manual`; ppm's own `dep:<pkg>` unchanged). Only the caller knows what its label means.
- ppm's stack-only behaviour (`_drop_satisfied_deps`: a `stack:` claim leaves an installed name
  as it is) becomes a general flag, **`--if-missing`**, which anfs passes for stacks.
- The `<source>/<name>` validation of `--stack` goes; a claim is any non-empty string.
- Later, separately: wsm may call `psm install --by space:<id>` for a space's skills (revisits
  03-skills' open question 2: one record of every skill install).

Built in core c61d71d (ppm 0.6.0, psm 0.5.0, anfs 0.10.2): `--by <claim>` on ppm and psm install
and remove (any non-empty word of the record's characters; no `--stack` alias), ppm
`--if-missing` (psm has no equivalent: installing again only puts links back), anfs passing
`--by stack:<id> --if-missing` (psm: `--by stack:<id>`) and `--by stack:<id>` on remove. psm
no longer swaps psm 0.2's bare `stack` claim itself: anfs's one-time migration drops it with
`psm remove --by stack`. Tested in records.bats (an arbitrary `space:x/y` label, `--if-missing`
with the manual claim, a `stack:` label without it installs again), skills.bats, stacks.bats.
