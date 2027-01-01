---
type: item
id: anfs-walj8
title: "migrate: a package's ~/ run path is looked up under the package root too"
kind: bug
state: done
unit_id: docs-cleanup
name: moss
created_at: "2027-01-01T14:49:47+08:00"
closed_at: "2027-01-01T19:10:53+08:00"
generated: {by: claude, at: "2027-01-01T14:49:48+08:00"}
---

# migrate: a package's ~/ run path is looked up under the package root too

Found by anfs-20z3d's fix (2027-01-01): under a package root (ANFS_PACKAGE_ROOT, a new machine's ~/.local/share/anfs/extensions) a package's `migrate: run: ["~/.local/lib/<tool>.d/<pkg>/migrate"]` is skipped with a warning: kernel distro/lib/anfs/migrate.sh `_anfs_migrate_argv` (~line 254) expands `~/` to $HOME only, and the script is at the root (~line 331 skips it). Hit: anfs/claude, mise, ruby, pi, opencode. distro/lib/anfs/service-save.sh `_anfs_svs_argv` (~line 74) has the same pattern (no user today).

Also: extensions packages/claude agm.d/claude/hook falls back to $HOME/.local/bin/{agm,wsm} when they are not on PATH; under a root it then silently does nothing.

## Log

### 2027-01-01

- state: draft → done (claude): fixed: kernel 9df30242, extensions deffca7 and a50545b
- landed: job moss-bin, extensions a50545b
  The coordinator hook messages line and listen both resolve agm through one _hook_agm (home bin, else the package root bin, else PATH); anfs/claude 0.14.3; new hook.bats test fails before, passes after. Coordinator reran hook.bats 23/24 (the one failure, "the space wsm.anfs beats ANFS_WSM_ANFS both ways", fails on main too) and failsafe.bats 12/12. Pushed extensions a50545b. coordinator, 2027-01-01.
- landed: job moss-fix, kernel 9df30242, extensions deffca7
  paths.sh: _anfs_package_root (the one place that knows the root) and anfs_home_path <rest> (the home path if it exists, else the root path); migrate.sh _anfs_migrate_argv and service-save.sh _anfs_svs_argv use it; the claude hook finds agm and wsm through anfs_tool_bin (anfs/claude 0.14.2). Coordinator reran after rebase: migrate 13/13, service-save 15/15, ppm root 10/10, install-path 7/7, install-dev 7/7, claude failsafe 12/12. The kernel fix suite hit its hour under load; the agent compared failures by name with main: none new. Pushed kernel 9df30242, extensions deffca7. Left: wsm.d/claude/hook lines 273 and 372 still call $_ANFS_BIN_DIR/agm (home only), a follow-up in job walj8-bin. coordinator, 2027-01-01.
