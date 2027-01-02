---
type: item
id: anfs-wbk1o
title: "pmm finds no installer a package ships in the package root; cim-lab lacks podman and pcm"
kind: bug
state: done
unit_id: g3hz3eprph
name: wingspan
created_at: "2026-12-30T02:14:06+08:00"
closed_at: "2026-12-30T05:43:28+08:00"
generated: {by: claude, at: "2026-12-30T02:14:06+08:00"}
---

# pmm finds no installer a package ships in the package root; cim-lab lacks podman and pcm

Report 3b5848eb from rws/technical (2026-12-29T18:13Z, node3, fresh Debian 13, 0.52.0): with packages in the package root (the default on a new machine, ~/.local/share/anfs/extensions), `pmm image build anfs/truenas` fails: nothing provides the 'truenas' installer. pmm's install.sh:61 looks in $ANFS_PMM_CONFIG_HOME/installers and $ANFS_PMM_LIB_HOME/installers, but ppm links anfs/pmm-installers' truenas at ~/.local/share/anfs/extensions/.config/anfs/tools/pmm/installers/truenas. It blocks rws's NAS in its lab. Also: the cim-lab stack (anfs/extensions) lacks anfs/podman (the proxmox image's build needs it) and anfs/pcm (cim's pcm kinds). The class: every tool that finds resources a package ships (pmm's installers and images, pcm's containers, others) must look in the package root too; same family as anfs-u2r9o and anfs-59reh.

## Log

### 2026-12-30

- confirmed live by rws/technical (2026-12-30, note ced6b03f): on node3's lab, anfs/truenas built and installed unattended and cim set up the NAS whole for the first time; OpenBao 0.1.1 up from nothing with its Raft snapshot on the NAS.
- the answer to 3b5848eb named kernel 16adb34f before the merge landed; the merge is kernel 7fe93523 (rebased over keel's ui fix); a correcting note sent to rws/technical.
- state: draft → done (claude): fixed by 3b5848eb, kernel 7fe93523
- fixed: job wingspan-fix, kernel 16adb34f and extensions c14a907, merged ff-only (rebased; cim to 0.16.8 over main's 0.16.7): what a package ships is found under the package root (core's anfs_conf_dirs, anfs_conf_file; pmm, pcm, agm, dvm, wsm, tsm, truenas, pim, ventoy, bitwarden, ovm, cim, vsm), cim-lab 0.1.1 brings podman and pcm. Eight new tests fail before and pass after; no failure that main lacks. Follow-ups left: herdr, txtx, surfpool install into ~/.local/bin; installer kinds' place is anfs-wvhe's.
