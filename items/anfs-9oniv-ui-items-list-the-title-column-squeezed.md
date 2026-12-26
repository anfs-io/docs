---
type: item
id: anfs-9oniv
title: "ui items list: the Title column squeezed to a character or a few at desktop widths"
kind: bug
state: draft
unit: ui
repos: [anfs/kernel, anfs/sdk]
alias: [dimple]
created: 2026-12-26
generated: {by: claude-code, at: "2026-12-26T23:59:22+08:00"}
---

# ui items list: the Title column squeezed to a character or a few at desktop widths

On the ui's items list (`/anfs/items`, wim's ui plugin) the Title column is squeezed to a few
characters at a desktop width, and to about one at 1280.

## Cause

`Views::ListTable` (anfs-ui-kit) lays its table out `table-fixed`, and wim's list gave every
column but Title a fixed width: 800 px in all (ID `w-44` since 5aaee1ee, the alias beside the
id). Beside the rail and the filters the list's pane is 874 px at 1440, so Title got 74 px
(about 714 px at 1280: nothing). The same widths were in dsm's plugin before the split
(anfs-rp3dk): it predates it. The kit had no way to say "this column takes the rest, the others
their content's width".
