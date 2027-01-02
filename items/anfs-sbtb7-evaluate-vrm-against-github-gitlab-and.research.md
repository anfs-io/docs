---
type: document
kind: research
created_at: "2026-12-28T11:38:50+08:00"
description: "vrm's model is anfs's own; only the forge (CI result, the tag's run, the release page) is a plug, through silo's forge tool; CI by the forge's commit checks, signing by protocol, the tap a wrap"
generated: {by: claude-code, at: "2026-12-28T11:37:30+08:00"}
---

# Research: Evaluate: vrm against GitHub, GitLab and the release tools: own the model, plug only the forge

For [anfs-sbtb7](anfs-sbtb7-evaluate-vrm-against-github-gitlab-and.md).

Baseline: [cork (anfs-bj4pp)](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md) (2026-12-21:
goreleaser for runtime's build, the tap, cosign and attestations; "vrm stays": no release tool
orders separate repos with pins), [lime (anfs-s1gc3)](anfs-s1gc3-vrm-releases-as-source-definitions-a.md)
(vrm's stages, its decided layering: "Providers (GitHub's releases and Actions ...) are stack's
adapters and plugins. vrm never names GitHub Actions"), [magic (anfs-xhvlj)](anfs-xhvlj-evaluate-changelog-release-notes-and.md)
(release notes). What changed since cork: vrm reads GitHub Actions' runs itself (ov2uo's fixes 5
and 6, 2026-12-23), the tap step is built with three formulas, silver's rule is written (kernel
81270562), and silo (anfs-4tfzx) proposes a forge tool. The changelog document is
[gazette (anfs-h88yz)](anfs-h88yz-evaluate-changelog-md-vs-anfs-s.md)'s.

## 1. What vrm does today (read 2026-12-28)

From kernel `packages/vrm` (README, `bin/vrm` 983 lines, `lib/vrm/freeze.sh` 575,
`lib/vrm/release.sh` 470), `releases/anfs/release.yml`, `install.sh`, runtime
`.github/workflows/{ci,release}.yml`, infra `cloudflare/workers/get/worker.js`.

- **Cut**: the window from the last release's record (or the parts' last tags) to each part's
  branch; the version from `release.yml` less its pre-release.
- **Gate**: the validate family on each part at the cut's commit (`anfs validate source`, each
  tool's `validate <noun> --at`, the hooks path), then rsm's reconcile of the window
  (`release-notes` report; blocking findings stop it unless the person goes on, recorded), then the
  benchmark set against `perf.tsv`. rsm writes the notes into the store.
- **Freeze**, per part in order: the part's last CI run at the cut's commit, read from **GitHub
  Actions' REST API** (`VRM_GITHUB_HOST`, `VRM_GITHUB_API`, `GH_TOKEN` when set; `freeze.sh`'s
  `_vr_ci_*`, about 120 lines; any other forge "unknown, and said so"); versions and pins set in
  one commit; the notes published to `docs/releases/`; `git tag -a` (unsigned unless git's own
  `tag.gpgSign` is set where it runs) and `git push`; for a releasing part, the run its tag started
  watched on GitHub's API, then `releases_to.sums` fetched over plain HTTP (a URL template:
  `{web}/releases/download/{tag}/SHA256SUMS`, GitLab's form documented beside it); for core, the
  tap's three formulas set to the tag's tarball and the tap pushed.
- **Record**: `releases/<release>-<version>.md` in the store; `release.frozen` and
  `release.recorded` on the bus.
- **Plugins**: `steps:` names plugins by stage; the contract is not built (a resource naming one
  stops there). lime put it at `~/.local/lib/vrm.d/<package>/<name>`; silver's amended path is
  `~/.local/lib/anfs/tools/vrm/<contract>/<package>` (weasel, anfs-3bcqh).
- **Builds** are not vrm's: runtime's `release.yml` builds anfsd in a hand-written loop and runs
  `gh release create "$TAG" dist/* --notes "anfsd $TAG: see SHA256SUMS ..."` (goreleaser, cork Q1,
  not adopted).
