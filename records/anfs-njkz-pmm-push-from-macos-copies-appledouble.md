---
type: item
id: anfs-njkz
title: "pmm push from macOS copies AppleDouble ._ files into the guest"
kind: bug
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T05:39:29+08:00"
closed_at: "2026-12-16T07:14:32+08:00"
generated: {by: claude-code, at: "2026-12-16T05:28:59+08:00"}
---

# pmm push from macOS copies AppleDouble ._ files into the guest

## Spec

Found 2026-12-16 trying anfs-c0gi's option B on mbp2 (a `pmm.yml` machine on core/debian-13 with
an `anfs: {sources: host}` step).

pmm's guest `push` (`lib/pmm/ssh.sh`, `guest_ssh`) is `tar -C <dir> -cf - . | ... tar -xf -`.
On macOS `tar` is bsdtar, which writes each file's extended attributes (today every file carries
`com.apple.provenance`) as an AppleDouble `._<name>` entry; GNU tar in the guest extracts them as
plain files. The anfs provisioner's `sources: host` copy of mbp2's clones got 10,223 `._*` files,
and `install.sh --sources` then failed in stow:

```
WARNING! stowing .../sources/core/packages/ppm would cause conflicts:
  * existing target is stowed to a different package: .local/._lib => core/packages/anfs/home/.local/._lib
  ...
All operations aborted. (ppm install -f moves them aside)
```

So `sources: host` (and any directory push: an image's `files/`) is broken from a Mac host.

Fix: the push's sending tar must not write Mac metadata: `COPYFILE_DISABLE=1` in its environment
(bsdtar honours it; GNU tar ignores it), or `--no-mac-metadata`/`--no-xattrs` where bsdtar is the
tar. A bats test: a pushed directory from macOS has no `._*` entry. The workaround used in the
trial: `COPYFILE_DISABLE=1 pmm provision ...` after removing the copies in the guest.

## Log

### 2026-12-16

- state: draft → done (claude-code): core a4084ba: pmm's push tars with COPYFILE_DISABLE=1 --no-xattrs --exclude='._*' (the fresh guest's sources: host copy stowed cleanly)
