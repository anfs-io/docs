---
type: item
id: anfs-2nyfh
title: "pcm: bind for a host app prints the network's host, valkey has no unbind, stale edge and help text"
kind: bug
state: ready
unit_id: 2fsc6hvq0z
name: storm
created_at: "2026-12-24T18:20:21+08:00"
generated: {by: claude-code, at: "2026-12-24T18:19:58+08:00"}
---

# pcm: bind for a host app prints the network's host, valkey has no unbind, stale edge and help text

Found while writing kernel `docs/guides/services.md` (anfs-6uzof, kernel@eb75bc52), from the code;
nothing run.

- [ ] `pcm bind postgres --as <app>` for an app on the host: extensions
      `containers/postgres/bind:237` (and valkey's `bind`) print `HOST=postgres` / `valkey`, a name
      only the shared network resolves; `packages/pcm/README.md:89` presents it as working. The
      guide tells the reader to use `localhost` and the published port.
- [ ] Valkey has no `unbind` hook: `pcm remove <app>` leaves its database number and keys; its
      README does not say so.
- [ ] Valkey's README (`containers/valkey/README.md:59`) says a new major "is to be `pcm
      upgrade`'s"; `pcm upgrade` exists and refuses a major without an upgrade hook, which valkey
      lacks.
- [ ] Traefik publishes 8443 but `containers/traefik/labels` routes only the `web` entry point:
      no HTTPS route (the guide says HTTPS comes only from an edge).
- [ ] `packages/pcm/home/.local/lib/pcm/edges.sh:9` names a `tailnet` edge provider as an
      example; only `local` and `cloudflare-tunnel` exist. `pcm help dependencies` and
      `bind.sh:4-6` keep history in help text ("Until pcm 0.11...").

## Log

### 2026-12-24

- state: draft → ready (claude-code)
