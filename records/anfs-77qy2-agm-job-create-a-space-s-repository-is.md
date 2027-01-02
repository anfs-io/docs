---
type: item
id: anfs-77qy2
title: "agm job create: a space's repository is never named by its wsm id, nor narrowed by the space"
kind: bug
state: done
unit_id: 65cb1y2n5d
name: kite
created_at: "2026-12-30T05:12:17+08:00"
closed_at: "2026-12-30T05:17:16+08:00"
generated: {by: claude, at: "2026-12-30T05:12:17+08:00"}
---

# agm job create: a space's repository is never named by its wsm id, nor narrowed by the space

## Spec

`agm job create --item anfs-yctw --name pim infra` in anfs/technical refuses: "'infra' is the name of several repositories spaces clone" (anfs/technical's, rws/technical's, roteoh/technical/technical's). No spelling gets past it: the wsm id `anfs/technical/infra` (wsm repo ls's REPOSITORY) is "neither a source nor a repository an installed space clones", and `--space anfs/technical` does not narrow it. `_aj_space_repo` (kernel packages/agm, job.sh) matches only the clone's directory name.

Fix: the wsm id names one repository (exact `repository` match first), and a bare name several spaces clone is narrowed to the job's space (`--space`, else the item's store's, else the current directory's) when one of them is its; the worktree is named for the directory (`infra`). Refused, the message names the ids to choose from. A test in packages/agm/tests/job.bats (two spaces cloning one name).

Done when the command above makes the job with `infra`'s worktree, and job.bats passes.

## Log

### 2026-12-30

- state: ready → done (claude)
- Fixed (kernel f4fced95): _aj_space_repo takes the wsm id (exact repository match, the worktree named for its directory) and narrows a bare name several spaces clone to the current space's (--space, ANFS_SPACE, the directory's); refused, the ids listed. Test in packages/agm/tests/job.bats (fails before the fix); job.bats 48 of 48 ok in a temp HOME.
