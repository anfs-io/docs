---
type: item
id: anfs-11wbv
title: "First onboarding: our first internal person on her own laptop, Friday 2027-01-01"
kind: plan
state: draft
unit_id: 4s0uotm6r0
name: confetti
created_at: "2026-12-30T18:59:11+08:00"
tags: [deferred]
generated: {by: claude, at: "2026-12-30T18:59:13+08:00"}
---

# First onboarding: our first internal person on her own laptop, Friday 2027-01-01

## Why

The person (2026-12-30): onboard the first internal person onto anfs on her own laptop on Friday 2027-01-01, "ringing in the new year with our first customer" (non-paying). The first real user outside the person: day one of dogfooding with someone new.

## The plan (the person's)

1. **Now until done (Wednesday night, Thursday morning):** wombat (anfs-imyze: R1-R12 answered, then merged) and fleet (badger anfs-gu7u9), at least a fleet of one at setup: her laptop the first member, her person entry (spider anfs-0v0i6, its first step).
2. **Thursday afternoon:** the person installs on a totally fresh Mac and tests the whole path.
3. **Friday 2027-01-01:** handed over; see how she goes.

## What has to be true by Thursday afternoon

- Everything her install needs is pushed (kernel, extensions, sdk, runtime, the tap), after the full-history secrets scan (`gitleaks --redact`, no value printed).
- A clean install works on a Mac with nothing on it: brew, `anfs setup`, her organisation and space, the ui, her agent; ocean (anfs-3q9b4) built.
- Her space has the `anfs` umbrella and only the skills her work needs (mountain anfs-fk39q's per-space delivery, or by hand if it hasn't landed).
- Her agent finds its way without the person (the umbrella, orient): the LGAT probe, for real.
- She does not meet what isn't ready for a non-developer (vsm's setup; fleet beyond a fleet of one).

## Open

- Which organisation she is in, and whether her work is technical or business (decides her space, her skills, how much of the setup she sees).

## The install, step by step

Walked 2026-12-30 20:00-20:40 on paper and in dry runs: core's v0.52.0 checkout run in a temp HOME
(every XDG path inside it), fakes first on PATH for brew, podman, launchctl, ssh, gh, curl, bw, op,
security and sudo. What she gets from GitHub today: every repository the install reads is public
(anonymous `git ls-remote`: anfs-io/system, homebrew-tap, anfs-extensions, .anfs, runtime, sdk),
main's `install.sh` and the v0.52.0 tarball answer 200, anfsd's v0.52.0 darwin-arm64 asset 200,
releases.herdr.dev 200.

