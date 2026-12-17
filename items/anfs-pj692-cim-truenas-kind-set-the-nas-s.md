---
type: item
id: anfs-pj692
title: "cim truenas kind: set the NAS's interfaces (static compute and storage addresses)"
kind: task
state: ready
unit: machine-images
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T23:49:36+08:00"}
---

# cim truenas kind: set the NAS's interfaces (static compute and storage addresses)

Found on node2 (2026-12-17, anfs-k1ur's storage run): an installed TrueNAS has DHCP on the one NIC
its install saw and nothing on a NIC added later, so the declared `address` and
`storage_address` don't answer. node2 set them by hand through the API (interface.update,
interface.commit with rollback, checkin from the new address). The truenas kind should do it at
adopt: match NICs by MAC (the metal provider knows them), static aliases, default route and DNS,
commit with rollback and checkin, then verify.
