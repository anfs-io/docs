---
type: item
id: anfs-9zcl5
title: "pcm-telemetry on a site host that is not the backplane: nothing installs pcm for its account"
kind: task
state: dropped
unit_id: mgjj62c0y0
name: mirror
created_at: "2026-12-17T23:35:20+08:00"
closed_at: "2026-12-30T14:23:58+08:00"
generated: {by: claude-code, at: "2026-12-17T23:26:48+08:00"}
---

# pcm-telemetry on a site host that is not the backplane: nothing installs pcm for its account

Found in anfs-gw0g (cim 0.8.0). The pcm-telemetry kind runs `pcm up telemetry` on its host as the
account cim reaches it as. On the lab's node2 (the backplane, configured locally) that is the
person's account, which has pcm and stack's source. On a production site host reached over ssh it
is the site's `automation_user` (ansible), for which nothing installs core's pcm, podman's
rootless setup or `anfs src add stack`; the playbook refuses with what to do ("has no pcm").

Fix: a hosts-layer role (the backplane's, or a `site_host` role) that installs anfs for the
automation user (core's installer, then `ppm install pcm`, `anfs src add stack`), subuids for
rootless podman, and lingering; or run pcm-telemetry as a named service account the role makes.

## Log

### 2026-12-30

- state: draft → dropped (claude): moved to rws/technical: rws-w4uk (talc Q12; ctm and cim are rws's)
