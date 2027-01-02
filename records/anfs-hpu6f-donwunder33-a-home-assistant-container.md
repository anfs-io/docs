---
type: item
id: anfs-hpu6f
title: "donwunder33: a Home Assistant container (HomeKit Bridge to Apple Home)"
kind: task
state: draft
unit_id: 2fsc6hvq0z
blocked_by_ids: [anfs-fdmwe]
needs: person
name: lion
created_at: "2026-12-22T12:40:02+08:00"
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

**Decided:** it runs on a Raspberry Pi 400 on the home network, with the devices (the person,
2026-12-22).

The person, 2026-12-22: some devices are from unknown vendors and should be on their own VLAN,
apart from the trusted home network; trusted devices are on both.

Claude's proposal (not decided):
- mDNS is link-local multicast: it does not cross VLANs on its own.
- The Pi sits on both networks (an 802.1Q tagged sub-interface per VLAN on its Ethernet, if the
  switch can tag; or Ethernet on one and Wi-Fi on the other). Home Assistant, on host networking,
  sees both: it controls the untrusted devices on theirs and advertises its HomeKit Bridge on the
  trusted one, where the iPhones and the Apple home hub are. No mDNS reflector needed, and the
  untrusted devices never reach the trusted network.
- Firewall: the untrusted VLAN may reach only the Pi (and, if wanted, nothing on the internet); the
  trusted network may reach the untrusted one.
- A device that pairs with Apple Home directly (a HomeKit or Matter accessory) on the untrusted VLAN
  needs the Apple hub to reach it: an mDNS reflector on the router plus a firewall rule, and Matter
  across VLANs is fragile (IPv6 link-local). Simpler: such devices are paired to Home Assistant,
  which bridges them to Apple Home.
- Home Assistant's network settings choose which interfaces it uses for discovery.

**Decided:** the network is UniFi; the Pi goes on a switch port carrying tagged VLANs, so it sits on
both the trusted and the untrusted network (the person, 2026-12-22). UniFi also has an mDNS
reflector and per-VLAN firewall rules, if a device ever must pair with Apple Home directly.

**Needs the person:** whether any untrusted device must pair with Apple Home directly (else all pair
to Home Assistant).

**Decided:** no device on the untrusted network needs to pair with Apple Home directly (the person,
2026-12-22).

The Philips Hue Bridge (paired directly with Apple Home today), Claude's research, 2026-12-22: Home
Assistant's built-in Philips Hue integration talks to the Bridge locally (its v2 API, pushed
events, no cloud), and the Bridge serves Apple Home and Home Assistant at the same time. Two shapes:
- A. The Bridge on the untrusted VLAN; Home Assistant (on both VLANs) controls it and shows it to
  Apple Home through its HomeKit Bridge: one path, the rule kept. Loses Apple's Adaptive Lighting
  (a Bridge feature only in its own HomeKit pairing); Home Assistant's community Adaptive Lighting
  integration (HACS) replaces it. The Hue app keeps working for scenes and firmware.
- B. The Bridge stays on the trusted VLAN, paired with Apple Home as now, and Home Assistant adds it
  too (Hue left out of HA's HomeKit Bridge, or every light shows twice). Keeps Adaptive Lighting;
  the Bridge is a trusted device.
Claude's view: A if the Bridge counts as untrusted (it is a cloud-connected device); else B, the
least change.

Open: A or B.
