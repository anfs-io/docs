---
type: document
kind: research
created_at: "2026-12-21T11:28:56+08:00"
description: "goreleaser (OSS) replaces runtime's hand-written release; a source-built tap formula avoids Apple signing; attestations verified at vrm's pin step; vrm stays"
generated: {by: claude-code, at: "2026-12-21T11:25:58+08:00"}
---

# Research: Evaluate: goreleaser, a Homebrew tap, signing and provenance vs vrm and install.sh (incorporate)

For [anfs-bj4pp](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md).

Baseline: [anfs-xhvlj](anfs-xhvlj-evaluate-changelog-release-notes-and.md) (release-please,
semantic-release, changesets, git-cliff for notes: ignore; lockstep confirmed);
[anfs-pkhqf](anfs-pkhqf-evaluate-what-anfs-s-install-assumes-and.md) (install inventory and
preflight). Our side read 2026-12-21: anfs-s1gc3, anfs-pkhqf, anfs-bjxsp, anfs-zzmqe, anfs-3ykjw;
core `install.sh` (622 lines), `releases/anfs/release.yml`, `packages/vrm` (vrm 649 lines,
freeze.sh 264, release.sh 319), `packages/anfsd/{install.sh,pins.yml}`, `lib/anfs/pins.sh`;
runtime `.github/workflows/{ci,release}.yml`. Nothing installed or run; goreleaser's docs read from
a shallow clone (`www/content/`).

## The tools (GitHub API, 2026-12-21)

| Tool | Licence | Stars | Latest release | Note |
|---|---|---|---|---|
| goreleaser/goreleaser | MIT (OSS); Pro under EULA.md | 16.2k | v2.20.6, 2026-12-10 (nightlies daily) | builds, archives, checksums, release, nfpm, sign, casks |
| goreleaser/nfpm | MIT | 2.7k | v2.49.2, 2026-12-12 | .deb/.rpm/.apk, no dpkg needed |
| sigstore/cosign | Apache-2.0 | 6.6k | v3.1.7, 2026-12-17 | keyless blob signing, `--bundle` (.sigstore.json) |
| actions/attest-build-provenance | MIT | 1.1k | v4.2.2, 2026-08-06 | GitHub's docs now name `actions/attest@v4` |
| anchore/quill | Apache-2.0 | 0.5k | v0.7.1, 2026-03-10 | cross-platform Apple sign + notarize (goreleaser OSS uses it) |
| googleapis/release-please | Apache-2.0 | 7.9k | v17.13.1, 2026-12-18 | one repo, manifest of packages |
| semantic-release | MIT | 24.2k | v26.0.3, 2026-12-18 | one repo per run |
| changesets | MIT | 12.6k | 2026-12-11 | monorepo, fixed/linked groups |
| knope-dev/knope | MIT | 0.2k | versioning v0.9.0, 2026-11-13 | one repo, many packages |
| crate-ci/cargo-release | Apache-2.0 | 1.6k | v1.1.7, 2026-10-21 | one Cargo workspace |
| orhun/git-cliff | Apache-2.0 | 12.5k | v2.14.2, 2026-09-18 | changelog only |

## goreleaser: what it does for runtime (its docs, `www/content/customization/`)

- `builds` (Go cross-compile, ldflags, `-trimpath`), `archives` (name templates: today's
  `anfsd-{tag}-{os}-{arch}.tar.gz`, binary at the root, are reproducible with
  `name_template` and `wrap_in_directory: false`), `checksum` (`name_template: SHA256SUMS`,
  sha256 default), `release` (GitHub release on the tag), `changelog` (can be `disable: true`:
  rsm owns notes).
- `nfpms`: .deb (and rpm/apk) from the same build, `contents:` for files (a systemd user unit in
  `/usr/lib/systemd/user/` is a plain file entry), scripts for postinstall. OSS.
- `signs`: any command; the documented cosign recipe signs `checksums` into
  `<file>.sigstore.json` (`cosign sign-blob --bundle`), keyless on GitHub Actions with
  `id-token: write`; verify with `cosign verify-blob --bundle ... --certificate-identity ...
  --certificate-oidc-issuer https://token.actions.githubusercontent.com`. OSS.
- Attestations: not a goreleaser feature; the documented pattern is `actions/attest@v4` with
  `subject-checksums: ./dist/checksums.txt` after goreleaser (permissions `id-token: write`,
  `attestations: write`). Verify: `gh attestation verify <file> -R anfs-io/runtime`.
- `notarize`: macOS sign and notarize. Cross-platform (quill) for plain binaries is OSS; the
  native `codesign`/`xcrun` path, `.pkg` (`pkgs`, pkgbuild) and DMG are **Pro**. Every route needs
  an Apple Developer account ($99/year), a Developer ID certificate (.p12 + password) and an App
  Store Connect API key (.p8): long-lived secrets in CI, no OIDC equivalent.
- Homebrew: `brews` (binary formulas) is **deprecated** (soft since v2.10, hard since v2.16);
  `homebrew_casks` replaces it. Its docs: "Casks are supposed to be signed, even if they are coming
  from a tap"; unsigned binaries get the quarantine bit and "is damaged and cannot be opened"
  unless a post-install hook runs `xattr -dr com.apple.quarantine`, which goreleaser itself warns
  "bypasses macOS security" and Apple "may disable". Pushing to a tap repo needs a token other than
  the workflow's `GITHUB_TOKEN` (`repository.token`): under anfs-bjxsp, the org's GitHub App token
  (`actions/create-github-app-token`), never a personal token.

