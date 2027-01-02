---
type: item
id: anfs-gglym
title: "Third-party software anfs installs pinned and checked: curl scripts, npx skills, mise tools, images"
kind: task
state: draft
unit_id: shqle1y94k
tags: [security, opening-night]
name: washboard
created_at: "2026-12-30T04:09:25+08:00"
generated: {by: claude, at: "2026-12-30T04:09:26+08:00"}
---

# Third-party software anfs installs pinned and checked: curl scripts, npx skills, mise tools, images

## Goal

What anfs installs from third parties is pinned and checked: curl-piped install scripts, npx
skills, mise tools, container and machine images. Each is pinned to a version or digest and
checked (a checksum, a signature) before it runs, and an upgrade changes the pin on purpose.

## Why

From [the security and opening-night sweep](anfs-30gku-security-a-fleet-s-nodes-in-the-owner-s.findings.md) (bellows, anfs-30gku), gap 7. A stranger's install runs whatever those sources serve at
that moment: one compromised upstream reaches every machine. empire (anfs-zfmk, psm's npx
version from an unverified key) is one case.