0. Before anything: the Mac. Apple silicon (the formulas refuse Intel: `depends_on arch:
   :arm64`), her macOS account an administrator (Homebrew's prefix needs sudo once), some 10 GB
   free (the Command Line Tools, Homebrew, Ruby's gems), the network.
1. `curl -fsSL https://raw.githubusercontent.com/anfs-io/system/refs/heads/main/install.sh | bash`
   - Does: fetches the bootstrap libraries from main; Homebrew's installer (NONINTERACTIVE), which
     installs the Command Line Tools; `brew install anfs-io/tap/anfs-agents`: anfs-core and
     anfs-agents 0.52.0 (the tag's tarball) with bash, jq, yq and git; then `anfs setup </dev/null`,
     the install only (no questions: stdin is not a terminal).
   - Asks: her Mac password once (sudo); the Command Line Tools take minutes.
   - Fails: not an administrator ("sudo is required to install Homebrew"); an Intel Mac; a disk
     too full for the Command Line Tools (said); Homebrew owned by another user.
2. Inside step 1, `anfs setup`'s install
   - Does: GitHub's host keys into `~/.ssh/known_hosts`; clones core from
     `https://github.com/anfs-io/system.git` at v0.52.0 (the source's ref pinned to the tag);
     the base packages anfs/ppm, anfs/core (brings gum by brew), anfs/linger, anfs/updater and
     anfs/updates (two launchd agents: io.anfs-updater, io.anfs.updates every 15 min) under the
     package root `~/.local/share/anfs/extensions`; `anfs source pull`: anfs/anfs (anfs-io/.anfs)
     and anfs/extensions (v0.52.0's origin anfs-io/stack, which GitHub redirects to
     anfs-io/anfs-extensions), both at main, anonymous https; then the agents layer: `stm
     install anfs/system` (core, ppm, stm, psm, wsm, dsm, wim, node, linger, updater, updates; the
     skills anfs-interactions, dsm and wim into `~/.agents/skills`), anfs/herdr (herdr-core by its
     vendor's installer) and anfs/agents.
   - Asks: nothing.
   - Fails: the skew of core at its tag against extensions and .anfs at main (Gaps 2); herdr's site.
   - Dry runs: `stm install -n anfs/system` and `ppm install -n` of the base, `anfs/herdr
     anfs/agents`, `anfs/claude`, `anfs/ui` and `anfs/nats anfs/anfsd anfs/agm`: clean plans,
     links under the package root only, no fake called.
3. The shell's line, by hand: `eval "$(/opt/homebrew/bin/anfs shell init zsh)"` added to
   `~/.zshrc`, then a new Terminal window (install.sh prints the line last; `anfs setup --check`:
   `shell todo`). Without it no `~/.local/bin` on PATH: `wsm`, `dsm`, `wim` are "command not found".
4. `anfs setup` again, at a terminal: her steps (or `anfs setup --collect`, then `anfs setup
   --answers ~/.config/anfs/answers.yml`)
   - Asks (`--collect` walked in a pty: plain words, four parts): which setup (onboard-full, "your
     keys and GitHub, your settings and your passwords", or onboard-minimal, "everything but your
     passwords"); her full name; her email; which SSH key (make a new one, recommended / the one
     already here / the password manager's / none); connect GitHub (the browser opens, the key goes
     on the account); where her settings are kept (this computer for now / this computer and a
     private GitHub repository / I have one / not now); keep her git settings with them; which
     password managers (1Password, Bitwarden, neither).
   - Does (`anfs setup --answers <file> -n`): `stm install anfs/onboard-full` (anfs/git, anfs/ssh,
     anfs/vsm, anfs/fnox, anfs/mise), then 9 steps: identity (git config), key (`ssh-keygen`,
     which asks a passphrase itself), access (n/a), github (`gh auth login` in a browser, the key
     uploaded), repo "this computer" (`git init` of `~/.local/share/anfs/sources/<her macOS
     user>/anfs`, her organisation named after her macOS user, priority 1), publish (her git
     config into that repo), backend (vsm's password managers; Bitwarden's then its own step).
   - Fails: the GitHub step with no GitHub account (answer No); Bitwarden's step is a stub ("not
     applied yet", the bitwarden package) and vsm's Bitwarden backend is broken (hunter
     anfs-3ycw0); 1Password needs its app and CLI integration first.
5. Her agent: `ppm install anfs/claude` (not part of setup): Claude Code by mise
   (`aqua:anthropics/claude-code`), agm with it, its hooks into `~/.claude/settings.json`; psm
   links the user skills into `~/.claude/skills` after the install. Then `claude` and her sign-in
   to Anthropic in a browser.
   - What her agent gets today: the user skills anfs-interactions, dsm and wim; agm and orient
     only with `stm install bus`; no `anfs` umbrella (mountain anfs-fk39q's is on the branch
     mountain-build, not merged); a space's own skills only if its space.yml names them.
   - Fails: no Claude subscription or seat of her own.
6. Her space: `wsm create <org>/<path>` in her own repo (step 4's), its docs store with dsm; or
   `wsm install <org>/<space>` of a space the person made for her. If she is in Roteoh's
   organisation: roteoh/.anfs is private (404 anonymously), so a GitHub account, an invitation and
   gh's credential for the https clone come first.
7. The ui: `ppm install anfs/ui` (Homebrew's Ruby, the gems from rubygems, the Tailwind build,
   the launchd agent io.anfs.ui on http://127.0.0.1:9292); `stm install bus` optional (nats-server
   v2.15.1 and anfsd v0.52.0 from their GitHub releases, pinned with sums). No Tailscale needed:
   the ui stays on 127.0.0.1.
   - Fails: a gem that will not build; the first Home cold (jersey anfs-6deiy: 21 s); v0.52.0's ui
     is older than what the person uses daily (Gaps 1).

## Gaps before Thursday

Most blocking first. Counts are `git log --oneline origin/main..main` on 2026-12-30 20:30, checked
against `git ls-remote` (origin/main was current for every repository).

1. She installs v0.52.0, not tonight's work. The formulas and core's pinned ref are v0.52.0
   (tagged 2026-12-29 17:15); kernel main has 133 commits since (38 of them unpushed). She would
   lack: the package-root fix (kernel 7fe93523: on a new machine's package root, agm's shipped
   hooks.yml and wsm's MCP adapters are not found, so an agent's session start reads no machine
   defaults: it bites exactly her install), dsmd (lifeboat anfs-sujq3), quire (hearth anfs-vpwr0),
   the ui's base and dill's phases (keel anfs-klmu0, elk anfs-m8uj0, cupboard anfs-a58qo, phase 2c's
   Home tiles, Jobs and Waiting), one `--store` flag (spring anfs-rg1oy), wombat's merged half,
   and the renamed words (v0.52.0's wsm still says "section"). Fix: release 0.53.0 (vrm: the
   kernel's tag, runtime's anfsd release and its pin, the tap's three formulas) after the
   full-history gitleaks scan. Who: an agent prepares the release locally; the person pushes.
2. Core follows its tag, extensions and .anfs follow main. Extensions' 4 unpushed commits need
   kernel main: its containers read bind outputs as `ANFS_PCM_<DEP>_<KEY>` (kernel 396df207,
   after the tag), and anfs/git now depends on gitleaks. Pushed without a release, a container
   that binds breaks on her machine. Fix: push extensions with the release, never before; an
   agent runs the extensions' suites against the release's kernel first.
3. Unpushed, per repository the install reads: kernel 38, anfs/extensions 4, runtime 6
   (anfsd rpc time limits, dsm.index.watch: they reach her only through a runtime release and
   its pin), homebrew-tap 0, anfs-io/.anfs 0, events 0. Not read by the install: sdk 10 (the
   kernel's ui vendors its copy), infra 3, this store 300. Who: the person pushes, after the
   gitleaks scan (an agent runs it, `--redact`).
4. Her organisation (Open, above). It decides whether she needs GitHub at all. Rec: her own
   repo on her computer (step 4's "On this computer for now") and a space the person creates with
   her; Roteoh's organisation means a GitHub account, an invitation and gh's sign-in first. Who: the
   person.
5. Passwords are not ready. Bitwarden's setup step is a stub, vsm's Bitwarden backend is
   broken (hunter anfs-3ycw0), vsm warns or fails until fleet. Fix: she picks "The short setup"
   (`anfs setup --profile onboard-minimal`). Who: the person, in her instructions.
6. Claude Code is a separate install and an account. Setup does not install anfs/claude; she
   needs `ppm install anfs/claude` and a Claude subscription or seat. Who: the person (her seat);
   an agent writes the one-line instruction (or `anfs setup --install anfs/claude`).
7. Her agent has no umbrella. No `anfs` skill on main (mountain anfs-fk39q, branch
   mountain-build, awaiting the person's review), orient only with the bus stack. Fix: merge
   mountain's umbrella and its delivery before Thursday, else `stm install bus` (agm, orient) and
   the umbrella's skill installed by hand. Who: the person's go on mountain; then an agent.
8. The shell's line is hers to add: a non-developer editing `~/.zshrc` (anfs writes into no
   rc, by design). Fix: her instructions give the one command that appends it, or the person does
   it with her. Who: the person.
9. GitHub and the ssh key: the github step needs a GitHub account (No skips it); the key step
   runs `ssh-keygen`, which asks for a passphrase in its own words. Who: the person decides
   whether she has a GitHub account; the instructions say what to answer.
10. The cold Home, 21 s (jersey anfs-6deiy), the demo's first ui screen after the install. Fix:
    jersey at its source; until then open the Home once before 19:00. Who: an agent (jersey).
11. Her Mac's prerequisites: Apple silicon, an administrator account, the disk, the network.
    Who: the person, before Friday.
12. Kept out of Friday: fleet (badger anfs-gu7u9: its hand steps open), Tailscale and tsm (the
    ui stays on 127.0.0.1), vsm, podman and pcm, the bus's publishers consent (flurry anfs-mpxvm).
    A fleet of one at setup is not ready by Thursday unless badger's steps land tomorrow.
13. Thursday's rehearsal reads GitHub: run it after the release is pushed, on a fresh Mac (or
    a throwaway macOS user), from step 1 exactly as above; before the push it can only prove
    v0.52.0. Who: the person.

## Log

### 2026-12-31

- Q5 answered by the person (2026-12-31): no pre-release, no ceremony. Fleet (join and the rest) is built first, now the demo moved; Sapphire tests the current code by pulling the sources directly (after a push), feedback, fix, pull again; when it all works, a pre-release tag, tested on the new Mac (likely 2027-01-01).
- Q1 (release 0.53.0) held by the person (2026-12-31 afternoon): no hurry; 0.53.0 will carry much more; perhaps Saturday or Sunday; the person says when.
- The person (2026-12-31): the demo moves back from Friday 2027-01-01 if needed, its date open: since talking to Melissa it is nearly a dress rehearsal, so the whole experience must be right rather than rushed ("I'll sell no wine before its time"). Her path: the anfs website, she copies the install link (its use counted: Cloudflare, Wrangler), installs on her Mac, the whole setup, the ui, creates her space, launches her agent, and fleet install. The person runs it all by hand on a clean Mac today first. Q3 (her access to anfs/marketing's repositories) kept in view for tomorrow.
- The person (2026-12-31): the first person is Melissa, in marketing; the UX study and heat map items (anfs-yjepj, anfs-60csf) came from her; after the demo she gets a marketing agent in anfs/marketing. Claude Code: if she isn't signed in on her laptop, the sign-in must be as seamless as can be (rugby anfs-0pksx's Sign in; the setup may do it at install). She needs a people record (hrm).
- Q1 (prepare release 0.53.0) held by the person (2026-12-31 morning): about 12 hours of work first, then the release is cut.

### 2026-12-30

- (claude-code) The fresh-Mac path walked on paper and in dry runs (v0.52.0 in a temp HOME, fakes first): The install, step by step, and Gaps before Thursday, 13, most blocking first: she gets v0.52.0 (133 kernel commits behind main, 38 unpushed, the package-root fix 7fe93523 among them) unless 0.53.0 is released; extensions at main skew against core at its tag; Bitwarden and vsm not ready; Claude Code and the umbrella skill not in setup.
- The person (2026-12-30 21:00): the demo moves to Friday 2027-01-01 19:00 Singapore time, joined with the onboarding: the installation demoed all the way through to the usability, in one go. Thursday afternoon the person's fresh-Mac test stands. Freeze: nothing merged or restarted on Friday after 17:30.
