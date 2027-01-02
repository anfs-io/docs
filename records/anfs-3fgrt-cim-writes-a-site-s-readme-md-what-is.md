---
type: item
id: anfs-3fgrt
title: "cim writes a site's README.md: what is deployed, in prose and Mermaid, from the site's assets"
kind: idea
state: dropped
unit_id: mgjj62c0y0
name: chess
created_at: "2026-12-18T09:24:29+08:00"
closed_at: "2026-12-29T11:18:57+08:00"
generated: {by: claude-code, at: "2026-12-18T09:24:24+08:00"}
---

# cim writes a site's README.md: what is deployed, in prose and Mermaid, from the site's assets

The person's idea (2026-12-18, reviewing node2's lab results). A site's assets (`sites/<site>`:
hosts.yml, services.yml, the cluster and kinds' files) say what is deployed, but only to someone
who reads YAML and knows cim's kinds. cim should write a markdown file beside them that tells a
human what the site is.

**What it holds** (all derived from the assets, never hand-edited):
- A summary: the site, its hosts and their roles, the services and which host runs each.
- Mermaid diagrams: the network (bridges, subnets, addresses, the router and its LANs); hosts and
  VMs (the Proxmox cluster, HA and replication targets); services and their dependencies
  (authentik on postgres, OpenBao's snapshots to the NAS share); storage (pools, shares, mounts,
  Proxmox storages).
- Tables: hosts (address, role), services (kind, host, listen, version), shares and mounts.
- Where telemetry and logs go; what holds secrets (names only, never values).

**How:** a `cim doc` (or a step of plan/apply) that renders it from the same inventory the layers
read, so it cannot drift; a check (`cim doc --check`, or verify) that fails when the committed file
is stale. *Unsure:* whether it also takes live state (versions, what verify saw), or only declared
state; whether one file or one per layer.

**Done when:** node2's lab's site has the file, a person new to it can say from it alone what runs
where and how it connects, and changing services.yml without regenerating fails the check.

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-osr2 (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
