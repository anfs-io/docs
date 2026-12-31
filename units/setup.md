---
type: unit
id: setup
objective: "Onboarding is not a mechanism of its own — any manifest (a stack, a space) lists ordinary toolkit commands to run, every command can ask for what it needs with -i, and the same list run backwards is offboarding"
state: active
---

Replaces `anfs onboard` (`lib/anfs/onboard.sh`, `onboard:` in `package.yml`, `ppm __onboard`,
`lib/ppm/onboard.sh`). Decided with the person, 2026-10-19.

## Why

Onboarding today is a one-off: it runs once, on a fresh machine, through code no other command
uses. But the same questions come back at other levels. A new space may be a department, or prod
beside test, and needs its own `opm add` (a 1Password account or vault), its own key, its own
identity. A person onboards to anfs, then to each space, and later to whatever else. So the steps
are ordinary commands, and a manifest at each level says which to run.

## Decisions

- **`-i, --interactive`**, on every command (cli.sh, like `-y`): ask for each declared value option
  and each positional argument not given, with the option's help as the question and its kind's
  completion (`complete_<kind>`) as the choices. Without `-i` nothing asks: a missing value is a
  usage error, as now. `-i` with no terminal exits 77; `-i` with `-y` is a usage error. The
  conventional pair (`rm -i`, `git rebase -i`; `apt -y`): `-y` asks nothing, `-i` asks for
  what is missing. pikvm's `-i --identity` keeps only `--identity`; pmm keeps `-p --publish`.
- **`setup:`** in a manifest: a list of toolkit commands, each an argument list. Run in order
  by one runner in `lib/anfs`. `anfs install system -i` runs system's; `wsm install <space> -i`
  a space's (open question 1).
- **Only the toolkit's commands.** The first word must be one of anfs's tools (the toolkit API's
  rule: resolved in `ANFS_BIN_DIR`, never `PATH`; an argument list, never a shell). A `space.yml`
  comes from someone's repository; cloning an org's space must not mean running its code.
- **An `add` already done does nothing and exits 0.** That keeps onboarding's best property: a
  rerun does only what is missing. `--check` on the runner runs each entry's detect alone.
- **No facts file.** A command reads what an earlier one left on the machine (`git config
  user.name`, the key on disk), never a value handed along by the runner.
- **Offboarding** is the record of what a run added, removed last first, each through its tool's
  `remove`; as `anfs remove <stack>` does from a stack's record.
- **The dashboard's forms** are a command's declarations: one field per option, its help as the
  label, its kind's completion as the choices. No wizard code (plan 05).
- `anfs onboard` and everything under "Replaces" go; no alias.

## Use cases (the person's, 2026-10-19), and the command each becomes

**`anfs install system -i`**: the toolkit's own setup, in this order:

| Question | Command | Notes |
| --- | --- | --- |
| Your GitHub / GitLab / other account? | `git account create -i` (`--host`, `--user`) | checks `<host>/<user>.keys` for public keys |
| Your public key | `ssh key add -i` | "I don't know" → a new key pair. Keys at the host but no private key here → a new key (or one from the password manager) |
| A password manager? | `secrets add -i` (a provider: 1Password, Bitwarden, KeePassXC, age, the OS keychain) | "I don't know / none" → a no-subscription one: age or KeePassXC (local), Vaultwarden (remote: a pcm container) |
| Your org's space? Its name? | `wsm create -i` | `wsm file adopt` moves files into a source |
| AI agents and their API keys | `ppm install -i @ai-agents` | a multi-select of the category; what is installed is preselected; API keys go to the password manager |
| Update anfs automatically? | later | a timer (launchd / systemd) running `anfs src update` |
| Register for updates (email)? | later | sends data off the machine: opt-in, needs a service |

The password manager comes before the key when the key is kept in it (today's op step does that).

**`wsm install <space> -i`**: onboarding to a space. A space has only `space.yml` (its
repositories) today; after its setup it also has the space's `fnox.toml`: the secrets it needs (a
1Password service account token for that space, for one) and where each comes from.

**Rerun.** Every question's default is what the machine has now: the account found, the key
present, the agents installed (preselected). So a second run asks the same things and changes
only what you change.

**Web vs terminal.** The dashboard is the better experience (plan 05); the terminal stays for a
machine with no browser, and is what the dashboard's forms are made from.

## What -i needs beyond plan 01

- **A current value.** `complete_<kind>` may mark a candidate as what the machine has now; `-i`
  makes it the default (a value) or preselects it (a `...` argument).
- **Multi-select** for a `...` argument with candidates: the candidates as a checklist, the
  current ones ticked.
- **A category as the selector**: `ppm install -i @ai-agents` offers the category's members.
  (Proposed instead of a package with `installable: no` and an onboarding script, which would
  bring back the contract this unit removes.)
- Split `ai` into `ai` (skills and tools) and `ai-agents` (the agents).

## Open questions

1. **When does a space's `setup:` run?** Proposed: every `wsm install` of it, with `-y`
   semantics (what can run without asking does); `-i` asks for the rest.
