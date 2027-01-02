---
type: item
id: anfs-2n5v5
title: "ui in its container shows the host's home as /Users/..., never ~ (Dir.home is the container's)"
kind: bug
state: draft
unit_id: 8mw2aomzbf
name: solstice
created_at: "2026-12-19T09:21:48+08:00"
generated: {by: claude-code, at: "2026-12-19T09:20:44+08:00"}
---

# ui in its container shows the host's home as /Users/..., never ~ (Dir.home is the container's)

Found building anfs-iaonu (2026-12-19). The ui shortens a path under the home to `~`
(`Views::Panel#home`, `Views::SkillPage#home`, `Views::SpacePage.home`) with `Dir.home`; in its
container that is `/root`, so every directory on Spaces, a skill's page and the kinds' panels
shows `/Users/<name>/...` whole. The specs pass because their fixtures use `Dir.home` too.

- Fix: the host's home given to the container (compose.yml's environment, e.g.
  `ANFS_HOST_HOME: ${HOME}`), one helper (`Anfs.home(path)`) every view uses, a spec with a
  fixture under another home.
