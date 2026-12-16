---
type: item
id: anfs-lssr
title: "anfs src add/remove rewrites user.yml's formatting, dirtying the user's source repo"
kind: bug
state: ready
unit: config
created: 2026-12-16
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
