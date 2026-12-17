---
type: item
id: anfs-sqx7g
title: "cim: pcm-telemetry's verify does not expect node_* from a router's members (lan_agents)"
kind: idea
state: draft
unit: deploy
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T00:18:43+08:00"}
---

# cim: pcm-telemetry's verify does not expect node_* from a router's members (lan_agents)

Found in anfs-ak26 (cim 0.9.0). The router kind's members run node_exporter when the site has
telemetry; their `lan_hosts` record the port, and `cim_lan_agents_json` puts them in the
playbook's `site.json` (`lan_agents`), so pcm-telemetry's `scrape.d/cim-<site>.yml` scrapes them.
Its verify still checks `node_*` and journald logs only for `tel.agents` (the Debian hosts of
hosts.yml): a router whose agents are down passes `cim service verify telemetry`. Add the
lan_agents' names to the node_* and logs checks (the router's own `verify.sh` does not look at
telemetry).
