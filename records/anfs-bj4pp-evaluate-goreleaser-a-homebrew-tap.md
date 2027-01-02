---
type: item
id: anfs-bj4pp
title: "Evaluate: goreleaser, a Homebrew tap, signing and provenance vs vrm and install.sh (incorporate)"
kind: idea
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [security, opening-night]
name: cork
created_at: "2026-12-21T11:28:56+08:00"
generated: {by: claude-code, at: "2026-12-21T11:25:55+08:00"}
---

# Evaluate: goreleaser, a Homebrew tap, signing and provenance vs vrm and install.sh (incorporate)

The evaluation of official publishing for anfs: runtime's build, signing and provenance, a
Homebrew install path, the consultant, and vrm against the release tools. The sources and the long
tables are in [the research](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.research.md).
Everything below is proposed (Claude, 2026-12-21).

## Spec

The person, 2026-12-21: "adopt official publishing ASAP: a Homebrew tap and the rest; macOS is
Apple silicon only; automation never acts as the person" (anfs-bjxsp). Evaluate goreleaser or an
alternative for runtime; cosign and GitHub attestations, and where verification goes; macOS
notarization if Homebrew or Gatekeeper needs it; a tap for anfs itself and what stays per-user;
how a second install path changes preflight (anfs-pkhqf), with the hunch that two paths make install
and preflight more robust; the consultant's path (anfs-zzmqe); vrm against release-please,
semantic-release, changesets, knope, cargo-release, git-cliff; an order of work. Focus:
incorporate (adopt or integrate), and gaps.

## Plan

### Verdict

Adopt goreleaser (OSS, MIT) for runtime: it replaces the hand-written build loop, keeps today's
asset names and `SHA256SUMS`, so vrm's `publishes:` line and core's pins hold unchanged, and adds a
.deb (nfpm), a cosign keyless bundle and a GitHub attestation for little config. Its Homebrew
output is the wrong fit: binary formulas are deprecated (v2.16) and casks need Apple notarization,
which needs a $99/year Developer ID and long-lived signing secrets in CI, against anfs-bjxsp's
"no long-lived key". A hand-written, source-built formula in `anfs-io/homebrew-tap` needs no Apple
account and no quarantine workaround; vrm can bump it as one more part. vrm stays: no release tool
orders separate repos with pins between them; what vrm should stop doing by hand is nothing big.
Agree with the hunch, with one condition: both paths must end in the same per-user `anfs setup`.

### The table

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Builds, archives, sums, release | goreleaser `builds`/`archives`/`checksum`/`release` | runtime release.yml, hand loop (anfs-s1gc3) | small | adopt | same names, less shell, `--snapshot` in CI |
| .deb for Debian | nfpm in goreleaser | none (pins only) | medium | adopt | one config block; an asset, no apt repo yet |
| Signing | cosign keyless `--bundle` | none | large | adopt | OIDC, no key held; fits anfs-bjxsp |
| Provenance | `actions/attest@v4`, `gh attestation verify` | none | large | adopt | free for public repos; a second, GitHub-only check |
| Verification | cosign verify-blob, gh attestation verify | sha256 vs pins (lib/anfs/pins.sh) | medium | integrate | verify once at vrm's pin step; installs keep sha256 |
| macOS notarization | quill (OSS), codesign/pkg (Pro), $99/year | none | n/a | watch | not needed for curl, pins or a formula |
| Homebrew for anfsd | `homebrew_casks` (needs notarization) | pins via ppm | none | ignore | pins already serve every platform |
| Homebrew for anfs | a tap, a source formula, `depends_on` | install.sh steps 2-4 (setup, anfs-pkhqf) | large | adopt | Homebrew owns the system half |
| Per-user setup | formula sandbox: no HOME | install.sh steps 5-10, anfs install | none | keep | `anfs setup`, the same after either path |
| Services | `brew services` (`service do`) | anfs_service_load (launchd, systemd user) | none | ignore | ours orders after NATS, on both OSes |
| Release orchestration | release-please, semantic-release, changesets, knope, cargo-release | vrm (anfs-s1gc3) | none | ignore | all one-repo; none waits or pins across repos |
| Changelog | git-cliff, release-please | rsm (anfs-esvxe, anfs-xhvlj) | none | ignore | decided in anfs-xhvlj |
| Consultant installer | notarized .pkg (goreleaser Pro or pkgbuild) | the portal (anfs-zzmqe) | n/a | ignore | she needs no anfs on her Mac |

