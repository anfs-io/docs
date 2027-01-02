---
type: item
id: anfs-eobx
title: "stack/fnox: remove leaves $XDG_STATE_HOME/fnox, the state it wrote"
kind: bug
state: done
unit_id: 1pu9rakntj
created_at: "2026-12-16T20:13:32+08:00"
generated: {by: claude-code, at: "2026-12-16T20:10:56+08:00"}
---

# stack/fnox: remove leaves $XDG_STATE_HOME/fnox, the state it wrote

## Spec

Found by anfs-khyn's lifecycle run 3 on Sapphire: `~/.local/state/fnox` is left after
`ppm implode -y`. post_remove deleted only `wraps`; the package also writes `config.toml` (fnox.sh,
at shell start) and points the daemon's sockets at `daemon/`. Fix: post_remove deletes those
(stopping a daemon listening there), keeps what others write (`imports.d/*.toml`, tools'; fnox's
own files such as its audit log), and removes `imports.d/` and the directory only when empty.

## Log

- 2026-12-16, **fixed** in stack 34b6797 (stack/fnox 0.4.8, local main, not pushed): post_remove
  also deletes `config.toml` (+ temps), stops a daemon on `daemon/` and removes its sockets, then
  `imports.d/` and the directory when empty; tools' imports and fnox's own files stay.
  `tests/wraps.bats` 11/11. Proven on a VM by anfs-khyn's next run.
