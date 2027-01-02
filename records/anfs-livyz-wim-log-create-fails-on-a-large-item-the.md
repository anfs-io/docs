---
type: item
id: anfs-livyz
title: "wim log create fails on a large item: the front matter read through a pipe gets SIGPIPE"
kind: bug
state: done
unit_id: 1y234rcrkc
name: parsley
created_at: "2026-12-27T15:02:23+08:00"
closed_at: "2026-12-28T10:56:13+08:00"
generated: {by: claude-code, at: "2026-12-27T15:02:15+08:00"}
---

# wim log create fails on a large item: the front matter read through a pipe gets SIGPIPE

Found by cowbell's sweep (2026-12-27): `wim log create <id> "<text>"` fails on a large item
(anfs-gptfs, over 1,000 lines): its front matter is read with `printf ... | yq
--front-matter=extract`, and yq exits before reading the whole pipe, so printf gets SIGPIPE and the
command fails; the log lines were written by hand. Fix: read the file by path (or a here-string),
never a pipe the reader may close early; a test with an item larger than the pipe buffer (64 KiB).
Look for the same pattern elsewhere in wim and dsm.

## Log

### 2026-12-28

- state: draft → done (claude-code): fixed in kernel a642996c
- fixed, kernel a642996c: dsm's _rec_fm_of hands the text to yq as a here-string, not printf into a pipe (yq stops at the front matter's end; printf took SIGPIPE past the pipe's buffer). Reproduced first in a temp HOME (a 200 KiB item: dsm: --from: its front matter is not YAML..., exit 65). Tests: dsm store-records.bats (record update --from, 200 KiB; fails without the fix), wim write.bats (log create on a large item, --trailer twice, update after); wim's 68, dsm's 99 ok. The rest of wim and dsm searched: no other printf into a reader that stops early. --trailer was there on log create already (now in its help's example, the README and the wim skill). Checked live: cowbell's 100 KB item logged by wim log create
