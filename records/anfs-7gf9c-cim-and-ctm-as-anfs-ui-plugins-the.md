---
type: item
id: anfs-7gf9c
title: "cim and ctm as anfs UI plugins: the single operator's console (infrastructure, one tenant)"
kind: plan
state: dropped
unit_id: 8mw2aomzbf
name: eagle
created_at: "2026-12-18T12:07:16+08:00"
closed_at: "2026-12-29T11:20:01+08:00"
generated: {by: claude-code, at: "2026-12-18T12:07:11+08:00"}
---

# cim and ctm as anfs UI plugins: the single operator's console (infrastructure, one tenant)

Decided by the person (2026-12-18), replacing anfs-vg36's separate tenant console.

- **One app:** the anfs ui. cim and ctm each ship a ui plugin from stack (as dsm's `packages/dsm/ui`
  does): cim's shows the site (hosts, cluster, services, what plan/verify say) and runs its
  plan/apply/verify as jobs; ctm's shows and deploys the one tenant's resources.
- **The engine is shared, the ui is thin:** both plugins drive ctm and cim (the tofu in
  `blueprints/`), never tofu directly; the same path RWS's customer app (cnfs, filed under RWS)
  will call through ctm's interface (anfs-y5g4).
- **Reach, not auth:** localhost and the tailnet only; actions from the tailnet only with
  `ANFS_UI_REMOTE_ACTIONS=1` (the tailnet identity is then the auth). Never outside-facing.
- **Conventions:** `records/026wmf03oc-roda-apps.md` (REST paths, matchers defined once, path helpers, Phlex
  components); telemetry as the ui has it (anfs-37q5x).

*Unsure:* what ctm's single-tenant deploy needs from ctm that it doesn't offer yet; vg36's Spec and
Plan, read for what carries over.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-qr5y (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
