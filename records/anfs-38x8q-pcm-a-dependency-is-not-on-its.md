---
type: item
id: anfs-38x8q
title: "pcm: a dependency is not on its dependents' network (found with telemetry)"
kind: task
state: done
unit_id: 2fsc6hvq0z
created_at: "2026-12-17T22:34:30+08:00"
closed_at: "2026-12-24T17:52:16+08:00"
generated: {by: claude-code, at: "2026-12-17T22:34:29+08:00"}
---

# pcm: a dependency is not on its dependents' network (found with telemetry)

Found building telemetry 0.4.0 (anfs-wesi's log, 2026-12-17): a service a dependent names in
`x-pcm.depends_on` is not put on a network the dependent shares, so the dependent reaches its
container names only when the dependency is in `PCM_ATTACHED_SERVICES`. telemetry's bind hook
warns. Check how postgres and valkey are reached today (host.containers.internal? a shared
network?) and make one rule: the dependency joins the dependent's network at `up`, or bind's
keys give an address that works from any container.

## Log

### 2026-12-24

- state: ready → done (claude-code)
- Built (kernel 0b7a3922, extensions b220536): a dependency joins the shared network as its dependent does — one a resource names in x-pcm.depends_on, whichever starts first (deps.sh service_is_dependency), and one start_deps starts for a dependent (a project's: AS_DEPENDENCY). PCM_ATTACHED_SERVICES stays for any other (default postgres valkey kept). telemetry's bind drops the warning and its podman inspect; README and the pcm-containers skill say the rule. A dependency running from before stays off the network until its next up. Tests: pcm network.bats (6, new; 4 fail on main), ingress, edges, dry-run, bind, run, up (bind.bats 'bind, stopped' and run.bats 'a line per service' fail on main too); telemetry bind.bats 10/10; ownership, layering, calls; anfs tool validate: no new rows.
