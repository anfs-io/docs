---
type: document
kind: research
created_at: "2026-12-17T20:51:36+08:00"
---

# anfs-vg36 research: ctm's tenant console, and what it shares with anfs-ui

For [anfs-vg36](anfs-vg36-ctm-s-tenant-console-its-own-app-not-an.md). Written 2026-12-17.
No code was changed, nothing was installed or run, and no web query was made. Everything here was
read from our own sources on 2026-12-17. A claim about outside software (podman-compose, OIDC
gems) is from memory and is marked *unsure* until a slice checks it.

What was read:

- core `containers/ui/` (0.13.1): README ("Styles", "Plugins", "The image", "Run", "Layout"),
  `Containerfile`, `bin/serve`, `bin/tailwind`, `container.yml`, `compose.yml`, `Gemfile`,
  `app.rb` (its Roda plugins), `lib/anfs/rpc.rb`, `bus.rb`, `kinds.rb`, `ruby_ui.rb`, `plugin.rb`.
- core AGENTS.md: "pcm: containers" (`toolkit:`, `depends:`, `plugins:`), "The toolkit API (anfs
  rpc)", "The listener", "Source Precedence"; pcm's `lib/pcm/ingress.sh` (`x-pcm.ingress`, the
  proxy and edge roles); `~/.config/anfs/system.yml` (core is last: anything may depend on it).
- stack's containers: traefik (`provides: proxy`), cloudflared (`provides: edge`), authentik.
- Items: anfs-8om8 and its research, anfs-6t7b, anfs-i2m5, anfs-bb2n, anfs-4ojg, anfs-n9lr and
  its review, anfs-lm04, anfs-sk5k, anfs-80xr; the unit container-images.
- The OpenBao evaluation (anfs-8om8 answer 8) landed while this was written, as
  [anfs-avta](anfs-avta-evaluate-openbao-and-alternatives-as.md) (draft, not yet committed:
  adopt OpenBao for machine secrets, 1Password/Bitwarden stay the person's). The rpc-secrets follow-up (anfs-8om8 recommendation 8) is
  not filed yet either.

## 1. Why a tenant-facing app is not a plugin of anfs-ui

anfs-ui is the host's dashboard. Its whole security model is "the person at this machine":

| anfs-ui today | What a tenant console needs |
|---|---|
| `toolkit: write`: pcm gives it `ANFS_RPC_URL` (macOS: the write token; Linux: `rpc-write.sock`). Every plugin runs inside that process | No toolkit grant at all, and no host socket. Any code in the process can do whatever the process can, so a plugin boundary inside anfs-ui cannot hold a tenant out of `ppm`, `pcm` or `anfs src push` |
| The bus's `reader` user, its password mounted from core/nats | No host bus. The reader sees every event on the host (`anfs.>`), every other tenant's included |
| Bound to 127.0.0.1. `host_authorization` takes localhost, the host's names and `ANFS_UI_HOSTS`. Writes are "local unless `ANFS_UI_REMOTE_ACTIONS=1`". No login | Reachable from the internet: TLS, a public host name, a login, sessions, CSRF |
| One user: the host's | Many tenants, many users per tenant. Every page and request is scoped to one tenant |
| Activity (`/jobs`) is in memory. Events are the operator's | An audit trail per tenant: who did what, from where, with what result. Rate limits per user and per IP |
| Plugins come from host packages, mounted at run time (anfs-lm04) | A public service ships what it runs: plugins baked into a versioned image |

anfs-4ojg is the same problem seen from the other side: even the person's own phone on the
tailnet is a question for anfs-ui. A tenant on the internet is out of the question. The person's
reading is right: a tenant console is not anfs. It is the provider's product (RWS's console),
built with anfs's tools.

### Exposure

- **Ingress**: `x-pcm.ingress` (`service`, `port`, `healthcheck`, `hosts`). The active proxy
  (stack/traefik, `provides: proxy`) routes the host name to the container over pcm's shared
  network. No host port is published. An edge (stack/cloudflared, `provides: edge`: a Cloudflare
  tunnel) reaches it from the internet with nothing listening on the host. TLS terminates at the
  edge, or at traefik with ACME when a site has a public address.
- **The healthcheck**: anfs-ui already answers `/up` (Roda's `heartbeat`). Ingress's default is
  `/up`.
- **Rate limits**: pcm's ingress has no rate-limit field. In the app: Rack::Attack (*unsure* of
  its current version) per IP and per session, on login and on every write. At the proxy later: a
  traefik `ratelimit` middleware through the labels hook. That would be a pcm question (an
  `x-pcm.ingress` field), not this item's.

