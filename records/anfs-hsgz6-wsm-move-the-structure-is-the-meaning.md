---
type: item
id: anfs-hsgz6
title: "wsm move: the structure is the meaning, ids are plumbing (forwarding, repair after a hand mv)"
kind: idea
state: draft
unit_id: 5lzols7sd3
blocked_by_ids: [anfs-ky0g6]
name: hammock
created_at: "2026-12-22T14:37:49+08:00"
generated: {by: claude-code, at: "2026-12-22T14:37:41+08:00"}
---

# wsm move: the structure is the meaning, ids are plumbing (forwarding, repair after a hand mv)

The person, 2026-12-22: the repositories are stable now, but spaces get reorganised. With the ui
robust enough for newcomers, reorganising a space is a drag and drop there, and `wsm move` does it;
so the generated ids may look superfluous: the hierarchy is the meaning. They were needed when spaces
were moved with a plain `mv` and wsm knew nothing of it.

**Decided:** keep the ids, as plumbing (the person agreed, 2026-12-22):
- The structure (`<org>/<path>`) is the meaning and the only thing a person sees: the ui, the CLI,
  URLs (`/<org>/spaces/<path>`, anfs-ky0g6). An id is never shown or typed.
- Why ids stay: what wsm cannot rewrite still names the space (git history and trailers, items,
  event logs, another organisation's files, a shared or bookmarked URL); after a move an old address
  is dead, or reused by a new space and wrong. An id resolves it to the same space.
- `wsm move` is the one way to move (the ui's drag and drop on top): it rewrites what it owns (links,
  records, space files, `space.yml` paths) and keeps a forwarding record, old address to new, so old
  links redirect and an old address is not reused by accident.
- A hand `mv` is repaired, not silent: wsm finds the space by its `.anfs/id` at its new place and
  heals its records ("lgat/spikes is now at ...").
