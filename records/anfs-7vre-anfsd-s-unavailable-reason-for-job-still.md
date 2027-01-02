---
type: item
id: anfs-7vre
title: "anfsd's unavailable reason for job: still names anfs-dev/dev"
kind: bug
state: draft
unit_id: 4oxn1ouk65
tags: [opening-night]
name: fudge
created_at: "2026-12-17T00:59:41+08:00"
generated: {by: claude-code, at: "2026-12-17T00:59:17+08:00"}
---

# anfsd's unavailable reason for job: still names anfs-dev/dev

runtime's `go/internal/space/space.go` says "job: needs anfs work (anfs-work, from the package
anfs-dev/dev), not on anfsd's PATH: ppm install anfs-dev/dev, or job: none". Since anfs-7834
`anfs-work` is core/anfs's: the reason should say `ppm install core/anfs` (core/anfsd's
`tests/bus.bats` fixture quotes the old text too). Left as it was by anfs-7834 (core and anfs-dev
only); needs an anfsd release.
