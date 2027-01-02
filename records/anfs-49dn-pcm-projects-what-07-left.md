---
type: item
id: anfs-49dn
title: "pcm projects: what 07 left"
kind: idea
state: draft
unit_id: vyc5p2ov6a
tags: [toolkit]
name: spaniel
created_at: "2026-12-15T19:32:15+08:00"
---

# pcm projects: what 07 left

**pcm projects: what 07 left** (2026-12-15, machines/07): a project's snapshots and `reset` are
refused (its data is podman's named volumes, which `snapshot create` does not copy); a project is
only reachable from its directory (or `-f`): `pcm ps -a` elsewhere shows its containers as
`<project>/<service>` with FROM `project`, but `pcm down <project>` there does not find it (pmm
finds a project's machines anywhere by their records; pcm keeps none for a project). A project
and a catalog service of one name are one compose project (Compose's rule, `-p <name>`): pcm
refuses to start the second, as for two sources' resources. Completion does not offer a
project's services yet.