2. **Whose is a space's setup: the space's, or a stack the space names?** Proposed: a space names a
   stack (`stack: lgat/prod-tools` in `space.yml`), so one mechanism carries records and removal,
   and offboarding from a space is `anfs remove` of its stack.

## Plans

1. `01-interactive` — `-i` in cli.sh; pikvm's `-i` goes
2. `02-setup` — the `setup:` key in `stack.yml`, the runner, the record and its reverse;
   `anfs install system -i`
3. `03-steps` — the onboard steps become `add` commands (stack's git, ssh, op; anfs's `repo` and
   `packages`); `anfs onboard` and the onboard contract go; `install.sh` ends with
   `anfs install system -i` when it has a terminal
4. `04-spaces` — after the open questions: a space's setup
5. `05-forms` — `<tool> __describe <command> --json` (the declarations); the dashboard renders a
   command as a form, and a stack's setup as a wizard
6. `06-revisit` (draft, 2026-12-12) — onboarding looked at again, after `units/cli.md` 03–05: the
   person finds today's onboarding not well implemented. Its plan has what changed since 01–05
   were written.

## Later: scaling up (the person, 2026-12-15)

The install is now a base (`core/system`, no background process) and, for scaling up, core's
`bus` stack (the bus, anfsd, agm) and `ui` stack (the dashboard). Onboarding may ask about it ("more than one machine, or agents working for you?" →
`stm install bus ui`); not designed yet (anfs-81u2, "The base and the
`bus` stack").

## Input to the space-setup rewrite

- r-20261022-4 (BACKLOG.md, from partitia/cnfs, 2026-10-22): a space's setup gives it a
  space-root `fnox.toml` whose 1Password provider authenticates with the space's
  `OP_SERVICE_ACCOUNT_TOKEN` (one vault per space), under a stable or discoverable provider name;
  app dirs below inherit it (their own `fnox.toml` holds only their keys); fnox's shell
  activation on cd; no unlock prompt when the token is set. The person asked that it be covered.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-mku3m](../items/anfs-mku3m-names-after-the-cutover-anfs-the.md) plan, ready: Names after the cutover: anfs the umbrella, the agent layer its own name, core alone a door
