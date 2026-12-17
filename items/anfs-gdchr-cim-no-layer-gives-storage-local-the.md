---
type: item
id: anfs-gdchr
title: "cim: no layer gives storage local the snippets and import content the kinds need"
kind: task
state: draft
unit: deploy
created: 2026-12-18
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
