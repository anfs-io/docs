---
type: item
id: anfs-a5mu
title: "pmm installers: the generic steps kind (QMP keys, OCR and serial waits), then record"
kind: plan
state: draft
unit_id: machine-images
blocked_by_ids: [anfs-j00a]
name: sugar
created_at: "2026-12-17T20:12:44+08:00"
generated: {by: claude-code, at: "2026-12-17T20:12:43+08:00"}
---

# pmm installers: the generic steps kind (QMP keys, OCR and serial waits), then record

From anfs-wvhe's evaluation, its recommendations accepted by the person 2026-12-17 (yes to all
six). The design, sources and caveats are there and in its research file; this is one of its
follow-ups.

After the truenas kind: a `steps` kind (a script of waits and keys: QMP send-key, OCR on QMP
screendump with tesseract, regex on the serial socket) whose first user is VyOS if no qcow2 route
fits (anfs-jcqz); then recording from a person's run (vncdotool's vnclog plus OCR waits) once
`steps` has one real script.
