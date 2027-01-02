---
type: document
kind: research
created_at: "2026-12-17T21:40:32+08:00"
---

# anfs-g0fl research: self-hosted identity providers for the tenant console and the operator

For [anfs-g0fl](anfs-g0fl-identity-provider-evaluation-and-the.md), the evaluation half. Written
2026-12-17. Nothing was installed or run. Every repository was read from a shallow, sparse clone
in a scratch directory, and numbers come from GitHub's API (unauthenticated) where it answered.
A claim marked *unsure* was not confirmed in a primary source.

**The baseline (ours):** anfs-vg36 (the tenant console: a Roda app and OIDC client, no local
passwords, tenants from a claim or group, MFA at the IdP; recommendation 5, "evaluate first"),
its research (section 1, "Identity and sessions"), anfs-8om8 (ctm: `tenant.yml` holds members;
tenants may span sites; point 6 revised: the shared pcm `postgres` goes to production with
databases `authentik`, `cim`, `ctm`), anfs-avta (OpenBao for machine secrets, adopted),
anfs-k85i (Postgres backups to the NAS), anfs-0e16 (a login role per database), anfs-4ojg and
anfs-n9lr (the anfs ui: loopback, reached over the tailnet with `tailscale serve`, the caller
from `Tailscale-User-Login` against an allowlist: no OIDC planned), and stack/containers/authentik
(below). No earlier IdP evaluation exists in `items/` or `notes/`.

## 1. What we already have: stack/authentik

`stack/containers/authentik` 0.6.0 is a working pcm definition. It has never been brought up on
this Mac: `pcm show authentik` says "Status: not created", with no data directory. It has the
following:

- `server` and `worker` from `ghcr.io/goauthentik/server:2026.5.3`, on the shared postgres
  (`x-pcm.depends_on: {postgres: {database: authentik}}`, `requires: {postgres: "14-18"}`), with
  no Redis (authentik 2025.10+).
- `bind`/`unbind` hooks. A dependent gets a **public** (PKCE) OAuth2/OIDC client through a
  blueprint applied with `ak apply_blueprint`, idempotently, and receives `PCM_AUTHENTIK_ISSUER`,
  `_CLIENT_ID` and `_CLIENT_TYPE`. `client_type=confidential` fails: "not yet supported".
- A bootstrap admin (`akadmin`) from `.env.schema`, with insecure dev defaults for the secret key
  and password.
- Used by: cnfs/partitia apps through `pcm bind --as` (anfs-hiw7, anfs-40le).

Found while reading it:

1. **The pin is out of support and carries known criticals.** authentik's SECURITY.md supports
   2026.8.x and 2026.11.x only. 2026.5.3 predates the fixes for "Flow stages skipped on errors
   during policy execution" (critical, fixed in 2026.5.9), the SAML NameID account takeover
   (2026.5.5) and "Privilege escalation via delegated group and user management" (2026.5.7).
   The current lines are 2026.11.0 (2026-12-03), 2026.8.7 (2026-11-25), and 2026.5.10 (2026-12-10,
   still patched although not listed as supported). It is harmless on a dev Mac, but it must move
   before anything is exposed.
2. **2026.11 requires a Base URL** (`AUTHENTIK_WEB__BASE_URL`): "authentik does not start until a
   base URL is configured". The schema has no such variable. The bind hook's note that the issuer
   follows the request's `Host` should be checked again on 2026.11 (*unsure* whether the base URL
   now fixes the issuer).
3. **The README's "Embedded outposts (off)" is wrong in part.** authentik's docs say the embedded
   outpost "runs as part of the main authentik server" on ports 9000/9443. Forward-auth through
   the embedded outpost therefore needs no container socket and no root. The socket is only for
   *managed* outposts, which authentik deploys as separate containers.
4. **No confidential clients from the hook.** The console is a server-side app, so it should be a
   confidential client (a secret, plus PKCE).

## 2. The candidates

Release and licence data comes from GitHub's API (2026-12-17). Commit and contributor counts come
from clones since 2026-09-18. Advisories are the published GHSAs.

