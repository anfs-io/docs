---
type: item
id: anfs-7j2wl
title: "pmm: a made machine's interfaces follow its networks: at up (added, removed, address moved)"
kind: task
state: done
unit_id: machine-images
created_at: "2026-12-17T23:58:29+08:00"
generated: {by: claude-code, at: "2026-12-17T23:57:49+08:00"}
---

# pmm: a made machine's interfaces follow its networks: at up (added, removed, address moved)

## Log

### 2026-12-17

Done in core@d91d08b (pmm 0.19.0). On node2 a pmm.yml machine (`truenas`) given a second network and fixed addresses after it was made booted with its old single interface, and validate said nothing. Now a made machine's interfaces follow `networks:` as its `disks:` do: at `up` of a stopped machine (and `install` with `PMM_INSTALL=create`), `ifaces_sync` (interfaces.sh) compares state.yml with the definition (`ifaces_drift`) and, when they differ, gives back the reservations and re-records them with `ifaces_record` (the old record as `<old>`, so MACs are kept): a network added gets a new MAC and its `ip-dhcp-host` reservation, one removed is dropped with its reservation, a changed `ipv4_address` keeps the MAC and moves the reservation, the order is the definition's. An address another machine holds is refused before anything is given back. `up` prints a line per interface changed; `pmm validate` warns per difference ("applies at the next up", "after pmm down" while running). The guest still runs DHCP on every interface (AGENTS.md, `pmm help networks`). Tests: network.bats (added + address moved, removed + reorder via create, a held address refused, a project machine's address moved).

On node2: `pmm down truenas`, `pmm up truenas` (it prints the changes), then `pmm show truenas` lists both interfaces with the .20 addresses.
