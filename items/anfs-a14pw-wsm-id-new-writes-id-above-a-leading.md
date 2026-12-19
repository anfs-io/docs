---
type: item
id: anfs-a14pw
title: "wsm id --new writes id: above a leading ---, leaving space.yml two YAML documents"
kind: bug
state: draft
unit: wsm-spaces
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T09:20:44+08:00"}
---

# wsm id --new writes id: above a leading ---, leaving space.yml two YAML documents

Found building anfs-iaonu (2026-12-19). `anfs_space_id_write` (core/anfs `lib/anfs/events.sh`)
puts `id: <id>` before the first line that is not blank or a comment; a space.yml that began
with `---` gets the id above it, so the file is two YAML documents (`id:` alone, then the rest).
On this machine: anfs-dev's root space, cnfs/apps, cnfs/partitia.

- wsm's manifest read copes, but `wsm ls <id> --json` printed two `{containers, machines}`
  objects (not JSON) for such a file until wsm 0.19.1 merged every document there; anything
  else reading space.yml as one document (a ui page, yq without `ea`) sees only the id.
- Fix: write the id after a leading `---` (and fold the existing files: drop the `---` under
  the id). A test in wsm's ids.bats for a space.yml that starts with `---`.
