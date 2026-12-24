---
type: item
id: anfs-8uxg
title: "Install state: ppm's trackers, psm's record, and who asked"
kind: plan
state: ready
unit: catalog
alias: [slipper, resources/04]
created: 2026-12-14
objective: "Decide whether psm should record what it installed the way ppm does, after judging whether ppm records it well"
v1_status: "review"
---

# 04 — Install state: ppm's trackers, psm's record, and who asked

The person's question (2026-12-14): psm now keeps an install record (`$PSM_STATE_HOME/skills.yml`,
plan `03-skills`). Should psm store its installed state the way ppm does, ppm being the most
mature tool? First establish whether ppm does it well.

Read-only review: code at core `7d58e0c`, the trackers on rjayroach's Mac. Line numbers are in
`packages/ppm/home/.local/lib/ppm/` unless another path is given.

## Verdict, in short

- **ppm records placement well and intent not at all.** Its trackers say exactly what was linked,
  which links point out of the tree, which brew formulas/casks ppm itself installed, and what
  resource handlers made. That part is careful, tested and survives a move between sources.
- What a tracker does not say is **why the package is there**: asked for by hand, pulled in as a
  dependency, or brought in by a stack. So ppm has no orphans, no prune, and no guard against
  removing what another package depends on.
- **Remove is driven by the sources, not by the record.** A package whose resource is gone or
  renamed cannot be removed (only `implode` can).
- **Trackers are written non-atomically and with no lock.**
- **psm's new record is ahead of ppm on intent** (`by:`) and behind on detail (no version, a kind
  instead of an identity in `by:`).
- **Recommendation**: do not copy ppm's layout into psm. Align both on a small common contract
  (envelope keys and a claims vocabulary), with shared helpers in `lib/anfs`. Fix ppm's intent and
  durability gaps first, because ppm is the tool the others would copy.

## 1. ppm's install state, precisely

### Where

| File | What | Written by | Read by |
| --- | --- | --- | --- |
| `~/.local/state/ppm/installed/<source>/<pkg>.yml` | the tracker: one per installed **layer** | `meta_mark_installed` (packages.sh:303), `meta_add_resource` (:358), `_tracker_add_file`/`_tracker_remove_file` (:440, :452), `ppm move` (move.sh:93, a `mv`) | almost everything: `meta_is_installed`/`_installed_version`/`meta_installed_*` (packages.sh:397-437, :528), `ppm list`, `_drop_satisfied_deps`, `unstow_package`, implode, `anfs report diag`, onboard |
| `installed/protected.yml` | `$HOME`-relative paths `ppm file protect` detached | file.sh | `_reset_skip_file` (installer.sh:844): never re-linked |
| `installed/claims.yml` | file claims (`ppm file claim`: file → claimant, owner) | file.sh | file.sh, move.sh. Not present on this Mac. Not "who asked" (see the naming note below) |
| `~/.local/state/ppm/backup/{files/,manifest}` | what `-f` moved aside (`repo/pkg<TAB>path`) | `_backup_file` | `_backup_restore` on remove/implode |
| `~/.local/state/anfs/callbacks/ppm.yml` | callback registrations, keyed `repo/pkg` | `anfs_callback_register` | ppm after each run |
| `~/.local/state/anfs/stacks/<source>/<stack>.yml` | anfs's stack record: the only place a stack's claim on a package lives | `stacks.sh` | `anfs remove`, `anfs list` |

### The tracker's keys

```yaml
version: 0.1.9                       # package.yml's at install ("unknown" if none)
installed_at: "2026-12-12T06:45:44Z" # rewritten on every install
files: ["..."]                       # links made, $HOME-relative; a directory link is one entry
links: [{dest: "...", src: "..."}]   # links out of the tree (links: {src})
installed_deps: {brew: [...], cask: [...]}  # what ppm installed, never what was already there
resources: {<key>: [paths]}          # declared-resource handlers' records
```

On this Mac there are 50 trackers: 41 have `version, installed_at, files`, 3 also have
`installed_deps`, and 5 have only `version, installed_at`. None has `links` or `resources`.
Copies (`files:`) are deliberately not recorded. There is nothing about the source's commit, the
platform, the flags (`-c`), or who asked.

