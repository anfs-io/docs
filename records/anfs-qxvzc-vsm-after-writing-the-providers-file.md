---
type: item
id: anfs-qxvzc
title: "vsm: after writing the providers file, fnox's imports list is stale until a new shell"
kind: bug
state: ready
unit_id: dzgujhsh3o
tags: [fleet, security]
name: sorrel
created_at: "2026-12-22T06:00:43+08:00"
generated: {by: claude-code, at: "2026-12-22T06:00:08+08:00"}
---

# vsm: after writing the providers file, fnox's imports list is stale until a new shell

Left over from anfs-1whd (its second part; the "no plugin" message now names the package, stack
e9f9cc5). After the plugin is installed and vsm writes `imports.d/vsm.toml`, fnox still says "No
providers configured" because stack/fnox's generated `~/.local/state/fnox/config.toml` (its
`import =` list) is written at shell start and predates the file. vsm should, after writing a
providers file, regenerate that list (stack/fnox's generator, callable outside a shell start) or
say "open a new shell". Needs a decision on which, and a callable generator in stack/fnox.
