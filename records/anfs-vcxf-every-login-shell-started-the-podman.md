---
type: item
id: anfs-vcxf
title: "every login shell started the podman machine"
kind: task
state: done
tags: [toolkit]
created_at: "2026-12-13T14:00:00+08:00"
closed_at: "2026-12-13T14:00:00+08:00"
---

# every login shell started the podman machine

**Done** (core `96f1c10`, core/podman 0.1.4, branch `repo-alias`): **every login shell started
the podman machine** (`sh/20-tools/podman.sh`), which on a Mac VM printed `Error:
podman-machine-default: VM does not exist` at every login. Removed: `pcm up` creates and starts
it when a container needs it.