### Who asked: not recorded

- **By hand vs. as a dependency.** Identical trackers. `resolve_deps` installs a dependency with
  the same `install_single_package` as a named package.
- **A stack.** Only anfs's stack record holds it: `{kind, resource, from: <stack>, before}`. The
  `before: true` flag is anfs's guess that the person had it already. ppm never sees a stack's
  claim.
- **Layering** is recorded implicitly: one tracker per layer (`stack/git`, `rjayroach/git`,
  `rws/git`), and a lower layer's link that a higher one replaced is dropped from the lower
  tracker (installer.sh:769). This works, and is tested (`layered-deps.bats`).
- **brew/cask dependencies** are the one place ppm reference-counts. `_dep_recorded_by_ppm`
  (installer.sh:567) keeps a formula recorded across packages, and `_dep_needed_elsewhere` (:580)
  removes it only when no other tracker records it and no installed package declares it. This is
  the model the rest lacks.

### Removal, orphans, prune

- `ppm remove` (`remover`, installer.sh:251) resolves each name **through the sources**
  (`find_package_dirs`). It then runs `pre_remove`, unlinks (from the tracker's `files`, falling
  back to the manifest, falling back to the whole `home/` tree: :819), runs the remove hooks,
  undoes the resources, removes ppm's brew deps, restores backups, deletes the tracker and drops
  the callback.
- **There are no orphans and no prune for packages.** A dependency stays forever after its
  dependents go (`anfs remove` of a stack that installed `stack/rails` leaves `ruby`, which no
  record anywhere names).
- `ppm implode` is the only record-driven path. It orders by `depends:` (`_implode_order`), and
  a tracker with no package left is undone from its `files` (`_implode_orphan`, implode.sh:117).
  Then it sweeps every link into the sources that no tracker knew of.

### Drift (record vs. disk)

- **Version only.** `ppm list` is `installed` or `outdated` (packages.sh:511), comparing the
  tracker's `version` with `package.yml`'s. Nothing in a list checks the links.
- `ppm install -n` (`plan_package`) is the file-level check: `keep`, `missing`, `replace`,
  `other`, `conflict`, per path. It is on demand, per package.
- `meta_cleanup_stale` (installer.sh:601) removes links a new version no longer ships, on install.
- The one-link rule (`links: [<dir>/]`) avoids most drift for directories: new upstream files
  appear without a reinstall.
- This Mac: no file drift found (every tracked link resolves into its own package). 14 trackers
  are `outdated`, and `core/pvm` has no source any more. `ppm list` calls it `installed`.

### Surviving a move or a rename

- **A move between sources**: handled. `ppm move` (move.sh) refuses unless every tracked link is
  still the package's, unlinks, moves the tree with history, `mv`s the tracker to
  `installed/<to>/` unchanged, relinks, and renames claims, the callback and the backup owner.
  Tested (`move.bats`, 7 tests).
- **A rename, or a package deleted from its source**: not handled. The tracker is stranded under
  the old name. `ppm list` shows it as `installed`, `ppm remove` cannot reach it (gap 2 below),
  and only implode undoes it.

### Locking and concurrency

None. There is no lock around `ppm install`/`remove`, and the tracker is written with `{ ... } >
"$tracker"` (packages.sh:351). A crash mid-write leaves a truncated tracker that still counts as
installed. `lib/anfs/files.sh` already has `anfs_lock` and `anfs_write_atomic` (used by
report.sh and lease.sh); ppm uses neither. Most runs are from one terminal, so the risk is low
today, but anfsd dispatch and the toolkit API (`anfs rpc` runs writes) make concurrent runs
possible.

### Tests

These exist: tracker quoting and reading old unquoted trackers (`backup.bats:244`, `:251`);
`unstow_package` with and without a tracker (`:221`); `meta_cleanup_stale` (`:234`);
directory-link and `src:` entries in the tracker (`manifest.bats:84`, `:156`, `:239`); a gone
package listed (`list.bats:98`); the move suite; events on install/remove/implode, a gone package
included (`events.bats:116`).

There are no tests for:
- `ppm remove` of a gone package;
- removing a package something installed depends on;
- an interrupted tracker write;
- concurrent runs;
- `-c` installs as recorded.

