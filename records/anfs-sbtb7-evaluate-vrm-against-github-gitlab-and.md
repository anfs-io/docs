---
type: item
id: anfs-sbtb7
title: "Evaluate: vrm against GitHub, GitLab and the release tools: own the model, plug only the forge"
kind: plan
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [kiv]
name: guava
created_at: "2026-12-28T11:38:50+08:00"
generated: {by: claude-code, at: "2026-12-28T11:37:12+08:00"}
---

# Evaluate: vrm against GitHub, GitLab and the release tools: own the model, plug only the forge

The evaluation of vrm, anfs's release manager, under silver's rule (kernel
`docs/architecture/own-wrap-plug.md`: own, wrap, plug; plug only where a second implementation is
real). The survey, what was read and the sources: [the research](anfs-sbtb7-evaluate-vrm-against-github-gitlab-and.research.md).

## Spec

The person, 2026-12-28, on what silver's rule covers: "Yeah I would add that our VRM, our release
manager, is another example of that. There's GitHub Actions, I'm sure GitLab has something, and
then we have something. I think we should have an eval of VRM specifically on those extendable
tools". Focus: which parts of vrm are owned, wrapped or plugged, and what plugging each would
cost. Baseline: cork (anfs-bj4pp, 2026-12-21: goreleaser, the tap, signing; "vrm stays"), lime
(anfs-s1gc3, vrm's stages and plugins), magic (anfs-xhvlj, release notes).

## Plan

**Verdict.** vrm's model is anfs's own and stays so: nothing on the market releases several
repositories in order, waits for one's artifacts and pins their sums into the next, gates on a
reconcile of items against commits, and records the release in a document store (re-checked
today: release-please, semantic-release, changesets, release-it, goreleaser and JReleaser all
release one project per run). The one seam where a second implementation is near is **the
forge**: the CI result before a tag, the run a tag starts, the release page. vrm reaches GitHub's
REST API for those itself today (`VRM_GITHUB_*`, about 120 lines of `freeze.sh`), against lime's
layering ("vrm never names GitHub Actions"); that belongs to silo's forge tool (anfs-4tfzx), as
every release tool with a large installed base meets several forges (goreleaser, JReleaser
and release-it one per release, semantic-release by plugin). **The CI runner is no plug**: vrm reads CI
only as the forge reports it for a commit, so Jenkins or any CI that reports to the forge works
with no adapter. **Signing is by protocol** (git's signed tags, a Sigstore bundle), never a plug.
The tap is a wrap of Homebrew. The changelog is gazette's (anfs-h88yz), not decided here.

**The table** (how anfs meets each; cost of plugging it)

| Area | vrm today | Elsewhere | Relation | Plugging it would cost |
|---|---|---|---|---|
| The model: window, lockstep version, parts in order, pins, gate, record, events | vrm (lime) | none across repos (research 2) | own | n/a: no second implementation exists |
| Versions | set at the freeze only (anfs-0iq1y) | Conventional Commits (release-please, semantic-release), changeset files | own | n/a: decided lockstep |
| Tags and push | `git tag -a`, `git push` | the same | own (git stood on directly) | none |
| Tag signing | none (crown, anfs-3djxi, not started) | git's own signing (SSH or GPG) | by protocol | none: git's config, `git verify-tag` |
| Artifact signing, provenance | none (cork Q2, open) | Sigstore bundle (cosign); GitHub attestations; GitLab keyless on gitlab.com only | by protocol; attestations a forge capability | a contract would restate Sigstore |
| Builds | the part's CI: runtime's hand loop, `gh release create` (goreleaser: cork Q1, open) | goreleaser, the forge's CI | not vrm's: the part's own | none: vrm only waits |
| Waiting for artifacts | `releases_to.sums`: a URL template, HTTP, `sha256sum` form | release assets on every forge | by protocol | none: already forge-neutral |
| CI before a tag; the tag's run | GitHub Actions' runs API, in vrm | GitHub check runs and statuses; GitLab pipelines and commit statuses; Jenkins reports into either | a forge verb | small: move to the forge tool; GitLab's adapter medium (*unsure*) |
| The release page (notes, assets) | none from vrm; runtime's workflow writes its own | GitHub releases (`body`), GitLab releases (`description`) | a forge verb | small with GitHub's adapter, per forge after |
| Push credentials | the person's SSH | an app per organisation (starling, anfs-bjxsp) | the forge tool's (silo) | silo's |
| The tap's formula | vrm edits `url` and `sha256`, pushes the tap | Homebrew only; an apt repo deferred (cork, Decided) | wrap (Homebrew) | n/a: no second host named |
| install.sh, get.anfs.io | anfs's script over Homebrew; a Cloudflare worker proxying the script | n/a | own (the worker is anfs-io's infra) | n/a |
| Steps after the freeze (deploy, publish) | `steps:` named, contract not built | GitHub Actions jobs, semantic-release's lifecycle | plug, named users: the website's wrangler, pdm (lime) | medium: the contract with its first plugin |
| The changelog document | rsm writes the notes, vrm publishes them | changelog.md and others | gazette's (anfs-h88yz) | not decided here |

**Ideas to lift**

1. semantic-release's lifecycle (verifyConditions, prepare, publish, success, fail) as the
   check for vrm's stages: every step a plugin may need has a stage (research 2).
2. The release page as one more place the notes are published: forge users look there; GitHub's
   `generate-notes` is not used (rsm writes the notes).
3. JReleaser's and goreleaser's "one forge per release, read from the remote" for the forge
   tool's choice: the part's remote names its forge, a setting overrides it.

**Our distinct ground**: releases across repos in order with pins; the reconcile gate; the record
in the store; events a fleet follows (hilltop, anfs-ewjz8). **Behind**: unsigned tags and
artifacts; GitHub named inside vrm; no release page written by the release.

**Risks.** A forge contract written before a second forge is used is a guess (silver: written
with its first adapter, settled once a second exists): GitHub's adapter first, the contract only
as wide as vrm and silo need. GitHub's check runs show only GitHub Apps' checks; a CI that posts
plain statuses is read through the statuses API, so the adapter reads both. GitLab's keyless
signing is gitlab.com only. The CI share figures are secondary (*unsure*).

**Needs the person:**

1. vrm's model stays anfs's own (window, lockstep version, parts in order, pins, gate, record,
   events); no release tool is adopted in its place. Rec: yes.
2. The forge is the one thing vrm plugs: the CI result before a tag, the run a tag starts and the
   release page are asked of silo's forge tool (anfs-4tfzx), never of a forge's API from vrm;
   `VRM_GITHUB_*` and vrm's GitHub calls move there, and vrm names no forge. Rec: yes.
3. Until an organisation on GitLab is named (silo Q9), GitHub is the forge tool's only adapter
   behind its one seam; GitLab's is built when one is. Rec: yes.
4. No CI-runner plug: vrm reads CI only as the forge reports it for a commit (check runs and
   statuses; pipelines and commit statuses), so any CI that reports to the forge works with no
   adapter. Rec: yes.
5. Builds stay each part's own (its CI; goreleaser is cork's Q1), and vrm only waits for what a
   part releases by `releases_to.sums`, which stays a forge-neutral URL template. Rec: yes.
