---
type: item
id: anfs-wvhe
title: "pmm: drive an interactive installer (keys plus screen/serial matching)"
kind: plan
state: ready
unit: machine-images
priority: 1
created: 2026-12-17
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
- **How a definition says it**: an image's `install:` script (steps of "wait for <text or
  needle>, type <keys>"), a provisioner-like plugin (`$PMM_CONFIG_HOME/installers/<kind>`, as
  provisioners are), so the library is a stack package's and pmm stays bash.
- **Recording**: whether a sequence can be recorded from a person's run (`pmm up --gui`) rather
  than written, which is the real speed-up.

First targets: TrueNAS SCALE (anfs-ug4q); then any appliance with an interactive installer.

## Log

### 2026-12-17

- state: draft → ready (claude-code)
