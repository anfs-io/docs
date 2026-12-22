---
type: item
id: anfs-flywa
title: "ppm: when a package needs a newer anfs, offer the upgrade and do it (-y: no question)"
kind: plan
state: draft
unit: ppm
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T18:24:04+08:00"}
---

# ppm: when a package needs a newer anfs, offer the upgrade and do it (-y: no question)

The person, 2026-12-22, after `ppm install anfs/pim` refused ("needs anfs 0.51.0 or later";
next: brew upgrade anfs-io/tap/anfs): ask, then upgrade and carry on with the install; with
`-y`, no question.

Proposed (Claude):
- The upgrade follows how this anfs was installed: Homebrew (`brew upgrade anfs-io/tap/anfs`),
  or a source checkout (anfs/kernel: `anfs source update anfs` then `ppm install anfs/anfs`). On a
  checkout the brew hint is wrong: it would install an older release beside it (this Mac today).
- Only when the version wanted exists where the upgrade comes from (the tap's formula, the
  source's main); otherwise say so and stop, as now.
- After the upgrade, ppm re-execs itself (the new ppm) and resumes the install.
- Agents: `-y` upgrades; the policy (anfs-m1y4f) may hold an anfs upgrade for the person.

Also found: pim declared `min: 0.51.0` while the anfs giving its kinds is 0.51.0-dev.7 (a dev
version sorts before its release); fixed in extensions 993631f. `anfs tool check` could warn when
a package's min is above the anfs it is developed against.
