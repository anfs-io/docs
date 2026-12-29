---
type: item
id: anfs-067x
title: "pmm image export/push of an installer image: its install state and the ssh key"
kind: idea
state: draft
unit_id: machine-images
blocked_by_ids: [anfs-j00a]
tags: [security]
name: crimson
created_at: "2026-12-17T20:29:48+08:00"
generated: {by: claude-code, at: "2026-12-17T20:29:32+08:00"}
---

# pmm image export/push of an installer image: its install state and the ssh key

Found building anfs-3oay (2026-12-17). An installer image (`installer: <kind>`) has no pmm login,
and what its install generates (TrueNAS's admin password) is in
`$PMM_STATE_HOME/installs/<image>/`, not in the image. `pmm image export` (and so `push`/`pull`)
still writes the root's ssh key into the manifest, making one with `img_key` when there is none
(`image-export.sh`), and carries nothing of the install's state: a pulled TrueNAS build arrives
without its admin password, and with an ssh key nothing uses.

Wanted: export leaves the ssh key out for an installer image (`ssh_key: null`, import accepting
it), and either carries `installs/<image>/` in the manifest (0600, like the key) or says plainly
that the receiving host has no password for the build. Decide which with the person: a password
in a transferred file is a new place for a secret.
