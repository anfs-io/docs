---
type: document
kind: research
created_at: "2026-12-17T20:02:00+08:00"
---

# anfs-wvhe research: driving an installer with no answer file (2026-12-17)

The evaluation behind [anfs-wvhe](anfs-wvhe-pmm-drive-an-interactive-installer-keys.md). Reading
only: nothing installed, no VM run. Baseline: no earlier evaluation in this source (`grep -ril
'boot_command\|vncdotool\|os-autoinst\|pexpect\|send-key' items notes units` finds only this item).

Sources, read 2026-12-17:

- **TrueNAS installer**: `github.com/truenas/truenas-installer` at e7fa816 (2026-12-15), cloned
  read-only into a scratch directory; its branches `release/25.04.2.6`, `release/25.10.10`,
  `release/27.0.2` read through raw.githubusercontent.com. No LICENSE file in the repo (GitHub
  reports none): we call it, we copy nothing.
- **TrueNAS ISO build**: `github.com/truenas/scale-build` (GPL-3.0) at master, cloned read-only:
  `scale_build/image/iso.py`, `scripts/grub.cfg`, `conf/cd-files/`; iso.py's history (GitHub API).
- TrueNAS 27 release notes (truenas.com/docs/scale/27/gettingstarted/versionnotes/) and press
  (phoronix.com/news/TrueNAS-27-Released): 27.0 is GA in December 2026, the first of the annual cadence.
- hostkey.com/blog/43-configuring-automatic-truenas-installation/ (2023, SCALE 22.12): the
  community route before the API (install once, copy the disk, edit `freenas-v1.db`).
- **pmm**: core's AGENTS.md ("pmm: machines", "Provisioners"); `packages/pmm/home/.local/lib/pmm/`
  `qemu.sh` (`qemu_argv_io`, `qmp`, hostfwd), `build.sh` (kernel+initrd+cpio answer), `media.sh`,
  `machine.sh` (blank machines, `ports:`).
- QEMU `qapi/ui.json` (master): `send-key`, `input-send-event`, `screendump` `format: png` (7.1).
- Packer qemu builder docs (developer.hashicorp.com/packer/integrations/hashicorp/qemu/latest/components/builder/qemu).
- vncdotool: `github.com/sibson/vncdotool` at master, cloned read-only (`LICENSE.txt` MIT,
  `CHANGELOG.md`, `docs/vnclog.md`, `docs/mcp.md`, `docs/commands.md`).
- NixOS test driver: nixpkgs `nixos/lib/test-driver/src/test_driver/machine/{__init__,ocr}.py`
  (nixpkgs is MIT).
- os-autoinst: `github.com/os-autoinst/os-autoinst` README (GPL-2.0).
- pexpect `LICENSE` (ISC); websocat (`github.com/vi/websocat`, MIT).
- Numbers: GitHub REST API, unauthenticated, 2026-12-17 ("90d" = commits since 2026-09-18).

## 1. TrueNAS: the installer has an API (no keys at all)

