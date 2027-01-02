---
type: item
id: anfs-ur4x
title: "anfs onboard's apply walk, for a newcomer"
kind: idea
state: draft
unit_id: 4s0uotm6r0
tags: [toolkit, fleet, opening-night]
name: garland
created_at: "2026-12-14T14:00:00+08:00"
---

# anfs onboard's apply walk, for a newcomer

**anfs onboard's apply walk, for a newcomer** (2026-12-14, setup/06's UX pass): `--collect` is
written for a newcomer now (intro, parts, labels, the answers said back), but applying
(`anfs onboard`, `--answers FILE`) still prints `== <step>: <summary>` lines and the
STEP/PACKAGE/STATUS table with ids, and steps' own proposals (`onboard_propose`, ssh-keygen's,
gh's) are technical. Next pass: the same parts and plain lines when applying, the table under
`-v` or `--check`. Also: `anfs onboard --help` is 83 lines with core and stack as sources (each
question is an option); `anfs tool validate` measures it with no sources (56), so it passes.
