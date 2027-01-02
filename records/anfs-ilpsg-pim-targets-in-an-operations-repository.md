---
type: item
id: anfs-ilpsg
title: "pim: targets in an operations repository, and static rows for targets and deployments"
kind: plan
state: ready
unit_id: mgjj62c0y0
tags: [opening-night]
name: arch
created_at: "2026-12-30T05:23:04+08:00"
generated: {by: claude, at: "2026-12-30T05:23:05+08:00"}
---

# pim: targets in an operations repository, and static rows for targets and deployments

## Spec

Found rewriting anfs's `infra/cloudflare` as pim deployments (aspen anfs-yctw). By oboe's rule (anfs-mh1cm) a target, one organisation's account and how to reach it, is an instance: it belongs in the operations repository beside the deployments (anfs-io/infra's `targets/cloudflare/target.yml`). pim reads targets only from sources (`pim target list`: "targets/<name>/target.yml in an organisation's source"), so `target: anfs/cloudflare` is not found there and `pim deployment apply -n` stops at once. The check of infra ran in a temp HOME with infra standing in as a source of anfs's.

1. pim finds targets in the spaces' repositories (`targets/<name>/target.yml`, found through `wsm repo list` as deployments are), addressed as the design settles (`<space>/<name>` beside deployments, or the organisation's `<org>/<name>` with a space's winning); sources' targets stay for a shared one.
2. Static rows for what an operations repository holds: `pim target validate` has no rules yet (a skip row: "no rules for a target yet"), and there is no `pim deployment validate` (the keys, blueprint and target found, inputs against the implementation's variables, a path input's directory, references). `pim validate --strict` fails on main: dns-zone's and static-site's `account_id` extra (a warn) is a target's input by design, which the rule cannot see.

Done when infra's target is found where it is and `pim deployment validate` and `pim target validate --strict` pass on infra.
