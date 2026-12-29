---
type: item
id: anfs-wvhe
title: "pmm: drive an interactive installer (keys plus screen/serial matching)"
kind: plan
state: ready
unit_id: machine-images
priority: 1
name: gosling
created_at: "2026-12-17T19:38:17+08:00"
generated: {by: claude-code, at: "2026-12-17T19:37:55+08:00"}
---

# pmm: drive an interactive installer (keys plus screen/serial matching)

From the person, 2026-12-17 (anfs-ug4q, TrueNAS SCALE): an installer with no answer file has
to be typed at. Packer's `boot_command` sends key presses to the VM; it worked, but writing the
sequences by hand was a pain and slow. Find an existing library that does this well, rather than
hand-writing keystrokes, and propose how pmm takes it.

## What to evaluate (the project-eval skill; one recommendation list)

- **Typing**: qemu's QMP `send-key` / `input-send-event` (pmm already has a QMP socket per
  machine), VNC key events (pmm's machines can have VNC), the serial console (when the
  installer runs on one: then plain text, no screen).
- **Waiting for the screen** (what makes it less of a PITA than Packer's fixed waits):
  - serial: an expect library (pexpect, or expect itself) on the console;
  - screen: vncdotool (types, captures, `expect` on a screen region), openQA's os-autoinst
    (needle matching, used by SUSE and Fedora to drive installers; heavy), OCR on a QMP
    `screendump`;
  - Packer's own qemu builder's boot_command code (VNC), and anything newer that does the same.
- **How a resource says it**: an image's `install:` script (steps of "wait for <text or
  needle>, type <keys>"), a provisioner-like plugin (`$PMM_CONFIG_HOME/installers/<kind>`, as
  provisioners are), so the library is a stack package's and pmm stays bash.
- **Recording**: whether a sequence can be recorded from a person's run (`pmm up --gui`) rather
  than written, which is the real speed-up.

First targets: TrueNAS SCALE (anfs-ug4q); then any appliance with an interactive installer.

## Evaluation (2026-12-17, the project-eval skill)

Research, sources and detail: [the research file](anfs-wvhe-pmm-drive-an-interactive-installer-keys.research.md).
Nothing installed, no VM run.

