---
type: item
id: anfs-vevwm
title: "pmm: a network kind open (libvirt forward mode open), and changing an installed network's kind"
kind: task
state: draft
unit_id: machines
name: pastel
created_at: "2026-12-31T12:51:09+08:00"
generated: {by: claude, at: "2026-12-31T12:51:09+08:00"}
---

# pmm: a network kind open (libvirt forward mode open), and changing an installed network's kind

## Why

rws/technical (report 82718986, 2026-12-31): pmm has no network kind for libvirt's `<forward mode='open'/>` (it has nat, isolated and bridged): nat and route both refuse a connection from outside to a machine, and no host rule overrides that. rws needs it for public addresses into a nested lab (rws-xno2, first slice, before node2's lab network is made; the why and the trial are in rws-xno2's research attachment). Also: pmm cannot change the kind of an installed network, so a lab has to stop for it.

## What

1. A network kind `open` (libvirt forward mode open: no NAT, no firewall rules of libvirt's own; the host's routing and firewall decide), declared like the others, validated, with its README row.
2. Changing an installed network's kind: `pmm network` says what it takes (the machines on it stopped, the network redefined, restarted), plans it with -n, and does it on -y, never silently.
3. Tests with fakes on macOS (never libvirt here); lands in 0.53.0.