## Homebrew (docs.brew.sh, read 2026-12-21)

- Formula Cookbook: a formula "builds from upstream sources"; a cask "installs pre-compiled
  binaries built and signed by upstream". New `post_install` methods are rejected in all taps:
  post-install work is `post_install_steps`, run under the post-install sandbox (writes to the
  prefix's `var`, `etc`; not the user's HOME). `service do` defines a `brew services` service: a
  user launchd agent / systemd user unit when started without sudo, root with `sudo brew services`.
  `depends_on macos: :<release>` sets a macOS minimum; `on_arm`/`on_intel` blocks for arch;
  `conflicts_with "<formula>", because:` is "a fairly blunt instrument"; `caveats` for
  install-specific notes.
- Cask Cookbook: casks now work on Linux (`binary` on either OS, `on_linux`, `depends_on
  :linux`); `depends_on arch: :arm64`; steps run "without network or general home-directory
  access"; official casks "must also meet the Gatekeeper requirement".
- Homebrew 5.0 (Nov 2025) deprecated `--no-quarantine`; unsigned casks in homebrew/cask were
  deprecated for removal by 2026-09 (secondary sources: workbrew.com, alternativeto; *unsure*
  whether removals happened). Third-party taps are not audited for it, but the quarantine bit still
  applies to their casks.
- Formulae and bottles poured by brew carry no quarantine bit (*unsure*: from practice, not a doc
  page read today); `curl` never sets it. A source-built Go binary on darwin/arm64 is ad-hoc signed
  by Go's linker, which Apple silicon requires and Gatekeeper accepts for an unquarantined file.
- Bottles for a tap: `brew tap-new` writes the test-bot and pr-pull workflows that build bottles on
  GitHub Actions and publish them to GitHub Packages (*unsure*: from memory of the tap template,
  not read today). Homebrew verifies attestations only for homebrew/core bottles.

## GitHub artifact attestations (docs.github.com, read 2026-12-21)

`actions/attest@v4`, inputs `subject-path`/`subject-checksums`/`sbom-path`; permissions
`id-token: write`, `contents: read`, `attestations: write`; `gh attestation verify PATH -R
ORG/REPO`, offline verification on a separate page. The page names no SLSA level; SLSA Build L2
for the plain action and L3 via a reusable workflow is GitHub's wider claim (*unsure*: not read on
this page). Plan availability for private repos: not on the page read.

## What vrm does that the release tools do not

| Need | vrm | release-please | semantic-release | changesets | knope | cargo-release |
|---|---|---|---|---|---|---|
| Several separate repos, tagged in order | yes (`parts:`) | no (one repo, manifest) | no (one repo) | no (monorepo) | no (one repo) | no (one workspace) |
| Wait for a part's published artifacts | yes (`publishes:` URL) | no | no | no | no | no |
| Pin a part's sums into the next part | yes (`pins:`) | no | no | no | no | no |
| Lockstep version over all definitions | yes | linked-versions plugin | no | fixed groups | yes | `shared-version` |
| Gate on a reconcile of items vs commits | yes (rsm) | no | no | no | no | no |
| Record in a docs store | yes (dsm `release`) | CHANGELOG.md | CHANGELOG plugin | CHANGELOG.md | CHANGELOG.md | no |
| Build and publish binaries | no (runtime's CI) | no | plugins | no | no | `cargo publish` |

## Install today and with a tap

install.sh's steps (its header): bootstrap set under bash 3.2; prerequisites (CLT, apt/dnf,
sudo once); Homebrew if missing; base tools yq, mise, bash; clone core, link anfs and ppm; GitHub
host keys; `--repo`, `--sources`; `anfs src update`, the login shell's package, `anfs install
system`. With a formula, Homebrew's own installer and the formula's `depends_on` (bash, yq, mise,
git) take steps 2-4 and the bash 3.2 constraint; the rest is per-user and stays anfs's.

## Sources (all read 2026-12-21)

- https://api.github.com/repos/{goreleaser/goreleaser, goreleaser/nfpm, sigstore/cosign,
  actions/attest-build-provenance, anchore/quill, googleapis/release-please,
  semantic-release/semantic-release, changesets/changesets, knope-dev/knope,
  crate-ci/cargo-release, orhun/git-cliff} and their `/releases`
- https://github.com/goreleaser/goreleaser (shallow clone): `www/content/customization/publish/
  {homebrew_casks,homebrew_formulas,attestations}.md`, `sign/{sign,notarize}.md`,
  `package/{nfpm,pkg}.md`, `resources/deprecations.md`, `includes/repository.md`
- https://docs.brew.sh/Formula-Cookbook, https://docs.brew.sh/Cask-Cookbook
- https://workbrew.com/blog/what-homebrew-5-0-0-means-for-your-mac-fleet (secondary)
- https://docs.github.com/en/actions/security-for-github-actions/using-artifact-attestations/using-artifact-attestations-to-establish-provenance-for-builds