## 2. Judging ppm

**Strengths**
- The tracker is the authority for unlinking (not the manifest, which may have changed), so a
  package that changed shape removes cleanly.
- brew/cask reference-counting that never touches software the person installed themselves.
- Declared-resource records survive the tracker rewrite, and their keys come from the tracker,
  not package.yml, so removal works after the package is gone.
- Moves between sources are atomic in effect and keep the tracker.
- Per-layer trackers make layering visible and removable layer by layer.
- Names are quoted (any file name round-trips).
- Per-item files: one bad tracker affects one package, and `ls installed/*/` is the inventory.

**Gaps and bugs**

1. **No intent.** Nothing says hand vs. dependency vs. stack (packages.sh:303-352). This leads to:
   - no `ppm prune`/autoremove of dependencies nobody needs;
   - `anfs remove <stack>` removes a package the person also asked for by hand after the stack
     installed it. anfs's `before` is decided once, at the stack's install, and a later
     `ppm install` by hand records nothing.
2. **Remove is source-driven.** `matches=$(find_package_dirs "$pkg") || continue`
   (installer.sh:257) silently skips a package whose resource is gone or renamed: `ppm remove
   core/pvm` would print nothing, change nothing and exit 0. The same loop runs every layer the
   sources have, installed or not. A bare `ppm remove git` runs `rws/git`'s hooks even when that
   layer was never installed, and adds it to `PPM_REMOVED` (:300), so callbacks hear of a removal
   that did not happen. (`package.removed` events are guarded; callbacks are not.)
3. **No reverse-dependency check on remove.** `ppm remove node` (or `anfs remove` of a stack
   that listed it) removes what `core/pcm` depends on, without a word. Only implode orders by
   `depends:`.
4. **Non-atomic writes, no lock** (packages.sh:351, :362). `meta_add_resource` seeds `{}` before
   the real write (:362). If the install dies between them, the result is a tracker with no
   `version` that `meta_is_installed` counts as installed and `_installed_version` reads as `?`.
5. **Currency is the version alone.** `_drop_satisfied_deps` (installer.sh:107) skips a
   dependency whose version matches. A local edit without a bump, say a new file in a package
   without a directory link, is never linked for a dependency. The pre-push hook bumps versions,
   but unpushed and worktree changes are not bumped.
6. **`-c` is invisible.** A config-only install (no brew, no hooks) writes the same tracker as a
   full one (installer.sh:186, :245). `ppm list` says `installed` while the software is missing.
7. **A gone package reads as `installed`** (packages.sh:513-523: an empty source version falls to
   `installed`). It should be its own status (`gone`, as psm's `missing src` and pmm's `orphan`).
8. **Naming**: `claims.yml` in ppm means file ownership (`ppm file claim`), while psm's "claims"
   (`by:`) mean who asked. One word, two meanings, in the same STATE tree.

## 3. psm's new record (`$PSM_STATE_HOME/skills.yml`)

- **Where**: one file for every user-scope install. It does not exist on this Mac yet: nothing
  has been installed since 0.2.0.
