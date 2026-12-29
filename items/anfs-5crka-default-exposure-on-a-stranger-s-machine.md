---
type: item
id: anfs-5crka
title: "Default exposure on a stranger's machine: every service on loopback until asked, checked in validate"
kind: task
state: draft
unit_id: operations
tags: [security, opening-night]
name: clipper
created_at: "2026-12-30T04:09:49+08:00"
generated: {by: claude, at: "2026-12-30T04:09:49+08:00"}
---

# Default exposure on a stranger's machine: every service on loopback until asked, checked in validate

## Goal

On a stranger's machine every service anfs starts listens on loopback until the person asks for
more (the tailnet, the LAN), and `anfs validate` checks it: a published port on 0.0.0.0 or a
serve open to the tailnet without a policy fails.

## Why

From [the security and opening-night sweep](anfs-30gku-security-a-fleet-s-nodes-in-the-owner-s.findings.md) (bellows, anfs-30gku), gap 10. On a Mac 0.0.0.0 is the LAN: a café's Wi-Fi reaches the
databases. parlor (anfs-z9lwe), onyx (anfs-qu9s8) and crow (anfs-sakp8) are cases of it.
