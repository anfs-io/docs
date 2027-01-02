---
type: item
id: anfs-clm2
title: "anfs report to both GitHub and a local file"
kind: idea
state: draft
unit_id: rrj1q1u17g
name: ibis
created_at: "2026-12-17T14:28:11+08:00"
generated: {by: claude-code, at: "2026-12-17T14:28:10+08:00"}
---

# anfs report to both GitHub and a local file

The person, 2026-12-17: reports should eventually go to both; for now local. ANFS_REPORT_TO takes one destination today. Then the anfs-dev dispatch rules match both (`to: file` and `to: github`), and anfsd's post-merge reports may stay local (known breakage is not public noise).
