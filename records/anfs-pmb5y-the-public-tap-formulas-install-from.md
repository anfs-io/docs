---
type: item
id: anfs-pmb5y
title: "The public tap: formulas install from released, signed tarballs only, no private source named"
kind: task
state: draft
unit_id: 4s0uotm6r0
tags: [security, opening-night]
name: gerbil
created_at: "2026-12-30T04:09:10+08:00"
generated: {by: claude, at: "2026-12-30T04:09:11+08:00"}
---

# The public tap: formulas install from released, signed tarballs only, no private source named

## Goal

The public Homebrew tap's formulas install only from released, signed tarballs (crown,
anfs-3djxi; cork, anfs-bj4pp), never from a branch's head, and no formula names a private
repository or source.

## Why

From [the security and opening-night sweep](anfs-30gku-security-a-fleet-s-nodes-in-the-owner-s.findings.md) (bellows, anfs-30gku), gap 5. The tap is what strangers trust first; a formula that
builds from main or reaches a private source either breaks for them (sandbar, anfs-2onie) or
installs what nobody signed.
