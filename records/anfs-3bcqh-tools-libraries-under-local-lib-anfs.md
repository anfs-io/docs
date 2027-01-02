---
type: item
id: anfs-3bcqh
title: "Tools' libraries under ~/.local/lib/anfs/tools/<tool>: ANFS_LIB_HOME, lib.tools, adapters' new path"
kind: task
state: draft
unit_id: v2w88ouq21
name: weasel
needs: person
created_at: "2026-12-28T11:06:36+08:00"
generated: {by: claude-code, at: "2026-12-28T11:06:28+08:00"}
---

# Tools' libraries under ~/.local/lib/anfs/tools/<tool>: ANFS_LIB_HOME, lib.tools, adapters' new path

From [silver (anfs-t11yo)](anfs-t11yo-architecture-review-how-every-tool-fits.md) Q8 as amended
by the person (2026-12-28): what anfs puts in `~/.local/lib` is scoped under anfs, as its data is.

## Spec

- `~/.local/lib/<tool>` (agm, dsm, pcm, pmm, vsm, wim, ...) moves to `~/.local/lib/anfs/tools/<tool>`;
  `<tool>.d` goes.
- A root of its own: `ANFS_LIB_HOME` (default `~/.local/lib/anfs`), and a `lib.tools` row in the
  paths register (`distro/lib/anfs/paths`; `anfs path list`), so a machine may move it as any root.
  Today `ANFS_LIB_ROOT="$HOME/.local/lib"` (paths.sh) and the register has no `lib` base.
- An adapter's path: `~/.local/lib/anfs/tools/<tool>/<contract>/<package>`; `anfs_lib_ext` and
  `anfs_lib_dir` find them there; every package's `home/.local/lib/...` links move with it.
- `anfs migrate`: one step that relinks an installed machine (old links out, new in), shown with `-n`
  and reversed by remove and implode.
- The `layout` finding (`lib/anfs/migrate.sh`): nothing of anfs's left flat in `~/.local/lib`.
- tests/calls.sh's `.local/lib/<name>` pattern, ownership's drop-in rule and kernel AGENTS.md
  (XDG rule, Package Structure, "Not a violation") follow the new path; core's docs
  `concepts/files-and-settings.md` too.

No shims: nothing is in production.

## The adapters' path

**Needs the person:** where the adapters go. The spec puts an adapter at
`~/.local/lib/anfs/tools/<tool>/<contract>/<package>`, inside the tool's library; but that library
is one directory link into the tool's package (core AGENTS.md: "`~/.local/lib/anfs/tools/<tool>/`
is always one directory link"), so a link made inside it is written into the tool's source
checkout, beside its code. And no tool names a `<contract>` today: the adapters are
`<tool>.d/<package>` (agm.d/claude, vsm.d/1password, ppm.d/ruby, anfs.d/nats, dvm.d/tsm, wsm.d,
pmm.d). Rec: a root of their own beside `lib.tools`, `lib.adapters`:
`~/.local/lib/anfs/adapters/<tool>/<package>` (`ANFS_LIB_ADAPTERS_HOME`), a real directory per tool
of one link per package, as `<tool>.d` is now; `<tool>.d` goes, `anfs_lib_ext` reads it. The job
`renames` moved the tools' own libraries (the rest of the spec) and left the adapters and core's
git hook runner (`anfs-git-hooks`, named by every repo's `core.hooksPath`) in `~/.local/lib`
(paths.sh's `_ANFS_LIB_LOCAL`) until this is answered.

## Log

### 2026-12-29

- Landed 2026-12-29 by ~/anfs-updater (run 20261228T221125Z-95608, done and verified): job renames ff-merged, kernel 40061af3, extensions d1f35dd, anfs 619449f, runtime 6b54c97, sdk e35bfb4; anfsd rebuilt; anfs migrate relinked 16 packages and rewrote 3 local.env files. Two runs before rolled back cleanly: macOS chmod refused -- after the mode (fixed in 40061af3 with a test), then the ui check ran 1 s after its start (the plan now waits 60 s). Open: the person's questions on this item, the old names in cnfs, lgat and rws files (11 said), the SDK schema re-export.
