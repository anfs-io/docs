---
type: document
kind: research
created_at: "2026-12-20T17:25:12+08:00"
description: "Nobody reconciles claims against shipped work end to end; keep deriving from items and trailers, lift authored notes, early trailer checks, evidence snapshots, doc tests"
generated: {by: claude-code, at: "2026-12-20T17:23:50+08:00"}
---

# Research: Evaluate: changelog, release-notes and docs-drift practice vs our claim, evidence, reconcile process

For [anfs-xhvlj](anfs-xhvlj-evaluate-changelog-release-notes-and.md).

Baseline: anfs-2h75h's "One process under every report: claim, evidence, reconcile", anfs-lje1i
step 7, core's `release.yml` (lockstep 0.50.0) and `docs/releases/0-50.md`, anfs-dcp1f (the
0.50 docs review; runtime's and events' CHANGELOGs). No earlier evaluation of this category in
the store (grep for changelog, release notes, towncrier, changeset, git-cliff, release-please).

## The two halves

Every tool does one of two things, never both:

- **Claims, authored.** A person writes what changed, with the change, in a file (towncrier,
  changesets, blurb) or the PR body (Kubernetes, Rust). A check asks "is there a note?" and never
  "is it true?".
- **Evidence, rendered.** A tool reads the commits between two refs and renders them (release-please,
  semantic-release, git-cliff, Kubernetes' `release-notes`). Nothing checks them against a plan.

Reconciling is done by people: Kubernetes' Enhancements team, Rust's release team, a release
manager. Jira and GitLab do slivers in tools. Our step 3 is the uncommon part.

## Per tool

**Rails** (per-gem CHANGELOG.md, release notes guides). The contributing guide: "If the change
adds, removes, or changes a feature, be sure to include a CHANGELOG entry"; bug fixes,
refactorings and doc changes need none; the entry goes at the top of the framework's CHANGELOG,
ends with the author's name; "Update the (surrounding) documentation, examples elsewhere, and the
guides: whatever is affected". The guides per release (e.g. 8.1) are hand-written, linking the
CHANGELOGs. Docs truth is the reviewer's job, with a docs preview check. Ours: lockstep as
Rails; `0-50.md` is the guide; core packages keep no CHANGELOG (runtime and events do). Verdict:
ignore the per-gem files (derive per-package sections); the guide we have.

**towncrier** (MIT; 940 stars; 26.9.0, 2026-09-04). A fragment per change, named
`<issue>.<type>` (feature, bugfix, doc, removal, misc; `+name` orphans with no issue); `build`
merges them into the news file and `git rm`s them; `build --draft` previews; `check` fails a
branch with no fragment against `origin/main`, skipped on a release branch. Verdict: lift the
check and the "misc: number only" idea; do not add the files.

**CPython blurb** (licence file LICENSE.txt, unread: *unsure*; v2.3.0, 2026-10-20).
`Misc/NEWS.d/next/<category>/<datetime>.gh-issue-<n>.<nonce>.rst`; one or two sentences, an
imperative verb, what users notice, no implementation detail; doc, test and internal changes need
none; `make patchcheck` checks one exists; important ones also go in What's New. Verdict: lift
the writing rules for the item's note.

**changesets** (MIT; 12.6k stars; release 2026-12-11). `.changeset/<id>.md`: front matter of
packages and bump types, a Markdown summary; a PR may carry several; `version` consumes them into
CHANGELOGs; "fixed" groups bump and publish together even when unchanged (our lockstep).
Verdict: ignore (npm-shaped; per-package semver bumps we do not want); confirms lockstep.

**release-please** (Apache-2.0; 7.9k stars; v17.13.1, 2026-12-18). Conventional commits drive the
version and notes; a standing Release PR updates as work lands and, merged, tags and releases; a
manifest for monorepos; `BEGIN_COMMIT_OVERRIDE` in the PR body rewrites the notes after the fact
(squash merges only). Verdict: ignore; the override is our idea 4 in another shape.

**semantic-release** (MIT; 24.2k stars; v26.0.3, 2026-12-18). Fully automated on CI: verify,
last release from tags, analyse commits, generate notes, tag, publish, notify; all plugins.
Verdict: ignore; it removes the person from the release, the opposite of lje1i.

**Conventional Commits 1.0.0.** `type(scope)!: description`; footers in git trailer form;
`BREAKING CHANGE`. Our `Dsm-Item:` is such a trailer. Verdict: ignore the types (the item's kind
and its note carry the meaning); `BREAKING CHANGE` maps to lje1i step 2's contract review.

**git-cliff** (Apache-2.0; 12.5k stars; v2.14.2, 2026-09-18). `cliff.toml`; commit parsers by
regex on message or `footer`, with `group`, `skip`, `continue`; `include_paths` and
`exclude_paths` per directory; templates; remote PR metadata. Verdict: ignore; git's own
`%(trailers:key=Dsm-Item,valueonly)` and `-- <paths>` give step 2 its evidence.

**Kubernetes** (release notes guide; `kubernetes/release`, Apache-2.0, v0.24.1, 2026-12-08). The
PR template asks "Does this PR introduce a user-facing change?"; the note in a `release-note`
block, "action required" for upgrades; no note adds `do-not-merge/release-note-label-needed`;
`/release-note-none` or `NONE` for none; past tense, name the API or flag, link docs; editable
until the release; cherry-picks copy the note. `release-notes` collects notes from the PRs
between two refs, with `kinds` and `sigs`, to Markdown or JSON. The **Enhancements team** keeps a
board where each KEP is "Tracked", "At risk", "Exception Pending" or "Removed from Milestone"; at
Code Freeze it confirms the KEP's code PRs are listed, approved and merged, and removes the rest;
a Docs status beside it. Verdict: lift the note-or-none and the planned/shipped/removed board;
the closest thing to our reconcile, run by people.

**Rust** (forge, release notes; `rust-lang/relnotes`, LICENCE-APACHE and MIT; no releases).
The `relnotes` label files a "Tracking issue for release notes of #n" with the RELNOTES.md text
and the blog text; the release team checks in beta that every qualifying PR is labelled, runs
`relnotes` for the draft; the tracking issue is the source of truth, review comments go back to
it; compatibility notes "not yet defined". Verdict: lift "edits flow back to the source".

**Jira** (release page). Warnings when a version's work items are "done" with open pull requests
or unreviewed code. Verdict: lift as a dsm lint (done, progress active).

**GitLab release evidence.** A JSON snapshot at release creation (milestones, their issues, test
report artifacts on Ultimate, packages matching the tag), more on demand by API; 2 MiB limit.
Verdict: lift as the report's evidence file.

**Docs as code.** rustdoc runs every example as a test (from memory: *unsure*, not read for
this). Doc Detective (AGPL-3.0; v5.20.0, 2026-12-17) runs the CLI, API and UI steps in
docs against the product in CI and reports where they fail. Swimm (proprietary) couples snippets
and tokens in docs to code, auto-syncs trivial moves, asks a person when unsure, can block a PR.
Vale (MIT; 6.6k stars; v3.32.0, 2026-12-15): style rules, not truth. Verdict: lift executable
docs and declared paths; ignore Vale.

## Non-code teams' periodic reports

The pattern that carries over is Kubernetes' board, not a changelog tool: a set planned at the
window's start, each item's status through the window, the evidence checked at a freeze, the
slipped items named. Jira and Linear status reports from tracked work exist (*unsure*: not read
for this); they report the tracker's claims only. For a marketing space the evidence is its
published files (2h75h step 2), and the same three findings apply. Our step 1 reads only what is
done in the window; adding the planned set (idea 3) gives the "slipped" a CEO asks about.

## Sources (read 2026-12-20)

- https://guides.rubyonrails.org/contributing_to_ruby_on_rails.html
- https://towncrier.readthedocs.io/en/stable/tutorial.html, .../cli.html
- https://devguide.python.org/getting-started/pull-request-lifecycle/, .../core-team/committing/index.html
- https://github.com/changesets/changesets; docs/adding-a-changeset.md and docs/fixed-packages.md (maintenance/v2)
- https://github.com/googleapis/release-please
- https://semantic-release.gitbook.io/semantic-release/
- https://www.conventionalcommits.org/en/v1.0.0/
- https://git-cliff.org/docs/, https://git-cliff.org/docs/configuration/git
- https://github.com/kubernetes/community/blob/master/contributors/guide/release-notes.md
- https://github.com/kubernetes/release/blob/master/cmd/release-notes/README.md
- https://github.com/kubernetes/sig-release/blob/master/release-team/role-handbooks/enhancements/README.md
- https://forge.rust-lang.org/release/release-notes.html
- https://support.atlassian.com/jira-software-cloud/docs/check-the-progress-of-a-version/
- https://docs.gitlab.com/user/project/releases/release_evidence/
- https://docs.doc-detective.com/
- https://swimm.io/blog/how-does-swimm-s-auto-sync-feature-work
- GitHub API (licence, stars, latest release) for twisted/towncrier, changesets/changesets,
  googleapis/release-please, orhun/git-cliff, semantic-release/semantic-release, vale-cli/vale,
  kubernetes/release, doc-detective/doc-detective, python/blurb, rust-lang/relnotes
