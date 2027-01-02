---
type: item
id: anfs-vmjje
title: "cim: a guest a network or service apply makes is replicated only at the next cim cluster apply"
kind: idea
state: dropped
unit_id: mgjj62c0y0
name: matrix
created_at: "2026-12-17T23:00:09+08:00"
closed_at: "2026-12-29T11:29:55+08:00"
generated: {by: claude-code, at: "2026-12-17T22:59:19+08:00"}
---

# cim: a guest a network or service apply makes is replicated only at the next cim cluster apply

Found in anfs-k1ur (stack@484a0cb). Replication and HA are the cluster layer's (cluster.yml's
`replication`, `ha`), and the cluster is below the network and the services: a VM an entry of
either makes (the router, a service's VM) has no replication job or HA resource until the next
`cim cluster apply`. `cim cluster verify` fails meanwhile ("not as declared: replicate vm ...")
and `cim cluster plan` shows the `+` lines, so it is said, not silent.

Options: the network's and the services' apply ending with the cluster's guests step (the cluster
role's `guests.yml`, through the key) for the guests it made; or a `cim apply` that runs the
cluster's guests step again after the layers above. Not decided.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-yss0 (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
