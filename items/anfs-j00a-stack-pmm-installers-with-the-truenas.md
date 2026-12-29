---
type: item
id: anfs-j00a
title: "stack/pmm-installers with the truenas kind; stack/truenas image (27.0.x)"
kind: task
state: done
unit_id: machine-images
priority: 1
blocked_by_ids: [anfs-3oay]
created_at: "2026-12-17T20:12:44+08:00"
closed_at: "2026-12-17T20:39:09+08:00"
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

## Log

### 2026-12-17

- state: ready → done (claude-code)
- Built (claude-code), stack@dcb452c on main, not pushed. `packages/pmm-installers` 0.1.0
  (`depends: [pmm, python]`): `~/.config/pmm/installers/truenas` (bash: check, fingerprint = itself
  and the client, run) and `~/.local/lib/pmm.d/pmm-installers/truenas.py`, python3's standard
  library only (a WebSocket client and JSON-RPC 2.0; no websocat). run: forward to the guest's
  8080, wait for the API, `is_adopted`, `adopt`, `authenticate`, `system_info`, `list_disks` (the
  one disk, else vda), `list_network_interfaces`, `install` {set_pmbr = not system_info.efi, as
  the text UI's "Legacy Boot" yes; truenas_admin; DHCP on every interface}, progress into the
  log, `reboot` (the build's `-no-reboot` ends the VM). The password: made once at
  `~/.local/state/pmm/installs/truenas/admin-password` (0600), reused by later builds, never
  printed; an installer error echoing it is scrubbed.
- `isos/isos.yml`: the `truenas` entry moves to the 27 line (download.truenas.com/TrueNAS-27,
  `TrueNAS-{version}.iso`), 27.0.1's sha256 pinned (anfs-ug4q's log; its `.sha256` agrees).
- `images/truenas` 0.1.0: `installer: truenas`, `iso.amd64: truenas@27.0.1`, build 2 cpus / 8G /
  32G, timeouts install 1800, ssh 900 (test.sh's wait). `test.sh` runs on the host: forwards the
  guest's 80, waits for `/api/versions`, then `/ui/` gives 200.
- `tests/truenas.bats` passes (5, against `tests/fake-installer.py`, a fake of the API). Not
  built: node2 runs `ppm install stack/pmm-installers` (after `anfs src update` brings core and
  stack), `pmm image validate truenas`, `pmm image build -v --test truenas`.
- Differs from node2's hand install: set_pmbr is true under SeaBIOS (node2 used false; both should
  boot). DHCP is configured on the build's interface names: a machine whose nics come up under
  other names may need its network set (README).
- 2026-12-17, node2: PASS. `pmm image build -v --test truenas` (core 9a924c3 pmm 0.17.0, stack
  dcb452c pmm-installers 0.1.0): the QMP hostfwd_add forward worked (8080 at 127.0.0.1:2822), API
  up in 30 s, adopt/authenticate, install (vda, set_pmbr true under BIOS, DHCP) in 77 s, installed
  in 109 s; test.sh on the host against the -snapshot boot: /api/versions after 50 s, /ui/ 200;
  163 s in all. Image bfe53c216b1aa69b.qcow2, 4.4 G (not sparsified: a note). Password file 0600.
