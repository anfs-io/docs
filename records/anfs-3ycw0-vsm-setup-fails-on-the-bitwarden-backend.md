---
type: item
id: anfs-3ycw0
title: "vsm setup fails on the Bitwarden backend after the renames"
kind: bug
state: draft
unit_id: dzgujhsh3o
tags: [fleet, security]
name: hunter
created_at: "2026-12-29T06:29:51+08:00"
generated: {by: claude, at: "2026-12-29T06:29:42+08:00"}
---

# vsm setup fails on the Bitwarden backend after the renames

The person, 2026-12-29: after the renames, `vsm setup` (to write fnox's providers again, `anfs validate`'s one vsm fail) gave an error on the Bitwarden backend. Not looked at now: later, with fleet (vsm's warnings and fails are expected until then).

To do then: reproduce in a temp HOME with a fake bw where it can be; the error's text from the person; whether the renames (ANFS_VSM_*, the bitwarden package's names) caused it.
