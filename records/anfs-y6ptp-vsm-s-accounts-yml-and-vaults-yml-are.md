---
type: item
id: anfs-y6ptp
title: "vsm's accounts.yml and vaults.yml are tracked in rjayroach's .anfs, against their header"
kind: bug
state: draft
unit_id: 9s74kxc69o
needs: person
tags: [security, opening-night]
name: hemlock
created_at: "2026-12-30T04:42:17+08:00"
generated: {by: claude, at: "2026-12-30T04:42:18+08:00"}
---

# vsm's accounts.yml and vaults.yml are tracked in rjayroach's .anfs, against their header

**Needs the person:** 

Found by oboe's audit (anfs-mh1cm, its review, 2026-12-30): in rjayroach's .anfs, vsm's accounts.yml and vaults.yml are tracked in git, though their own header says they are never committed. Check what they hold (references only, or values: never print one; lengths and names only), then: untrack them with a .gitignore line, and if any value was ever committed, rotate it and decide on the history (the person's). Also: why vsm writes them into the source (the audit: vsm writes accounts.yml/vaults.yml into the source), and where they belong under oboe.
