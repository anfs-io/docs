---
type: item
id: anfs-xfws
title: "anfs-ui: detail pages for a package, a container, a machine, an event (with breadcrumbs)"
kind: idea
state: draft
unit_id: toolkit-api
name: satchel
created_at: "2026-12-16T09:46:39+08:00"
generated: {by: claude-code, at: "2026-12-16T09:46:31+08:00"}
---

# anfs-ui: detail pages for a package, a container, a machine, an event (with breadcrumbs)

Found in anfs-6vcb: the person asked for breadcrumbs "on the other detail pages (a package, a container, a machine, an event)", and core/ui has none: a kind's row is the whole record, and the only detail page is a command's (`/jobs/<id>`, which now has Activity › Commands › the command). A detail page per kind (a package: its package.yml, description, files, depends and who asked; a container: its compose service, ports, logs; a machine: its image, address, console; an event: its whole CloudEvent) would get the same `Views::Crumbs` (System › Packages › stack/ruby, Packages going back to the list as it was through `Anfs::Back`). Worth asking the person which of them earn a page before building any.