### Identity and sessions

- **OIDC, the app as a client.** No passwords in the app. The IdP holds users, MFA and recovery.
  Roda has Rodauth, whose `rodauth-omniauth` signs in through OmniAuth's OpenID Connect strategy
  (*unsure*: names and maintenance to check in the slice). Sessions use Roda's `sessions` plugin
  (an encrypted cookie: `same_site: :lax` for the OIDC redirect, `secure`, `http_only`) and
  `route_csrf`.
- **The IdP.** stack/authentik is a definition already (OIDC, SAML, users and groups), but it
  needs Postgres. The person declined Postgres for tofu state (anfs-8om8 answer 6) as too big a
  dependency. The IdP is a different case: it is the one stateful service users touch, and it is
  central, not per site. Lighter ones (Kanidm, Pocket ID, Zitadel; Dex federates but has no users
  of its own) are to be compared in the auth slice. Not decided here.
- **The tenant from the token.** A claim or group (`ctm:tenant:<name>`, or `groups`) maps a user
  to one or more tenants. The session holds the chosen tenant, and the app never takes a tenant
  from a form or a URL without checking it against the session.

### Isolation

- **In the app**: every ctm call names the session's tenant, set by the framework, never by a
  plugin. A read cache's key starts with the tenant. No page lists across tenants.
- **In ctm, again** (defence in depth): ctm checks that the actor is a member of the tenant
  (`tenant.yml`'s members, anfs-8om8's model) and that the verb is a tenant's, applies the
  quotas, and runs under the tenant's own Proxmox token (anfs-8om8 answer 3). So a bug in the app
  cannot take a tenant past its pool's ACLs.

## 2. How the app calls ctm

| Option | For | Against |
|---|---|---|
| A. A ctm HTTP API, run as a service | Familiar. Works across hosts | A second server to write and secure, beside a console that is already one. ctm is a bash tool: the API would shell out to it anyway, so it adds a layer without a boundary |
| B. ctm's own narrow socket and grant | The toolkit's pattern (`anfs rpc` and its listener). Nothing runs between connections. File permissions or a token decide who may connect. The console's JSON-lines client is anfs-ui's | On one host only: a unix socket does not span sites |
| C. A tenant-scoped identity that ctm enforces | The boundary is in ctm, not in the app. A compromised app can act only for its users | Needs a transport anyway (B or A). ctm has to verify a token |
| **B + C** | **B is the transport, C is the rule** | |

**Recommended: `ctm rpc`, B carrying C.**

- `ctm rpc` speaks `anfs rpc`'s protocol (a JSON request per line, `{"exit":..,"data":..}`,
  `stream`, `yes`, exit 77), so `Anfs::RPC`, generalised, is the client.
- Every request carries `{"tenant":"<t>","actor":"<login>"}`, and later the user's OIDC token.
  The verbs are a fixed allowlist: the tenant's surface of ctm (`vm`, `network`, `bucket`
  `list|show|new|rm`, `start|stop|reboot`, `plan`, `apply` of its own entries, `quota show`). The
  operator's verbs (`tenant new|set|rm`, quota changes, `ctm status` across tenants) are never on
  it.
