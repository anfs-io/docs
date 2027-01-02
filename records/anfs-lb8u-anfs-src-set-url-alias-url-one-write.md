---
type: item
id: anfs-lb8u
title: "anfs src set-url <alias> <url>: one write through sources.sh; stack/git onboard publish uses it"
kind: task
state: done
unit_id: v2w88ouq21
created_at: "2026-12-16T18:03:39+08:00"
closed_at: "2026-12-16T18:03:39+08:00"
generated: {by: claude-code, at: "2026-12-16T17:57:59+08:00"}
---

# anfs src set-url <alias> <url>: one write through sources.sh; stack/git onboard publish uses it

From anfs-t01n's Log: stack/git's `onboard_publish` re-lists the user's own source with
`gitsrc_remove` + `gitsrc_add --top` because sources.sh had no "set a source's url" writer.
`anfs src set-url <alias> <url>`: one write through sources.sh (`gitsrc_set_url`), in the YAML
lists (user.yml, system.yml; the entry keeps its place); an old `.list` is refused with the
convert message. Then stack/git's onboard publish uses it.

## Log

### 2026-12-16

- state: ready → done (claude-code)
core@3e88735 (core/anfs 0.38.0): `anfs src set-url <alias> <url>` = `gitsrc_set_url`: one
`.sources[alias].url` write through the link, place and active: kept; a directory linked as add
does; refused for an old-format user.list (convert message), an alias only system.yml lists, a url
another source has. core@1b8e461 (0.38.1): a clone's origin follows only when it was the old URL
(any form), else left and said: stack/git's in-place repo keeps the remote gh gave it (the onboard
test caught it). stack@2c57e9e (stack/git 0.4.3): onboard publish uses it, and stops before
`gh repo create` when the anfs has no `gitsrc_set_url`. Tests: sources.bats 40/40 (3 new),
stack/git onboard.bats 25/25.
