---
type: item
id: anfs-z9y5
title: "authentik bind: user= seeding (cnfs-kgf1's spec) and group= for tenants"
kind: task
state: done
unit_id: shqle1y94k
created_at: "2026-12-17T21:31:29+08:00"
closed_at: "2026-12-17T22:31:47+08:00"
generated: {by: claude-code, at: "2026-12-17T21:31:28+08:00"}
---

# authentik bind: user= seeding (cnfs-kgf1's spec) and group= for tenants

The person, 2026-12-17: the lab seeds test tenants and users into authentik through the same
mechanism cnfs's `cnfs seed` already calls. cnfs planned it as cnfs-kgf1 (cnfs's docs, 9c7100f:
its item `cnfs-kgf1-authentik-bind-hook-take-users-seeded.md`); the hook is stack's, so it is written
here, and cnfs-kgf1 is done when this lands.

- `bind` takes `user=<email>[,<email>...]` (repeatable): create or update each user (never
  delete), `password=` defaulting to the bootstrap one, and sets the app's provider
  `sub_mode: user_email` so the iam link (issuer, subject: the email) matches. Exactly as
  cnfs-kgf1 specifies; its header advertises `user=` (`# user=` is what cnfs's caller,
  `_seed_authentik_users` in the cnfs source's `packages/rails/home/.local/bin/cnfs`, checks for).
  A bind with `user=` and no redirect is valid (cnfs's call has none).
- **Added for the lab:** `group=<name>`: the group made if missing and the `user=` users added
  to it (never removed); and the group in the tokens (a `groups` claim), so ctm's console reads
  a user's tenants from it (anfs-vg36, anfs-g0fl).
- Through authentik blueprints, as `bind` registers clients today (`ak apply_blueprint`), not
  hand API calls, if blueprints cover users, passwords and groups; else its API.
- `unbind` unchanged (users are never deleted by a hook).

## Log

### 2026-12-17

- state: ready → done (claude-code)
- stack@c249b7f (authentik 0.7.0, on main, not pushed): `bind` takes `user=<email>[,...]`
  (repeatable), `password=` (default: the worker's `AUTHENTIK_BOOTSTRAP_PASSWORD`; sent on
  stdin, never printed) and `group=<name>` (repeatable, never split on commas). The header line
  `#   user=<email>[,<email>...]` matches cnfs's `_seed_authentik_users` grep. (claude-code)
- **Decided:** users, passwords and memberships go through `ak shell` (Django models), not the
  blueprint: a blueprint's `groups`/`users` replace the whole membership and its `password`
  re-hashes on every apply (neither additive nor a no-op). The provider (`sub_mode: user_email`)
  stays in the client's blueprint. (claude-code)
- **Decided:** a bind with `user=`/`group=` and no redirect is directory-only (cnfs's
  `slug=<slug> user=<emails>`, after its client bind): it seeds users and groups, leaves the
  client's redirects alone, adds `sub_mode: user_email` to the existing `pcm-<slug>.yaml` and
  applies it; with no client bound it only seeds. It prints no keys. sub_mode is sticky: a later
  client bind without `user=` keeps it when the blueprint has it. (claude-code)
- Groups claim: authentik 2026.5.3's own `profile` scope mapping already returns
  `groups: [g.name for g in request.user.groups.all()]`; no extra mapping. (claude-code)
- Tests: `containers/authentik/tests/bind.bats`, podman stubbed, 13/13 (bash 5 and 3.2). Not
  run against a live authentik. (claude-code)
- Loose end: `unbind` (unchanged, as asked) rejects unknown keys, so a pcm definition with
  `user:`/`group:`/`password:` in its `depends_on.authentik` map would fail `pcm remove`'s
  unbind; cnfs's unbind passes no users, so it is unaffected. (claude-code)

## Log: proven against a live authentik on Sapphire (2026-12-17)

sapphire-main, stack/authentik 0.7.1 (dev): `pcm bind authentik slug=kgf1-check redirect=...
user=ada@kgf1.test,bo@kgf1.test group=kgf1-tenant`, twice. Run 1: users_created=2
groups_created=1 members_added=2; run 2: users_unchanged=2, nothing created or added, blueprint
unchanged. Auth code + PKCE as ada: `sub`, `email`, `preferred_username` = ada@kgf1.test,
`groups=["kgf1-tenant"]`. The password in neither run's output. A seeded user signs in. Cleaned
up (unbind removed the client; users and group deleted). `cnfs seed <app>` end to end not run: no
app on Sapphire boots with a sign_in seed set (mygtd wants the retired partitia-telemetry; testbed
fails on its credentials): cnfs-kgf1 stays open for that, on cnfs's side.
