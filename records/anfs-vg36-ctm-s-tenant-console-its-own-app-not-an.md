---
type: item
id: anfs-vg36
title: "ctm's tenant console: its own app, not an anfs ui plugin; a shared Roda base (proposal)"
kind: plan
state: dropped
unit_id: mgjj62c0y0
created_at: "2026-12-17T20:51:36+08:00"
generated: {by: claude-code, at: "2026-12-17T20:49:22+08:00"}
---

# ctm's tenant console: its own app, not an anfs ui plugin; a shared Roda base (proposal)

## Spec

The person, 2026-12-17 (in substance):

- The tenant-facing UI for ctm should be its own application, not a plugin of the anfs ui. It is
  tenant-facing: it isn't anfs, and it isn't for a host.
- Build it the same way: Roda, Phlex, ruby_ui components, and the plugin architecture. The stack
  is identical, but the implementation and the container are separate.
- With two Roda apps, find what to share: a base container image (and maybe a gem) holding the
  common parts, customised for anfs (the host dashboard) and for ctm (tenants).

Focus: separate app or plugin, how it calls ctm, what to share and where it lives, where it
runs, and what plugins mean in it. Relevant: anfs-8om8 (ctm; the person's answers: the ui plugin
is a POC, and tenants may span sites), [anfs-6t7b](anfs-6t7b-a-ctm-plugin-for-the-anfs-ui-a-tenant.md),
[anfs-i2m5](anfs-i2m5-ctm-slice-6-the-ui-plugin-a-poc-meta-rpc.md),
[anfs-bb2n](anfs-bb2n-a-cim-plugin-for-the-anfs-ui-the-first.md),
[anfs-4ojg](anfs-4ojg-anfs-ui-who-may-write-from-the-tailnet.md),
[anfs-n9lr](anfs-n9lr-tailnet-ui.md) and [anfs-lm04](anfs-lm04-ui-plugins-in-a-shipped-image-versions.md).
Secrets: the OpenBao evaluation, [anfs-avta](anfs-avta-evaluate-openbao-and-alternatives-as.md) (draft: adopt OpenBao for machine secrets).

## Plan

The research, with what was read, the comparisons and the definitions in full:
[anfs-vg36-ctm-s-tenant-console-its-own-app-not-an.research.md](anfs-vg36-ctm-s-tenant-console-its-own-app-not-an.research.md).

### Verdict

- **A separate app: yes.** anfs-ui runs with the toolkit's write grant and the host bus's reader,
  bound to loopback, with no login. Every plugin runs inside that process, so a plugin boundary
  cannot keep a tenant out of the host. A tenant console needs the opposite on every axis:
  internet ingress with TLS, OIDC logins, per-tenant isolation, rate limits and an audit trail.
  It is the provider's product, built with anfs's tools.