- **Keys**, per entry in `skills:` (psm:119-159):
  - `address` (canonical: a source skill's `<source>/<name>` even when given as an npx address);
  - `name` (`*` for a whole npx repo);
  - `how` (`link`|`npx`);
  - `scope: user` (always);
  - `dir` (link: the absolute directory in the source checkout) or `repo` (npx);
  - `by` (a set of `stack`, `hand`);
  - `installed_at` (kept from the first install).
- **Writers**:
  - `_rec_put` on a successful install (adds the claim);
  - `_rec_unclaim` on remove (drops one);
  - `_rec_del` when nobody is left, or on prune of a `gone` link.
  - Each is a `yq -i` read-modify-write of the whole file. yq writes a temp file and renames, so
    a single write is atomic, but two runs lose an update. There is no lock.
- **Readers**: `_rec_rows` for `ls`, `sync`, `remove`, `prune`, `agents rm`, `implode`. `anfs`
  reads it only through `psm list --json` (`skill`, `status`).
- **Who asked**: `by: [stack, hand]`. `anfs install` passes `--stack` (stacks.sh:474) and `anfs
  remove` passes `remove --stack` (stacks.sh:579). A skill both a stack and the person asked for
  stays until both let go (`skills.bats:199`). `stack` is a kind, not an identity: which stack
  holds it is anfs's record, and two stacks holding one skill are one `stack` claim. That works
  only because anfs never calls `psm remove --stack` while another stack record holds the skill
  (stacks.sh:549), so psm's `stack` mirrors "some anfs record holds it".
- **Removal/orphans**: `remove` drops a claim and uninstalls only when `by` is empty. `prune`
  removes `gone` links (the record's `dir` no longer exists) and npx skills **nobody recorded**
  (`unrecorded`). That is psm's orphan rule, and it is about npx copies the record doesn't own,
  not about skills nobody asks for (a record entry always has a claim).
- **Drift**: per entry, from disk on every `ls`. A link is `ok`, `partial`, `missing`,
  `replaced` or `missing src`; npx is `ok`, `missing`, `waiting` or `unknown`. This is
  better than ppm's version-only list.
- **Move/rename**: `dir` is an absolute path. A skill moved to another source, or renamed, reads
  `missing src`, and `prune` deletes the entry, which silently drops a stack's or the person's
  claim. There is no `psm move`. A source alias renamed changes the path too.
- **Tests**: `psm/tests/skills.bats` (19). Claims, interception, `ls` states and prune are
  covered. Nothing covers concurrency or the moved-skill case.
- **Scope**: wsm's space skills are not in it (03-skills open question 2). `scope:` is a
  constant.

**Gaps**:
- (a) `by:` loses which stack, and will need identities for package-attached skills (step 5:
  `package:core/pcm`).
- (b) `dir` duplicates what the address derives, and goes stale on a move.
- (c) No version or ref for what was linked (a source skill has no `version`; the source's commit
  would do).
- (d) No lock.
- (e) The address recorded is the canonical one, not the one asked for: the BACKLOG item "a stack
  entry that psm intercepts reads as not installed".

**Found while reading (not about the record; BACKLOG)**: core's `packages/psm/package.yml` at
`2434d00` is **invalid YAML**. Its `description:` holds `: ` unquoted ("...at the user scope:
source skills linked..."), so `yq` refuses it. `ppm list` warns "skipping unreadable", `ppm show
core/psm` prints only its name, and `ppm install core/psm`/`anfs install system` will refuse it
("invalid package.yml, not installed"). Quote the description.

## 4. The other tools, for context

| Tool | Records what is installed as | Who asked |
| --- | --- | --- |
| pcm | podman labels on the containers themselves (`io.pcm.id`, `io.pcm.name`, `io.pcm.source`, `io.pcm.oneoff`, `io.pcm.snapshot`), plus `state/containers/<name>/state.env` for fetched secrets | none |
| pmm | `state.yml` per machine beside its disk (image, build key, settings, project `file:`), `meta.yml` per image build, `state.yml` per network; orphans derived (`mach_orphan`) | none (a project's file is the nearest thing) |
| wsm | no record: a space is installed when its `space.yml` link exists; links are the state | none |
| anfs stacks | `state/anfs/stacks/<source>/<stack>.yml`: `stack, version, installed_at, build, resources[{kind, resource, from, before}]` | the stack (`from`), and `before` as "the person had it" |

**Are stack claims recorded consistently?** No. A stack's claim is in anfs's record for every
kind. psm records it a second time, as a bare `stack` in `by:`. ppm, pcm, pmm and wsm do not.
"By hand" is recorded only by psm (`hand`). For the rest, anfs infers it once as `before: true`
and never updates it. So the same situation, a stack installs X and then the person asks for X
by hand, protects a skill on `anfs remove` and does not protect a package.

## 5. Recommendation

1. **Don't make psm copy ppm's tracker layout.** ppm's strength is the placement detail (files,
   links, deps, resources), and psm already has its equivalent (`how`, `dir`/`repo`, links
   checked live). ppm's weakness, intent, is the part psm got right. Copying would be a step back.
2. **Align on a contract, not a storage format.** Every tool's record of an installed thing has
   the same envelope:
   - `id` (as its list prints it);
   - `version` (or `ref`: the source's commit for something live);
   - `installed_at`;
   - `by: [...]`.
   Then each tool adds its own placement keys (ppm: `files`, `links`, `installed_deps`,
   `resources`; psm: `how`, `repo`; pmm: its `state.yml`).
3. **One claims vocabulary, with identities**: `hand`, `stack:<source>/<stack>`,
   `dep:<source>/<pkg>` (ppm), `package:<source>/<pkg>` (psm step 5; later pcm/pmm if packages
   ask for containers). A thing goes when `by` is empty, and that one rule gives:
   - ppm a prune (dependencies whose dependents are gone);
   - a reverse-dependency guard (`dep:` claims block a remove);
   - hand protection on `anfs remove` for every kind.

   anfs's `before` then becomes derivable (a `hand` claim exists) and can go. Whether anfs's stack
   record stays as the stack's own manifest of what it did (useful: `anfs show`'s FROM) or the
   tools' `by` becomes the single truth is the person's choice. Recommended: keep anfs's record
   for "what this stack did", and make the tools' `by` the authority for "may it go".
4. **Shared code in `lib/anfs`**: a small `record.sh` with:
   - `anfs_record_write` (over `anfs_write_atomic`);
   - `anfs_record_lock` (over `anfs_lock`, one per tool's state dir, held for an install/remove
     run, 75 when busy);
   - `anfs_record_claim`, `anfs_record_unclaim` and `anfs_record_holders` over the `by:` list.

   It should not own the layout or the placement keys. ppm's trackers, psm's record and anfs's
   stack records would all use it, and pcm/pmm/wsm need not (their state is the thing itself: a
   label, a disk, a link) until they get a "who asked" of their own. **A shared "install record"
   library makes sense at that size**: atomic write, lock, claims. A shared schema or database
   for all tools does not: pcm's labels and wsm's links are better records than any file would
   be, because they cannot drift from what they describe.
5. **One file vs. per-item files**: keep psm's one file for now. Installed user-scope skills are
   tens of entries, and npx's `owner/repo` (`name: "*"`) entries don't map onto per-name files.
   Revisit if psm records a space's skills (then one file per scope). ppm stays per-layer.
6. **Small psm changes**:
   - `by:` entries become identities (`stack:<id>`), with a migration that reads the bare
     `stack`/`hand`;
   - drop or derive `dir` (resolve from `address` at read time, keeping `dir` only as the last
     known place for `missing src`);
   - record the source's short commit for a linked skill;
   - also record the address as asked (fixes the BACKLOG stack-entry mismatch);
   - `prune` should not drop an entry that still has a claim: say `missing src` and leave it to
     `remove`.

**What in ppm should change first** (in order; each is small and self-contained):

1. Remove from the record, not from the sources. `ppm remove <source>/<pkg>` of a tracker with no
   source undoes it as `_implode_orphan` does, and a bare name only touches installed layers (gap
   2). `ppm list` says `gone` for such a tracker (gap 7).
2. Atomic tracker writes and a run lock (gap 4), using `files.sh`, which is already
   bootstrap-safe.
3. `by:` in the tracker (`hand`, `dep:<pkg>`, `stack:<id>`). `ppm remove` refuses while a `dep:`
   claim holds (`-f` overrides), and a new `ppm prune` handles dependencies nobody holds (gaps 1
   and 3).
4. Record `-c` (`config_only: true`) and let `list` say so (gap 6). Optionally record the source
   commit beside `version` for live-tree currency (gap 5).

## Decisions for the person

1. **Who is the authority for "may it go"**: each tool's `by:` (recommended), or anfs's stack
   records (today, for everything but psm's `hand`)?
2. **Claims as identities** (`stack:core/system`) rather than kinds (`stack`): yes or no. It
   changes psm's just-built record, which is cheap now, since nothing is recorded on this Mac yet.
3. **ppm gains `by:` and `prune`**: this changes what `anfs remove` and `ppm remove` do (refusals
   where today they silently break dependents).
4. **`lib/anfs/record.sh`** as the shared helper (atomic write, lock, claims), not a shared
   schema.
5. Whether wsm's space skills join psm's record (03-skills open question 2). This review does not
   need it either way.
