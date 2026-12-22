---
type: item
id: anfs-hpu6f
title: "donwunder33: a Home Assistant container (HomeKit Bridge to Apple Home)"
kind: task
state: draft
unit: pcm
after: [anfs-fdmwe]
needs: person
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T12:39:53+08:00"}
---

# donwunder33: a Home Assistant container (HomeKit Bridge to Apple Home)

The person, 2026-12-22: donwunder33's first resource, once its `.anfs` is started (anfs-fdmwe):
Home Assistant (the official image, `ghcr.io/home-assistant/home-assistant`), exposed to Apple Home
through its HomeKit Bridge integration. At `donwunder33/anfs/containers/home-assistant/`, made with
the pcm-containers skill; `pcm up donwunder33/home-assistant`.

Known before it is built:
- HomeKit and Home Assistant's discovery use mDNS (Bonjour) on the local network, so the container
  needs host networking. On macOS podman runs containers in a Linux VM and mDNS does not cross out
  of it: Apple Home on the LAN would likely never see the bridge. A Linux host on the home network
  (Debian, a Pi) has none of that.
- Its config (`/config`) is state to keep and back up: a pcm data volume.
- Pairing with Apple Home is a one-time step on a phone (the HomeKit code the integration shows).

**Needs the person:** which machine runs it: this Mac (likely no Apple Home discovery) or a Linux
machine on the home network (which one).
