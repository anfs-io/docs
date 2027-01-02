---
type: item
id: anfs-ro9hp
title: "The Debian router as a network entry gets no node_exporter or journal-upload from cim"
kind: task
state: done
closed_at: "2026-12-18T00:28:08+08:00"
unit_id: mgjj62c0y0
created_at: "2026-12-17T23:35:20+08:00"
generated: {by: claude-code, at: "2026-12-17T23:26:47+08:00"}
---

# The Debian router as a network entry gets no node_exporter or journal-upload from cim

Found in anfs-gw0g (cim 0.8.0). The hosts layer installs Debian's `prometheus-node-exporter` and
`systemd-journal-upload` on every Debian host (`debian`, `proxmox` in hosts.yml), pointed at the
site's pcm-telemetry, and the pcm-telemetry kind scrapes them. The Debian 13 router (anfs-p6yf) is
meant to be a network entry (a VM pair cim's network layer makes), not a host in hosts.yml, so
neither reaches it: no node_exporter, no journal in VictoriaLogs, no scrape target.

Fix, either: the router kind's cloud-init / provisioning installs the two packages and the same
`journal-upload.conf.d/cim.conf` (from `cim_telemetry`, which the kind's site.json can carry), and
the pcm-telemetry scrape file takes a network entry's `lan_hosts`; or the router's members join
the hosts layer as hosts once made. Its listen address must be the LAN leg alone (never the uplink).

## Log

### 2026-12-18

- Done in anfs-ak26 (cim 0.9.0, stack@c02ced0): the router kind installs the two agents at first
  boot when the site has telemetry, node_exporter on the member's LAN address; its lan_hosts
  carry the port and pcm-telemetry's scrape takes them. Its verify's gap: anfs-sqx7g.
