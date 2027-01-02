---
type: item
id: anfs-mi44z
title: "A space's page does not scroll while the pointer is over its repositories' box"
kind: bug
state: draft
unit_id: 8mw2aomzbf
name: jigsaw
created_at: "2026-12-28T18:42:49+08:00"
generated: {by: claude-code, at: "2026-12-28T18:42:40+08:00"}
---

# A space's page does not scroll while the pointer is over its repositories' box

## Spec

Found checking anfs-0326r (2026-12-28): on a space's page (`/anfs/technical`, desktop) the wheel does
nothing while the pointer is over the repositories' box (`.space-repos-scroll`, kernel
`containers/ui/views/space_page.rb`): it is `overflow: auto` with `overscroll-behavior: contain`, so
when it has nothing to scroll it still swallows the wheel instead of passing it to the page. Seen on
main (the live ui) and with anfs-zdd5z's rail alike; only where the pointer lands differs. Fix: the
containment only while the box can scroll (or none), with a headless check that the page scrolls from
over it.
