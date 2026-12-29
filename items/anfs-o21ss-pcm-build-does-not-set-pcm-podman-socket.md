---
type: item
id: anfs-o21ss
title: "pcm build does not set PCM_PODMAN_SOCKET for a container's build"
kind: bug
state: draft
name: pitcher
created_at: "2026-12-22T22:54:22+08:00"
generated: {by: claude-code, at: "2026-12-22T22:54:21+08:00"}
---

# pcm build does not set PCM_PODMAN_SOCKET for a container's build

Found by the OpenShell spike (anfs-g5i69, 2026-12-22): `pcm build` does not set `PCM_PODMAN_SOCKET`, which `pcm up` does, so a build step that talks to podman (the openshell container's Podman driver) has no socket. Worked around on branch openshell-spike (extensions aaa5d02); see its Spike section for the exact step.
