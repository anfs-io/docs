---
type: item
id: anfs-gdchr
title: "cim: no layer gives storage local the snippets and import content the kinds need"
kind: task
state: dropped
unit_id: mgjj62c0y0
name: flask
created_at: "2026-12-18T00:28:08+08:00"
closed_at: "2026-12-29T11:23:23+08:00"
generated: {by: claude-code, at: "2026-12-18T00:18:46+08:00"}
---

# cim: no layer gives storage local the snippets and import content the kinds need

Found in anfs-ak26 (cim 0.9.0). cim's OpenTofu kinds put files on each node's `local` storage:
the members' cloud-init user-data and network-config as **snippets** (vyos, router), and the
router's image, uploaded from the site host, as **import** (`image.path`; content type import,
PVE 8.4+). A Proxmox node's `local` allows neither by default (`iso,vztmpl,backup`), so the
first `cim network apply` fails at the upload. No layer sets it: today it is a hand step,
`pvesm set local --content iso,vztmpl,backup,snippets,import` once on any member (storage.cfg is
the cluster's).

Fix: the cluster layer sets the content types the declared network and service kinds need (or
always `snippets,import` on `local`), shown in `cim cluster plan` as a `~ storage local` line and
checked by `cim cluster verify`; the kinds' `snippets_datastore` and `image.datastore` named in
the check when not `local`.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-knxm (the person, 2026-12-29: rws/technical owns cim); closed here as moved.

### 2026-12-18

- stack@1c7fc13 (cim 0.11.0, on main, not pushed): the cluster layer, not the hosts layer:
  `local`'s directory is per node but its definition (content types) is in /etc/pve/storage.cfg,
  the cluster's, and a joining node's own storage.cfg is replaced. Once, through the plan's via
  member (roles/cluster/tasks/storage.yml): what it allows kept, snippets and import added (pvesh
  set /storage/local --content); `cim cluster plan` shows `~ cluster storage local: content + ...`;
  `cim cluster verify` checks it. Not done: naming a kind's `snippets_datastore` or
  `image.datastore` other than local in the check (the cluster play does not read the kinds'
  entries). Tests: 17/17 cluster tests in cim's Linux bench. (claude-code)
- node2 proves it: `cim cluster plan` (pve1's hand setting: no change), `cim cluster verify`.