- **The listener**: a socket-activated `ctm-portal.socket` (systemd `Accept=yes`, as anfs-rpc's),
  `$XDG_RUNTIME_DIR/ctm/portal.sock`, mode 0600, mounted into the console's container
  (`x-pcm.allow_mounts`). ctm is Linux-only beside cim, so the macOS token variant is not needed
  for v1. The console gets this socket and nothing else of the host's.
- **ctm's secrets**: a listener runs ctm directly, so ctm's Proxmox tokens (fnox) do not reach
  it. This is anfs-8om8's rpc-secrets gap again: the listener runs `ctm rpc` through `fnox exec`
  with ctm's declared wraps, or OpenBao when its evaluation lands.
- **Phase 1** (the app asserts the actor): ctm trusts the socket's caller for identity, as
  `anfs rpc` trusts its grant, and checks membership, verbs and quota. **Phase 2** (ctm verifies
  the actor): the app forwards the user's access token, and ctm verifies its signature against
  the IdP's JWKS, its audience and expiry, and its tenant claim. Verifying a JWT in bash needs a
  helper (a small verifier shipped with ctm, or `openssl` over the JWKS: *unsure* which is
  cleaner).
- **Audit**: ctm emits `io.anfs.tenant.<verb>` with `actor`, `tenant`, `via: portal` and the
  result for every write and every refusal, on the operator's bus. The console logs logins and
  logouts. The console never reads the bus.
- **Across sites**: the same protocol runs over `ssh ctm@<site> ctm rpc`, a key with a forced
  command (anfs-n9lr's `anfs connect` pattern and its decision 3). So the socket choice does not
  lock the console to one host.

## 3. What to share, and where it lives

### What is anfs-ui's, and what is generic (from its Layout table)

| Generic: the base | anfs-ui's own |
|---|---|
| Roda skeleton: `heartbeat`, `host_authorization`, `public`, `default_headers`, `content_security_policy` with nonces, `cookies`, `not_found`, `error_handler` | `lib/anfs/kinds.rb` (the toolkit's lists), `poller.rb`, `container_rows.rb`, `coordinators.rb`, `store.rb` over the kinds |
| `lib/anfs/plugin.rb` and `plugin_routes.rb`: the loader, `define`, `nav`, `attention`, `routes`, `read`, `action`, reloading in development; `bin/plugin-spec`, `spec/plugin_helper.rb` | `jobs.rb` as the host's command runner (Activity), the four places (Home, Work, Assets, System), `tailnet.rb` and `views/phone.rb` |
| Styles: `bin/tailwind` (Tailwind's standalone binary, no Node), `lib/anfs/styles.rb`, `assets/app.tailwind.css`'s token mapping, `public/styles.css`'s layers, `lib/anfs/ruby_ui.rb` (the Phlex::Kit) and ruby_ui's Stimulus controllers | `views/overview.rb`, `events.rb` and the pages of the kinds |
| Views: `Pager` (pagy), `SortHead` and `Anfs::Sort`, `Crumbs` and `Anfs::Back`, `Markdown`, `Clock` and `local_time.js`, `Help`, `PluginFlash`, `PageTabs`, `Sortable` | `ANFS_UI_*` settings, `.env.schema` |
| `public/vendor/` (Turbo, Stimulus, Floating UI), keys, filter and sort controllers, the theme toggle | |
| `Anfs::RPC` (the JSON-lines client), `Anfs::Bus` (a NATS consumer with backoff and a redacted password), the SSE hub (`event_stream.rb`, `hub.rb`) | The bus's `reader` user and subjects |
| `bin/serve` (styles, then Puma; watch in development), `config.ru`'s reloader | |

### Options for where the shared part lives

| Option | For | Against |
|---|---|---|
| **In core, inside `containers/ui/`**: a `web/` directory that is a gem (`anfs-web`, `Anfs::Web`), and a `base` target in the ui's Containerfile that installs it | core/ui uses it, and core may depend on nothing above it ("core is last", system.yml). stack may build on core. No new kind of directory in a source (the catalog unit's rule), no new repo | The base's version moves with core's releases |
| Its own repo (`anfs-io/web`) | Its own cadence. Usable outside anfs | A new source that core/ui must depend on, which the layering does not allow unless it ranks below core. A gem server or git gem. Two places for one team |
| A top-level `core/gems/` | Clean | A new kind of thing in a source (catalog unit) for one gem |

**Recommended: in core, as `containers/ui/web/` plus a `base` image target.** Move it out when a
third consumer appears outside anfs.

- **The gem travels inside the image**, not through rubygems: the `base` target installs it
  from the build context. An app built FROM the base has it. A gem server (cnfs's gemstash is a
  definition already) is only needed if someone outside the image wants it.
- **The base image**: Ruby (4.0.7-slim today), build-essential, the shared Gemfile's gems
  (phlex, roda, puma, ruby_ui, tailwind_merge, tailwindcss-ruby, pagy, kramdown, nats-pure),
  `anfs-web` itself, the vendored JS, and `bin/serve` and `bin/tailwind` taking the app's
  directory and its plugins variable. An app adds its own Gemfile on top (Bundler with the base's
  gems already installed).
- **Building across sources**: core/ui's `dev` and `release` stay in the same Containerfile,
  `FROM base`, so nothing changes for `pcm build ui`. stack's console needs the base as an image:
  `ghcr.io/anfs-io/anfs-web:<version>` published with core's release, or built locally with
  `podman build --target base -t localhost/anfs-web:<version>` and named through a build `ARG
  BASE`. pcm has no build order between definitions today. That belongs to the container-images
  unit (`pcm image build`), and is not needed for v1.
- **The plugin API's version** (anfs-lm04 point 2) becomes the base's version. A plugin declares
  `api:`, and the base refuses one it does not support.

### Extracting it without breaking anfs-ui

1. Move the generic files into `web/` under `Anfs::Web::*`, with the old constants kept as
   aliases (`Anfs::Plugin = Anfs::Web::Plugin`, `Anfs::RPC`, `Views::Markdown`...), so
   stack/chorus's Items plugin and its specs run unchanged.
2. `Anfs::Web::Plugin` takes the plugins variable as a setting (`ANFS_UI_PLUGINS` for anfs-ui).
   pcm already names it from the meta path's first segment (`ANFS_<FIRST>_PLUGINS`), so a console
   with `plugins: portal.plugin` gets `ANFS_PORTAL_PLUGINS` with no pcm change.
3. `bin/tailwind` takes the app's own `assets/*.tailwind.css` and `@source`s. `assets/` splits
   into the base's tokens and components and the app's theme.
4. The Containerfile gains `base`. `dev` becomes `FROM base` plus the app's Gemfile. `release`
   is unchanged. `compose.yml` does not change.
5. The whole suite (`bundle exec rspec`, rubocop, `bin/plugin-spec` on chorus's `ui/`) passes
   before and after with no change to a spec's expectations. That is the slice's acceptance.

### The design system

Share the components and the token mechanism. Make the brand deliberately different. ruby_ui's
colour names map onto CSS variables (`--accent`, `--surface`, `--text`, `--muted`, `--line`)
today. The base keeps that mapping, and each app sets the values: anfs-ui keeps its indigo, and
the console takes the provider's theme (name, logo, accent; RWS's, then any provider's) from its
settings. One component family, so a fix lands once. Two products, so a tenant never sees
"anfs".

## 4. Where the console runs

- **One console per provider, not per site.** Tenants span sites (anfs-8om8 answer 7), so a
  tenant sees one account with placements, not a console per site.
- **On the host where ctm keeps its tenants directory**, beside ctm. Today that is the site's
  host beside cim (anfs-8om8 answer 11). Other sites' ctm are reached with `ssh ctm@<site> ctm
  rpc` (section 2) when a tenant has placements there. Whether ctm itself becomes one control
  plane that reaches each site's Proxmox API and cim is a question for ctm (anfs-8om8), not for
  the console. The console works either way.
- **Its pcm definition**, in stack beside ctm (`stack/containers/ctm-console/`; the name is to
  confirm):

```yaml
# container.yml
version: 0.1.0
description: ctm's tenant console: tenants provision their own resources (Roda, Phlex)
upstream: ghcr.io/anfs-io/anfs-web        # the base (core containers/ui, target base)
plugins: portal.plugin                     # resource kinds' pages, from packages (later)
# no toolkit:, no depends: [nats, anfsd]: no host API, no host bus
```

```yaml
# compose.yml (the x-pcm part)
x-pcm:
  ingress:
    port: 9292
    healthcheck: /up
    hosts: ${CTM_CONSOLE_HOSTS}            # console.<provider domain>
  allow_mounts:
    - ${XDG_RUNTIME_DIR}/ctm/portal.sock   # ctm rpc, the tenant surface; nothing else of the host's
```

  The secrets are the OIDC client secret and the session key: fnox now, OpenBao if anfs-avta is
  accepted. They are never in `.env.schema`'s defaults or the image. The release image
  has its plugins baked in (anfs-lm04 point 4). The dev target mounts the source read-only, as
  anfs-ui does.

## 5. Plugins in the console

The same loader, with a different contract:

- **A plugin is a resource kind's pages**: its list, its detail, its new form, its actions. v1's
  kinds are ctm's: `network`, `vm`, `bucket` (anfs-sk5k). Later: `container`, Kubernetes
  (anfs-7f58), and whatever moves to `resources/` (anfs-mnbg).
- **Where they come from**: v1's are built in (`plugins/` in the console's own directory, loaded
  by the same loader). A kind shipped by another package (a future stack/k8s) declares `meta:
  {portal: {plugin: <dir>}}`, and the console's `plugins: portal.plugin` takes it. That is pcm's
  mechanism as it is.
- **What a plugin may call**: not `read(tool, *argv)` or `action { argv }`. It gets
  `ctm.read(kind, verb, args)` and `ctm.act(kind, verb, args)`. The framework adds the session's
  tenant and actor, and ctm's allowlist is the limit. A plugin never names a tenant, a tool or an
  argv.
- **Forms from declarations** (anfs-2ywq T001's one-source rule): a kind's fields come from
  ctm's kind schema (sizes, templates, networks the tenant has), never from text only the ui has.
- **Writes follow cim's confirmed-plan rule**: the form produces a plan (what is made, what it
  costs against the quota), the user confirms it, and apply runs that plan only. Applies stream
  their progress (the rpc's `stream`).