- **Signing**: none. crown (anfs-3djxi) plans signed tags verified by `anfs upgrade`; cork Q2
  proposes a cosign keyless bundle on `SHA256SUMS` and GitHub attestations; both open.
- **Install**: `install.sh` installs Homebrew, a door's formula from `anfs-io/homebrew-tap`, then
  `anfs setup`; get.anfs.io is a Cloudflare worker proxying `install.sh` from
  raw.githubusercontent.com at a ref (anfs-io's infra).
- **Where the repos are**: every origin under `~/.local/share/anfs` is on github.com (anfs-io 14,
  cnfs-io 11, rws-io 3, lgat-io 3, two personal): no organisation of ours is on another forge.

## 2. The external systems (verified 2026-12-28)

| System | What it is | Repos per run | Forges | Licence, activity (GitHub API) |
|---|---|---|---|---|
| GitHub Actions + Releases | CI in the forge; a release is a tag with `body`, assets, `draft`, `prerelease`, `make_latest`; `generate-notes` returns notes it does not save | one | GitHub | hosted |
| GitLab CI + Releases | pipelines filtered by `sha`, `ref`, `status`; a release is a tag with `description`, asset links, milestones, evidence; auth by token or `CI_JOB_TOKEN` | one | GitLab | hosted, self-managed |
| goreleaser | builds, archives, sums, signs, publishes a release | one | GitHub, GitLab or Gitea, one per release, default from the origin remote | MIT, 16.2k stars, nightly 2026-12-27 |
| release-please | release PRs from Conventional Commits, changelog, tags, a GitHub release; a manifest for several packages in one repo | one | GitHub only (by its mechanics) | Apache-2.0, 7.9k, v17.13.1 2026-12-18 |
| semantic-release | versions from commits; lifecycle verifyConditions, analyzeCommits, generateNotes, prepare, publish, success, fail; each a plugin | one | GitHub and GitLab official plugins, Gitea community, no Bitbucket listed | MIT, 24.2k, v26.0.3 2026-12-18 |
| changesets | per-change files, versions and changelogs for a monorepo's packages | one (monorepo) | (its README names none) | MIT, 12.6k, 2026-12-11 |
| release-it | versions, tags, GitHub and GitLab releases; plugins since v11 | one (a monorepo recipe) | GitHub, GitLab | MIT, 9.1k, 21.3.0 2026-12-16 |
| JReleaser | release and publish for the JVM and others | one | Codeberg, Forgejo, Gitea, GitHub, GitLab, generic; "only a single release service ... at a time" | Apache-2.0, 1.3k, snapshot 2026-12-28 |
| cosign (Sigstore) | keyless signing with an OIDC identity, a `.sigstore.json` bundle | n/a | GitHub Actions; GitLab CI keyless on gitlab.com only (self-managed needs its own Sigstore) | Apache-2.0, 6.6k, v3.1.7 2026-12-17 |
| Forgejo Actions | familiar to GitHub Actions users, "not designed to be compatible"; falls back to `.github/workflows` | one | Forgejo | n/a |

**How a forge reports CI for a commit**, whatever runs it: GitHub's check runs
(`GET /repos/{o}/{r}/commits/{ref}/check-runs`: status, conclusion, `details_url`; only GitHub
Apps create them) and its commit statuses (for anything else); GitLab's commit statuses (`GET
/projects/:id/repository/commits/:sha/statuses`; an external CI posts to `POST
/projects/:id/statuses/:sha`, GitLab making a pipeline with source `external`). So Jenkins,
Buildkite or any other CI that reports to the forge is read there with no adapter of its own.

**Installed base** (*unsure*: secondary, JetBrains' CI/CD surveys as reported by a search summary
and the Jenkins blog; JetBrains' own pages refused automated fetches): of organisations, GitHub
Actions about 41% (2025) to 47% (2026), GitLab CI about 32-34%, Jenkins about 28-31%, Azure DevOps
about 14% (2025); about 41% use more than one CI tool. Two forges cover most of it; Jenkins reports
into either.

## 3. Against silver's five tests

| Seam | 1. Second real | 2. Differs in code | 3. Our words | 4. One tool fronts it | 5. Testable with a fake | Relation |
|---|---|---|---|---|---|---|
| The release model | no tool does it | n/a | yes | vrm | yes | own |
| The forge (CI result, the tag's run, the release page, attestations) | GitLab: the person's direction, no organisation yet (silo Q9) | yes (APIs differ) | yes (a commit's checks, a release's notes and assets) | silo's forge tool | yes (a fake adapter) | wrap behind one seam now; plug when GitLab is named |
| The CI runner | Jenkins, Buildkite exist | yes | only as "a commit's checks", which the forge already gives | none needed | n/a | none: read through the forge |
| Builds | goreleaser, the part's own CI | n/a | n/a | the part, not vrm | n/a | not vrm's |
| Signing | git (SSH, GPG), Sigstore | standards | they are standards | vrm verifies | yes | by protocol |
| Package hosts (the tap) | an apt repo, deferred | yes | n/a now | vrm | yes | wrap of Homebrew |
| Steps after the freeze | the website's wrangler, pdm (lime) | yes | yes (a step's record in, its outcome out) | vrm | yes | plug, built with its first user |

## 4. What each plug would cost (*unsure*: sizes)

- **The forge, through silo's tool**: vrm's `_vr_ci_*` (about 120 lines) and its settings move to
  the forge tool's verbs (a commit's checks, a run's watch, a release page written); GitHub's
  adapter is that code; a fake adapter and its suite. Small once silo's tool exists; GitLab's
  adapter medium (pipelines and statuses, the release API, its token) when an organisation needs
  it. Without silo, vrm would grow a forge contract of its own beside silo's: two tools fronting
  one thing (test 4 fails).
- **A CI-runner contract**: one adapter per CI (Jenkins, Buildkite, CircleCI ...) to learn what the
  forge already reports; large and for nothing. Rejected.
- **A signing contract**: would restate git's signatures and Sigstore's bundles; the cost of the
  protocol is a declared dependency (cosign) and a verify step in vrm. Rejected as a plug.
- **The steps contract**: a JSON-in, JSON-out program per step at silver's path; medium, with the
  website's release as its first user.

## Sources (read 2026-12-28)

- Ours: kernel `docs/architecture/own-wrap-plug.md`, `packages/vrm/README.md`,
  `packages/vrm/home/.local/{bin/vrm,lib/vrm/freeze.sh,lib/vrm/release.sh}`,
  `releases/anfs/release.yml`, `install.sh`; runtime `.github/workflows/{ci,release}.yml`; infra
  `cloudflare/workers/get/worker.js`; items anfs-bj4pp (and its research), anfs-s1gc3, anfs-3djxi,
  anfs-4tfzx, anfs-ov2uo, anfs-bjxsp, anfs-xhvlj, anfs-h88yz; the origins of every clone under
  `~/.local/share/anfs`.
- https://docs.github.com/en/rest/releases/releases
- https://docs.github.com/en/rest/actions/workflow-runs
- https://docs.github.com/en/rest/checks/runs
- https://docs.gitlab.com/api/releases/
- https://docs.gitlab.com/api/pipelines/
- https://docs.gitlab.com/api/commits/
- https://docs.gitlab.com/ci/yaml/signing_examples/
- https://goreleaser.com/customization/publish/scm/
- https://github.com/googleapis/release-please
- https://semantic-release.gitbook.io/semantic-release/extending/plugins-list
- https://github.com/changesets/changesets
- https://github.com/release-it/release-it
- https://jreleaser.org/guide/latest/reference/release/index.html
- https://forgejo.org/docs/latest/user/actions/overview/
- https://api.github.com/repos/{goreleaser/goreleaser, googleapis/release-please,
  semantic-release/semantic-release, changesets/changesets, release-it/release-it,
  jreleaser/jreleaser, sigstore/cosign} and their `/releases?per_page=1`
- https://www.jenkins.io/blog/tags/popularity/ (secondary); JetBrains' CI/CD survey pages
  (blog.jetbrains.com) returned 403: their figures above are from a search summary (*unsure*)