- [anfs-46eb9](../items/anfs-46eb9-xdg-only-the-tools-write-nothing-in-home.md) plan, ready: XDG only: the tools write nothing in home outside XDG; spaces and work move from ~/spaces and ~/work
- [anfs-ur4x](../items/anfs-ur4x-anfs-onboard-s-apply-walk-for-a-newcomer.md) idea, draft: anfs onboard's apply walk, for a newcomer
- [anfs-vgm0](../items/anfs-vgm0-no-one-command-brings-a-machine-up-to.md) idea, draft: No one command brings a machine up to its sources
- [anfs-c0gi](../items/anfs-c0gi-zero-touch-joining-the-tailnet-the-bus.md) idea, draft: Zero-touch joining: the tailnet, the bus, and onboarding at package install
- [anfs-5993](../items/anfs-5993-onboarding-as-a-wizard-in-the-ui-anfs.md) idea, draft: Onboarding as a wizard in the ui: anfs onboard's steps as forms
- [anfs-j7g6q](../items/anfs-j7g6q-preflight-what-a-machine-already-has-for.md) idea, draft: Preflight: what a machine already has, for developers, novices and the installer
- [anfs-pkhqf](../items/anfs-pkhqf-evaluate-what-anfs-s-install-assumes-and.md) idea, draft: Evaluate: what anfs's install assumes, and how careful installers check first (preflight)
- [anfs-bjxsp](../items/anfs-bjxsp-automation-never-acts-as-the-person-an.md) plan, draft: Automation never acts as the person: an app per organisation, trusted publishing, break-glass
- [anfs-bj4pp](../items/anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md) idea, draft: Evaluate: goreleaser, a Homebrew tap, signing and provenance vs vrm and install.sh (incorporate)
- [anfs-vlxf0](../items/anfs-vlxf0-evaluate-what-anfs-is-before-it-is.md) idea, draft: Evaluate: what anfs is before it is packaged: the product, machine management, and content
- [anfs-c5s5e](../items/anfs-c5s5e-milestone-anfs-and-anfs-ui-from-the-tap.md) plan, draft: Epic: anfs and anfs-ui from the tap, ppm restructured, a stable SDK, then the Partitia engine
- [anfs-5sio4](../items/anfs-5sio4-ssh-signing-and-pushes-without-a-prompt.md) idea, draft: SSH signing and pushes without a prompt every few minutes, for the Mac and the dev VM
- [anfs-4tfzx](../items/anfs-4tfzx-a-core-forge-tool-one-interface-over.md) plan, draft: A core forge tool: one interface over GitHub and GitLab, app tokens through a git credential helper
- [anfs-uay60](../items/anfs-uay60-milestone-organisations-as-code-anfs.md) plan, draft: Epic: organisations as code: .anfs records, delegation, references, work across organisations
- [anfs-g3v89](../items/anfs-g3v89-anfs-implode-and-reinstall-from-a-remote.md) plan, draft: anfs implode and reinstall from a remote agent, without losing the agent doing it
- [anfs-d95zx](../items/anfs-d95zx-clean-install-on-node2-the-throwaway.md) plan, draft: Clean install on node2 (the throwaway) through its own agent: implode, install, prove
- [anfs-z16l3](../items/anfs-z16l3-clean-install-on-sg-main-the-backplane.md) plan, draft: Clean install on sg-main (the backplane, RPi 500, remote): the same, once node2 is proven
- [anfs-51cm0](../items/anfs-51cm0-anfs-tmux-fails-to-install-where-the.md) bug, draft: anfs/tmux fails to install where the package root is not the home: tpm finds no tmux.conf
- [anfs-3djxi](../items/anfs-3djxi-signed-releases-anfs-upgrade-verifies.md) plan, draft: Signed releases: anfs upgrade verifies the tags of core and of the sources a fleet pulls
- [anfs-ignk0](../items/anfs-ignk0-sweep-sh-after-an-implode-a-standalone.md) task, draft: sweep.sh: after an implode, a standalone report of anything anfs left, and --clean to move it aside
- [anfs-jba9g](../items/anfs-jba9g-guided-user-onboarding-a-first.md) idea, draft: Guided user onboarding: a first conversation that sets up a non-technical user's work
- [anfs-sbtb7](../items/anfs-sbtb7-evaluate-vrm-against-github-gitlab-and.md) plan, draft: Evaluate: vrm against GitHub, GitLab and the release tools: own the model, plug only the forge
- [anfs-59uxm](../items/anfs-59uxm-vrm-s-own-front-matter-keys-under-the.md) task, draft: vrm's own front-matter keys under the naming standard (acorn Q14)
- [anfs-1hip3](../items/anfs-1hip3-glossary-the-words-of-updates-updates.md) task, draft: Glossary: the words of updates (updates, upgrade, the window, a release found)
- [anfs-2onie](../items/anfs-2onie-anfs-core-formula-rewrites-lib-anfs.md) bug, draft: anfs-core formula rewrites lib/anfs/VERSION that the 0.52.0 tarball carries: installs fail
- [anfs-59reh](../items/anfs-59reh-fresh-install-on-bp1-setup-says-anfs.md) bug, draft: Fresh install on BP1: setup says anfs-agents is not brewed, tag read as a commit, ppm check named
- [anfs-0mi2s](../items/anfs-0mi2s-bp1-pulls-rws-anfs-unattended-watch-the.md) task, draft: BP1 pulls rws/anfs unattended: watch the updater with it unpullable, then the GitHub App
- [anfs-pmb5y](../items/anfs-pmb5y-the-public-tap-formulas-install-from.md) task, draft: The public tap: formulas install from released, signed tarballs only, no private source named
- [anfs-11wbv](../items/anfs-11wbv-first-onboarding-our-first-internal.md) plan, draft: First onboarding: our first internal person on her own laptop, Friday 2027-01-01
- [anfs-foxoq](../items/anfs-foxoq-claude-code-at-setup-remote-control.md) task, draft: Claude Code at setup: Remote Control asked once, anfs's folders trusted by default
- [anfs-dkhj](../items/anfs-dkhj-interactive.md) plan, done: `-i, --interactive` on every command
- [anfs-1ha4](../items/anfs-1ha4-git-account.md) plan, done: `git account` and `ssh-key`: the first onboarding step as commands
- [anfs-eysi](../items/anfs-eysi-revisit.md) plan, done: onboarding, revisited
- [anfs-reya](../items/anfs-reya-install-sources.md) plan, done: install.sh --sources
- [anfs-7otf](../items/anfs-7otf-links-the-sources-it-would-clone-from-a.md) task, done: `install.sh --sources DIR` links the sources it would clone from `DIR/<alias>`; a source whose…
- [anfs-mzgt](../items/anfs-mzgt-pcm-anfs-tests-failing-on-main-before.md) bug, done: pcm/anfs tests failing on main before machines/03
- [anfs-d29d](../items/anfs-d29d-no-sudo-anfs-install-system-exit-69.md) bug, done: no-sudo anfs install system: exit 69, misleading; exit 77 and the sudo ask must reach install.sh
- [anfs-gnla6](../items/anfs-gnla6-anfs-setup-runs-stm-but-the-formula-does.md) bug, done: anfs setup runs stm, but the formula does not install stm: a fresh brew install's setup fails
- [anfs-u2r9o](../items/anfs-u2r9o-fresh-0-52-host-shell-init-leaves-xdg.md) bug, done: Fresh 0.52 host: shell init leaves XDG unset, so zsh writes /zsh; the rc line is never named
- [anfs-c1d9b](../items/anfs-c1d9b-machine-care-in-core-an-upgrade-policy.md) plan, dropped: Machine care in core: an upgrade policy in machine.yml, a timer, hooks for the layers
<!-- /dsm:items -->
