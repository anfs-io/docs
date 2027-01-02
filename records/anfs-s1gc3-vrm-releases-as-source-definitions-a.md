---
type: item
id: anfs-s1gc3
title: "vrm: releases as source resources, a reconciled freeze in stages, plugins for the steps after it"
kind: plan
state: draft
unit_id: 1pu9rakntj
tags: [opening-night]
name: lime
created_at: "2026-12-21T06:23:28+08:00"
generated: {by: claude-code, at: "2026-12-21T06:23:20+08:00"}
---
# vrm: releases as source resources, a reconciled freeze in stages, plugins for the steps after it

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
   with the `release-notes` resource (anfs-esvxe). One reconcile engine, so a weekly report and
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
7. vrm's resources are releases, `releases/<name>/release.yml` in a source (the
   resource standard, anfs-tq2dn). It replaces today's `release.yml` at core's root.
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

## The release resource

Data only, never scripts: the code comes from installed packages (a plugin, a pdm provider), as
report resources are data and rsm's code is rsm's.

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
release resource names it. Core names none.

## Versions between releases

After a release, a part's main carries the next minor's pre-release, `X.Y.0-dev.N`. Today anfs-dev's
pre-push hook does it (anfs-dev/dev, a developers' package, which was not installed on the dev Mac,
so the bumps had silently stopped). The bump moves into vrm (`vrm bump`, or as part of its record),
and the hook only calls it.

**The git hooks move to core** (Claude, 2026-12-21, proposed): one thin hook runner in core calls
each tool's piece from an extension folder (`~/.local/lib/anfs/hooks.d/<tool>/<hook>`); core names
no tool. vrm's piece is the bump, for a repo that a release resource names as a part; the
resource standard's piece checks the manifests; core's layering check runs where a
`.layering-allow` is; agm's piece (later) warns on a commit with no `Dsm-Item:`. Each piece
decides whether it applies, so no repo is touched by a tool it does not use (today git's hooks
path is global on the dev Mac, and anfs-dev's hooks would bump cnfs's packages too). This replaces
anfs-dev/dev's hooks rather than reinstalling them.

**Decided:** (the person, 2026-12-21) pushes of core, runtime and anfs-dev wait for vrm slice 1:
the work merged since 0.50.0 goes out with vrm's first bump. The other hosts are waiting anyway.

## Records

Each release's record (its window, findings, scores, every step's outcome) is a document in the
space's document store, so rsm's next window starts where the last release ended.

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
2. The release resource's fields beyond the sketch above.
3. Hosts following a release (anfs-dcp1f Q1: a host-local `local.yml`) as part of vrm, or apart.
4. anfs-lje1i's deferred questions (cadence, the contracts document, the audit step).

## Slice 1: what was delivered (2026-12-21)

Merged to main locally, nothing pushed or tagged:

- core 3cdb5d1: the git hook runner (`lib/anfs/git-hooks`), core/anfs's pieces
  (`lib/anfs.d/anfs/hooks/{pre-commit,pre-push}`: manifests through `lib/anfs/meta.sh`, bands, the
  layering check, patch bumps if asked), and `anfs hooks` (`anfs-hooks`, moved from anfs-dev/dev).
