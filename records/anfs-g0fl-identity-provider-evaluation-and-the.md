---
type: item
id: anfs-g0fl
title: "Identity provider evaluation and the console's auth (OIDC login, sessions, tenants, audit)"
kind: plan
state: ready
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-hky9]
tags: [security]
name: rumba
created_at: "2026-12-17T21:26:09+08:00"
generated: {by: claude-code, at: "2026-12-17T21:26:07+08:00"}
---

# Identity provider evaluation and the console's auth (OIDC login, sessions, tenants, audit)

From anfs-vg36 (ctm's tenant console, its own app; a shared Roda base), accepted by the person
2026-12-17; one of its slices. The design and answers are there (the gem inside the image, built
locally: no gem server).

## Spec (the evaluation half)

The person, 2026-12-17 (anfs-vg36, answer 5): "evaluate first". They had not heard of any of the
options and want an evaluation of authentik, Kanidm, Pocket ID, Zitadel and others before
committing. authentik's Postgres is acceptable (anfs-8om8 point 6, revised). Constraints: free,
self-hosted as a pcm container, maintained with security fixes, small team to operate. Needs:
OIDC for the console, tenants as groups or claims (a user in several), MFA (TOTP, WebAuthn),
signup or invites per tenant, an admin API for ctm; later SSO for operator tools and
forward-auth with traefik. Focus: adopt.

## Plan: the evaluation

The research, with every candidate, the tables and the sources:
[anfs-g0fl-identity-provider-evaluation-and-the.research.md](anfs-g0fl-identity-provider-evaluation-and-the.research.md).

### Verdict

**Adopt authentik for the tenant console, as a second, separate instance from anything the
operator uses.** It meets every need with free features, and ctm already owns membership
(`tenant.yml`), so groups are enough. It also brings forward-auth, LDAP and an official
Terraform provider, and it is already a pcm resource with bind hooks. **Keycloak is the
runner-up**: Organizations, Apache-2.0 and the largest team, but a JVM, no forward-auth and
nothing in pcm. The resource we have is not production-ready: it pins **2026.5.3, which is out
of support and predates critical fixes**. 2026.11 also needs a Base URL, and the bind hook can't
make the confidential client the console needs. Operators stay apart: a public, sign-up-able IdP
must never be the issuer Proxmox trusts.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Tenant console IdP | authentik: groups, invites, TOTP/WebAuthn, REST, official TF | stack/authentik 0.6.0 (dev only); anfs-vg36 | medium | **adopt** authentik | all needs free; we have the definition |
| Runner-up | Keycloak: Organizations, invites by REST, certified | none | n/a | **watch** | wins if tenants' own admins are wanted in the IdP |
| Org model | Zitadel: orgs, but one org per user; AGPL; 60 advisories in 2026 | n/a | n/a | **ignore** | the multi-tenant user is awkward |
| Operator SSO | Pocket ID, Kanidm, a second authentik | Tailscale identity (anfs-n9lr) | small now | **later**: a second authentik, tailnet-only | trust separation |
| Forward-auth | authentik's embedded outpost (no socket); oauth2-proxy for others | traefik (stack) | small | **integrate** when an app needs it | no app needs it yet |
| ctm's calls | REST `/api/v3`, service-account token | ctm (anfs-8om8) | medium | **integrate** | groups, invitations, verify |
| Static config | blueprints; Terraform provider | bind hook writes blueprints | small | **integrate** blueprints | pcm's mechanism already |
| Logto | orgs fit; 8 GiB, no TF, some console features paid | n/a | n/a | **watch** | closest fit on paper |
| Rauthy | small, forward-auth, passkeys; no TOTP, pre-1.0 | n/a | n/a | **watch** | promising, not yet steady |
| Authelia, Ory, Casdoor, Dex, LLDAP, tinyauth | gate, toolkit, open-core, broker, directory | n/a | n/a | **ignore** | each fails a hard constraint (research §3) |

### Ideas to lift

1. **ctm is the authority, the IdP mirrors it**: groups `tenant-<t>` written only by ctm, and
   checked by `ctm tenant verify` → ctm (anfs-8om8).
2. **A `tenants` claim from a scope mapping**, listing only `tenant-*` groups (not every group)
   → the console's slice.
3. **Invitations carry the tenant** (`fixed_data`), and a policy adds the group at enrollment →
   stack/authentik's blueprints.
4. **Blueprints as the declaration** (pcm's bind hook already applies them idempotently) rather
   than a second tool → stack/authentik.

### Our distinct ground, and where we are behind

Ours: membership in git (`tenant.yml`), checked twice (console and ctm), and per-tenant Proxmox
tokens behind it. The IdP is only the login. Behind: a production authentik (TLS, Base URL,
confidential clients, SMTP, upgrades on a schedule), and an upgrade routine for a service with a
two-minor support window.

### Risks

- **Advisory volume**: 35 authentik GHSAs in 2026 (6 critical). Zitadel had 60 and Casdoor 20
  CVEs, so this is the year, not authentik alone. Mitigations: upgrade within the supported
  lines (quarterly), enable only OAuth2/OIDC (no SAML, RAC or Kubernetes outposts), and keep the
  admin UI off the internet.
- **Open-core creep**: password lockout and required actions became enterprise in 2026.11.
  Reputation policy, a captcha stage and Rack::Attack cover brute force for free.
- **Footprint**: 2 containers and 2 GB. It is one more stateful, public service, and Postgres
  becomes production for it (anfs-k85i's backups).
- **Email**: invites and recovery need SMTP for the provider's domain (not chosen).
- *Unsure*: how narrow authentik's RBAC can make ctm's token, the issuer under 2026.11's Base URL,
  TrueNAS's OIDC support, Proxmox's group mapping (research, "Not verified").

Was needed from the person: the numbered recommendations (answered 2026-12-17). "Yes to all" is a valid answer.

1. **The tenant IdP.** (a) authentik; (b) Keycloak; (c) Zitadel. Recommendation: (a), with
   Keycloak as the fallback if authentik's upgrade cadence proves too much.
2. **Production-ready stack/authentik first.** Move the pin to 2026.11.x, add
   `AUTHENTIK_WEB__BASE_URL`, support confidential clients in bind, secrets from OpenBao, fix the
   README (the embedded outpost needs no socket), and add an upgrade routine (stay on a supported
   minor). Recommendation: yes, before the console's login slice.
3. **One IdP or two.** (a) Tenants and operators in one instance; (b) two instances, operators
   apart. Recommendation: (b). The tenant IdP never becomes Proxmox's or the NAS's issuer.
4. **The operator side.** (a) Nothing until a tool needs SSO (the anfs ui keeps Tailscale
   identity, Proxmox keeps its own logins with TOTP), then a second authentik on the tailnet only;
   (b) Pocket ID; (c) Kanidm. Recommendation: (a).
5. **Where the tenant IdP runs.** One per provider, beside ctm and the console. It uses the
   shared production postgres (`authentik` database and role) behind traefik at
   `id.<provider domain>`, with the admin UI tailnet-only. It moves into the console's VM later.
   Recommendation: yes.
6. **What ctm calls.** REST with a service-account token from Bao: `tenant new` creates the group,
   `member add` adds the user or sends an invitation that carries the tenant, `member rm` and
   `tenant rm` remove, and `verify` compares the group with `tenant.yml`. Static configuration
   goes in authentik blueprints in the pcm resource, and the Terraform provider is not used for now.
   Recommendation: yes.
7. **MFA and signup policy.** Tenants join by invitation only (no open signup in v1), and TOTP or
   a passkey is required at enrollment. Recommendation: yes.

### Follow-ups proposed (not filed)

- task, deploy (stack/authentik): recommendation 2 (pin, Base URL, confidential clients, secrets,
  README, upgrade routine).
- task, deploy (stack/authentik): blueprints for the tenant enrollment flow, the `tenants` scope
  mapping, MFA enforcement, the reputation policy and ctm's service account.
- task, deploy (ctm): `ctm tenant member add|rm` and the IdP calls in `tenant new|rm|verify`.
- idea, deploy: the operator IdP, only when Proxmox's OIDC realm or Grafana needs it.

### Follow

For anfs-pu32: "follow authentik: supported lines, enterprise moves, advisories; follow Rauthy
toward 1.0 and TOTP; follow Logto's self-hosted licence". Proposed, not written there.

### Sources

All in the research file's "Sources", read 2026-12-17: each candidate's repo (LICENSE,
SECURITY.md, docs from shallow clones), GitHub's API for releases and advisories, the OpenTofu
registry, Pocket ID's and Keycloak's docs sites, and NVD for Logto and Casdoor.

## The person's answers (2026-12-17)

- 1: asked what Keycloak is (explained: the fallback only); authentik stands.
- **2 Production-ready authentik: yes, but OpenBao must not become a dependency of the
  container.** CNFS and LGAT run authentik for testing with no OpenBao. Where a secret comes from
  is the host's setting, not the resource's: the `.env.schema` declares the `@sensitive`
  variables; on a dev host they are generated into pcm's `state.env` (as postgres's role
  passwords are) or set in `local.env`; on a site host cim sets them from the vault (fnox, OpenBao
  behind it, anfs-avta). The container names no vault.
- 3, 5, 6: yes. 4: yes, nothing for operators for now (the person, 2026-12-17).
- **7 MFA: yes for production, configurable.** A container setting gives the default (off in
  dev, required on a site); authentik decides MFA per flow (an authenticator-validation stage
  whose policy can bind to a group), so a tenant's own rule (stricter, or passkeys only) is
  possible later through ctm, as a group policy.
