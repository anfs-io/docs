---
type: item
id: anfs-l71mk
title: "Review the linking strategy: packages and extensions link their files, grown from early ppm"
kind: idea
state: draft
unit_id: 6uto690puj
needs: person
name: mallow
created_at: "2026-12-29T15:55:48+08:00"
generated: {by: claude, at: "2026-12-29T15:55:49+08:00"}
---

# Review the linking strategy: packages and extensions link their files, grown from early ppm

**Needs the person:** 

The person, 2026-12-29, after 0.52.0: review how packages put their files on a host. Packages and
the extensions still link their files (symlinks from the home, `~/.local/bin`, `~/.config`,
`~/.local/lib/anfs.d`, into the source clones or the package root), a strategy that grew from ppm's
first days and was never reviewed as a whole.

Questions:
1. What linking buys (an edit in a clone is live at once, `ppm remove` takes a link) and what it
   costs: a merge is live before anyone installs (the standing "linked packages are live at once"
   rule), a moved or renamed clone breaks every link (the renames of 2026-12-29), a release-following
   host's files change when a source moves, tools that do not follow links (rg, find), macOS and
   Linux differences, implode's sweep for dangling links.
2. The alternatives: copies installed per version (as the updater's copy already is,
   `~/.local/lib/anfs/updater`), a versioned package root with one switch link (Homebrew's
   Cellar and opt/), hard links, or links only on a development host and copies elsewhere.
3. What the release channels need (anfs-lje1i): a stable host should not change until it upgrades.
4. What moves if it changes: ppm's install and remove, the `anfs.d` extension points, the git hooks
   (anfs-3bd9j), the ui's plugins, implode, migrate.
