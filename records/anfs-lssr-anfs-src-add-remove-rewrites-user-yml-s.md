---
type: item
id: anfs-lssr
title: "anfs src add/remove rewrites user.yml's formatting, dirtying the user's source repo"
kind: bug
state: done
unit_id: v2w88ouq21
created_at: "2026-12-16T18:13:19+08:00"
closed_at: "2026-12-16T18:19:44+08:00"
generated: {by: claude-code, at: "2026-12-16T18:13:18+08:00"}
---

# anfs src add/remove rewrites user.yml's formatting, dirtying the user's source repo

Found 2026-12-16 on Sapphire (anfs-j9p7's test): `anfs src add --inactive j9p7org` then `anfs src
remove -y j9p7org` left rjayroach's `packages/anfs/home/.config/anfs/user.yml` (user.yml is a link
into the user's source repo) modified: yq re-quoted every url (`'git@…'`), content otherwise the
same. The dirty checkout then blocks `anfs src update` for that source. Expected: writes keep the
file's formatting and comments (edit the one entry, e.g. yq with preserved style, or a line edit),
and a round trip leaves the file byte-identical. Check `set-url` (anfs-lb8u) too. Also: yq prints
"default output is now auto" in a provision log: pass the output format explicitly.

## Log

### 2026-12-16

- state: ready → done (claude-code)
- Fixed in core@9003d95 (core/anfs 0.38.3): `_gitsrc_list_edit` makes add (end/--top), remove,
  set-url, ssh and rename's list step a line edit (`_gitsrc_list_lines`) that keeps every other
  line byte for byte, the url in its own quoting; written only when yq reads it as the yq change
  would make the list, else yq's output (a shape the line edit does not know, e.g. a flow map).
  Test: packages/anfs/tests/src-list-edit.bats (6 pass: round trips byte-identical on a list
  shaped like rjayroach's); sources, src-rename, src-show, stacks, tool, skill, pmm provision,
  pcm packages/edges pass.
- yq's warning comes from `-p <fmt>` with a file argument and no `-o`: every such call in core's
  code now passes `-o yaml` (pcm 0.16.1, pmm 0.13.1, psm 0.6.1, wsm 0.17.2, anfsd 0.7.2). Test
  files left as they are.
