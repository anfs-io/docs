---
type: item
id: anfs-j00a
title: "stack/pmm-installers with the truenas kind; stack/truenas image (27.0.x)"
kind: task
state: ready
unit: machine-images
priority: 1
after: [anfs-3oay]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T20:12:42+08:00"}
---

# stack/pmm-installers with the truenas kind; stack/truenas image (27.0.x)

From anfs-wvhe's evaluation, its recommendations accepted by the person 2026-12-17 (yes to all
six). The design, sources and caveats are there and in its research file; this is one of its
follow-ups.

Stack: a package `pmm-installers` shipping `~/.config/pmm/installers/truenas` (the installer API
client: wait for :8080 on the guest's DHCP address, adopt, authenticate, list_disks, install
{the system disk, set_pmbr by firmware, truenas_admin with a generated password kept in pmm's
STATE like a key, dhcp}, follow installation_progress, reboot), with websocat or python as its
declared dependency. An ISO entry for TrueNAS 27.0.1 (sha256 in anfs-ug4q's log). `images/truenas`
(image.yml, README, test.sh: the web UI and `/api/versions` answer). Built and tested on node2 with
`pmm image build --test truenas`; then anfs-ug4q's machine runs from the image.
