---
type: item
id: anfs-bb2n
title: "A cim plugin for the anfs ui, the first operator ui: a site's cloud, metal to services"
kind: idea
state: dropped
unit_id: mgjj62c0y0
name: napkin
created_at: "2026-12-17T11:09:00+08:00"
closed_at: "2026-12-29T11:21:30+08:00"
generated: {by: claude-code, at: "2026-12-17T11:07:25+08:00"}
---

# A cim plugin for the anfs ui, the first operator ui: a site's cloud, metal to services

The person, 2026-12-17: "CIM should be the first to get a UI." (of the operator plugins:
before ctm's, [anfs-6t7b](anfs-6t7b-a-ctm-plugin-for-the-anfs-ui-a-tenant.md), which is now
`after:` this one).

## What it means today

cim (stack `packages/cloud-infrastructure-manager`, 0.5.0) is a site's own cloud from its metal to
its services, converged in layers over one site directory ([records/kwby7lxkjb-cim-eval.md](kwby7lxkjb-cim-eval.md)):
devices, hosts, cluster, network, services, each `plan|apply|verify` behind a gate, with a
STATUS and a NEXT everywhere. It already has what a ui reads: `status --json` (one typed object),
shows declared for detail.sh (site, device, host, cluster, network, service), lists, and
`io.anfs.site.applied|failed|blocked` events on the bus. It ships no ui plugin; the ui takes one
from a package's `meta: {ui: {plugin: <dir>}}` (core `containers/ui/README.md` "Plugins";
dsm's Items is one).

What cim's pages would show, from the evaluation:

- **The site**: its layers top to bottom (devices → hosts → cluster → network → services), each
  entry's status and its NEXT; where the gate stops (`site.blocked`: the entry below and what
  blocks it); which site is in use (`site list`, `site use`).
- **Metal**: devices found and defined (address from the IP plan, PiKVM, enrolled or not), hosts
  with their record and log (`host log`), `changed` from fingerprints.
- **Network and services**: entries by kind (vyos, telemetry, cloud-vm), their outputs
  (`site show`'s per-layer blocks).
- **Actions** as cim's commands run as ui jobs: plan, then apply of what the plan showed (the
  confirmed-plan rule of cim 0.5.0 is the ui's too: apply never runs what the person did not see),
  verify, discover, define. The forms for them follow the one-source principle
  ([anfs-5993](anfs-5993-onboarding-as-a-wizard-in-the-ui-anfs.md),
  [anfs-2ywq](anfs-2ywq-ui-dashboard-create-a-space-add-skills.md) T001): fields from cim's
  declarations, no ui-only text.

Read-only views first (status, shows, events) need nothing new in cim; actions need the forms.

## Depends on

- ui plugins (anfs-skck, done); plugins in a shipped image: [anfs-lm04](anfs-lm04-ui-plugins-in-a-shipped-image-versions.md)
- forms from declarations, for the actions: [anfs-2ywq](anfs-2ywq-ui-dashboard-create-a-space-add-skills.md) T001
- an operator is often not on the site's host: [anfs-n9lr](anfs-n9lr-tailnet-ui.md), [anfs-4ojg](anfs-4ojg-anfs-ui-who-may-write-from-the-tailnet.md)

## Open questions

1. cim is Linux only (`platforms: [linux]`) and a site's directory and token live on its
   backplane: does the plugin run in the ui on that host only, or does a laptop's ui reach it
   (over the tailnet, anfs-n9lr)?
2. Apply from the ui: allowed at first, or read-only plus plan until anfs-4ojg settles who may write?

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-cdzl (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
