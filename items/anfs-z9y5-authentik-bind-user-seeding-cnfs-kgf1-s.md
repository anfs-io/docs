---
type: item
id: anfs-z9y5
title: "authentik bind: user= seeding (cnfs-kgf1's spec) and group= for tenants"
kind: task
state: ready
unit: catalog
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T21:31:28+08:00"}
---

# authentik bind: user= seeding (cnfs-kgf1's spec) and group= for tenants

The person, 2026-12-17: the lab seeds test tenants and users into authentik through the same
mechanism cnfs's `cnfs seed` already calls. cnfs planned it as cnfs-kgf1 (cnfs's docs, 9c7100f:
`items/cnfs-kgf1-authentik-bind-hook-take-users-seeded.md`); the hook is stack's, so it is written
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