- **It calls ctm through `ctm rpc`**: ctm's own narrow socket, in `anfs rpc`'s protocol, carrying
  a tenant-scoped identity that ctm enforces (membership, a fixed tenant verb list, quota, and
  the tenant's own Proxmox token). It is not `anfs rpc` as the host user, and not a separate HTTP
  API.
- **What is shared: a gem and a base image, both in core**, inside `containers/ui/`
  (`web/` as the `anfs-web` gem, and a `base` target that installs it). core/ui is FROM it.
  stack's console is FROM its published tag. Core names nothing in stack: stack builds on core,
  which the layering allows.
- **The console runs once per provider**, beside ctm, and reaches other sites' ctm over
  ssh with a forced command. Its plugins are **resource kinds** (network, vm, bucket), which can
  only call ctm for the session's tenant.

### The table

| Area | anfs-ui (host) | Tenant console (proposed) | Where |
|---|---|---|---|
| Trust | `toolkit: write`, the bus's `reader`, loopback, no login | No `toolkit:`, no host bus, only ctm's tenant socket | this item |
| Exposure | 127.0.0.1, `ANFS_UI_HOSTS`, the tailnet (anfs-4ojg) | `x-pcm.ingress` behind traefik, TLS at the edge (cloudflared) or proxy, `/up` | stack/traefik, cloudflared |
| Identity | none (the host's user) | OIDC client (IdP to choose), encrypted cookie sessions, `route_csrf` | slice 4 |
| Isolation | n/a | tenant from the session, set by the framework; ctm checks it again | slices 2, 4 |
| Limits, audit | Activity in memory | Rack::Attack per IP and session; ctm emits `io.anfs.tenant.*` with the actor | slices 2, 4 |
| Calls | `anfs rpc` (read, write) | `ctm rpc` (the tenant's verbs), JSON lines, later ssh across sites | slice 2 |
| Plugins | packages' pages (`ui.plugin`), argv actions | resource kinds (`portal.plugin`), `ctm.read`/`ctm.act` only | slice 3, 5 |
| Look | indigo, "anfs" | the same components, the provider's theme | slice 1 |

### What is shared, and the changes to core's ui

Shared (`Anfs::Web`): the Roda skeleton (host check, CSP with nonces, headers, cookies, errors,
`/up`), the plugin loader and its spec helper, styles (`bin/tailwind`, tokens, layers, the
ruby_ui kit and its controllers), the views (Pager, Sort, Crumbs, Markdown, Clock, Help, Flash,
tabs), the vendored JS, the JSON-lines RPC client, the NATS client, the SSE hub and `bin/serve`.
anfs-ui keeps its own: kinds, poller, container rows, coordinators, jobs, the four places,
tailnet and phone.

Extraction without breaking: old constants kept as aliases (so chorus's Items plugin and its
specs run unchanged), the plugins variable a setting (pcm already names it `ANFS_<FIRST>_PLUGINS`
from the meta path), `bin/tailwind` taking the app's assets, and the Containerfile gaining `base`
with `dev` FROM it. `compose.yml` stays as it is. Acceptance: the ui's suite and
`bin/plugin-spec` on chorus's `ui/` pass with no spec's expectations changed.

### Risks

- **The app asserting the actor (phase 1)**: a compromised console could act for any member of
  any tenant through the socket. ctm's membership, verb list, quotas and per-tenant tokens bound
  the damage. Phase 2 (ctm verifies the forwarded OIDC token) closes it.
- **ctm's secrets under a listener**: the same gap as anfs-8om8's recommendation 8, still not
  filed. `ctm rpc` must run through `fnox exec`, or read OpenBao (anfs-avta) once adopted.
- **The IdP is a new stateful, central service.** authentik needs Postgres, which the person
  declined for tofu state. The choice is open (recommendation 5).
- **Cross-source builds**: pcm cannot build one definition's image before another's. Until it
  can (the container-images unit), the console needs the base published, or built by hand.
- **A public service on the site's host** shares its kernel with cim and ctm. A separate VM
  for the console is the stronger option later.
- *Unsure*: rodauth-omniauth's and Rack::Attack's current state, podman-compose's handling of a
  build `ARG` in `FROM`. To check in the slices, not from memory.

Was needed from the person: the numbered recommendations (answered 2026-12-17, below). "Yes to all" is a valid answer.

1. **Separate app.** The tenant console is its own Roda app and container, not an anfs-ui plugin.
   It has no toolkit grant, no host bus and no host socket but ctm's tenant one. Recommendation:
   yes.
2. **How it calls ctm.** (a) `ctm rpc` on its own socket, in anfs rpc's protocol, with tenant
   and actor in every request and a fixed tenant verb list enforced by ctm; (b) a ctm HTTP API
   service; (c) `anfs rpc` with `meta.rpc`. Recommendation: (a), phase 1 the app asserts the
   actor, phase 2 ctm verifies the forwarded OIDC token. Across sites, the same protocol over
   `ssh ctm@<site> ctm rpc` with a forced command.
3. **Where the shared part lives.** (a) In core, `containers/ui/web/` as the `anfs-web` gem plus
   a `base` target, published as `ghcr.io/anfs-io/anfs-web:<version>`; (b) its own repo; (c) a
   new top-level `core/gems/`. Recommendation: (a), moved out only when a third consumer outside
   anfs appears. The gem travels inside the image, not through rubygems.
4. **The design system.** The same components and token mechanism, with each app setting its
   theme: anfs-ui stays indigo and "anfs", the console takes the provider's name, logo and
   accent. Recommendation: yes, one family, two brands.
5. **Identity.** The console is an OIDC client: no local passwords, tenants from a claim or group,
   MFA at the IdP. The IdP is compared in the auth slice (authentik, which needs Postgres;
   Kanidm, Pocket ID, Zitadel). Recommendation: yes, and the IdP decided from that comparison.
6. **Where it runs.** One console per provider, beside ctm, through `x-pcm.ingress`. Its
   definition is `stack/containers/ctm-console` (name to confirm), with plugins baked into its
   release image. Recommendation: yes.
7. **Plugins are resource kinds.** v1's network, vm and bucket are built in. Others come from
   packages through `plugins: portal.plugin`. A plugin calls only `ctm.read` and `ctm.act`, and
   the framework adds the tenant. Writes follow cim's confirmed-plan rule. Recommendation: yes.
8. **anfs-6t7b and anfs-i2m5.** anfs-i2m5 (slice 6: a ui plugin POC through `meta.rpc`) is
   superseded by slices 2-5 below, so drop it with a link here. anfs-6t7b is reshaped into the
   operator's ctm pages in anfs-ui (all tenants, quotas, drift: host-facing, like cim's
   anfs-bb2n), low priority. Recommendation: yes. Their states are left as they are until the
   person answers.
9. **File the slices** below in this order. Recommendation: yes.

### Slices (proposed, not filed)

1. **Extract the base** (toolkit-api, core): `Anfs::Web` in `containers/ui/web/`, the `base`
   target, the aliases, a theme hook, and the base's version as the plugin API's (anfs-lm04 point 2).
   anfs-ui's suite unchanged.
2. **ctm's tenant surface** (deploy, stack; after anfs-ty6n): `ctm rpc` with the tenant verb list,
   `tenant`/`actor` checked against members, the `ctm-portal` socket, `fnox exec`, and audit
   events. Bats with a fake ctm.
3. **The console's skeleton** (deploy, stack): FROM the base, the pcm definition (ingress, the
   socket mount, no grant), the provider's theme, read-only network, vm and bucket pages against a
   fake `ctm rpc`.
4. **Auth** (deploy): the IdP comparison and choice, the OIDC login, sessions, CSRF, tenant
   selection, Rack::Attack, and login audit.
5. **The ctm calls** (deploy): writes through plan, confirm and apply, streamed, with quota shown.
   On the lab (anfs-xd44) with two tenants and isolation drills through the console.
6. **Later**: ctm verifies the forwarded token (phase 2), ssh to other sites' ctm, and the
   console in its own VM.

### Follow-ups proposed (not filed)

- task, toolkit-api: `anfs rpc` (and so `ctm rpc`) runs a tool through `fnox exec` with its
  declared wraps: anfs-8om8's recommendation 8, still unfiled.
- idea, container-images: `pcm image build` orders a definition's build after the base image it
  names (a build `ARG BASE`).
- idea, pcm: rate limits as an `x-pcm.ingress` field, through the proxy's labels hook.

## The person's answers (2026-12-17)

Yes to all, with two notes:
- **5 (identity): evaluate first.** The person had not heard of the options; an evaluation of
  authentik, Kanidm, Pocket ID, Zitadel and others before committing (a follow-up item).
  authentik's Postgres is acceptable (Postgres is promoted to production, anfs-8om8 point 6).
- **3 (the gem): no publishing for now.** The gem travels inside the base image (Bundler `path:`),
  never through a gem server; the base image is built locally from core's checkout
  (`localhost/anfs-web:<version>`, the console `FROM` it). Later, a GitHub Action pushes it to
  ghcr.io on tag (anfs's own workflow: no dependency on CNFS's). Gemstash only when something
  outside an image needs the gem, as a hosted service with an owner; not in this phase.

## Superseded (the person, 2026-12-18)

Reversed: there is one anfs app, the anfs ui; cim and ctm ship plugins to it (as chorus does), for
the single operator: the infrastructure's state, and deploying as the one tenant. It is never
outside-facing (localhost and the tailnet; remote actions only with `ANFS_UI_REMOTE_ACTIONS=1`), so
it needs no auth of its own; telemetry yes. Customers get RWS's own app, built on cnfs (Rails,
Partitia), filed under RWS. Both drive the same engine (the tofu in `resources/`, through ctm and
cim); RWS's app never shells into tofu: it calls ctm through a defined interface (anfs-y5g4). No
shared Roda base or workbench. Continued in anfs-7gf9c.
