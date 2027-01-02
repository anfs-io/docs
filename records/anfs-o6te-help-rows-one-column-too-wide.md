---
type: item
id: anfs-o6te
title: "Help rows one column too wide"
kind: idea
state: draft
unit_id: 88snwjneq8
tags: [toolkit]
name: pencil
created_at: "2026-12-14T14:00:00+08:00"
---

# Help rows one column too wide

**Help rows one column too wide** (2026-12-14, cli/03 phase 4): a list's `--help` has the
library's `[PATTERN]…  Only rows whose <key> matches one of these globs (node*)` row at 81-82
columns when the first key is long (anfs list, psm list, pcm ps, vsm status, every `config list`);
`ppm install --help`'s `<PACKAGE-SPEC>…` row is 81. Not looked into (the label column, or how
the wrap counts `…`). `cim device define --help` is 61 lines (limit 60).
