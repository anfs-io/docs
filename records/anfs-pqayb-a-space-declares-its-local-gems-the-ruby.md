---
type: item
id: anfs-pqayb
title: "A space declares its local gems: the ruby block links them through gem-local at install"
kind: task
state: draft
name: jade
created_at: "2026-12-24T16:51:49+08:00"
generated: {by: claude-code, at: "2026-12-24T16:51:48+08:00"}
---

# A space declares its local gems: the ruby block links them through gem-local at install

Found 2026-12-24: `~/spaces` moved to `~/.local/share/anfs/spaces`, and every partitia gem link in `~/.local/share/gems` dangled; gem-local's own list (`~/.config/ruby/local-gems`) was empty. The coordinator added the partitia repo and the anfs sdk by `gem-local source add` and rebuilt (extensions e4e0409 fixed the build linking a vendored bundle's gemspecs).

**Decided:** (the person, 2026-12-25) a space declares its local gems: the ruby package's block in space.yml names the repos (cnfs: partitia; anfs: the sdk), and installing the space links them through gem-local (and removing it unlinks them), so no hand-kept list. The SDK's path in an app's Gemfile comes from a setting (`ANFS_SDK_PATH`) or gem-local's link, never a hard-coded `~/spaces` path.
