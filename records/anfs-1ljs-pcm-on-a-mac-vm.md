---
type: item
id: anfs-1ljs
title: "pcm on a Mac VM"
kind: task
state: done
tags: [toolkit]
created_at: "2026-12-13T14:00:00+08:00"
closed_at: "2026-12-13T14:00:00+08:00"
---

# pcm on a Mac VM

**Done** (core `26c80e3`, pcm 0.4.4, branch `fresh-install`): **pcm on a Mac VM** downloaded and
created the podman machine, then failed twice with "krunkit exited unexpectedly". It now checks
`kern.hv_support` first and exits 69 with one line; `pcm machine supported` asks alone.

