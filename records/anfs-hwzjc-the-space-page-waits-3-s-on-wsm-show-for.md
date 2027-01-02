---
type: item
id: anfs-hwzjc
title: "The space page waits ~3 s on wsm show for a space like anfs-dev"
kind: bug
state: draft
unit_id: 8mw2aomzbf
name: ticket
created_at: "2026-12-19T20:56:00+08:00"
generated: {by: claude-code, at: "2026-12-19T20:55:07+08:00"}
---

# The space page waits ~3 s on wsm show for a space like anfs-dev

Found building anfs-qen3r (2026-12-19). `/spaces/anfs-dev` takes 3.7-4 s to answer; nearly all of it
is `wsm show anfs-dev --json` (3.0-3.3 s on the host, the same before wsm 0.22's policy and
recorded: measured against wsm 0.21's script). `wsm show lgat/next` is 0.7 s. A Turbo visit to the
page shows nothing until then (a click on a policy link to an ancestor seemed to do nothing for
seconds).

What to look at: where `wsm show` spends it for a space with skills and links (`cmd_list` run
again for the one space, `_skill_list_rows`, `_repo_rows`' git per clone), and whether the page
should render from the Spaces list's row first and fill the rest in (a Turbo frame, lazy).
