---
type: item
id: anfs-qalpi
title: "authentik production-ready: 2026.11, Base URL, confidential clients, MFA setting"
kind: plan
state: ready
unit: catalog
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T22:19:39+08:00"}
---

# authentik production-ready: 2026.11, Base URL, confidential clients, MFA setting

From anfs-g0fl's recommendation 2 and the person's answers (2026-12-17), and anfs-pzce's slice 2:
- the pin moved to a supported line (2026.11.x) with `AUTHENTIK_WEB__BASE_URL` (2026.11 refuses
  to start without it), and an upgrade routine: stay on a supported minor (`pcm upgrade`);
- `bind` makes confidential clients (a generated secret, kept stable across re-runs);
- **no vault dependency**: secrets declared `@sensitive` in `.env.schema`, generated into
  `state.env` on a dev host when unset, set by the host on a site (cim from fnox/OpenBao);
- **MFA as a setting**: default off in dev, required on a site (a blueprint's
  authenticator-validation stage on the default flows); invite-only enrollment on a site;
- the README fixed (the embedded outpost's forward-auth needs no container socket);
- cnfs's and the lab's seeding (anfs-z9y5) still pass after the bump.
