---
type: item
id: anfs-orvi2
title: "glitchtip's INTERNAL_DSN host is its web container name (underscores)"
kind: bug
state: ready
unit_id: 2fsc6hvq0z
name: gravel
created_at: "2026-12-22T06:00:43+08:00"
generated: {by: claude-code, at: "2026-12-22T06:00:08+08:00"}
---

# glitchtip's INTERNAL_DSN host is its web container name (underscores)

Left over from anfs-0hny (valkey and postgres bind now print the service names `valkey` and
`postgres`, stack 989a5ef). glitchtip's `bind` still prints `INTERNAL_DSN` on the web container's
name (`glitchtip_web_1`: underscores, rejected by strict URL parsers). Its compose service `web` is
not unique on the shared network, so the alias needs pcm to give a resource an alias of its own
(e.g. its name, for a resource of one exposed service): a design decision for pcm, not a bind fix.
