---
type: item
id: anfs-xuaax
title: "pcm cannot say where a service's data is (PCM_VOLUMES_HOME): cim computes it from XDG"
kind: idea
state: dropped
unit_id: 2fsc6hvq0z
name: curlew
created_at: "2026-12-17T23:35:20+08:00"
closed_at: "2026-12-30T14:24:08+08:00"
generated: {by: claude-code, at: "2026-12-17T23:26:47+08:00"}
---

# pcm cannot say where a service's data is (PCM_VOLUMES_HOME): cim computes it from XDG

Found in anfs-gw0g (cim 0.8.0). cim's pcm-telemetry kind writes the scrape file the telemetry
container documents, `$PCM_VOLUMES_HOME/telemetry/scrape.d/cim-<site>.yml`, on the site host
through Ansible. pcm has no way to print where that is: `pcm config get PCM_VOLUMES_HOME` says it
is not a pcm setting, `pcm path` gives the resource, not its data. So the playbook computes
`${XDG_DATA_HOME:-~/.local/share}/pcm/volumes` itself, pcm's default (`bin/pcm`); a host that sets
`PCM_VOLUMES_HOME` (or `PCM_DATA_HOME`) elsewhere would get its scrape file where nothing reads it.

Fix: `pcm path --data <service>` (or `pcm show <service> --json` carrying its data directory),
and cim asks pcm.

## Log

### 2026-12-30

- state: draft → dropped (claude): moved to rws/technical: rws-5kd7 (talc Q12; ctm and cim are rws's)
