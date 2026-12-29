---
type: item
id: anfs-dnde2
title: "wsm home move: the claude adapter skips a project folder that is a link, leaving it dangling"
kind: bug
state: done
unit_id: wsm-spaces
blocked_by_ids: [anfs-46eb9]
created_at: "2026-12-24T03:18:10+08:00"
closed_at: "2026-12-24T03:59:14+08:00"
generated: {by: claude-code, at: "2026-12-24T03:18:09+08:00"}
---

# wsm home move: the claude adapter skips a project folder that is a link, leaving it dangling

Found 2026-12-24 by the person's `wsm home move` on this Mac. `~/.claude/projects/-Users-robertroach-spaces-anfs`
was a link to `-Users-robertroach-spaces-anfs-dev` (the space's old name, anfs-dev). The adapter
renamed the real folder (to `-Users-robertroach--local-share-anfs-spaces-anfs-dev`) and left the
link alone, dangling; Claude Code then made a new, empty project folder for the anfs space, with no
memory. The coordinator fixed it by hand: the new anfs folder is a link to the renamed one, the
dangling link removed.

The fix: the adapter's plan follows a project folder that is a link: the link is re-made under the
new name, pointing at the renamed target (relative), and `--back` restores both; a test with a
linked project folder.

## Log

### 2026-12-24

- Its move part is gone: the claude adapter's home script (e3182b9's link fix with it) went with wsm home move, extensions 1f4112c (anfs-72pd1).
- state: draft → done (claude-code): merged in extensions e3182b9

- Fixed (claude-code, 2026-12-24), merged to extensions main (ff), not pushed: extensions e3182b9.
  The adapter (`packages/claude/home/.local/lib/wsm.d/claude/home`) moves the real project
  directories, then the links: a link for `<old>` or below is re-made under the new name pointing
  at its target's new name (relative, the name alone; a target outside projects kept as it was),
  a link elsewhere whose target moved is re-pointed, chains follow, a taken new name keeps the link
  (said) but re-pointed; `--back` (the move reversed) restores both. Tests:
  `packages/claude/tests/home.bats` (5 ok; the 2 new fail on the old adapter). Kernel's
  `tests/home.bats` uses a fake adapter, the contract unchanged: not needed.