- core 382c0f4: core/vrm 0.50.0 (list, show, status, cut, gate, freeze, record, bump, config; the
  `VRM_ARTIFACTS` contract; release.frozen and release.recorded), `releases/anfs/release.yml`
  replacing the root `release.yml` (read now by `anfs rpc` and the ui's About), dsm's `release`
  document type (`releases/`, FORMAT.md), the docs (vrm README, guides/releases.md, the
  catalog row, the reference row), the skill `releases`, and AGENTS.md ("vrm: releases", "Git hooks").
- stack 6b4d547: stack/github 0.1.0, `~/.local/lib/vrm.d/github/artifacts` (GitHub's public
  releases API, no sign-in, no gh).
- anfs-dev b156636: dev 0.5.0 ships no hooks (ppm-hooks, package-meta.sh, anfs-hooks and
  hooks.bats removed; AGENTS.md "Git Hooks" points at core's).

Tests, each in a temp HOME: core/vrm vrm.bats 4/4, freeze.bats 4/4 (a three-part fixture
release over local bare remotes: cut, gate, freeze stopped by a failing artifacts wait, the resume,
record, the events, the next cut from the record), bump.bats 5/5 (the hook runner's refusal and
the second push included); core/anfs hooks.bats 6/6, anfs-work 25/25, rpc 32/32, sources 42/42,
bash 10/10, work 14/14, src-show 12/12; dsm docs.bats 9/9; ui rspec 370 (0 failures), rubocop
clean; stack/github artifacts.bats 4/4; `tests/layering.sh` clean, with no new allow lines;
`anfs tool check vrm` all ok. settings.bats and isolation.bats fail as they do on main (unchanged
debts, none of them vrm's). Before the merge, `chorus check`, `chorus brief`, the Claude Code hook
(pre-edit deny on stack's main, session-start), `chorus show anfs-hgiui` and `chorus lint` ran
in a temp HOME on the merged core.

`vrm cut anfs --dry-run` on the real release: anfs 0.51.0, window 0.50.0..now from the tags
v0.50.0; events 05742ee..05742ee (0 commits), runtime dd45a96..1639f49 (1), core 2cfcc50..e7650d6
(5, before these merges); freeze would tag v0.51.0 on each part in order and push them. It stops at
runtime's anfsd wait while `VRM_ARTIFACTS` is unset, then sets 25 definitions in core to 0.51.0,
pins anfsd, and publishes docs/releases/0-51.md. Nothing was written.

Proposals from slice 1, not decided:

1. The pieces live in `~/.local/lib/anfs.d/<package>/hooks/<hook>`, not
   `~/.local/lib/anfs/hooks.d/<tool>/<hook>`. `~/.local/lib/anfs` is one link into core, so no
   other package can add to it. `anfs.d` is already the extension folder (core/nats's).
2. Installing the hooks: per repo, `anfs hooks install <repo>...` (a source's alias or a path), or
   the repos listed in `ANFS_HOOKS_REPOS` (anfs.env). It sets the repo's own `core.hooksPath` and
   never the global one. It moves a repo off the old ppm-hooks and leaves a repo with a
   hooksPath of its own alone. ppm installs nothing by itself. `anfs work new` only moves old wirings.
3. The events catalog (anfs-io/events REGISTRY.md, a minor version), not committed:
   `io.anfs.release.frozen`, subject `<release>/<version>`, data `release`, `version`, `tag`,
   `parts` ("name=head12 ..."), published when every part is tagged and pushed;
   `io.anfs.release.recorded`, the same subject, data `release`, `version`, `tag`, `record` (the
   record's path in the store), published when the record is written.
4. The definition's fields beyond the sketch: `tag:` (default `v{version}`), `notes.part`
   (default the last part), `gate.waits` (none, blocking or all; default blocking), and per part
   `remote:` and `branch:` (defaults: origin, the remote's default branch).
5. Patch bumps are opt-in now (`git config anfs.bump patch`): stack and other repos that no
   release names stop being bumped at push unless a repo sets it. The old hook did this by default.
6. vrm's own commits (versions, pins, notes, the record) carry no `Dsm-Item:`. The gate's
   reconcile would count them as unattributed if a later window included them, but each release's
   window starts after its own tags.
7. The window starts 1 s after the newest tagged commit's time, because rsm's window is to the
   second. A finer bound (by commit) would need rsm to take a per-repo start.
8. The pre-release counter (`X.Y.0-dev.N`) lives only in the definition's own repo (core). The
   other parts take its current value when they change.

What the person does for the first push (0.51.0-dev.1):

1. `ppm install core/anfs core/vrm` (upgrade core/anfs: `anfs hooks` and the runner are its
   now; the old `~/.local/bin/anfs-hooks` link points at a file that is gone) and
   `ppm upgrade anfs-dev/dev` (0.5.0: takes away `~/.config/git/ppm-hooks`).
2. `anfs hooks install core runtime events anfs-dev` (`~/spaces/anfs-dev/runtime` and
   `~/spaces/anfs-dev/events` as paths if they are not sources). This moves each one off the old
   ppm-hooks. For stack and rws, also run `git config anfs.bump patch` if you want their
   patch bumps kept.
3. `git push` in core. The pre-push piece commits `versions: release anfs 0.51.0-dev.1, ...` and
   refuses the push with `bumped: push again`; push again. Then push runtime and anfs-dev.
4. Before the first freeze: nothing. runtime's `publishes.sums` in `releases/anfs/release.yml`
   says where its SHA256SUMS appears (below).

## Published files as URL templates (2026-12-21)

**Decided:** (the person, 2026-12-21)

1. A part in a release definition declares where its published files appear as a template:
   `publishes: {sums: "{web}/releases/download/{tag}/SHA256SUMS"}`. vrm fills `{web}` (the
   part's web address, from its checkout's remote: ssh or https forms, `.git` stripped, to
   `https://<host>/<path>`), `{tag}` and `{version}`. Nothing in vrm names a forge: GitLab's form
   is `{web}/-/releases/{tag}/downloads/SHA256SUMS`; Gitea and Forgejo have GitHub's.
2. vrm polls the URL over plain HTTP (curl; timeout and interval are settings) until it appears,
   then reads the checksums from it into the pins, as before.
3. `VRM_ARTIFACTS` and its contract are removed, and stack/github with them. A clean cut: no
   alias, no fallback.

Delivered, merged to main locally, nothing pushed or tagged: core ccc6d3e (vrm: `publishes.sums`,
`vrm help publishes`, `VRM_WAIT_TIMEOUT` 3600 and `VRM_WAIT_INTERVAL` 30 in vrm.env, the old
`publishes: <name>` refused; README with both template forms, guides/releases.md, AGENTS.md, the
`releases` skill; `releases/anfs/release.yml`'s runtime part has GitHub's form), stack e07e245
(packages/github removed). Tests in a temp HOME: vrm.bats 6/6 (ssh, ssh:// with a port and https
remotes give the same `{web}`; a GitLab-style template with `{version}`; the old form refused),
freeze.bats 5/5 (a `python3 -m http.server` on a loopback port: a missing file times out with
`<url> did not appear in 2s (last: HTTP 404; VRM_WAIT_TIMEOUT)`, then the freeze resumes and gets
the sums once they appear after a delay; `{web}` on a path remote; a file with no sums), bump.bats
6/6. `vrm cut anfs --dry-run`: anfs 0.51.0, runtime would wait for
`https://github.com/anfs-io/runtime/releases/download/v0.51.0/SHA256SUMS`, core would pin anfsd
at v0.51.0.

Later, not built: an authenticated download (a private repo's files) through a provider adapter.
Today only public files can be read.

Proposals (Claude, 2026-12-21), not decided:

1. `repo:` stays on each part. vrm still reads it: it finds the part's checkout among the sources
   by its remote's `owner/name`, `vrm bump` finds the releases that name a repo by it, and the
   record's table shows it. `{web}` comes from the checkout once found.
2. A later part's pin is set from an earlier publishing part when the pin's own `repo:` (in its
   pins file) is that part's `repo:`. `publishes:` used to name the pins (`publishes: anfsd`);
   the template form has no names, and matching by repo keeps the "no sum for <asset>" error for a
   platform the build left out.
3. The freeze step keeps its name, `artifacts`, so records read the same.
4. `{web}` also comes from `git://` and scp-like remotes with no user (`host:owner/name`); a
   path or `file://` remote has none, and a template that uses it stops the freeze saying so.
   Credentials in an https remote are dropped.
5. core/vrm's version is left to `vrm bump` at the next push (lockstep), not raised by hand.
6. core's `tests/layering.sh` no longer names `github` or `pi` (vrm's `_vr_parts` had a local
   `pi`, renamed `pf`). It still fails on `packages/anfs/tests/hooks.bats:11`
   (`"${!CLAUDE@}"`, from core 3cdb5d1): not fixed here.

Publishing evaluated (2026-12-21): [anfs-bj4pp](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md): goreleaser for runtime keeps `publishes:`; the tap as a part; vrm verifies the sums' Sigstore bundle before pinning.
