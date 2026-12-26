---
type: item
id: anfs-vrahl
title: "kinds: a failed build wrote a register of #watch lines only"
kind: bug
state: draft
unit: config
repos: [kernel]
alias: [hawthorn]
created: 2026-12-27
generated: {by: claude-code, at: "2026-12-27T05:10:30+08:00"}
---

# kinds: a failed build wrote a register of #watch lines only

During `ppm install -y --reinstall wsm` (2026-12-27 04:57) the kinds register
`~/.local/state/anfs/kinds/declared` (core's `lib/anfs/kinds.sh`, `_anfs_kinds_build`) was rewritten
with only its `#watch` lines and no kind rows: its yq step failed, and the build's failure branch
kept the watches on purpose. pcm, pmm, psm and wsm left the tools list and `rpc.discover`; the live
ui and anfsd saw that for about 5 minutes, until the next install. The second such outage: the
first (00:57, an empty line) was guarded by kernel c5c1d7a5 for a missing tracker only.

The rule: the register is replaced only by a complete build. A failing step (ppm list, yq, the
tracker's read) leaves the old file in place and returns non-zero; the result is checked plausible
(a kind row when an installed package declares kinds) before the `mv`. `lib/anfs/sections.sh`'s
`_anfs_sections_build` has the same flaw (`done < <(... yq ...)`: yq's failure unseen, an empty
register written; and its load then reads nothing).
