---
type: item
id: anfs-3oay
title: "pmm installer kinds: the seam, the serial console socket, validate"
kind: plan
state: done
unit_id: machine-images
priority: 1
created_at: "2026-12-17T20:12:44+08:00"
closed_at: "2026-12-17T20:39:08+08:00"
generated: {by: claude-code, at: "2026-12-17T20:12:42+08:00"}
---

# pmm installer kinds: the seam, the serial console socket, validate

From anfs-wvhe's evaluation, its recommendations accepted by the person 2026-12-17 (yes to all
six). The design, sources and caveats are there and in its research file; this is one of its
follow-ups.

Core/pmm: `installer: <kind>` in image.yml (a root image with media and no answer file), found at
`$PMM_CONFIG_HOME/installers/<kind>` then pmm's own dir, verbs `check`, `fingerprint`, `run`
(provisioner-shaped), `ANFS_INSTALL_*` (the VM's QMP socket, serial socket, the guest's address
when known, the image dir, a work dir, the vars), in the build key through `fingerprint`;
`validate` checks the kind. The serial console becomes a chardev socket whose log is still kept
(`qemu_argv_io`). Tests in pmm's suite (stubs); the real proof is anfs-j00a (stack/truenas) on node2.

## Log

### 2026-12-17

- state: ready → done (claude-code)
- Built (claude-code), core@9a924c3 on main, not pushed; core/pmm 0.17.0. `lib/pmm/install.sh`:
  `installer: <kind>`, the kind at `$PMM_CONFIG_HOME/installers/<kind>` then pmm's own
  `installers/` (none shipped), verbs `check`, `fingerprint` (`installer <kind>` plus what it names
  in the build key; no finalize line), `run`. `ANFS_INSTALL_*`: KIND, DIR, ARCH, WORK, VARS (a JSON
  file), STATE (`$PMM_STATE_HOME/installs/<image>/`, 0700: STATE as pcm's generated passwords are),
  and for run QMP, SERIAL, SERIAL_LOG, FORWARD, FIRMWARE (bios|uefi), TIMEOUT. pmm boots the ISO
  as a CD with `-no-reboot` on the user-mode network; the kind ends the VM; `installer.log` is the
  kind's output, `install.log` the console's.
- **Decided:** the guest is reached through `ANFS_INSTALL_FORWARD <guest port>`: a script pmm
  writes per boot that runs qemu's `hostfwd_add` on net0 through QMP's `human-monitor-command`
  and prints the 127.0.0.1 port (from `PMM_SSH_PORT_BASE`+600). No libvirt network and no port
  declared ahead; the kind asks for what it needs.
- **Decided:** no login is faked. An installer image has no pmm user or key: no ssh boot, no
  provision steps (validate refuses them), no finalize, `user:` warned about, nothing `from:` it
  (validate). Its `test.sh` runs on the host against a `-snapshot` boot (`_test_on_host`:
  `ANFS_TEST_FORWARD`, `_QMP`, `_SERIAL`, `_SERIAL_LOG`, `_TIMEOUT` = timeouts.ssh,
  `ANFS_INSTALL_STATE`). A machine from it is not waited for (as a blank one); `pmm shell`
  refuses it; `pmm down` of any machine with no pmm key goes to ACPI at once (it waited 60 s on
  an ssh that could not log in).
- Serial console: `-chardev socket,id=ser0,path=<sock dir>/<name>.serial,server=on,wait=off,
  logfile=<log> -serial chardev:ser0` (`qemu_argv_io`, `qemu_serial_sock`), every qemu run; the
  socket is removed with the QMP one.
- `pmm help images`, the builds topic and core's AGENTS.md ("Images", "Installer kinds", the XDG
  table) say all of it. Checked by hand in a temp HOME: `pmm image validate` and `image show
  --json` of stack's truenas through the seam. `tests/installer.bats` (new) and the adjusted
  `machine.bats`/`media.bats` lines are unrun (pmm's suite is off); bash -n and shellcheck clean.
- 2026-12-17, node2: PASS. `pmm image build -v --test truenas` (core 9a924c3 pmm 0.17.0, stack
  dcb452c pmm-installers 0.1.0): the QMP hostfwd_add forward worked (8080 at 127.0.0.1:2822), API
  up in 30 s, adopt/authenticate, install (vda, set_pmbr true under BIOS, DHCP) in 77 s, installed
  in 109 s; test.sh on the host against the -snapshot boot: /api/versions after 50 s, /ui/ 200;
  163 s in all. Image bfe53c216b1aa69b.qcow2, 4.4 G (not sparsified: a note). Password file 0600.