### Ideas to lift

1. goreleaser's `--snapshot` run in CI on every push: the release build is tested before a tag
   (runtime ci.yml).
2. The cosign recipe: sign `SHA256SUMS` only, one `.sigstore.json` beside it; verify the sums, and
   the sums verify the archives (runtime, core/vrm).
3. The tap as a vrm part: `{name: tap, repo: anfs-io/homebrew-tap, pins: [Formula/anfs.rb]}`,
   the formula's `url`/`sha256` being core's tag tarball, so the tap moves with the release and
   no CI token writes it (core/vrm, setup).
4. `depends_on` as preflight: arch, macOS minimum, bash/yq/mise/git declared, not checked by hand
   (setup).

### Our distinct ground, and where we are behind

Ours: a release across separate repos in order, waiting for one part's artifacts and pinning their
sums into the next; a gate that reconciles items against commits; the record in the document store;
one install model (brew, casks, mise, apt, links) with a record per package. Behind: unsigned
artifacts with no provenance; an install that must be curl | bash; darwin-amd64 still built though
unsupported; no .deb for servers that will not run Homebrew.

### Risks

GitHub's tag tarballs are not promised byte-stable (Homebrew relies on them widely; a core
release asset built by CI removes the risk). A source formula compiles nothing for anfs (shell) but
pulls Go for anfsd if anfsd ever becomes a formula. goreleaser Pro features are tempting (pkg,
native notarize): its EULA, not MIT. cosign's identity check must name the workflow and the tag
ref, or any repo's workflow passes. Layering: core verifies a Sigstore bundle (provider-neutral,
cosign a declared dependency); `gh attestation` is GitHub's, so it is stack/github's adapter.
Unsure: the quarantine claim for formulae, the tap bottle workflow (research, marked).

**Needs the person:**