Since 24.10 the installer is `truenas-installer` (Python). Its `__main__.py` has two modes: the
dialog TUI (`InstallerMenu`, what root's `.bash_profile` on the ISO runs on the console) and
`--server`, a JSON-RPC 2.0 server over a WebSocket on `0.0.0.0:8080`, path `/ws`
(`server/__init__.py`, `serve(8080)`; nginx on :80 proxies `/ws` to it as well). The package
ships `truenas-installer.service` (`ExecStart=python3 -m truenas_installer --server`), and
scale-build enables it in the live ISO (`iso.py`: `systemctl enable truenas-installer.service`,
commit "Make sure truenas-installer is enabled when ISO boots", 2025-05-15). Avahi advertises it
as `_truenas_installer._tcp`. First commit of the server: "Installer HTTP API", 2024-04-16;
present on `release/25.04.2.6`, `release/25.10.10` and `release/27.0.2`.

The methods (`server/api/*.py`; `API.md` is generated and partly stale: it says `admin` where
the code says `truenas_admin`):

| Method | Does |
| --- | --- |
| `system_info`, `list_disks`, `list_network_interfaces`, `get_available_ip_addresses` | what is there |
| `install {disks, set_pmbr, authentication: {username: truenas_admin\|root, password (>=6)} \| null, wipe_disks?, post_install?: {network_interfaces: [{name, aliases: [{type, address, netmask}], ipv4_dhcp, ipv6_auto}]}}` | installs; returns when done; `installation_progress` notifications `{progress, message}` on the way |
| `reboot`, `shutdown` | power |
| `is_adopted`, `adopt`, `authenticate` | optional: once someone calls `adopt`, connections need its key. Not adopted = open |
| TrueNAS Connect methods | registration; not needed |

The live system around it (scale-build `conf/cd-files`): `systemd-networkd` with
`99-wildcard.network` (`Name=*`, `DHCP=yes`): every NIC asks DHCP, so qemu's user network
(10.0.2.15) works and a `ports:` forward to guest 8080 reaches the server; root's password is
`root`, gettys log root in (`agetty --skip-login -f root`) and start the TUI. GRUB
(`scripts/grub.cfg`): default entry `video` when gfxterm loads, `serial` (console=ttyS0,115200n8)
otherwise, timeout 15 s: it boots by itself, no key. The `serial` entry makes the TUI reachable on
ttyS0 too (a fallback, not needed).

So for TrueNAS: boot the blank machine with the ISO, wait for `ws://127.0.0.1:<fwd>/ws` to accept,
`list_disks` (pick the boot disk: the one that is not a pmm `disks:` serial), `install` with the
admin password and the static address (anfs-ug4q's 10.40.0.20 as a `post_install` alias), then
`reboot` (the disk boots before media). After that the installed system's own middleware API
(JSON-RPC over WebSocket, `/api/current`; REST removed in 26) enables ssh and adds the key, which
is anfs-ug4q step 4's territory.

*Unsure until tried*: whether a 25.04 ISO starts the service (the explicit enable landed
2025-05-15, after 25.04.0; `dh_installsystemd --no-start` normally still enables); the disk name
`list_disks` gives a virtio boot disk (`vda` expected); whether the server is reachable before
the TUI is touched (it is a separate unit, so expected yes). Use 25.10 or 27.0, not 25.04.

Other TrueNAS routes, for the record: no answer file or preseed exists in the installer; the
community route (hostkey, 2023) copied an installed disk and edited the config database by hand;
building a disk from scale-build is a full Debian build (GPL-3, root, hours). The API beats all.

## 2. Typing

| Route | Notes |
| --- | --- |
| QMP `input-send-event` / `send-key` | pmm has the socket already (`qmp()`, socat). qcodes, so no keymap: what is sent is a key, layout-independent. `send-key` takes chords (`ctrl-alt-f2`) and a hold time; `input-send-event` per key down/up. Typing text is a char-to-qcode table (US). No VNC needed. Best default |
| VNC key events | Needs VNC on; QEMU maps keysyms through its keymap (`-k`, en-us), and drops a character outside the layout (vncdotool docs/commands.md). Packer types this way. Equal to QMP for ASCII, worse otherwise, one more moving part |
| Serial console | Plain text both ways, no screen at all; works only where the installer runs on a serial console (VyOS, Debian's text installer with `console=ttyS0`, TrueNAS's serial entry). **pmm today writes the console to a file** (`-serial file:serial.log`, `qemu_argv_io`): nothing can type into it. Needs `-chardev socket,id=ser0,path=<sock>,server=on,wait=off,logfile=serial.log -serial chardev:ser0`: the log stays, and a socket appears |

## 3. Waiting on the screen or the console

| Tool | What | Licence | Maturity (API, 2026-12-17) | Fit |
| --- | --- | --- | --- | --- |
| **Packer qemu `boot_command`** | VNC keys; waits are only time (`boot_wait`, `<waitXX>`, `boot_key_interval`); nothing looks at the screen | MPL-2.0 (plugin) | packer-plugin-qemu v1.1.8 2026-11-02, 8 commits/90d | the pain the person had; ignore |
| **pexpect** | expect on a spawned process or fd (socat to the serial socket); regex, timeouts | ISC | 4.9 2023-11-25; quiet (mature) | serial: yes. Or no library: bash `read -t` on `socat - UNIX:` and a regex loop |
| **expect / autoexpect** | Tcl's expect; `autoexpect` records a session into a script | public domain (NIST) | old, stable, in Homebrew and Debian | serial recording (section 4) |
| **QMP screendump + tesseract** | `screendump {filename, format: png}` (QEMU 7.1+), then OCR, regex on the text | QEMU GPL (we call it); tesseract Apache-2.0 | tesseract 5.5.5 2026-11-26, 227/90d | screen waits by text: robust to resolution and colours, no reference images. **NixOS's test driver does exactly this** (`wait_for_text`: three tesseract passes, raw and pre-processed inverted/not, any match wins) and has for years over thousands of tests |
| **vncdotool** | `vncdo`: `type`, `key`, `expect`/`rexpect` (pixel match of a full screen or region against a PNG, fuzz/blur), `stable SECONDS` (screen settled), `capture`; a Python API; `vnclog` recorder; `vncdo-mcp` (an agent drives a VNC screen) | MIT | v2.0.0 2026-12-10, 106 commits/90d, 550 stars; very active this year | the image-match and "settled" waits OCR lacks; recording. Needs VNC on |
| **os-autoinst (openQA)** | `isotovideo`: needles (PNG + JSON regions), `assert_screen`, `type_string`, `wait_serial`; drives qemu itself | GPL-2.0 | 138 commits/90d (no releases: rolling) | proven (SUSE, Fedora) but Perl, its own qemu backend, test-distribution layout; "designed to be executed together with openQA". Ideas only: needles as regions + tags |
| **NixOS test driver** | Python: `send_key`/`send_chars` (QEMU sendkey), `wait_for_text` (OCR), `wait_for_console_text` (serial regex), `screenshot` | MIT (nixpkgs) | maintained in nixpkgs | the closest design to what pmm needs; tied to nix's machine model: lift the shape and the OCR trick, don't adopt |
| QEMU's own functional tests | `wait_for_console_pattern`, `exec_command_and_wait_for_pattern` on serial | GPL-2.0 | in qemu | same idea as pexpect; ideas only |
| vision models (an agent over `vncdo-mcp` or screendump) | an LLM reads the screen and picks keys | n/a | new | good for *writing* a script once; not for a build (not deterministic, costs, needs a model) |

## 4. Recording

- **vnclog** (vncdotool): a VNC proxy; a person installs through a viewer pointed at it, every
  key and pointer event lands in a `.vdo` script with `pause` lines for the timing; it records no
  screen, so no `expect`s (its docs say: add them). As of 2.0 it records QEMU's extended key
  events (the changelog's fix).
- **autoexpect**: the same for a serial session, writing an expect script with the prompts it saw
  as the patterns (so it *does* record waits, the serial case is the easy one).
- **What makes a recording usable** (lifted from the two): turn each recorded pause longer than
  ~1 s into a wait. pmm can do it without a person: during the recording take a QMP screendump at
  each keypress that follows a pause, OCR it, and write `wait-text "<a distinctive line of it>"`
  before the keys. The person reviews a short text file instead of writing one.

## 5. How pmm takes it

pmm has the pieces: a QMP socket per machine (`qmp`, socat), VNC on request (`--vnc`,
`query-vnc`), a console log, blank machines (`media:` + empty disk), port forwards on the user
network (`ports:`), and the provisioner seam (verbs `check` / `fingerprint` / `run`, executables
found in `$PMM_CONFIG_HOME/provisioners/<ext>` then pmm's own, env `ANFS_IMAGE_*`). An image built
from an ISO today goes `kernel + initrd + cpio(answer)` (Debian, Fedora) or a derived ISO
(Proxmox); `validate` says "distro X has no installer (debian, fedora or proxmox)".

The fit: an **installer** is the provisioner pattern one step earlier.

- `image.yml`: `installer: <kind>` (e.g. `installer: truenas`), with the ISO as today
  (`iso:`) and the installer's own input file beside it (`install.json` for truenas,
  `install.steps` for the generic one); `distro:` stays for the shipped three.
- Found as `$PMM_CONFIG_HOME/installers/<kind>`, then `~/.local/lib/pmm/installers/<kind>`.
  Verbs: `check` (what the host lacks: websocat, tesseract, python), `fingerprint` (files in the
  build key: the input file, any reference PNGs), `run` (does the install; exit 0 = installed and
  powered off or ready for ssh).
- `run` gets, besides `ANFS_IMAGE_*`: `ANFS_INSTALL_QMP` (the socket), `ANFS_INSTALL_SERIAL`
  (the console's socket, once pmm has one), `ANFS_INSTALL_SERIAL_LOG`, `ANFS_INSTALL_VNC`
  (host:port, when the kind asks for it), `ANFS_INSTALL_PORTS` (`guest:host` forwards the kind
  asked for, e.g. 8080), `ANFS_INSTALL_INPUT` (the rendered input file), `ANFS_IMAGE_SSH_PUBKEY`.
  The kind declares what it needs (`check` could print it, or a `needs` verb: `vnc`, `serial`,
  `port 8080`), so pmm boots the machine with exactly that.
- After `run`: pmm's build goes on as for any ISO image: wait for ssh with the image's key,
  provision steps, finalize. So the kind leaves the guest reachable by ssh as `user:` with the
  key (TrueNAS: through its middleware API after the reboot).
- **The library is a stack package's**, not core's: e.g. `stack/pmm-installers`, stowing
  `~/.config/pmm/installers/{truenas,steps}` and declaring `brew: [websocat, tesseract]`, python
  deps in its own venv (uv). pmm stays bash; pmm changes only for the seam (the key, the lookup,
  the env, the serial chardev).

The generic `steps` kind: a line file, a superset of what vnclog writes, so a recording is the
first draft:

```
# install.steps: one action per line; waits fail the build at their timeout
wait-text   'Install' 120          # OCR on QMP screendump, regex
key         ret                    # QMP send-key qcode (chords: ctrl-alt-f2)
type        '${PASSWORD}\n'        # QMP input-send-event, US table; rendered like answer files (render)
wait-serial 'login:' 600           # regex on the serial log/socket
wait-stable 3                      # screen unchanged for 3 s (screendump hash)
wait-image  needles/disk.png 60    # optional: region match (vncdotool's expect, or PIL)
wait-port   22 900                 # guest port answers through a forward
```
