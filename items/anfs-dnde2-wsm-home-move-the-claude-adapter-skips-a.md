---
type: item
id: anfs-dnde2
title: "wsm home move: the claude adapter skips a project folder that is a link, leaving it dangling"
kind: bug
state: draft
unit: wsm-spaces
after: [anfs-46eb9]
created: 2026-12-24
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
