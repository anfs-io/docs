---
type: item
id: anfs-jcqz
title: "Lab: VyOS as the lab's router (an automated install, cim's vyos kind)"
kind: plan
state: ready
unit: machine-images
after: [anfs-7rg7]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T19:54:54+08:00"}
---

# Lab: VyOS as the lab's router (an automated install, cim's vyos kind)

From the person, 2026-12-17: after TrueNAS and Ceph, VyOS: the lab's router, so the cluster's
networks look like production (anfs-k1ur): the nodes' uplink through it, VLANs, NAT, firewall,
DNS forwarding. cim already has a `vyos` kind (stack/cloud-infrastructure-manager,
`kinds/vyos/*.tf`): configure it through that, so the lab exercises cim.

- The install: VyOS's own images. Check first what is available without a subscription (the
  rolling ISO, nightly builds) and whether a qcow2/cloud-init image can be built (the vyos-vm-images
  project) so pmm treats it like a cloud image; else its `install image` is interactive
  (anfs-wvhe's installer driving), or a config.boot on the ISO.
- Where: a machine in the lab's pmm.yml, between a pmm nat network (uplink) and the lab's
  networks, the nodes' default route through it.
- Done when: the nodes reach out only through VyOS, cim's vyos kind applies its config, and a
  reset from snapshot brings it back.
