---
type: item
id: anfs-7f58
title: "Kubernetes on RWS's Proxmox cluster: wrap it (as anfs does) or use Helm and kubectl as they are"
kind: idea
state: draft
unit_id: mgjj62c0y0
name: attic
created_at: "2026-12-17T11:11:50+08:00"
generated: {by: claude-code, at: "2026-12-17T11:11:49+08:00"}
---

# Kubernetes on RWS's Proxmox cluster: wrap it (as anfs does) or use Helm and kubectl as they are

The person, 2026-12-17, **later in the backlog, not now**: once RWS runs its Proxmox cluster we will want Kubernetes on it. Open: do we wrap it the way anfs wraps tools (a stack package, cim/ctm layers, pcm-like resources), or use Helm charts and kubectl as they are, since a wrapper may be "just ceremony"? Decide when RWS's cluster is up; depends on cim (anfs-bb2n, records/kwby7lxkjb-cim-eval.md), ctm (anfs-4wig), the Proxmox provider (anfs-cajq).
