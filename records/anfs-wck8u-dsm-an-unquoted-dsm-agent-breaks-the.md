---
type: item
id: anfs-wck8u
title: "dsm: an unquoted DSM_AGENT breaks the generated: line of the front matter it writes"
kind: bug
state: done
unit_id: 1y234rcrkc
created_at: "2026-12-24T05:40:29+08:00"
closed_at: "2026-12-24T05:57:54+08:00"
generated: {by: claude-code, at: "2026-12-24T05:40:06+08:00"}
---

# dsm: an unquoted DSM_AGENT breaks the generated: line of the front matter it writes

## Spec

Finding 2 of the dsm audit ([anfs-2qwi5](anfs-2qwi5-dsm-audit-what-to-delete-merge-or-split.md)):
`new item`, `new doc`, `new item --attach` and `promote` wrote `generated: {by: $DSM_AGENT, ...}`
unchecked, so `DSM_AGENT="claude, opus"` made `opus` a key and a `#` cut the line.

When DSM_AGENT is not an actor's name (letters, digits and `_.:@/+-`), dsm shall refuse the
write (64) and write nothing. One `_dsm_actor` and one `_dsm_generated` in `dsm.sh`, used by the
four writers, `_fmt_actor`, `_nt_by` and `_qa_by`.

## Log

### 2026-12-24

- state: draft → done (claude-code): merged in kernel 8d8ca98b
