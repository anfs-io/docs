---
type: item
id: anfs-51cm0
title: "anfs/tmux fails to install where the package root is not the home: tpm finds no tmux.conf"
kind: bug
state: draft
unit_id: 4s0uotm6r0
tags: [opening-night]
name: frigate
created_at: "2026-12-22T22:49:42+08:00"
generated: {by: claude-code, at: "2026-12-22T22:49:33+08:00"}
---

# anfs/tmux fails to install where the package root is not the home: tpm finds no tmux.conf

Found on anfs-g3v89's phase 1 test bed (a pmm Debian 13 VM, the real installer from the implode
branches, 2026-12-22): `ppm install anfs/tmux` fails, every time, fresh or again:

```
anfs/tmux     failed     its install hooks exited 1
              Cloning into '/home/pmm/.local/share/tmux/plugins/tpm'...
              unknown variable: TMUX_PLUGIN_MANAGER_PATH
              FATAL: Tmux Plugin Manager not configured in tmux.conf
```

The package root there is `~/.local/share/anfs/extensions` (ANFS_PACKAGE_ROOT), so tmux.conf is
linked at `<root>/.config/tmux/tmux.conf`, and nothing puts one at `~/.config/tmux` (not in
PPM_HOME_PLACES). tmux, and tpm's install script that the hook runs, read the home's. Either
`.config/tmux/` goes into PPM_HOME_PLACES (as `.config/mise/` did), or the hook starts tmux with
`-f <root>/.config/tmux/tmux.conf`; the first also fixes tmux itself at run time. The bed
(`~/scratch/implode-bed/bed all`) reproduces it.
