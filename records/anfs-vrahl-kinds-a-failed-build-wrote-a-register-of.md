---
type: item
id: anfs-vrahl
title: "kinds: a failed build wrote a register of #watch lines only"
kind: bug
state: done
unit_id: v2w88ouq21
repo_names: [kernel]
name: hawthorn
created_at: "2026-12-27T05:10:38+08:00"
closed_at: "2026-12-27T05:26:30+08:00"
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

## Log

### 2026-12-27

- state: draft → done (claude-code)
- fixed: kernel b43e5428, c0aaaca8, e5c5c383 (job kinds-partial), ff-merged; core reinstalled, the live register has pcm's, pmm's, psm's and wsm's rows
  The kinds build (and the sections one) now checks every step's status (ppm list, the tracker's
  manifests, both yq calls: no process substitution), requires a kind row when an installed package
  declares kinds, and only then moves the temp file over the register; any failure keeps the old
  register and returns 1, so the next start retries (the tracker stays newer). Tests, temp HOME:
  kinds-cache.bats 8/8, sections.bats 14/14, wsm sections.bats 14/14, source.bats 40/40; resolve.bats
  37/38 and registry.bats 73/78 (resolve 31 and registry 41-43, 77-78 fail on main too); ownership,
  layering, calls clean. Why yq failed at 04:57 is not found: a read-only probe of the build's two
  steps ran 51 times across `ppm install --reinstall` of anfs/core and of wsm and built 69 rows every
  time (yq is brew's, unlinked since 12-16; ppm keeps wsm's tracker through a reinstall), so it is no
  race with ppm's writes; likely another process's environment (a test run at 04:56-04:58). Also
  found: yq answers a line of no kind (" package=<org>/<name>") for a value it cannot read.
  Coordinator's agent, 2026-12-27.
