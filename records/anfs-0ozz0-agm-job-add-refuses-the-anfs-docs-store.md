---
type: item
id: anfs-0ozz0
title: "agm job add refuses the anfs docs store by its wsm repo id (anfs/docs) and by its path"
kind: bug
state: done
unit_id: 65cb1y2n5d
name: squire
created_at: "2026-12-25T15:51:13+08:00"
closed_at: "2027-01-02T21:26:27+08:00"
generated: {by: claude-code, at: "2026-12-25T15:51:07+08:00"}
---

# agm job add refuses the anfs document store by its wsm repo id (anfs/docs) and by its path

## What

`agm job new <job> extensions docs` says `docs` is the name of several spaces' repositories (lgat/next, lgat/spikes, rws, anfs), and `agm job add <job> anfs/docs` (the id `wsm repo ls` gives the anfs space's document store) and the store's path are refused: "neither a source (anfs source list) nor a repository an installed space clones (wsm repo ls)". So a job cannot take the document store by any name; anfs-4ekph's agent made the worktree with `git worktree add`.

Seen 2026-12-25, in the anfs space. Fix: accept the id `wsm repo ls` prints (and the path), or say which name to use.

## Log

### 2027-01-02

- state: ready → done (claude)
- fixed in kernel 806762db (rebased 200c202b)
  - fixed in kernel 806762db (rebased 200c202b): the wsm id worked since f4fced95; a path to a clone now works for agm job create and worktree create (agm job add is now agm worktree create); job.bats 50/50
