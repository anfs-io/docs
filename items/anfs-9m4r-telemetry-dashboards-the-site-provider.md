---
type: item
id: anfs-9m4r
title: "telemetry dashboards: the site provider, vendored and pinned dashboards"
kind: task
state: done
unit_id: operations
created_at: "2026-12-17T22:17:29+08:00"
closed_at: "2026-12-18T01:56:22+08:00"
generated: {by: claude-code, at: "2026-12-17T22:17:27+08:00"}
---

# telemetry dashboards: the site provider, vendored and pinned dashboards

A slice of anfs-9rxb (telemetry for an RWS site), accepted by the person 2026-12-17; the design and
answers are there.

## Log

### 2026-12-18

- state: ready → done (claude-code)
stack@3813e0f (stack/telemetry 0.5.0; on main, not pushed). Left: node2's proof (below).

- **Provider `site`** beside the project seam (`GRAFANA_DASHBOARDS_DIR`, kept): `dashboards/`
  mounted file by file (ppm's symlinks), read-only in the UI, folders Site and Telemetry. Every
  datasource by its provisioned uid (`victoriametrics`, `victorialogs`): no `__inputs`, no
  datasource variable, no prompt.
- **Ours** (Site), for the series the lab sends: Site overview (`anfs-site-overview`: hosts and
  the router by `job="cim-node"`, the router's members by `cim_entry`; Proxmox nodes pushing;
  TrueNAS series; journald by host, errors; the PVE webhook's `{source="proxmox"}`), Proxmox VE
  (`anfs-proxmox-ve`: by `proxmox_node`, the label verify reads; 23855 used as a reference only,
  no licence, and it filters `node`), TrueNAS (`anfs-truenas`: a panel per Graphite chart, the
  names TrueNAS's own).
- **Vendored**, pinned in `dashboards/sources.json` (url at a ref, sha256, licence):
  Node Exporter Full (rfmoz/grafana-dashboards 974cb9e, version 105, grafana.com 1860, Apache-2.0);
  VictoriaMetrics single-node (VictoriaMetrics v1.158.0 = VM_TAG, grafana.com 10229) and
  VictoriaLogs single-node (VictoriaLogs v1.56.0 = VL_TAG, 22084), Apache-2.0.
  `dashboards/vendor` re-fetches, refuses a sha256 change, fixes the datasources.
- **`dashboards/check`**: Grafana's API only (for node2, no browser): each dashboard provisioned,
  each panel's queries through `/api/ds/query` with its variables resolved; `ok`/`empty`/`FAIL`.
- Tests: `pcm validate telemetry` (a temp HOME); `bats containers/telemetry/tests` 14/14
  (dashboards.bats new, static). Smoke on the Mac (podman: Grafana 11.6.16, VM, VL, plugin
  0.36.1, synthetic series and logs in the lab's names): the six listed in their folders,
  provisioned; `check`: ours 37/37 panels with data, none failed in any dashboard. Cleaned up.
- **node2's steps** (after the person pushes stack): `anfs src update stack`; `cim service plan
  telemetry` (`~ pcm up telemetry`: the definition changed; if it says nothing, `pcm up
  telemetry` there), `cim service apply telemetry`, `cim service verify telemetry`; then on node2
  `GRAFANA_PASSWORD="$(cat ~/.local/state/cim/sites/<site>/secrets/services/telemetry/grafana-admin-password)"
  "$(pcm path telemetry)/dashboards/check" --url http://10.40.0.1:8080 --quiet` (the password
  file is where cim runs): six dashboards, provisioned, no FAIL; Site overview, Proxmox VE all
  with data; TrueNAS with data once the NAS exports; an `empty` in ours is a name to fix here.


- 2026-12-18, node2: proven on rws-lab after `pcm up telemetry` (the plan missed the new definition: anfs-fmeta). 6 dashboards provisioned; dashboards/check 0 failed panels. Site overview 17/17 and Proxmox VE 17/17 with data; TrueNAS 3/3 (Graphite flowing); Node Exporter Full 112 with data, 12 empty (collectors off by default or hardware VMs lack: zswap, processes, interrupts, tcpstat, fans, ECC, PSU, throttling); VictoriaLogs 65/2 and VictoriaMetrics 72/3 empty (zero or absent counters in a quiet lab). Verify names router1 for node_* and logs.
