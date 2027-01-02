---
type: item
id: anfs-p81v
title: "pcm up says 'started' when the build failed and no container exists"
kind: bug
state: done
unit_id: 2fsc6hvq0z
created_at: "2026-12-16T05:39:29+08:00"
closed_at: "2026-12-16T07:14:26+08:00"
generated: {by: claude-code, at: "2026-12-16T05:32:29+08:00"}
---

# pcm up says 'started' when the build failed and no container exists

## Spec

Found 2026-12-16 trying anfs-c0gi's option B (a Debian guest whose rootless podman had no user
dbus, anfs-fn05). `pcm -v up ui`:

```
Error: building at STEP "RUN apt-get update ...": while running runtime: exit status 1
ERROR:podman_compose:Build command failed
Trying to pull localhost/anfs-ui:dev...
Error: initializing source docker://localhost/anfs-ui:dev: ... connection refused
Error: no container with name or ID "ui_ui_1" found: no such container
  core/ui       started
next: pcm logs ui -f
```

exit 0, and `pcm logs ui` then says "core/ui has no containers". podman-compose's failures don't
reach pcm's status (it exits 0 or pcm does not read it). Inside `anfs install chorus` the first
try did report `core/ui failed`, then `status` applied `pcm up` and reported `core/ui started`,
so the stack's summary said 14 of 15 with the ui apparently running.

Fix: after `up`, pcm checks the service's containers exist and run (podman's labels: what
`pcm list` reads) and fails, naming the build's error, when not. A bats test with a failing build.

`anfs install chorus -y` itself exits 0 after `Installed 14 of 15 resources` (a resource failed):
a stack install with a failed resource should exit non-zero, so a provision step stops.

## Log

### 2026-12-16

- state: draft → done (claude-code): core f9a1a16, 294202d: pcm up checks its containers exist and one runs (failed, the build's tail, exit 1); a stack install with a failed resource exits 1 (seen on the fresh guest: the step exited 1)
