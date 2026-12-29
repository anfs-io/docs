---
type: item
id: anfs-m5qb3
title: "dvm's device in code: the anfs device command, the devices/ kind, DEVICE_<device> accounts, keys"
kind: task
state: draft
unit_id: remote-agents
blocked_by_ids: [anfs-udzpy]
tags: [fleet, security]
name: millpond
created_at: "2026-12-24T02:03:42+08:00"
generated: {by: claude-code, at: "2026-12-24T02:02:37+08:00"}
---

# dvm's device in code: the anfs device command, the devices/ kind, DEVICE_<device> accounts, keys

From anfs-udzpy (the person, 2026-12-24): host is the bus's word for a computer running anfs,
leaf for one that joined a hub; "device" is avoided. The docs, the dvm skill and dvm's help say
host or leaf now; what follows still says "device".

## What to rename

- The command `anfs device <verb>` and dvm's own name ("the device manager"); the kind
  `devices/` (`devices/<name>/device.yml`, `meta.kinds`' noun and summary, resolve's marker,
  the ui kit's fake kinds); dvm's package.yml description and `dvm.env`'s comments.
- dvm's messages ("this device's bus key pair", "the device has not run anfs device join yet":
  `dvm.bats` asserts them), its JSON key `device` and its list's `DEVICE` column.
- anfs/nats's `bus.sh`: `ANFS_BUS_DEVICES`, `anfs_bus_device_perms`, `anfs_bus_device_names`, its
  messages ("this device has no bus key", "no device joins rendered"); the NATS account
  `DEVICE_<device>`; anfsd's `ANFS_SRC_<device>` and the placeholders `<device>` in the READMEs.
- dvm's events `io.anfs.device.*` (an event type: the spec's register, and its consumers).
- The item anfs-ytxbm's title ("takes one device"), left while its fix was in progress.
