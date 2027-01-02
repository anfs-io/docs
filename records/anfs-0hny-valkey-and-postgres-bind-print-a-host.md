---
type: item
id: anfs-0hny
title: "valkey and postgres bind print a host with underscores (valkey_valkey_1); JVM clients reject it"
kind: bug
state: done
unit_id: 2fsc6hvq0z
created_at: "2026-12-16T11:39:13+08:00"
closed_at: "2026-12-22T06:00:23+08:00"
generated: {by: claude-code, at: "2026-12-16T11:37:49+08:00"}
---

# valkey and postgres bind print a host with underscores (valkey_valkey_1); JVM clients reject it

Found 2026-12-16 while proving stack/containers/penpot (anfs-kc4b). `anfs report` could not file it
(gh is not logged in on this Mac), so it is written here.

## Spec

`stack/valkey`'s and `stack/postgres`'s `bind` print `HOST=<container name>` and a URL on it:
`URL=redis://valkey_valkey_1:6379/1`. A container name from compose has underscores, which are
not legal in a host name (RFC 952/1123). Strict URL parsers drop the host: Penpot 2.20's backend
(Lettuce over `java.net.URI`) fails with `Unable to connect to valkey_valkey_1:6379/<unresolved>:6379`
and `UnknownHostException: Failed to resolve 'valkey_valkey_1:6379'` (the whole authority taken as
the name). Postgres's URL got through only because pgjdbc parses its own.

- [ ] `bind` prints a host every client accepts (an alias without underscores on the shared
      network that pcm guarantees unique, e.g. the resource's name), for valkey and postgres
      (and glitchtip's `INTERNAL_DSN`)
- [ ] the dependents (glitchtip, twenty, penpot) still start; penpot then drops its workaround

Workaround in place: stack/containers/penpot builds `redis://valkey:${PCM_VALKEY_PORT}/${PCM_VALKEY_DATABASE}`
from the compose service alias `valkey` on dev-net (podman-compose adds it), which holds only while
no other service on the shared network is named `valkey`.

## Log

### 2026-12-22

- state: ready → done (claude-code): stack 989a5ef: valkey/postgres bind print HOST valkey/postgres; bind.bats 1+1, pcm validate penpot/gitlab; penpot on PCM_VALKEY_URL; glitchtip INTERNAL_DSN left: anfs-orvi2
