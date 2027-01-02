---
type: item
id: anfs-7ojcd
title: "runtime: follow anfs-25m4x (org/name keys, sources by label, anfs source update)"
kind: bug
state: done
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-25m4x]
created_at: "2026-12-22T13:35:58+08:00"
closed_at: "2026-12-22T15:15:04+08:00"
generated: {by: claude-code, at: "2026-12-22T13:35:50+08:00"}
---

# runtime: follow anfs-25m4x (org/name keys, sources by label, anfs source update)

Found by anfs-25m4x's agent (2026-12-22); the runtime (~/spaces/anfs/runtime after the move) was
not changed with it, and breaks at the switch-over:
- `postmerge.go` rejects `/` in keys, so the anfs repo's `post_merge:` stays keyed `core`;
- `land/git.go` names a source by the last segment of its path (now `sources/<org>/<source>`);
- `harness.go` runs `anfs src update`, which is gone (`anfs source update`);
- README line 181.
Right after the switch-over, before anything uses the runtime.

## Progress (2026-12-22, claude-code)

Fixed in worktrees `~/work/7ojcd` (runtime) and `~/work/7ojcd-anfs` (the anfs repo), branch
`7ojcd`, fast-forwarded into each main; not pushed.

- runtime `689dc11`: a job's repo whose origin is `$ANFS_SOURCES_HOME/<org>/<label>` is the
  source `<org>/<label>` (`space.SourceID`; land's three call sites): `source.updated`'s subject,
  `anfs report close --source`, the land record. A changed `packages/<name>/` installs as
  `<org>/<name>` (ppm's `installed/<org>/<name>.yml`). `post_merge:` keys are source ids
  (`space.IsSourceID`; a bare label is invalid), state under `post-merge/<org>/<label>/` (Start
  reads that layout, as the kernel's `anfs bus status` already does), a failure filed with
  `--package <org>/<pkg>`, the scratch checkout named for the label. `job.repos:` takes a source
  id as well as a label (as `anfs work new` does). The harness denies `anfs source update`.
  README (post_merge:, install, state paths), AGENTS.md, comments and messages (`ppm install
  anfs/nats`, `ppm install anfs/anfs` for anfs work) off core/, stack/ and anfs-dev; CHANGELOG.
  Tests: TestPostMerge (id keys, bad ids), TestSourceID, TestJobRepos, packageOf across orgs; the
  land, postmerge and anfsd suites on `sources/anfs/<label>`. go test 191 top-level tests pass,
  go vet clean, the kernel's layering.sh clean, e2e.bats 7 ok + 1 skip.
- anfs `3a76aae`: `spaces/space.yml`'s `post_merge:` is `{anfs/kernel: [...]}`.

Left: push both; until an anfsd built from `689dc11` is released and installed (`ppm install
anfs/anfsd`), the installed anfsd reads `post_merge:` as invalid (it rejects `/`): no post-merge
runs meanwhile. Not this item: e2e.bats's kernel-backed tests (ANFS_CORE_LIB) still derive the
kernel checkout from `packages/anfs/home/.local/lib/anfs`, gone since the distro/ move (5bda822),
so they fail when ANFS_CORE_LIB is set, on main before this change too; the kernel's
`space.schema.yml` describes `post_merge:` as `{source: [argv...]}`.

## Log

### 2026-12-22

- state: ready → done (claude-code)
