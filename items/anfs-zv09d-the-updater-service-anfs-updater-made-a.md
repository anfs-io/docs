---
type: item
id: anfs-zv09d
title: "The updater service: ~/anfs-updater made a service, run by anfs upgrade and its timer"
kind: task
state: draft
unit: cli
alias: [magma]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T22:31:01+08:00"}
---

# The updater service: ~/anfs-updater made a service, run by anfs upgrade and its timer

## Spec

The person (2026-12-28): the upgrade's runner lives outside anfs, so no move or merge of anfs ever
changes it while it runs. Its first version is `~/anfs-updater`, a self-contained script in the
person's home (not a service), running a plan: `anfs service stop --all --save`, the plan's record,
apply, verify and rollback, then always `anfs service start --saved`.

This item makes it the updater service: installed and kept outside anfs's own paths (a binary or a
copy made before it runs), run by the anfs/updates timer for `anfs upgrade --tonight` and by
`anfs upgrade --now`, with the plan written by `anfs upgrade` itself (the sources' pulls, ppm
upgrade, a local job's merge, migrate); its log and lock where the paths register says, its
state surviving a reboot mid-upgrade. Built from `~/anfs-updater` as it stands then.
