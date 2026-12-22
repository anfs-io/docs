---
type: item
id: anfs-7ojcd
title: "runtime: follow anfs-25m4x (org/name keys, sources by label, anfs source update)"
kind: bug
state: ready
unit: agents
after: [anfs-25m4x]
created: 2026-12-22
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
