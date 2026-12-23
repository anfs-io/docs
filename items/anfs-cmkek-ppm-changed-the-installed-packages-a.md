---
type: item
id: anfs-cmkek
title: "ppm changed: the installed packages a commit range touches, for the install after a merge"
kind: task
state: draft
unit: ppm
after: [anfs-k3ehi]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:37:06+08:00"}
---

# ppm changed: the installed packages a commit range touches, for the install after a merge

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 5 (§3, landing) and the migration's step 11.3, following
the person's Decided of 2026-12-24 (recommendations 1-12 taken).

What: `ppm changed <repo> <base>..<head>` lists the installed packages a commit range touches,
so the coordinator installs what a merge changed; anfsd and nats flagged by hand (they need a
restart, not only an install).

Why: anfsd's landing decides today what to install after a merge; that is a tool's question.
