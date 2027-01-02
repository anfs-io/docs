---
type: item
id: anfs-ro9so
title: "Internal-only names out of what ships: the person's names, hosts, tailnet, anfs-dev; a gate check"
kind: task
state: draft
unit_id: 1pu9rakntj
tags: [security, opening-night]
name: tuba
created_at: "2026-12-30T04:09:18+08:00"
generated: {by: claude, at: "2026-12-30T04:09:18+08:00"}
---

# Internal-only names out of what ships: the person's names, hosts, tailnet, anfs-dev; a gate check

## Goal

Nothing internal ships: the person's names, hosts, the tailnet's names, anfs-dev and other
internal-only packages are out of the code, docs and defaults anfs publishes, and a release-gate
check (with dingo, anfs-ov2uo) fails a release that still names one.

## Why

From [the security and opening-night sweep](anfs-30gku-security-a-fleet-s-nodes-in-the-owner-s.findings.md) (bellows, anfs-30gku), gap 6. Internal names in shipped code leak how our machines are
set up and break on a stranger's machine. dingo (the release gate's leftovers) and fudge
(anfs-7vre, anfs-dev/dev named in anfsd) are cases of it.
