---
type: item
id: 5r651wl1y8
title: "After a boot, podman restarts only restart: always containers; ours say unless-stopped"
kind: bug
state: draft
unit_id: docs-cleanup
name: globe
created_at: "2027-01-02T07:25:24+08:00"
generated: {by: claude, at: "2027-01-02T07:25:25+08:00"}
---

# After a boot, podman restarts only restart: always containers; ours say unless-stopped

## What

Podman's podman-restart.service (5.4.2 up to 5.7.0) starts only containers with `--filter
restart-policy=always` after a boot; podman's main branch has moved to `should-start-on-boot=true`
("Always Or Unless-Stopped"). The kernel's ui and fleet-ui containers and the pcm-containers
skill's example use `restart: unless-stopped`, so on Debian 13 they do not come back after a boot.
Found by the fix of rws's report 970f7839 (kernel af1c0ab1), 2027-01-02; not verified on Linux.

## Wanted

Decide the policy pcm's containers use (always, or a start at boot pcm arranges itself) so every
container comes back after a boot on the podman versions the fleet runs, with a test.
