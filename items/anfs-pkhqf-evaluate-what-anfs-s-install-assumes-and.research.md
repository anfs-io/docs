---
type: document
kind: research
created_at: "2026-12-21T10:53:39+08:00"
description: "anfs's install checks Homebrew's owner, link conflicts and a few platform facts; it misses an Intel or Rosetta Homebrew, an existing zshrc, Docker, another tailnet and ssh config scoping, and it already has most of a planner and a receipt in pieces"
generated: {by: claude-code, at: "2026-12-21T10:52:04+08:00"}
---

# Research: Evaluate: what anfs's install assumes, and how careful installers check first (preflight)

For [anfs-pkhqf](anfs-pkhqf-evaluate-what-anfs-s-install-assumes-and.md).
## Part 1: the inventory (read from the code, 2026-12-21)

Read: core/install.sh (622 lines), core/stacks/{system,onboard-full,onboard-minimal},
stack/stacks/{chorus,cim-lab}, each package's package.yml, home/ and install.sh, and the libraries
they call (ppm platform.sh and core.sh, anfs link.sh, stacks.sh, onboard.sh, listener.sh, pcm
runtime.sh and validate.sh, nats bus.sh, tsm). Class: B blocks the install, T trouble when
operating, A advice or a choice.

### What install.sh does, in order

1. Refuses root; resolves `--sources`; sources ppm's and anfs's bootstrap libraries (checkout,
   clone, or a download from raw.githubusercontent.com).
2. `platform()`: macOS, or `/etc/os-release` ID/ID_LIKE debian or fedora; anything else stops.
   No CPU, OS version or disk check (Debian "13" is documented, any ID_LIKE=debian passes).
3. Records which tool homes already exist (`~/.local/state/anfs/bootstrap`, `existing_homes`): the
   one receipt today, so `anfs implode --all` removes only what it made.
4. Prerequisites: macOS needs the Command Line Tools when Homebrew is there (dies with the fix);
   Debian/Fedora apt/dnf `build-essential procps curl file git` with one sudo.
5. Homebrew: looks only in `/opt/homebrew` and `/home/linuxbrew/.linuxbrew`
   (`PPM_BREW_PREFIXES`). None: sudo, then Homebrew's own installer with `NONINTERACTIVE=1`.
   Present and owned by another user: used read-only; a missing base formula stops with "ask
   <owner> to run brew install ...". Brews `yq mise` (+ `bash` on macOS).
6. Clones core to `~/.local/share/anfs/sources/core`; links core/anfs and core/ppm with ppm's
   planner (`anfs_link_plan`): a plain file or a foreign link at a target stops the run, nothing
   is force-removed; `ppm file protect`ed files are left.
7. Appends GitHub's host keys to `~/.ssh/known_hosts` unless github.com is there (recorded).
8. `--repo`: adds the person's repo, installs its anfs package.
9. `anfs src update`; installs the login shell's package (stack/bash or stack/zsh, with
   stack/cli); then `anfs install system -y`: the stack's plan is printed but not confirmed.
10. No background process in the base except core/anfs's post_install: the toolkit API listener.

### Package by package