**Verdict.** For TrueNAS the question goes away: its installer (since 24.10; enabled in the live
ISO explicitly from 25.10, and in 27.0, GA this month) runs a **JSON-RPC 2.0 API over a WebSocket
on port 8080** (`ws://<ip>:8080/ws`, `install {disks, authentication, post_install:
{network_interfaces}}`, `reboot`), with DHCP on every NIC and GRUB booting by itself after 15 s.
No keys, no screen: boot the blank machine, forward 8080, make three calls. For the installers
that have nothing like it (VyOS's `install image`, appliances), nothing is worth adopting whole:
Packer only sleeps, os-autoinst is a Perl test framework (GPL-2.0) with its own qemu. The right
shape is **NixOS's test driver's**, built on what pmm has: type with **QMP** (`send-key` /
`input-send-event`, layout-free, socket already there), wait with **OCR on a QMP `screendump`**
(tesseract) or a **regex on the serial console**, and record with **vncdotool's `vnclog`** (MIT,
v2.0.0 last week, very active), turning its pauses into OCR waits. pmm takes it as an
**installer kind**, the provisioner pattern one step earlier, with the code in a stack package.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
| --- | --- | --- | --- | --- | --- |
| TrueNAS unattended | installer RPC API, :8080/ws | hand install (anfs-ug4q step 3) | large, closes with ~40 lines | **integrate** | three calls replace the TUI; anfs-ug4q |
| Typing | QMP send-key/input-send-event; VNC keys | `qmp()` (socat) exists, unused for keys | small | **adopt** (QEMU's) | no VNC, no keymap; machine-images |
| Serial driving | pexpect, expect | console is `-serial file:` (write-only) | medium | **adopt** chardev socket + logfile | the cheap route where an installer has a console |
| Screen waits by text | NixOS `wait_for_text` (tesseract) | none | large | **lift** (MIT) + tesseract | no reference images to keep |
| Screen waits by image / settled | vncdotool `expect`, `stable` | none | medium | **integrate** (MIT) when needed | needles for what OCR misses |
| Packer boot_command | VNC keys + fixed sleeps | none | none worth taking | **ignore** | the pain we are leaving |
| openQA os-autoinst | needles, isotovideo | none | n/a | **lift** idea (GPL-2.0) | needle = region + tag; too heavy to run |
| Recording | vnclog (.vdo keys), autoexpect (serial) | none | large | **integrate** vnclog | the real speed-up; pauses → OCR waits |
| Agent-driven screen | vncdo-mcp, vision models | none | n/a | **watch** | for writing a script once, not for builds |
| Where it lives | n/a | provisioners seam (anfs-ygzm) | small | an **installer kind** | pmm stays bash |

**Ideas to lift**

1. TrueNAS's own API as the TrueNAS installer kind: `list_disks` → `install` → `reboot`, then
   the middleware API (ssh on, key for `truenas_admin`) so pmm's build waits for ssh as usual
   (anfs-ug4q).
2. Installer kinds: `image.yml` `installer: <kind>`; `$PMM_CONFIG_HOME/installers/<kind>` then
   pmm's own; verbs `check` / `fingerprint` / `run`; `run` gets `ANFS_INSTALL_QMP`,
   `_SERIAL`, `_SERIAL_LOG`, `_VNC`, `_PORTS`, `_INPUT` beside `ANFS_IMAGE_*` (machine-images).
3. The serial console as a socket with the log kept: `-chardev socket,...,logfile=serial.log`
   (`qemu_argv_io`), so `pmm logs` is unchanged and a kind can type into it (machine-images).
4. A generic `steps` kind: a line file (`wait-text`, `key`, `type`, `wait-serial`,
   `wait-stable`, `wait-image`, `wait-port`), rendered like answer files; the research file has
   the sketch (stack package).
5. NixOS's OCR trick: tesseract three ways (raw, pre-processed, inverted), any match wins.
6. `pmm image record <image>` (or the kind's `record` verb): vnclog in front of the machine's VNC,
   a screendump + OCR at each key after a pause, written as a first `install.steps`.

**Our distinct ground**: pmm owns the qemu process, so it needs no VNC to type or to see (QMP
both ways), and a kind is a plain executable behind a seam we already have. **Behind**: no
console input at all today (the serial log is a file), and `validate` knows three distros only.

**Risks**: the TrueNAS API is undocumented for this use (built for TrueNAS Connect; `API.md` is
stale; no LICENSE file in the repo, so we call it and copy nothing); it could change between
majors: pin the ISO release and test the kind per release. Anyone on the network can call it
until the install ends (fine on a pmm user network, note it for the lab's `mgmt`). 25.04's ISO
may not start the service (*unsure*): use 25.10 or 27.0. OCR misreads small or styled fonts
(regex on a distinctive word, timeouts that fail loudly, a screendump kept in the build log).
tesseract and websocat are new host dependencies (brew/apt, in the stack package's `check`).

**Was needed from the person** (decided 2026-12-17: yes to all six; 27.0.x for the lab):

1. TrueNAS through its installer API, not through keys? Recommendation: yes; anfs-ug4q step 3
   becomes an image (`stack/truenas`) built by the `truenas` installer kind, on 25.10.x or 27.0.x.
2. Which TrueNAS release for the lab: 25.10 (mature) or 27.0 (current, annual)? Recommendation:
   27.0.x if the ISO entry is new anyway; the kind is the same for both.
3. An installer seam in pmm (`installer: <kind>`, `$PMM_CONFIG_HOME/installers/<kind>`,
   provisioner-style verbs and `ANFS_INSTALL_*` env), with kinds shipped by a stack package
   (`stack/pmm-installers`)? Recommendation: yes; pmm changes only for the seam.
4. The serial console becomes a socket with its log kept (a small `qemu_argv_io` change)?
   Recommendation: yes, with the seam; it is what makes serial installers (VyOS) cheap.
5. A generic `steps` kind (QMP keys, OCR and serial waits) after TrueNAS, its first user VyOS
   (anfs-jcqz) if no VyOS qcow2 route works? Recommendation: yes, second; Python in the stack
   package, tesseract from brew/apt; vncdotool only for `wait-image`.
6. Recording (`vnclog` + OCR waits) as a third step? Recommendation: yes, after `steps` exists
   and has one real script, so the recorder writes a format already proven.

**Follow-ups proposed** (not filed):

- plan, machine-images: pmm installer kinds (the seam, the serial socket, `validate`).
- task, machine-images (stack): `stack/pmm-installers` with the `truenas` kind; anfs-ug4q uses it.
- plan, machine-images (stack): the `steps` kind; then `record`.

**Follow** (for anfs-pu32, proposed): "follow vncdotool: v2 added `stable`, ws:// and `vncdo-mcp`;
watch for OCR or text matching."

**Sources** (read 2026-12-17; the research file lists each with what was read):
github.com/truenas/truenas-installer, github.com/truenas/scale-build,
truenas.com/docs/scale/27/gettingstarted/versionnotes/, github.com/qemu/qemu `qapi/ui.json`,
developer.hashicorp.com/packer/integrations/hashicorp/qemu/latest/components/builder/qemu,
github.com/sibson/vncdotool, github.com/NixOS/nixpkgs `nixos/lib/test-driver`,
github.com/os-autoinst/os-autoinst, github.com/pexpect/pexpect, github.com/vi/websocat,
hostkey.com/blog/43-configuring-automatic-truenas-installation/.

## Log

### 2026-12-17

- state: draft → ready (claude-code)
- evaluated (project-eval): TrueNAS has an installer API; recommendations for the person (claude-code)