1. runtime's release: replace release.yml's build and release steps with goreleaser (OSS):
   targets darwin/arm64, linux/amd64, linux/arm64 (darwin-amd64 dropped, pins.yml with it);
   archive names unchanged; `checksum.name_template: SHA256SUMS`; changelog disabled (rsm's);
   `goreleaser check` and `release --snapshot` in ci.yml. vrm's `publishes:` line is unchanged.
   Recommendation: yes.
2. Signing and provenance: (a) cosign keyless bundle on SHA256SUMS, (b) `actions/attest@v4` on
   the sums, (c) both. Recommendation: (c); vrm's freeze verifies (a) with cosign before it writes
   the pins (identity: runtime's release workflow at `refs/tags/v<version>`), stack/github checks
   (b) as an optional gate; installs keep checking sha256 against the pins, with no new tool.
3. macOS notarization and a Developer ID: needed only for a cask, a browser download or a .pkg.
   Recommendation: not now; enrol (the person, MFA) when a signed app or .pkg is wanted.
4. A .deb of anfsd via nfpm, attached to the release (binary in /usr/bin, the user unit in
   /usr/lib/systemd/user/), no apt repository yet. Recommendation: yes, in slice 1; an apt repo
   when a server runs without Homebrew.
5. The tap: `anfs-io/homebrew-tap` with one formula, `anfs`, source-built from core's tag (shell:
   `libexec` plus a bin wrapper), `depends_on` bash, yq, mise, git, `on_macos { depends_on arch:
   :arm64 }`, a macOS minimum, no `post_install_steps`, no `service do`, `caveats` saying "run
   anfs setup". anfsd stays on pins (no formula, no cask). Options for what the brewed `anfs` is:
   (a) a bootstrap that runs setup, then hands off to the toolkit in sources (edge and stable stay
   anfs-lje1i's channels); (b) the toolkit itself, upgraded by `brew upgrade`. Recommendation: (a).
6. Who bumps the formula: (a) vrm, the tap as the last part with `pins:` (idea 3); (b) a tap
   workflow with the org's GitHub App (anfs-bjxsp). Recommendation: (a); no token in CI.
7. install.sh shrinks to: refuse Intel and Rosetta, install Homebrew if missing, `brew install
   anfs-io/tap/anfs`, `anfs setup "$@"`. `--repo`, `--sources`, `--no-shell` and packages move to
   `anfs setup`; the bash 3.2 bootstrap set and the raw.githubusercontent library fetch go.
   Recommendation: yes, after the tap works; no compatibility window.
8. Preflight: Homebrew's declarations take arch, macOS version, CLT, prefix ownership and the base
   tools; anfs-pkhqf's other checks (links, ZDOTDIR, ssh config, ports, Docker, version managers,
   Tailscale, casks) stay anfs's and run inside `anfs setup` (`anfs check --before`), so they are
   the same whatever installed anfs. The hunch: agree, because Homebrew's installer is tested on
   far more machines than ours and its refusals come before anything is written, and because one
   per-user step means one preflight, not two. Recommendation: yes; this narrows pkhqf's check 1
   and 2 to "Homebrew said so".
9. The consultant: no anfs on her Mac. The consultant level is GitHub only (anfs-zzmqe): the
   portal and GitHub in a browser are all she needs. If she later runs agents, the brew path with
   the person on a call. Recommendation: this; no .pkg.
10. vrm: keep it; nothing in the field orders separate repos, waits for artifacts and pins them.
    By hand today that a standard should do: building and checksumming (goreleaser, rec. 1) and
    unsigned tags (git's `tag.gpgSign` with an SSH key, the person's, set where vrm runs).
    Recommendation: both; no change to vrm's model.
11. Order of work: (1) runtime goreleaser + cosign + attestation + .deb, proven by cutting 0.51
    (the person pushes the tag); (2) vrm verifies the bundle before pinning; (3) the tap and
    `anfs setup`; (4) install.sh shrinks; (5) pkhqf's checks in setup. First slice: (1) and (2).
    Recommendation: yes.

### Follow-ups proposed (not filed)

- plan, setup: runtime on goreleaser with cosign, attestation and .deb (rec. 1, 2, 4).
- task, audit: vrm freeze verifies a part's Sigstore bundle before pinning (rec. 2).
- plan, setup: the tap, the `anfs` formula and `anfs setup`; install.sh shrinks (rec. 5-8).
- task, setup: drop darwin-amd64 from runtime's targets and anfsd's pins (rec. 1).

### Follow

For anfs-pu32: "follow goreleaser: casks vs formulas, quill notarization, Pro-only features
moving to OSS".

### Sources

In [the research](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.research.md), all read 2026-12-21.

What anfs is before it is packaged (the boundary this waits on): [anfs-vlxf0](anfs-vlxf0-evaluate-what-anfs-is-before-it-is.md) (it reverses rec 5 to (b) and leaves slice 1 free to start).

**Decided:** (the person, 2026-12-21) the .deb is planned, not hosted: the release slice may build
it (going through the motions), but nothing is published to an apt repository or any package host
until anfs's own deployment tool is ready.

**Decided:** (the person, 2026-12-21) the .deb is deferred entirely, not built in the release slice; Homebrew is the path on Linux too (anfs-vlxf0).

### Progress: vrm's tap step (Claude, 2026-12-21)

Merged on this Mac's main, not pushed: core@72ff928, homebrew-tap@00c25b4 (local main). Worktrees
removed.

- **vrm**: a part's `formula: {repo, file, url}` names the formula its release sets, in which tap
  repo, and where the tag's tarball is (a template, as `publishes.sums`). Core's part in
  releases/anfs/release.yml: `{repo: anfs-io/homebrew-tap, file: Formula/anfs.rb, url:
  "{web}/archive/refs/tags/{tag}.tar.gz"}` (`{web}` from core's `origin`,
  git@github.com:anfs-io/system.git). The tap's checkout is found as a part's (it is a repo of the
  anfs document store). The freeze's last step for the part, `formula`, runs after the part's push:
  - it fetches the tarball until two fetches in a row give the same sha256, retried as the sums
    wait (`VRM_WAIT_INTERVAL`, `VRM_WAIT_TIMEOUT`); a stop says the URL and why (an HTTP error,
    no gzipped tar, a changed sum), and `vrm freeze` again tries again;
  - it sets the top-level `url` and `sha256` (and `version` when the formula has that line),
    commits that file alone in the tap, and pushes the tap's branch, with no tag;
  - a pre-release is refused.
  `freeze -n` and `cut -n` print the formula as it would be and the commands. `vrm help formula`,
  the README and the releases guide describe it.
- **The formula**: `depends_on "jq"`, beside yq, mise, and bash on macOS. `brew style` is clean.
- **install.sh**: it no longer brews yq, mise or bash. It installs Homebrew's Linux prerequisites,
  then Homebrew, then the formula (`--tap`), then runs `anfs setup`. Its header, the README,
  AGENTS, ppm's package.yml and implode's lines say the same. `implode --all` now finds
  `formulas=anfs` in the record: it uninstalls anfs, and `brew autoremove` takes the dependencies.
- **Tests** (temp HOME): vrm's new formula.bats 5/5 (a local bare tap, a loopback tarball server
  and file://: url, sha256 and version rewritten, the bottle's sums untouched, pushed and not
  tagged; `-n` writes nothing; `-dev` refused; a non-tarball stops the step; a malformed
  `formula:` is refused). Also freeze, vrm and bump; anfs install-brew 4/4 (new: nothing is
  brewed but the formula), bash, xdg, system; layering.bats 8/8, layering.sh clean with no new
  allow lines.
