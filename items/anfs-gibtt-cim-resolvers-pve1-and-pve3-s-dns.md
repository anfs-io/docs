---
type: item
id: anfs-gibtt
title: "cim resolvers: pve1 and pve3's DNS drifted after a restart; node_exporter not running"
kind: bug
state: ready
unit: deploy
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T00:50:21+08:00"}
---

# cim resolvers: pve1 and pve3's DNS drifted after a restart; node_exporter not running

Found on node2 (2026-12-18): after the stopped `storage-telemetry` snapshot restarted pve1-3, `cim host apply` changed pve1 and pve3 again: resolvers ("pvesh set /nodes/<node>/dns") and, on pve1, "node_exporter runs, at boot too". So the 0.8.1 resolvers (dhclient hook, dhcpcd nohook) do not hold across a reboot on PVE 9, and node_exporter did not start at boot on pve1. Find which DHCP client rewrote resolv.conf at boot (journal of the boot), fix it so `cim host plan` shows no changes after a reboot, and add a reboot to the lab proof.
