---
type: item
id: anfs-20z3d
title: "anfs/claude: the hooks in settings.json name ~/.local/lib, not the package root"
kind: bug
state: done
unit_id: docs-cleanup
name: horseshoe
created_at: "2027-01-01T14:37:11+08:00"
closed_at: "2027-01-01T14:48:42+08:00"
generated: {by: claude, at: "2027-01-01T14:37:12+08:00"}
---

# anfs/claude: the hooks in settings.json name ~/.local/lib, not the package root

Seen on Cherry (clean macOS, new user, `install.sh --dev`, 2027-01-01): every Claude Code hook fails to spawn, ENOENT on `~/.local/lib/wsm.d/claude/hook` and `~/.local/lib/agm.d/claude/hook`. The files are at the package root, `~/.local/share/anfs/extensions/.local/lib/{wsm,agm}.d/claude/hook`; `~/.local/lib` holds only `anfs/`.

Cause: anfs/claude's settings writer (extensions packages/claude/home/.local/lib/wsm.d/claude/settings, HOOK= and GUARD= ~line 77-80) builds the paths from paths.sh's `_ANFS_LIB_LOCAL` ($HOME/.local/lib), not the package root (ANFS_PACKAGE_ROOT). 7fe93523 (anfs-wbk1o) moved dvm's and wsm's adapters to `anfs_lib_ext` but missed this writer; package.yml's `migrate: run: ["~/.local/lib/agm.d/claude/migrate"]` has the same fault.

## Log

### 2027-01-01

- state: draft → done (claude): fixed in extensions, horseshoe-fix merged
- fixed: job horseshoe-fix, extensions 14f481d (claude 0.14.1): hooks, statusLine and wsm's callback from anfs_lib_dir; settings.bats 12/12, claude tests 134/135 (hook.bats 58 fails on HEAD too); migrate's ~/ run path is kernel's, a follow-up
