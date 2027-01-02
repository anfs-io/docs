---
type: item
id: anfs-r1e2
title: "pcm bind.bats 'bind, stopped' fails on main: its compose stub creates no container"
kind: bug
state: draft
unit_id: 2fsc6hvq0z
name: skunk
created_at: "2026-12-17T17:31:02+08:00"
generated: {by: claude-code, at: "2026-12-17T17:29:41+08:00"}
---

# pcm bind.bats 'bind, stopped' fails on main: its compose stub creates no container

Found 2026-12-17 while building [anfs-hsf3](anfs-hsf3-pcm-upgrade-shared-services-majors.md): on
core@dfefad2 (main), `ANFS_TESTS_PMM_PCM=1 bats -f 'bind, stopped' packages/pcm/tests/bind.bats`
fails. `pcm bind` on a stopped service starts it through `compose_command up`, whose
`_pcm_compose_up` (anfs-p81v) now checks every compose service has a container (`podman ps -a`
with `{{.Label "com.docker.compose.service"}} {{.State}}`); the test's podman stub answers that
query with nothing, so up says "no container for app: its build or create failed" and bind exits
1. Expected: the stub reports the started container (as upgrade.bats's does), and the test passes.
The code is likely right; the test predates the check.