6. vrm publishes the release notes to each releasing part's forge release page through the forge
   tool, beside `docs/releases/`; runtime's workflow stops writing notes of its own. Rec: yes.
7. Signing is by protocol, never a plug: tags signed with git's own signing (crown), the sums with
   a Sigstore bundle (cork Q2 a), checked by vrm before it pins; GitHub's attestations an optional
   capability of GitHub's forge adapter. Rec: yes.
8. The tap's formula step stays a wrap of Homebrew; another package host is cork's deferred
   decision, not a contract now. Rec: yes.
9. vrm's `steps:` contract is built with its first named user, the website's release (lime's
   slice 2), at silver's adapter path (`~/.local/lib/anfs/tools/vrm/<contract>/<package>`,
   weasel, anfs-3bcqh), not before. Rec: yes.

**Follow-ups proposed** (not filed until the answers):

- task, setup: vrm's CI and run reads moved behind the forge tool, after silo (Q2, Q4).
- task, setup: the notes on each part's forge release page (Q6), after the move.
- a line on crown (anfs-3djxi): git's own tag signing, checked by `git verify-tag` (Q7).
- a line on lime (anfs-s1gc3): the steps contract waits for the website's release (Q9).

**Follow**: none new (cork's goreleaser line stands).

**Sources**: in [the research](anfs-sbtb7-evaluate-vrm-against-github-gitlab-and.research.md), read 2026-12-28.

## Log

### 2026-12-28

- Kept in view (the person, 2026-12-28): the horizontal spread across document families waits; work goes down one vertical first, the ticketing system with several task backends (lamb, anfs-gbdqc). Its questions wait.
