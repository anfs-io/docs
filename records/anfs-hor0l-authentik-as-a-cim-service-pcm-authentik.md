---
type: item
id: anfs-hor0l
title: "authentik as a cim service (pcm-authentik), so cim manages it and the site's DNS names it"
kind: task
state: dropped
unit_id: mgjj62c0y0
name: leopard
created_at: "2026-12-18T10:40:48+08:00"
closed_at: "2026-12-29T11:23:51+08:00"
generated: {by: claude-code, at: "2026-12-18T10:40:45+08:00"}
---

# authentik as a cim service (pcm-authentik), so cim manages it and the site's DNS names it

Found on node2 (2026-12-18, anfs-ng4d3). authentik (stack's pcm container, proven under qalpi)
runs on node2 by `pcm` by hand, not as a cim service. So cim doesn't plan, apply or verify it, it
isn't in services.yml, and the site's DNS (pcm-dnsmasq, names from services.yml) has no
`authentik.lab.internal`. **Do:** a `pcm-authentik` kind like pcm-openbao and pcm-dnsmasq
(listen, names, its postgres, restart `always` per anfs-m8dwu, verify the OIDC issuer); node2's
running one plans as no change.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-empe (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
