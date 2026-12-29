---
type: item
id: anfs-tylra
title: "wsm cd/path: an organisation's name fails inside its scope when it has no root space"
kind: bug
state: done
repo_names: [kernel]
name: ochre
created_at: "2026-12-25T18:53:19+08:00"
closed_at: "2026-12-25T19:27:05+08:00"
generated: {by: claude-code, at: "2026-12-25T18:53:15+08:00"}
---

# wsm cd/path: an organisation's name fails inside its scope when it has no root space

`wsm cd cnfs` (and `wsm path`, `show`, `install`, `remove`) fails inside an organisation's scope
when the name is an organisation with no root space of its own:

```
$ cd ~/.local/share/anfs/sources/cnfs/anfs && wsm cd cnfs
wsm: no space cnfs from the current directory (tried cnfs/cnfs, cnfs, cnfs)
```

From `<sources>/cnfs` (no organisation detected) it works: `~/.local/share/anfs/spaces/cnfs`.
The same fails in `<spaces>/cnfs`, `<spaces>/cnfs/technical`, and `wsm path cnfs` in `<spaces>/anfs`.

**Cause:** wsm's `_spec_named` walks the bare name up from the directory's space, then falls back
to the name as written only when it is a space (`_spec_named_exists`); an organisation's own name
(its folder, which `_resolve_query` takes) is not one, so it fails. Outside every organisation the
scope is not on and the name passes through, which is why `<sources>/cnfs` worked.

Expected: an organisation's name resolves from anywhere, as it does outside one; relative names
still resolve first inside a space.

## Log

### 2026-12-25

- state: ready → done (claude-code)
- fixed: kernel a09e1f9b (wsm _spec_named takes an organisation's own name after the walk), merged ff-only