| | Licence (file) | Latest stable | Cadence | Who | Advisories |
|---|---|---|---|---|---|
| authentik | MIT core; `authentik/enterprise/` under the EE licence (paid in production); website CC BY-SA | 2026.11.0 (12-03), 2026.8.7, 2026.5.10 | a minor every ~3 months, patches every 2-4 weeks; two minors supported | Authentik Security Inc. (company, open core); 26.7k stars | 58 total, **35 in 2026 (6 critical)** |
| Kanidm | MPL-2.0 | 1.12.4 (12-15) | quarterly minors (Feb/May/Aug/Nov 1), frequent patches | volunteers; one lead (52 commits since Sept) + 14 others | 10, all 2026 (1 critical) |
| Pocket ID | BSD-2-Clause | 3.2.0 (12-16); 3.0.0 on 12-10 was breaking | weekly | **one maintainer** (544 of ~650 commits since Sept) | ≥18, all 2026 (1 critical) |
| Zitadel | AGPL-3.0 (login app MIT) | 4.22.1 (12-16) | weekly | ZITADEL (company; Cloud is the business) | 96 total, **60 in 2026 (8 critical)** |
| Keycloak | Apache-2.0 | 26.8.3 (12-15); 27.0 in the docs, not out | ~4 minors a year | CNCF; maintainers mostly IBM/Red Hat; 188 human contributors since Sept | CVEs tracked as issues (not counted) |
| Authelia | Apache-2.0 | 4.39.28 (**09-17**: nothing since) | was weekly; paused, reason not published | 2-3 volunteer core members | not counted |
| Ory Kratos + Hydra | Apache-2.0 (OSS); OEL commercial | 26.2.0 (**2026-03-20**) | OSS ~2 a year; OEL builds newer (26.3.4, 07-28) | Ory Corp. | OSS patching "self-managed", "can lag" (Ory's words) |
| Rauthy | Apache-2.0 | 0.38.4 (12-15); pre-1.0 | weekly-monthly; 0.38.0 breaking, no downgrade | one lead + NLnet funding; audited at 0.32 | 10 published on 12-11/12-15 (several high) |
| LLDAP | GPL-3.0 | 0.6.4 (12-05) | ~1 a year | bus factor 1 (its own FAQ) | none published (0.6.4 was a security release) |
| Dex | Apache-2.0 | 2.46.1 (10-21) | a few a year | CNCF-hosted maintainers (*unsure* of status) | not counted |
| Logto | MPL-2.0; paid self-hosted licence for some console features | 1.47.0 (12-07) | monthly | Silverhand (company, Cloud) | 20 NVD CVEs, all 2026; no SECURITY.md |
| Casdoor | Apache-2.0 **except `ee/`** (proprietary since 2026-11-19; ~30 features need a key in production) | 4.37.0 (12-12) | several a week | Casdoor Inc.; two authors make most commits | 20 NVD CVEs in 2026 (8 critical); SECURITY.md bans AI-assisted scanning, even of your own deployment |
| tinyauth | **AGPL-3.0** | 5.2.0 (09-07) | | one maintainer, who asks for help | |
| oauth2-proxy | MIT | 7.15.6 (11-05) | quarterly | CNCF sandbox, volunteers | (an adapter, not an IdP) |

2026 saw a surge of advisories across every project that publishes them, which is consistent with
automated finding. Read the counts as a measure of exposure *and* of responsiveness: what matters
is that fixes ship as patch releases on supported lines, and that we take them.

### Footprint

| | Language | Storage | Redis | Containers | Documented size |
|---|---|---|---|---|---|
| authentik | Python + Go | Postgres 14-18 | no (since 2025.10) | 2 (server, worker) | ≥2 CPU, 2 GB RAM |
| Kanidm | Rust | embedded SQLite only ("Postgres … will not be considered") | no | 1 | ~64 KB per entry; TLS mandatory on the server |
| Pocket ID | Go | SQLite or Postgres | no | 1 | not stated (small) |
| Zitadel | Go + Next.js login | Postgres 14-18 only | optional | 2 (API, Login v2) + init/setup jobs | ~512 MB; 4 cores advised for hashing |
| Keycloak | Java (Quarkus) | Postgres and others | no (Infinispan) | 1 | ~1.25 GB per pod |
| Authelia | Go | SQLite/Postgres/MySQL + users in a YAML file or LDAP | sessions in Redis or memory (4.39) | 1 (+ LLDAP for users) | small |
| Ory | Go | Postgres | no | ≥3 (Kratos, Hydra, a UI app you write) | small each |
| Rauthy | Rust | Hiqlite (embedded Raft) or Postgres | no | 1 | ~35-65 MB |
| LLDAP | Rust | SQLite/Postgres/MySQL | no | 1 | ~15 MB |
| Logto | Node.js | Postgres (seeding role needs CREATEROLE; RLS) | optional | 1 (+ Postgres) | 2 vCPU, **8 GiB** |
| Casdoor | Go + React | MySQL default; Postgres and others | for >1 replica | 1 | not stated |

### What each does against our needs

C = the tenant console (OIDC; tenants as groups or claims, a user in several; MFA; signup or
invites per tenant; an admin API for ctm). O = the operator (Proxmox's OIDC realm, Grafana-like
tools; TrueNAS *unsure*: whether its UI takes OIDC was not checked). F = forward-auth with traefik.
T = a Terraform/OpenTofu provider.

| | OIDC | Tenancy model | MFA | Signup / invites | Admin API | T | F | LDAP out |
|---|---|---|---|---|---|---|---|---|
| authentik | full: code+PKCE, confidential, refresh, client credentials, device, logout, DPoP-bound ID tokens; groups in `profile`, custom scope mappings (Python) | groups (and roles); built-in multi-tenancy **removed in 2026.11** (was an enterprise preview); brands per domain | TOTP, WebAuthn/passkeys (autofill), static codes, email; enforced in flows (free) | enrollment flows; invitations (single-use, expiring, fixed data); a policy can add the invited user to a group | REST `/api/v3`, tokens for users and service accounts | **official** (goauthentik, GPL-3.0, 2026.11.0 on 12-07) + blueprints | **yes**: proxy provider in forward-auth mode, embedded outpost | yes (LDAP outpost) |
| Kanidm | code+PKCE, confidential, client credentials, refresh, introspection, revocation; **no end-session (logout)** (*unsure*) | groups only, one domain; delegated group admins | passkeys, TOTP with password; **enforced per group** (account policy) | open signup new in 1.12 (off); **no invites**: an admin creates the person and sends a reset link | REST, service-account tokens; declarative "entry migrations" | community only (4 providers) | no (oauth2-proxy) | yes (read-only) |
| Pocket ID | OpenID Certified; code+PKCE, confidential, refresh, client credentials, device, back-channel logout | groups only; admin or user, no delegation | **passkeys only**: no TOTP, no passwords | signup tokens that assign groups, with expiry and use limits | REST `/api/admin` (moved in v3), scoped API keys | **official** (`pocket-id/pocketid`) | no | no (LDAP in only) |
| Zitadel | the most complete: everything listed, plus JWT profile, token exchange, dynamic registration | **organizations** → projects; a user belongs to **one** org and gets grants in others | TOTP, WebAuthn, passkeys, OTP; policy per org | self-registration per org; invite codes by API | gRPC/REST v2, service accounts; `AddOrganization` with its first admin | **official** (3.8.8, 11-17) | no | no |
| Keycloak | OpenID Certified (core, logout variants, session management, CIBA); mappers for groups and roles | realms; **Organizations** in a realm, **a user in several**, claim `organization` | OTP, WebAuthn, passkeys, recovery codes; flows and conditions | realm registration; org invitations by REST (needs SMTP) | admin REST v1 (v2 experimental), service-account clients | **official** (keycloak org, 5.11.0) | no | no |
| Authelia | OpenID Certified for basic profiles but "open beta"; **no logout**; clients in YAML | groups from file or LDAP; no tenancy | TOTP, WebAuthn, passkeys | **none** | **none** in 4.39 (an admin UI on master) | none | **yes** (its main use) | no |
| Ory | Hydra certified, complete | Kratos OSS is "single-tenant only"; organizations are OEL | TOTP, WebAuthn, passkeys | registration; invites = create + recovery link | full REST, **no admin UI** | Ory Network only | Oathkeeper | no |
| Rauthy | complete, incl. logout, DPoP, dynamic registration | groups and roles; delegated group admins | passkeys; **no TOTP** (email OTP only) | open registration with PoW captcha; no invites | REST, API keys made only in the UI or bootstrap | none | **yes** | yes (minimal) |
| LLDAP | **none** (a directory) | groups | none | none | GraphQL | community | no | it is LDAP |
| Dex | federation broker; not certified | static users or connectors | TOTP/WebAuthn behind a feature flag (new) | none | gRPC | none | no | no |
| Logto | complete (node-oidc-provider) | **organizations**, user in several, org roles; claims `organizations`, `organization_roles` | TOTP, WebAuthn/passkeys, backup codes | invite-only possible; org invitations by API | Management API, M2M apps | **none** | Cloud-only (Protected App) | no |
| Casdoor | complete | orgs, **one org per user**; delegation paid | TOTP, SMS, email; passkey as first factor | per-app signup; invitation codes | REST | official (6 commits in 6 months) | separate container | yes |

## 3. Scoring against the constraints

Out on a hard constraint:

- **Authelia + LLDAP**: no signup, no invites, no admin API (in a release), no logout, and no
  release since September. Its forward-auth is excellent, but authentik also has it.
- **Ory**: OSS is single-tenant, has no admin UI, ships twice a year, and security patching is
  "self-managed". The login UI is ours to build. Too much for a small team.
- **Dex, LLDAP, tinyauth, oauth2-proxy**: not identity providers for users (a broker, a
  directory, a gate). oauth2-proxy stays useful as the forward-auth adapter for an IdP without it.
- **Casdoor**: open core since November (delegated administration and the security policy are
  paid), 8 critical CVEs in 2026, and a security policy that forbids scanning your own deployment.
- **Pocket ID** for tenants: passkeys only (no TOTP), no tenancy, no delegation, one maintainer,
  and a breaking major a week ago. It is a good small IdP for one person's tools, and is
  considered as such below.
- **Rauthy** for tenants: no TOTP, pre-1.0 with breaking minors and no backports, ten advisories
  in one week, no Terraform. Watch it.
- **Logto**: the closest fit on paper (organizations, a user in several, org invitations by API).
  But it needs 8 GiB per its docs, has no Terraform and no forward-auth, gates the console's team
  invites and mandatory console MFA behind a paid self-hosted licence, allows one console admin
  in OSS, and has no SECURITY.md. Watch it.

The serious three, for the tenant console:

| | authentik | Keycloak | Zitadel |
|---|---|---|---|
| Tenants | groups (`tenant-<name>`), a custom `tenants` claim; multi-membership is natural | Organizations, multi-membership, `organization` claim | organizations, **one org per user** (grants elsewhere): awkward for "a user in several tenants" |
| Invites per tenant | invitation + enrollment flow + a group policy (configuration, once) | org invite by REST (built in) | invite codes, `AddOrganization` with its first admin |
| MFA | TOTP, WebAuthn, passkeys; forced in the flow | same | same, per org |
| ctm's calls | REST + a service-account token | REST + a service-account client | gRPC/REST + a service account |
| Terraform | official | official | official |
| Forward-auth | **built in** | oauth2-proxy | oauth2-proxy |
| Operator SSO (Proxmox, Grafana) | yes; LDAP outpost too | yes | yes |
| Footprint | 2 containers, 2 GB, Postgres | 1 container, ~1.25 GB JVM, Postgres | 2 containers + jobs, ~0.5 GB, Postgres |
| Licence | MIT core; the paid part is lockout, required actions, device and Entra/Google sync | Apache-2.0, nothing paid | AGPL-3.0 (fine unmodified; changes must be published if served) |
| Upgrades | quarterly minor; **only two lines supported** → an upgrade at least every ~6 months, ideally quarterly; breaking notes each time | ~4 minors a year; fixes "may break compatibility in any release"; 27.0 removes the v1 login theme | weekly; v3→v4 had its own guide |
| What we have | **a pcm definition, bind hooks, used by cnfs apps** | nothing | nothing |
| Operating it | flows and stages are a learning curve; blueprints make it declarative | realms, flows and mappers are a learning curve; the largest community | event-sourced, a newer model; two UIs during the Login v2 move |

**Why authentik for the console.** ctm already owns membership: `tenant.yml`'s members, checked
again on every `ctm rpc` call (anfs-vg36 section 2). The IdP only has to authenticate a person,
enforce MFA, run signup and invites, and say which tenants the person belongs to. Groups do that,
so an organizations model is a nicety, not a need. authentik covers every need with free
features, adds forward-auth and LDAP for operator tools later, has an official provider, and is
already a pcm definition with hooks that other apps use. Keycloak is the closest alternative.
It would win if organizations were wanted inside the IdP (per-tenant admins managing their own
users there), or if authentik's support window proves too short to keep up with. Its costs are
the JVM's size, oauth2-proxy for forward-auth, and starting from nothing in pcm.

**authentik's costs, honestly:**

- the support window: two minors, so upgrades are routine work, not optional;
- the advisory volume in 2026, many of them in features we would not enable (SAML, RAC,
  Kubernetes outposts, the nginx forward-auth path). Enable only OAuth2/OIDC, and the proxy
  provider when it is needed;
- open-core creep: password **lockout** became enterprise in 2026.11. The free reputation policy
  plus a captcha stage covers brute force, together with Rack::Attack in the console;
- multi-tenancy was withdrawn, which confirms groups (not authentik tenants) as the model;
- 2 GB of RAM and two containers.

## 4. One IdP or two: trust separation

The tenant IdP faces the internet: signup, invites, password resets, and strangers. An operator
IdP guards Proxmox, the NAS, Grafana and the anfs ui's neighbours, which are the keys to every
tenant. If they were one instance, then:

- a flaw in its login or flows (six critical advisories in authentik this year, most in
  login-path code) would reach the operator realm;
- an admin of the tenant IdP (ctm's service account included) would be an admin of the
  operator's logins;
- Proxmox's OIDC realm would trust an issuer that strangers can sign up to, so a group-mapping
  mistake would be a privilege escalation into the cluster.

authentik has no realms any more (multi-tenancy was removed). Brands separate looks and flows,
not trust. Keycloak's realms do separate trust inside one process, but the process and its
database are still shared.

**So: two instances, operators apart.** The operator side does not need an IdP yet. The anfs ui
uses Tailscale identity (anfs-n9lr, `Tailscale-User-Login` with an allowlist), Proxmox keeps
`pam`/`pve` logins with TOTP for the few operators, and cim uses tokens. When an operator tool
needs SSO (Proxmox's OIDC realm for more than the person, Grafana, a forward-auth gate), there
are three options:

- **a second authentik**, tailnet-only (`tailscale serve`, no public ingress), with its own
  database and role. This is one product to learn and keeps forward-auth. It costs 2 GB more;
- **Pocket ID**: passkey-only suits operators, is tiny, has an official Terraform provider and
  OIDC certification. But it has one maintainer, no forward-auth, and no TOTP;
- **Kanidm**: passkey-first with MFA enforced per group, an LDAP interface and no Postgres. But
  it requires its own TLS, has sequential upgrades, and only community Terraform.

The second authentik is recommended for the small team (one set of skills, one upgrade routine),
filed only when a tool needs it.

## 5. Where the tenant IdP runs

- **One per provider** (RWS), like the console (anfs-vg36 answer 6), because tenants span sites.
  It runs on the host beside ctm and the console, on the shared production postgres (database
  `authentik`, its own role, anfs-0e16), backed up with it to the NAS (anfs-k85i).
- **Exposure**: `x-pcm.ingress` behind traefik at `id.<provider domain>`, reached from the
  internet through cloudflared (TLS at the edge) or traefik's ACME. The admin interface
  (`/if/admin/`) is blocked at traefik for anything but the tailnet (a path rule, *unsure* of the
  exact middleware).
- **Secrets** (`AUTHENTIK_SECRET_KEY`, the bootstrap password, ctm's API token, SMTP): OpenBao
  (anfs-avta) through fnox, never in `.env.schema` defaults.
- **Email** is needed for invites and recovery: an SMTP relay for the provider's domain (not
  chosen; *unsure* what RWS uses).
- **Later**: the console and the IdP in their own VM, apart from cim and ctm (anfs-vg36's risk
  "a public service on the site's host").

## 6. What ctm calls

ctm is the authority for who belongs to a tenant. authentik holds the people and their
credentials, and mirrors membership as groups that only ctm writes.

| ctm command | authentik (REST `/api/v3`, a service-account token from Bao) |
|---|---|
| `ctm tenant new <t>` | create the group `tenant-<t>` with attribute `{tenant: <t>}` |
| `ctm tenant member add <t> <email>` | user exists: add them to the group. Otherwise: create a single-use, expiring invitation (`fixed_data: {tenant: <t>, email}`) on the tenant enrollment flow and email the link (authentik's email stage) or print it |
| `ctm tenant member rm <t> <login>` | remove the user from the group; end their sessions for the console (*unsure* of the exact endpoint) |
| `ctm tenant rm <t>` | delete the group (users stay: they may be in other tenants) |
| `ctm tenant verify` | compare the group's members with `tenant.yml`; report drift |

The static configuration is applied as blueprints shipped in the pcm definition, which is pcm's
existing mechanism: the console's confidential OIDC provider, the `tenants` scope mapping (a
claim listing only the `tenant-*` groups' names, so no other group leaks), the tenant enrollment
flow with its invitation stage and the policy that adds the group, MFA-enforcing authentication,
the reputation policy, the brand, and ctm's service account with a role limited to groups, users
and invitations (*unsure* how narrow authentik's RBAC can make it). The Terraform provider is the
alternative if cim ever manages the IdP from tofu. Two tools for one job is worse, so blueprints
come first.

The console reads the `tenants` claim to offer a tenant picker, and ctm checks membership again on
each call (phase 1), then verifies the forwarded token against authentik's JWKS (phase 2,
anfs-vg36).

## Sources (read 2026-12-17)

- authentik: github.com/goauthentik/authentik `LICENSE`, `authentik/enterprise/LICENSE`,
  `SECURITY.md`; `website/docs/` (enterprise/enterprise-features.mdx, install-config/install/
  docker-compose.mdx, add-secure-apps/outposts/embedded, providers/proxy/forward_auth.mdx,
  providers/oauth2/index.mdx, flows-stages/stages/invitation, user_write, authenticator_webauthn,
  customize/policies/types/reputation.mdx, customize/branding, releases/2026/v2026.11);
  API: releases, security-advisories; goauthentik/terraform-provider-authentik (releases).
- Kanidm: kanidm/kanidm `LICENSE.md`, `SECURITY.md`, `book/src/` (supported_features,
  integrations/oauth2 and custom_claims, accounts/*, account_policy, account_signup,
  frequently_asked_questions, server_updates, repl, backup_and_restore); OpenTofu registry.
- Pocket ID: pocket-id/pocket-id `LICENSE`, `CHANGELOG.md`, `README.md`; pocket-id.org/docs
  (reference/oidc, setup/user-management, setup/database, guides/sign-in-methods, api,
  guides/terraform, advanced/high-availability, setup/upgrade-to-v3, guides/proxy-services).
- Zitadel: zitadel/zitadel `LICENSING.md`, `SECURITY.md`, `apps/docs/` (self-hosting/deploy/
  compose, manage/production, requirements, adopt-login-v2, apis/openidoauth/*, concepts/
  structure, guides/solution-scenarios/b2b, support/technical_advisory); `proto/zitadel/org/v2`;
  zitadel/terraform-provider-zitadel.
- Keycloak: keycloak/keycloak `LICENSE.txt`, `MAINTAINERS.md`, `RELEASES.md`, `SECURITY.md`,
  `docs/guides/` (server/db, caching, high-availability perf recommendations,
  server-admin organizations, authentication, realm-access/fine-grain-v2), `docs/documentation/
  securing-apps/specifications.adoc`; keycloak.org REST API docs;
  keycloak/terraform-provider-keycloak.
- Authelia: authelia/authelia `LICENSE`, `SECURITY.md`, `docs/content/` (integration/
  openid-connect, configuration/first-factor, second-factor/webauthn, session, storage,
  integration/proxies/traefik, roadmap/active); the 4.39 release notes.
- Ory: ory/docs (oss/getting-started, oel/getting-started, kratos/guides/multi-tenancy,
  deploy-compare, oauth2-oidc/*, oathkeeper traefik guide).
- Rauthy: sebadob/rauthy `LICENSE`, `SECURITY.md`, `CHANGELOG.md`, `book/src/` (intro, config/*,
  work/forward_auth, group_admins, api_keys, ldap, logout).
- LLDAP: lldap/lldap `LICENSE`, `README.md`, `docs/faq.md`, `docs/scripting.md`.
- Dex: dexidp/dex (`api/v2/api.proto`, `server/mfa`, `cmd/dex/config.go`), dexidp/website docs.
- Logto: logto-io/logto `LICENSE`; logto-io/docs (logto-oss/*, organizations/*, end-user-flows/
  mfa, developers/custom-id-token); NVD.
- Casdoor: casdoor/casdoor `LICENSE`, `ee/LICENSE`, `edition/edition.go`, `SECURITY.md`;
  casdoor-website docs; casdoor/terraform-provider-casdoor; NVD.
- tinyauth (tinyauthapp/tinyauth, docs repo) and oauth2-proxy (oauth2-proxy/oauth2-proxy docs).

**Not verified:** authentik's contributor and commit counts (the API's rate limit was spent);
whether authentik's RBAC can limit a service account to groups, users and invitations; the
issuer's behaviour under 2026.11's Base URL; TrueNAS's support for OIDC logins; Proxmox's OIDC
realm's group mapping on the current PVE; Kanidm's logout support; Logto's 8 GiB figure in
practice; Keycloak's Terraform support for organizations. No candidate was run.
