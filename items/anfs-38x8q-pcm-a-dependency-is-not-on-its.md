---
type: item
id: anfs-38x8q
title: "pcm: a dependency is not on its dependents' network (found with telemetry)"
kind: task
state: ready
unit: pcm
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T22:34:29+08:00"}
---

# pcm: a dependency is not on its dependents' network (found with telemetry)

Found building telemetry 0.4.0 (anfs-wesi's log, 2026-12-17): a service a dependent names in
`x-pcm.depends_on` is not put on a network the dependent shares, so the dependent reaches its
container names only when the dependency is in `PCM_ATTACHED_SERVICES`. telemetry's bind hook
warns. Check how postgres and valkey are reached today (host.containers.internal? a shared
network?) and make one rule: the dependency joins the dependent's network at `up`, or bind's
keys give an address that works from any container.
