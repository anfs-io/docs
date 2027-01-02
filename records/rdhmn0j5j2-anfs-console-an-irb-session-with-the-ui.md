---
type: item
id: rdhmn0j5j2
title: "anfs console: an IRB session with the ui's models, a space or store opened on the command line"
kind: task
state: done
unit_id: 6ee2b9sfi6
name: banner
created_at: "2027-01-02T12:56:17+08:00"
closed_at: "2027-01-02T13:18:36+08:00"
generated: {by: claude, at: "2027-01-02T12:56:18+08:00"}
---

# anfs console: an IRB session with the ui's models, a space or store opened on the command line

## What

The person (2027-01-02): the ui ships a console, an IRB session with what the ui has loaded (the sdk, the models, the plugins' libraries, its rpc client), so a person can open a space or a store on the command line and explore the models as the ui uses them.

## Shape

- `bin/console` in the ui container (kernel/containers/ui), run by `anfs console [<space>]` on the host (`pcm exec` into the running ui, a terminal attached); the space defaults to the current directory's (wsm).
- Helpers: `space "anfs/technical"` (the space), `store "anfs/technical"` (its store: `store.items.where(state: "ready")`, `item.unit`, `item.blocked_by`, `store.reports`), `reload!`, `help`.
- Read only by default: a write through the models is refused unless the console was started with `--write` (writes go through dsm, commits to the real store).
- Built on today's sdk; its class names follow beret Q13 (`Anfs::Item`, `Cnfs::Proposal`) when that lands.

## Log

### 2027-01-02

- state: draft → done (claude): anfs ui shell, kernel eecf7a44
- landed: anfs ui shell
  - landed 2027-01-02: kernel 15019f69..eecf7a44 (4 commits) merged and pushed; the ui restarted (irb in its bundle); anfs ui shell anfs/technical answered store.items.count 1232 read only. Named shell, not console: the grammar's verb for an interactive shell.