| Package (layer) | Installs | Links / writes in HOME | Services, ports | Collides with | Class | Checked today |
|---|---|---|---|---|---|---|
| install.sh | CLT (macOS), apt/dnf prereqs, Homebrew, yq, mise, bash | `~/.ssh/known_hosts` (append), `~/.local/state/anfs/bootstrap` | none | Homebrew at /usr/local (Intel Mac, or a Rosetta brew on Apple Silicon): not in `PPM_BREW_PREFIXES`, so treated as absent; the Homebrew installer then finds it and the script dies "none of these prefixes exist" | B | no |
| | | | | Homebrew owned by another user, missing a base formula | B | yes: stops, names the owner and the command |
| | | | | a non-admin macOS user (no sudo for the prefix) | B | yes: exit, the ask for an admin (Linux: the exact mkdir/chown) |
| | | | | an unsupported distro, an old Debian or Ubuntu via ID_LIKE, too little disk | B | distro only; version and disk not |
| core/anfs | gum (brew) | `~/.local/bin/{anfs,anfs-work,anfs-hooks,iso}`, `~/.local/lib/anfs`, `~/.config/anfs/{anfs.env,system.yml}`, `~/.config/sh/...`, `~/.config/zsh/20-tools/anfs.zsh` | launchd `io.anfs.rpc` on 127.0.0.1:47100 (macOS); systemd user sockets `anfs-rpc(.write).socket` (Linux, no port) | 47100 taken: the listener fails to bind, the ui and `anfs rpc` fail later | T | no |
| | | | | another tool named `iso` or `anfs` in `~/.local/bin` | B (link conflict) | yes, as a link conflict, with no "why" |
| core/ppm | yq, mise, bash (declared, untracked) | `~/.local/lib/ppm`, `~/.config/sh/00-env/mise.sh` (`mise activate`) | none | nvm / asdf / pyenv / rbenv beside mise: both edit PATH; whichever the rc runs last wins; asdf's `.tool-versions` is read by mise too | T | no |
| | | | | an existing mise with its own `~/.config/mise/config.toml` pins | A (conf.d merges; our `node = "latest"` sits beside theirs, *unsure* which wins per tool) | no |
| core/pcm | (depends podman, varlock) | `~/.local/bin/pcm`, `~/.config/pcm/pcm.env` | creates the podman machine on first `pcm up` (macOS), recorded `existing`/`clean` | a host port a container publishes already in use | T | yes: `pcm validate` and `up` name the process (`lsof`) |
| | | | | no hardware virtualization (a Mac VM) | B for containers | yes: `pcm machine supported`, exit 69 before a stack's containers |
| core/podman | macOS: brew podman, podman-compose; Linux: distro podman, uidmap, passt, dbus-user-session, nftables, aardvark-dns | `~/.config/containers/containers.conf.d/50-anfs.conf` (Linux); `~/.config/sh/20-tools/podman.sh` with `alias docker=podman` | Linux: `podman.socket` (user); macOS: the podman machine VM | Docker Desktop / OrbStack / colima: the alias hides their `docker` in every interactive shell; two VMs share RAM; `podman compose` picks `docker-compose` before `podman-compose` when Docker's is on PATH (*unsure*: podman's default provider order, to verify), and pcm is written to podman-compose's semantics | T | no |
| | | | | an existing podman (Podman Desktop's pkg in /opt/podman) beside brew's | T (two podmans on PATH, two machine configs) | partly: an existing machine is recorded and not removed |
| | | | | an account with no subuid range (Linux) | B for rootless | yes: adds one with sudo, or says the command |
| core/varlock | brew dmno-dev/tap/varlock | `~/.config/sh/{00-env,20-tools}/varlock.sh` (telemetry off) | none | none found; works with no password manager (it validates `.env` files against their schema) | A | n/a |
| core/node | node + npm:bats via mise (`node = "latest"`, global) | `~/.config/mise/conf.d/node.toml` | none | nvm's node; Homebrew's `node` formula | T | no |
| core/psm, wsm, dsm | sqlite3 (Linux) | `~/.local/bin/{psm,wsm,dsm}`, `.config/<tool>/` | none | none | - | - |
| stack/zsh (install.sh, when zsh is the login shell) | distro zsh (Linux) | `~/.zshenv` (`export ZDOTDIR=$HOME/.config/zsh`), `~/.config/zsh/.zshrc` and bands; chsh via `/etc/shells` with sudo | none | an existing `~/.zshrc`, `~/.zprofile`: silently no longer read (ZDOTDIR moves zsh's rc dir), so the person's PATH, nvm/conda/pyenv init and aliases vanish; an existing `~/.zshenv` stops stack/zsh as a link conflict (install.sh warns and goes on without a shell package) | T (rc), B for the package (zshenv) | no; bash's hook has the move-aside, zsh's has none |
| stack/bash | bash-completion | `~/.bashrc`, `~/.bash_profile` | chsh to brew's bash 5 (macOS) | existing `~/.bashrc`/`.bash_profile`/`.bash_login` | A | yes: moved aside to `.pre-ppm`, said once; `~/.profile` then unread by login bash (commented in the hook, not told to the person) |
| stack/cli | bat, fzf, htop, tree | `~/.inputrc` | none | an existing `~/.inputrc`: link conflict, stops the shell package | B (package) | as a conflict |
| stack/git (onboard) | gh, git-filter-repo | `~/.config/git/ignore`, `git-account`, an nvim plugin; writes `~/.config/git/config` only when no `~/.gitconfig` | none | existing `~/.gitconfig`: adopted (git config --global writes there; identity detected first) | A | yes: detect reads user.name/email |
| | | | | an existing `~/.config/git/ignore` | B (package) | as a link conflict |
| stack/ssh (onboard) | - | `ssh-key`; appends `Include config.d/*.conf` to `~/.ssh/config` (recorded for remove) | none | an existing `~/.ssh/config` ending in a `Host`/`Match` block: the Include is appended inside that block, so config.d applies only to that host | T | no |
| | | | | an existing key or agent | A | yes: the key step's choices (new, existing, the password manager's agent) |
| stack/vsm, fnox (onboard-full) | fnox via mise | `~/.config/fnox/config.toml`, `vsm` | fnox daemon (8h idle) | none: "Neither" is a choice; core works without them | A | the step offers none |
| stack/1password (a vsm pick) | casks 1password, 1password-cli | `~/.ssh/config.d/99-op.conf` (IdentityAgent = 1Password's agent for local sessions), `opm` | none | an existing 1Password.app from the website (the cask refuses an app it did not install, *unsure*: the message); another ssh agent (Secretive, gpg-agent, the system one): overridden for every host | B (cask), T (agent) | no |
| stack/bitwarden | bitwarden-cli | `bitwarden` | none | Bitwarden's own app: none | A | no |
| stack/tailscale (not in a default stack; `anfs install` by name) | cask tailscale-app (macOS); the vendor installer (Linux) | `tsm`, `~/.config/tailscale/config.example.yml` | Linux: `tailscaled` enabled with sudo | the App Store or standalone Tailscale.app: the cask refuses or replaces it (*unsure*); logged in to the person's own tailnet: `tsm join` sees `Running` and runs `cmd_set`, reconciling our config (tags, hostname, flags) onto *their* node; it never asks which tailnet | B (cask), T (join) | identity only (`BackendState`), not which tailnet; an ssh guard; prereq ack per tailnet fingerprint |
| core/nats (chorus stack) | pinned nats-server, nats CLI | `~/.config/nats/nats.env` | launchd `io.anfs.nats` / `anfs-nats.service` on 127.0.0.1:47222, monitoring 47223 | 47222/47223 taken | T | no (chosen to avoid 4222) |
| core/anfsd (chorus stack) | pinned anfsd | `anfs-bus`, `anfs-agents`, `anfs-inbox` | launchd `io.anfs.anfsd` | - | - | - |
| core/ui (chorus stack, container) | ruby image, built locally | - | 127.0.0.1:9292 (Rack's default: any local `rackup`/Puma dev server) | 9292 taken | T | yes: pcm's port check |
| stack/claude (chorus stack) | claude via mise | `~/.config/mise/conf.d/claude.toml`, wsm.d adapter | none | Claude Code's native installer (`~/.local/bin/claude`) or npm's: two claudes on PATH | T | no |

### Secrets with no password manager

Core needs none. varlock checks `.env` files against `.env.schema`; pcm runs a service under
`fnox exec` only when fnox is installed and a fnox config applies (`uses_fnox`), else plain env and
`local.env`. core/nats's leaf password reads a variable first, then `fnox get` when fnox is on PATH.
The system keychain: no core path reads or writes it (anfsd.env mentions claude's keychain login
only). So "none" works today, and the system keychain is not a backend: a vsm plugin would be the
place (stack), never core. Debt found while reading: core/nats's bus.sh and pcm's runtime.sh and
edges.sh name fnox and 1Password in code and messages (strict layering: core names no stack tool).

### What already checks, plans or records

- `anfs install <stack>` prints a plan (each kind's tool and resources, "already installed") and
  confirms; install.sh passes `-y`.
- `ppm install -n` (what would be linked, kept or in the way); `anfs_link_plan` (ok, other,
  conflict, with the reason) before any link; `ppm file protect`.
- `anfs onboard`: every step is detect, propose, apply; `--check` runs the detects alone; `-n`
  is a dry run; `--json` is JSON Lines items `{"item","status","detail"}`.
- The bootstrap record and per-package records (`existing_homes`, `homebrew=installed|existing`,
  known_hosts lines, ssh's include record, pcm's machine-created): a receipt in pieces, which
  `anfs implode --all` reads.
- Exit codes: 77 (needs sudo nobody can give), 69 (unsupported: no virtualization), 64 (usage).
- stack/tailscale: `tsm prereqs` (manual tailnet setup, checked where it can be), an ssh guard
  before a join; `tsm doctor` is planned (anfs-4y7p, draft).

## Part 2: practice (primary sources, read 2026-12-21)

| Tool | What it does before changing anything | What to lift |
|---|---|---|
| Homebrew install.sh | "This script will install:" with every path, "existing directories will have their owner set to", then "Press RETURN to continue"; `sudo -n -k -l` probe; non-interactive when `NONINTERACTIVE`, `CI` or no TTY, and says which | the plan printed first; saying why it is non-interactive. Not: it chowns another user's prefix (ours refuses: better) |
| `brew doctor` | each finding a `Warning:` with prose; `--list-checks`, a check run by name; a hidden `--json` (`tier`, `findings`); non-zero on any finding; "Your system is ready to brew." | checks with names, run singly; a reason per finding |
| `brew bundle check` | 0 when every declared dependency is installed and current; `-v` lists each unmet one and the fix (`brew bundle install`) | a manifest-driven "is this machine what we declared": `anfs check`'s second half |
| rustup-init | finds rustc/cargo on PATH: "rustup can coexist with and adopt your existing Rust ... reply yes, or -y"; shows RUSTUP_HOME, CARGO_HOME, the exact rc files it edits, "uninstall at any time with rustup self uninstall"; menu Proceed / Customize / Cancel | detect, explain, offer to adopt; name the rc files touched; the uninstall promise said up front |
| Determinate nix-installer | a planner builds a plan of actions (each: synopsis, execute description, revert description, state Uncompleted/Completed/Skipped); `plan` writes it as JSON; `install --explain`; `--no-confirm`; the receipt `/nix/receipt.json` (plan + states) beside a copy of the binary; `uninstall` reverts the completed actions; refuses a mismatched receipt; `self-test`, `repair` | the action model (do + undo + state), a JSON plan, the receipt as the plan with states |
| Docker Desktop / Podman / OrbStack | `podman machine start` says when the helper is missing and gives `DOCKER_HOST`; Docker Desktop's launchd task re-points `/var/run/docker.sock` (*unsure*: from search snippets); docker contexts with a stated precedence (`DOCKER_HOST` > `DOCKER_CONTEXT` > `context use`); OrbStack adds its own `orbstack` context | coexist by a selector (a context), never by taking a shared path or an alias |
| devbox, devenv | devbox installs Nix itself when missing; neither has a doctor or adopts an existing Nix explicitly | nothing; a caution |
| Tailscale | one active account at a time, `tailscale switch <account>` and `switch --list`, no re-auth for a known account; node sharing (invite, quarantined, the sharer's ACLs, tags stripped); App Store and Standalone variants must never both be installed | adopt a person's own tailnet by adding ours beside it (switch), or by sharing one node; detect the macOS variant |
| `mise doctor` | version, activation, shims, dirs, config, toolset; each problem with a fix; "shims shadowed by executables earlier in PATH"; `--json` (`errors`, `warnings`, redacted to share); exit 1 on errors in either mode | the PATH-shadowing check; redacted JSON fit to paste in a report |
| flutter doctor, chezmoi doctor | graded results (`[✓] [!] [✗]`, ok/info/warning/error/failed/skipped), the fix inline; chezmoi exits 1 only above warning, `--check <regexp>` | the grades and the exit rule |
| GNU stow, chezmoi apply | stow scans everything and refuses before any change; `--adopt` moves the person's file into the package; chezmoi `-n -v` shows diffs, asks before overwriting a changed target, `--error-on-conflict` | `--adopt` for dotfiles (ours: move aside, or protect) |

What we already have of this: the plan and confirm (anfs install, bypassed by install.sh's `-y`),
the link planner (stow's two phases), `ppm install -n`, onboard's detect/propose/apply with
`--check`, `-n` and JSON Lines, and a receipt in pieces (the bootstrap record, each package's own
records). Missing: a check that runs before anything is installed, a "why" per package, one
receipt a person can read, and graded results the installer acts on.

## Sources

- core/install.sh; core/stacks/*; stack/stacks/*; core/packages/{anfs,ppm,pcm,podman,node,varlock,nats,anfsd,dsm}; stack/packages/{zsh,bash,cli,git,ssh,vsm,fnox,1password,bitwarden,tailscale,claude,ruby}; read 2026-12-21 from ~/.local/share/anfs/sources
- https://docs.brew.sh/Manpage; https://raw.githubusercontent.com/Homebrew/brew/main/Library/Homebrew/cmd/doctor.rb; https://raw.githubusercontent.com/Homebrew/brew/main/Library/Homebrew/bundle/subcommand/check.rb; https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
- https://raw.githubusercontent.com/rust-lang/rustup/master/src/cli/self_update.rs; https://rust-lang.github.io/rustup/installation/already-installed-rust.html
- https://github.com/DeterminateSystems/nix-installer (README; src/action, src/planner, src/self_test.rs, src/cli/subcommand/repair.rs)
- https://docs.podman.io/en/latest/markdown/podman-machine-start.1.html; https://podman-desktop.io/docs/migrating-from-docker/managing-docker-compatibility; https://docs.docker.com/engine/manage-resources/contexts/; https://docs.orbstack.dev/docker/
- https://www.jetify.com/docs/devbox/installing-devbox; https://devenv.sh/getting-started/
- https://tailscale.com/kb/1225/fast-user-switching; https://tailscale.com/kb/1084/sharing; https://tailscale.com/kb/1065/macos-variants
- https://mise.jdx.dev/cli/doctor.html; https://raw.githubusercontent.com/jdx/mise/main/src/cli/doctor/mod.rs; https://mise.jdx.dev/faq.html
- https://raw.githubusercontent.com/flutter/flutter/master/packages/flutter_tools/lib/src/doctor_validator.dart; https://www.chezmoi.io/reference/commands/doctor/; https://raw.githubusercontent.com/aspiers/stow/master/doc/stow.texi
All read 2026-12-21.
