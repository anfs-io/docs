---
type: item
id: anfs-lwx6
title: "bash, from shell-frameworks/03's log"
kind: idea
state: draft
unit_id: shell-frameworks
tags: [toolkit]
name: quiver
created_at: "2026-12-12T14:00:00+08:00"
---

# bash, from shell-frameworks/03's log

**bash, from shell-frameworks/03's log** (2026-12-12):
- With oh-my-bash, its `grep` and `ls` aliases are expanded into every function defined after
  them (bash fixes aliases at definition). Harmless today. A rule that functions call
  `command grep`?
- Plain bash keeps bash's default history (`~/.bash_history`, 500 lines), while zsh's is in
  `$XDG_STATE_HOME`. stack/bash could own its history the way stack/zsh does.
- oh-my-bash adds about 60 ms to a start. Settings that skip `tput`, or fewer libs, not tried.
- oh-my-bash's `l`/`ll`/`lsa` differ in flags from zsh's (with the deferred 30-ui aliases item).
