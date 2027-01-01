---
type: item
id: anfs-walj8
title: "migrate: a package's ~/ run path is looked up under the package root too"
kind: bug
state: draft
unit_id: docs-cleanup
name: moss
created_at: "2027-01-01T14:49:47+08:00"
generated: {by: claude, at: "2027-01-01T14:49:48+08:00"}
---

# migrate: a package's ~/ run path is looked up under the package root too

Found by anfs-20z3d's fix (2027-01-01): under a package root (ANFS_PACKAGE_ROOT, a new machine's ~/.local/share/anfs/extensions) a package's `migrate: run: ["~/.local/lib/<tool>.d/<pkg>/migrate"]` is skipped with a warning: kernel distro/lib/anfs/migrate.sh `_anfs_migrate_argv` (~line 254) expands `~/` to $HOME only, and the script is at the root (~line 331 skips it). Hit: anfs/claude, mise, ruby, pi, opencode. distro/lib/anfs/service-save.sh `_anfs_svs_argv` (~line 74) has the same pattern (no user today).

Also: extensions packages/claude agm.d/claude/hook falls back to $HOME/.local/bin/{agm,wsm} when they are not on PATH; under a root it then silently does nothing.
