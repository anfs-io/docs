---
type: item
id: anfs-c1lgf
title: "Secrets out of transcripts: harnesses' transcripts, the event log and reports never hold a secret"
kind: task
state: draft
unit_id: 9s74kxc69o
tags: [security, opening-night]
name: arrow
created_at: "2026-12-30T04:08:39+08:00"
generated: {by: claude, at: "2026-12-30T04:08:39+08:00"}
---

# Secrets out of transcripts: harnesses' transcripts, the event log and reports never hold a secret

## Goal

No secret is ever kept in what anfs records about agents' work: harnesses' transcripts, the event
log (anfsd's and the bus's streams) and the reports rsm and `anfs report` write. Each is checked
for secrets as it is written, and what slips through is redacted.

## Why

From [the security and opening-night sweep](anfs-30gku-security-a-fleet-s-nodes-in-the-owner-s.findings.md) (bellows, anfs-30gku), gap 1. A transcript or an event that holds a token is a leak the
moment it is shared, synced or filed as a report; strangers will run agents that read `.env`
files and command output. spindle (anfs-djhbn, a secret in anfs.log's start line) is one case;
saffron (anfs-mm0od) is the deferred redaction of what was already readable.
