---
type: item
id: anfs-jqplb
title: "pim: pim.bats 12's summary line fails; validate by address fails from inside the clone"
kind: bug
state: draft
unit_id: mgjj62c0y0
name: windmill
created_at: "2026-12-30T04:42:33+08:00"
generated: {by: claude, at: "2026-12-30T04:42:33+08:00"}
---

# pim: pim.bats 12's summary line fails; validate by address fails from inside the clone

Found building jar (anfs-boxs0), 2026-12-30; both on extensions main before jar's commits.

1. pim.bats 12 ("apply -n, no credentials: the worked example's root modules and tfvars ...") fails with the registry reachable: `lines[3]` is not "Planned 0, stopped before planning 1, waiting 1, failed 0; nothing is changed (-n)" (pim.bats line 359 on 29c8a48). The summary line's wording or position has moved from what the test expects.
2. `pim validate <org>/<name>` run from inside the extensions clone (`spaces/technical/extensions`) fails every implementation with `hcl fail tofu could not read it`; the same command from `~`, or `pim validate ./blueprints/<name>` from the clone, passes. `tofu show -json -module=<dir>` run by hand in the clone works, so the difference is in how pim runs it there (its cwd, or mise's config in that directory).
