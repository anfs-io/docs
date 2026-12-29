---
type: item
id: anfs-pj692
title: "cim truenas kind: set the NAS's interfaces (static compute and storage addresses)"
kind: task
state: dropped
unit_id: machine-images
name: lasso
created_at: "2026-12-17T23:49:37+08:00"
closed_at: "2026-12-29T11:27:13+08:00"
generated: {by: claude-code, at: "2026-12-17T23:49:36+08:00"}
---

# cim truenas kind: set the NAS's interfaces (static compute and storage addresses)

Found on node2 (2026-12-17, anfs-k1ur's storage run): an installed TrueNAS has DHCP on the one NIC
its install saw and nothing on a NIC added later, so the declared `address` and
`storage_address` don't answer. node2 set them by hand through the API (interface.update,
interface.commit with rollback, checkin from the new address). The truenas kind should do it at
adopt: match NICs by MAC (the metal provider knows them), static aliases, default route and DNS,
commit with rollback and checkin, then verify.

## Found on node2 with pmm 0.19.0 (2026-12-18)

pmm 0.19 gave the TrueNAS VM its second NIC and moved mgmt's reservation to .20 (DHCP).
TrueNAS 27 allows DHCP on **only one interface** (`interface.update ipv4_dhcp: true` on a second
is EINVAL), so the storage NIC needs a static alias: node2 set `enp0s4` to 10.41.0.20/24 by
interface.update, interface.commit with rollback, checkin from the new address. The kind should
do exactly that, keyed on the MAC.

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-e8rz (the person, 2026-12-29: rws/technical owns cim); closed here as moved.

### 2026-12-18

- stack@3002792 (cim 0.11.0, on main, not pushed): the truenas kind's interfaces step: ports
  by MAC (the entry's mac/storage_mac, else hosts.yml's mac_address/storage_mac, which the
  playbook passes), mgmt as declared (`mgmt: static|dhcp`; unset, either while it is at its
  address, so the lab's DHCP reservation is no change), storage_address a static alias with DHCP
  off, one commit with a 60 s rollback and a checkin (reconnecting when the commit cut the
  connection), then lan_gateway and lan_dns (network.configuration.update; with DHCP on mgmt the
  lease's are compared, a gateway that differs is a note). Built from the item's call list and
  the address role's midclt steps: node2's own client was not here to read. Tests: truenas, 6/6,
  against the fake middleware. (claude-code)
- node2 proves it: `cim service plan nas` = no changes on the lab as it is (enp0s3 DHCP .20,
  enp0s4 static .20).
