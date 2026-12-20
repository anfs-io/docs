---
type: item
id: anfs-s1gc3
title: "vrm: releases as source definitions, a reconciled freeze in stages, plugins for the steps after it"
kind: plan
state: draft
unit: audit
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T06:23:20+08:00"}
---
# vrm: releases as source definitions, a reconciled freeze in stages, plugins for the steps after it

The person and Claude, 2026-12-21. **vrm** (a placeholder name) is core's release tool. It
implements the release process of anfs-lje1i, and anfs is its first user; cnfs, RWS and lgat can
use it the same way. The 0.50.0 release (anfs-dcp1f) was cut by hand: this replaces that sequence.

## What a release is

**Decided:** (the person, 2026-12-21)

1. A release freezes a reconciled state: the code, documents, reports and items worked on since
   the last release, checked against each other, versioned and tagged together. It is
   reconciliation, not deployment.
2. vrm owns the release notes (when, for which window, that they gate and are part of the bundle,
   where they are published); rsm produces them, running its reconcile over the release's window
   with the `release-notes` definition (anfs-esvxe). One reconcile engine, so a weekly report and
   the release notes for the same days cannot disagree.
3. Pluggable, in stages. Only reversible work runs before the freeze; everything after it is
   recorded, never undone (a failed step is retried, or a new release is made).
4. Steps first: a plugin is a synchronous step at a stage, its outcome in the release. vrm also
   publishes its events from the start (`release.frozen`, `release.recorded`), so a follower is
   an anfsd rule whenever one is wanted, with nothing more to design.
5. A release's dependencies are pins (anfsd's in core), not releases of their own inside it.
6. Two tools: vrm releases; pdm (the paused `deploy` unit, its own placeholder name) deploys. A
   deployment can happen with no release (a rollback, a new target) and a release with no
   deployment (core's). pdm ships a vrm plugin, so a release's act stage can run a deployment and
   record its outcome; pdm keeps what is published where.
7. vrm's resource is the release definition, `releases/<name>/release.yml` in a source (the
   definition standard, anfs-tq2dn). It replaces today's `release.yml` at core's root.
8. The website is vrm's second release, after anfs 0.51: its docs reconciled with core's
   release, a plain `wrangler` step plugin until pdm resumes.

## The stages

| Stage | vrm does | Plugins can |
|---|---|---|
| 1. Cut | the window: the last release's tag to now | |
| 2. Gate | the reconcile through rsm; blocking findings stop it (a setting) | add gates: CI green, `cim plan` with no drift |
| 3. Freeze | the version, a tag on every part in order, the pins | build and publish artifacts between parts (runtime's anfsd) |
| 4. Act | | what follows the freeze: a deployment, a machine pushed, cim applied |
| 5. Record | the release record and its notes, every step's outcome | report what they did, for the notes |

A plugin can also give evidence to the reconcile: cim's declared against actual is a claim and its
evidence like any other, so "reconciled" can cover infrastructure as well as the repos.

## The release definition

Data only, never scripts: the code comes from installed packages (a plugin, a pdm provider), as
report definitions are data and rsm's code is rsm's.

```yaml
# releases/anfs/release.yml (core's source)
version: 0.51.0
parts:                 # in order
  - {name: events,  repo: anfs-io/events}
  - {name: runtime, repo: anfs-io/runtime, publishes: anfsd}   # wait for its artifacts
  - {name: core,    repo: anfs-io/system, pins: [packages/anfsd/pins.yml]}
notes: {report: release-notes, publish: docs/releases/}
steps: {}              # gate, freeze, act: plugins by name, none for anfs
```

```yaml
# releases/website/release.yml (anfs-admin's source)
parts: [{name: website, repo: anfs-admin/website}]
follows: anfs          # reconciled with core's release
steps:
  gate: [wrangler-build]
  act:  [wrangler-deploy]  # pdm's plugin later
```

A plugin is an executable a package installs in vrm's extension folder
(`~/.local/lib/vrm.d/<package>/<name>`, as wsm's and ppm's extensions are), given the release
record as JSON on stdin and returning its outcome as JSON. An installed plugin does nothing until a
release definition names it. Core names none.

## Versions between releases

After a release, a part's main carries the next minor's pre-release, `X.Y.0-dev.N`. Today anfs-dev's
pre-push hook does it (anfs-dev/dev, a builders' package, which was not installed on the dev Mac,
so the bumps had silently stopped). The bump moves into vrm (`vrm bump`, or as part of its record),
and the hook only calls it.

**The git hooks move to core** (Claude, 2026-12-21, proposed): one thin hook runner in core calls
each tool's piece from an extension folder (`~/.local/lib/anfs/hooks.d/<tool>/<hook>`); core names
no tool. vrm's piece is the bump, for a repo that a release definition names as a part; the
definition standard's piece checks the manifests; core's layering check runs where a
`.layering-allow` is; chorus's piece (later) warns on a commit with no `Dsm-Item:`. Each piece
decides whether it applies, so no repo is touched by a tool it does not use (today git's hooks
path is global on the dev Mac, and anfs-dev's hooks would bump cnfs's packages too). This replaces
anfs-dev/dev's hooks rather than reinstalling them.

**Decided:** (the person, 2026-12-21) pushes of core, runtime and anfs-dev wait for vrm slice 1:
the work merged since 0.50.0 goes out with vrm's first bump. The other hosts are waiting anyway.

## Records

Each release's record (its window, findings, scores, every step's outcome) is a document in the
space's docs store, so rsm's next window starts where the last release ended.

## Layering

Core: the stages, the plugin contract, the record, the bump. Providers (GitHub's releases and
Actions for "wait for the artifacts", Cloudflare, cim) are stack's adapters and plugins. vrm never
names GitHub Actions, Kamal, wrangler or cim.

## Slices

1. vrm 0.1: `releases/<name>/release.yml` (anfs's own, replacing core's root `release.yml`),
   cut, gate (rsm's reconcile, once rsm slice 1 lands), the core hook runner with vrm's bump as
   its first piece, freeze (tags in order, wait for a part's
   artifacts through a provider adapter, update pins), record, the events; `vrm bump` with the
   hook calling it. Proof: cut 0.51 with it.
2. The plugin contract and its first plugins (stack's GitHub adapter; a `wrangler` step plugin);
   the website release.
3. pdm's vrm plugin, when the deploy unit resumes.

## Open, not decided

1. The name (vrm is taken in other fields: vendor relationship management, voltage regulator
   modules, the VRM avatar format).
2. The release definition's fields beyond the sketch above.
3. Hosts following a release (anfs-dcp1f Q1: a host-local `local.yml`) as part of vrm, or apart.
4. anfs-lje1i's deferred questions (cadence, the contracts document, the audit step).
