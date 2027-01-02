---
type: item
id: anfs-ujktl
title: "Public repos scanned before opening night: history for secrets, personal data, internal hosts, names"
kind: task
state: draft
unit_id: 1pu9rakntj
tags: [security, opening-night]
name: dowel
created_at: "2026-12-30T04:08:46+08:00"
generated: {by: claude, at: "2026-12-30T04:08:47+08:00"}
---

# Public repos scanned before opening night: history for secrets, personal data, internal hosts, names

## Goal

Before any anfs repository is made public, its whole history is scanned: secrets, personal data
(names, addresses, emails beyond the public ones), internal hosts, the tailnet's names and
anything of a private organisation. What is found is removed from the history or the repository
is published fresh.

## Why

From [the security and opening-night sweep](anfs-30gku-security-a-fleet-s-nodes-in-the-owner-s.findings.md) (bellows, anfs-30gku), gap 2. A repository's history is public with its tip: a secret
committed once and removed later is still published. talc (anfs-xd0jk) decides which repositories
go public; this checks them before they do.
