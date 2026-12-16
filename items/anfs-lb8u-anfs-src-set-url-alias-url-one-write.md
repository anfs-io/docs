---
type: item
id: anfs-lb8u
title: "anfs src set-url <alias> <url>: one write through sources.sh; stack/git onboard publish uses it"
kind: task
state: done
unit: config
created: 2026-12-16
closed: 2026-12-16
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