- **The VM** (tapstep-deb/deb, Debian 13 arm64, fresh disk, left running; ~/scratch/tapstep-deb:
  install.log, proof.sh, proof.log; the tap from ~/scratch/tapstep-tools/mktap). Before the run,
  `command -v jq yq mise brew` found nothing. Then `install.sh --tap /tap --sources /src` exit 0:
  - "Installing dependencies for anfs-io/tap/anfs: oniguruma, jq, ca-certificates, openssl@4,
    bzip2, mise and yq";
  - `brew deps anfs-io/tap/anfs` lists jq, mise and yq, and `brew uses --installed` names
    anfs-io/tap/anfs for each of the three;
  - the bootstrap record has `formulas=anfs`;
  - `anfs --version` and `ppm --version` give 0.51.0-dev.2, `anfs package list` shows 6
    packages, and `brew test anfs-io/tap/anfs` passes.
- **This Mac**: after the merge, a new zsh login shell runs `anfs --version`, `dsm list`,
  `wsm ls`, `chorus brief` and `vrm show anfs`. `vrm cut anfs -n` ends "would set formula:
  anfs-io/homebrew-tap Formula/anfs.rb to https://github.com/anfs-io/system/archive/refs/tags/v0.51.0.tar.gz".
- **The real release**, the person's, from ~/spaces/anfs-dev/docs: `vrm cut anfs && vrm gate anfs
  && vrm freeze anfs && vrm record anfs`. The tap must be on GitHub first: its local main tracks
  `origin/main`, which is gone (never pushed).

#### Proposals (Claude), none decided

1. `formula:` is a key on the part, not a part of its own (research idea 3's `{name: tap, pins:
   [...]}`). As a part, the tap would be versioned and tagged in lockstep, and it carries no
   resources. Its commit `release anfs <version>: Formula/anfs.rb` is the record.
2. The formula keeps no `version` line: Homebrew reads it from the url, and `brew audit` calls a
   matching one redundant. vrm writes the line only where a formula has it (mktap's local tap does).
3. The sum is taken when two fetches agree. A fetch is not checked against a second source:
   GitHub's tag tarballs are not promised byte-stable (the research's risk). A release asset
   built by CI would remove that risk.
4. Add jq to core/ppm's `brew:` list, so that `ppm upgrade` keeps it current like yq and mise.
   Not done: it changes what ppm installs on live hosts.
5. Push the tap repo (anfs-io/homebrew-tap) to GitHub before the first release. The freeze's
   formula step pushes to its `origin main`.
6. pmm: `pmm rm` says "(still defined in )": the resource's path is missing from the message.
