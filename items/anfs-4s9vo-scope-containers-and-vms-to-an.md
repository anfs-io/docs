---
type: item
id: anfs-4s9vo
title: "Scope containers and VMs to an organisation or space: one shared instance, or one instance per scope"
kind: idea
state: draft
tags: [christmas-2026]
name: goat
created_at: "2026-12-23T02:27:12+08:00"
generated: {by: claude-code, at: "2026-12-23T02:27:12+08:00"}
---

# Scope containers and VMs to an organisation or space: one shared instance, or one instance per scope

The person's idea (2026-12-23), as Claude summarised it back:

Containers (pcm) and VMs (pmm) need a scope: the host, an organisation, a space or a child space.
Today all are host-scoped: one instance each, data under `~/.local/share/pcm`, mounts at fixed
host paths; nothing knows an organisation or a space.

Two kinds:
1. The app scopes its own content (multi-tenant): one instance at host scope, a slice inside it per
   organisation or space. Postgres already does this (a database and role per dependent); likewise
   GlitchTip (an organisation and its projects), Authentik (a tenant or application), Grafana (an
   org). The app gives the isolation; `pcm bind` gives a dependent its slice.
2. The app cannot: pcm runs one instance per scope that wants it (its own name, data folder, ports,
   settings; mounts into that scope's folder). Not every space needs one; an instance exists only
   where a scope asks for it.

So each container declares which kind it is, and pcm (pmm for VMs) either binds a slice in the
shared instance or runs a scoped instance. Example: GlitchTip collecting only LGAT's errors is a
GlitchTip organisation `lgat` in the host's instance, bound for LGAT's apps.

Open: where a scope's instances and data live (under the organisation's or space's folders?); how a
scoped instance is named and addressed; which shipped containers are which kind.
