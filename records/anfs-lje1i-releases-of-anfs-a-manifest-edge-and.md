---
type: item
id: anfs-lje1i
title: "Releases of anfs: a manifest, edge and stable, the release manager's cycle with auditors"
kind: plan
state: draft
unit_id: 1pu9rakntj
tags: [opening-night]
name: chisel
created_at: "2026-12-20T08:52:02+08:00"
generated: {by: claude-code, at: "2026-12-20T08:51:55+08:00"}
refs: [anfs-gvlp, anfs-dd5r, anfs-zzmqe, anfs-2h75h, anfs-hgiui]
---

# Releases of anfs: a manifest, edge and stable, the release manager's cycle with auditors

**Implemented by anfs-s1gc3** (vrm, 2026-12-21): the release tool; this item keeps the process and its deferred questions.

The person (2026-12-20): auditors (ponytail-audit first, anfs-gvlp, then others curated from the
web) are called in from time to time to sanity-check the design, before a release; anfs releases
its packages one by one but not anfs as a whole yet. Still beta; plan for a release cadence soon,
with auditing part of it. **All the open questions below are deferred by the person until this is
taken up.**

**Decided:** (the person, 2026-12-20) releases are lockstep, as Rails releases its gems: one
version for the release, every part tagged with it even when unchanged, the docs reviewed and
tagged with it. For now the release is **core, core's dependencies and core's documentation**:
core (its packages, core/docs), runtime (anfsd, pinned by core) and events (the spec core and
runtime implement). Stack stays out for now. The first shared version is 0.50.0 (above core/anfs's
0.49): events goes from 1.4.0 down to 0.50.0, its old tags (v1.1.0 to v1.4.0) and any GitHub
releases deleted; the commits and CHANGELOG stay. Nothing pins events by version (no Go module,
no payload field: `specversion` is CloudEvents' 1.0); "spec 1.4.0" appears only in comments,
which the release rewrites. A docs review is part of every release: an agent checks core/docs
and the packages' READMEs against what changed since the last release.

**Decided:** (the person, 2026-12-29) extensions joins the release from 0.52.0, reversing "Stack stays out for now": vrm tags it in lockstep with the other parts (v0.52.0, even when unchanged; its packages keep their own versions), and the updater, on a host off the development branch, holds every anfs source at its release tag, extensions included (organisations' own sources stay on their main). The manifest, edge and stable, and the auditors stay this item's, for later.

**Decided:** (the person, 2026-12-29) rjayroach/anfs (rjayroach/.anfs) stays out of the release: an end user's own source follows its main; how end users' repositories keep up with a release that changes a format is anfs-sxirx. Whether anfs/anfs (anfs-io/.anfs, the organisation anfs's own repository) is tagged with releases at all is open there too; untagged, a host off the development branch keeps it where its install cloned it.

## Where the rules live: one truth, three readers

- **Checks in the tools**, for every commit: whatever can be checked is (the layering ratchet,
  lint, `anfs tool validate`, schema validation, FORMAT versions). A rule that can be a check
  becomes one.
- **AGENTS.md**, for the agent working in that repo now: a few imperative lines and a pointer per
  rule, no rationale (it is in every session's context).
- **A contracts document** (`core/docs/architecture/`, or anfs-dev's: open), for designers,
  reviewers and auditors: the principles with their why, the layers, every interface core offers
  (the event envelope, file formats: space.yml, the store's FORMAT, `.anfs/`; rpc verbs; plugin
  points), the invariants, each with the check that enforces it or "unchecked". The why stays in
  AGENT-NATIVE.md.

## Auditors

One input pack for every auditor: the contracts document, the checks' output (with the layering
allowlist's change), and the diff since the last release. Each auditor is a skill; each writes
its findings as an attachment of the release's item; each finding is triaged: block, next, or
accepted with a reason. A finding that recurs becomes a check.

## A release

Packages keep their versions. A release (`anfs-2027.01`) is a manifest pinning core, stack and
runtime at commits, with the package versions. Two channels: **edge** (main, this Mac) and
**stable** (the last release). Other hosts (node2, bp1, Sapphire) follow stable: no drift between
hosts, and a rollback target; it is what anfs-dd5r's self-syncing hosts sync to.

## The release manager's cycle

1. Cut: choose the commits, write the manifest, freeze contract changes.
2. Contract review: every change since the last release to events, file formats, rpc verbs,
   space.yml keys; each a migration or a stated compatibility.
3. The full checks: the suites that are off day to day (pcm/pmm end-to-end, the lifecycle round
   trips on the test VMs), shellcheck, rubocop, go vet; the layering allowlist has not grown.
4. Audits: the auditor skills on the pack; triage.
5. Upgrade path: from the previous release on a test host, every migrate (`wsm migrate`, `dsm
   migrate`); the old names whose window ends now are removed (a ledger of "still read" names).
6. Security: a secrets scan, pins and vendor installers (anfsd's pin, herdr's installer), the
   permission levels (anfs-zzmqe).
7. Docs and notes (the claim, evidence and reconcile process in anfs-2h75h): core/docs true for the release; release notes from the items done and the
   item trailers since the last release (a "release" report format, anfs-2h75h).
8. Rollout: a canary host, then the rest, verified by anfs itself; rollback is the previous
   release.
9. Retro: recurring findings become checks or items; the next release's item opens.

Most of it can be an agent role that a space's `rules:` starts on a schedule, handing the person
only the decisions (which findings block; go or no-go).

## Questions (deferred)

1. The contracts document first, then the manifest, the audit step on top?
2. Cadence: monthly, or when the release item's ready queue is empty?
3. Hosts other than the dev Mac on stable once the first release exists?
4. The contracts document in `core/docs/architecture/` (public) or anfs-dev's (developers only)?

## Log

### 2026-12-31

- The person (2026-12-31, given in rws/technical, note e9c8a54f), for later, the release manager's: (1) on each MAJOR release, a security audit by at least two of the installed audit skills (ponytail-audit and another, e.g. security-audit or sharp-edges), each independent of the other; (2) they produce a report with remediations; any remediation HOLDS the release until fixed (open: whether triage's "next" and "accepted with a reason" stay for a major release's security findings: the person's); (3) new: a report for marketing, kept from release to release: why this platform is secure, and where it is not, said plainly; its reader anfs/marketing, then users. rws's note: ponytail-audit leans to over-engineering, so the security weight is on the other skill or two. Near: anfs-ho7k0, anfs-n5phd (merlin).

### 2026-12-29

- extensions joins the release from 0.52.0, built (kernel 6660d0a7, 5fa31404): vrm's part field versions: own (tagged in order, even unchanged, its packages' own versions; no versions step); anfs/anfs's parts events, runtime, extensions, core (extensions before core so core's notes and the tap's formulas come last); the updater, development false, holds every other source of the core's organisation at its newest v* tag and moves it to a newer one, never pulls main (one with no tag yet, anfs/anfs, is held where it is); other organisations' sources pull main. vrm cut -n anfs/anfs --version 0.52.0: extensions window, would check ci, would tag v0.52.0, would push. Tests: vrm own.bats 2/2, vrm/freeze/formula/ci 30/30, core upgrade.bats 27/27.
