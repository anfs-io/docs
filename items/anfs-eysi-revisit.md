---
type: item
id: anfs-eysi
title: "onboarding, revisited"
kind: plan
state: done
unit: setup
alias: [setup/06]
created: 2026-12-12
objective: "Onboarding is redone on what the toolkit is now: a newcomer is taken from a fresh machine to a working one by ordinary commands, asked only for what is missing, in the CLI's own look"
v1_status: "design decided 2026-12-14 (below); prototype built 2026-12-14 (log.md: core 3790800 anfs 0.16.2, ppm 0.7.0; stack e144a4d); follow-ups 2026-12-14 (log.md open questions 2-4 answered: core 8c2153b anfs 0.17.0, ppm 0.7.2; stack c18bf87 git 0.3.0); the UX pass 2026-12-14 (log.md \"The UX pass\": core c45f1d8 anfs 0.20.0, ppm 0.9.0; stack 2579f54: onboard-full by default, plain names and helps, parts with progress), to try with --collect and --answers -n at a terminal, then --answers on a clean VM (ROADMAP order 3)"
---

# Plan 06: onboarding, revisited

The person, 2026-12-12: onboarding "is not particularly well implemented currently"; revisit the
CLI framework (colour, summary, help as cim has them, and `-i`) first, then onboarding. This draft
records what changed since this unit's plans 01–05 were written (2026-10-19), so the revisit starts
from today, not from them.

## What changed since

- **stack/op's onboarding steps are gone** (`pm`, `pm-key`, `pm-github`; removed in secrets/03,
  2026-12-12, nothing ported). Secrets setup is vsm's: `vsm init`, `vsm vault add`, `vsm item add`,
  and `vsm secret add` once vsm/04 exists. The ssh key in 1Password (`pm-key`) has no home now:
  decide it here (stack/ssh's `ssh-key` with 1Password's agent, or vsm).
- **Secrets have a model** (`units/secrets.md`): packages declare `meta.fnox.wrap`, the person's
  values are one file per source, providers come from vsm's accounts. A newcomer's secrets steps
  are vsm's commands, not files written by hand.
- **tsm is being rewritten** as guided Tailscale onboarding (`units/tsm.md`): `tsm setup` and
  `tsm join` are themselves onboarding steps, written in the style this plan settles.
- **The shells are portable** (`units/shell-frameworks.md`): bash and zsh both, `ANFS_SHELL`.
- **`-i` is built** (plan 01); `units/cli.md` 05 reviews it at a terminal.
- **`git account` and `ssh-key`** are commands (plan 03a).

## The design (the person, 2026-12-14)

Onboarding is an **orchestrator** over components, and **collecting answers is separate from
acting on them**. The person wants to design and test the flow (`-i` and the guided workflow)
without anything being done to the machine.

1. **Components are packages' steps, as now** (`onboard:` in package.yml: stack/git's `identity`,
   `github`, `publish`; stack/ssh's key; anfs's `packages` and `repo`; ordering by `after`/
   `before`). Each step **declares its questions** instead of hiding them in its code: per
   question a name, a type (`input`, `confirm`, `select`, `multi`), its choices (a list, or a
   command that prints them: vsm offers the backends its installed plugins provide, 1Password and
   Bitwarden), a default (or a command that finds one: git's existing name), and a check. The flag
   list (`options:`) is derived from the questions, not written twice.
2. **Collect, then apply.** `anfs onboard --collect [-o answers.yml]` asks every question of the
   steps in play and acts on nothing; `anfs onboard --answers answers.yml` applies them (asking
   only what the file lacks, with `-i`). A preseed / cloud-init user-data for a person. It makes
   the flow testable here with no side effects, and VM runs unattended (the same file each time).
   A step's "look at the machine first" still decides what it asks: an answered or already-done
   step is skipped.
3. **Onboarding stacks are profiles**: `stacks/onboard-minimal` (git identity, the toolkit) to
   `stacks/onboard-full` (git, GitHub, ssh key, vsm, the user repo, ...). A profile picks the
   packages, and so the steps, in play. The first question is the profile (a `select`).
4. **A component's own choices, from what is available, not what is installed** (the person,
   2026-12-14): at onboarding nothing is installed yet, so vsm's choices come from the packages
   the sources offer. A backend's package declares it in its package.yml (`meta.vsm.backend:
   1password` in stack/1password; `bitwarden` in vsm/05's package), as `meta.agent`, `meta.skills` and
   `meta.fnox.wrap` already declare things for other tools. The question's choices are the
   packages with that key (a generic ppm query: `ppm list --all --json` gains a way to select by a
   meta key and show its value; today its JSON has no meta), and **what the person picks is
   installed** (`ppm install stack/1password`), then its own steps ask their own questions (the account).
   The same query serves every "packages that provide X to tool Y": chorus's harnesses, psm's
   skill folders, pdm's providers, pmm's provisioners. Secrets steps wait for Bitwarden (ROADMAP
   order 4). A newcomer has one password manager, not both: each backend's steps bootstrap it
   alone (its own login; an unattended credential into the OS keychain), never from another
   backend (vsm/05).
5. **gum is the front end** (Charm's: `gum choose`, `--no-limit` for multi, `gum filter` for long
   lists, `gum input`, `gum confirm`), declared in core/anfs's package.yml (`brew: [gum]`), never
   installed by hand. cli.sh's `-i` uses it too, so every tool's prompts get the same pickers.
   Without gum, or without a terminal, cli.sh's plain prompts; with no terminal `-i` still exits 77
   and `--answers` is the unattended way. huh (Charm's Go forms library) is the later option if
   onboarding grows into a forms app.

**The UX pass (2026-12-14, anfs-eysi-revisit.log.md "The UX pass")** changes 3: the profile is not asked
(onboard-full unless `--profile` names one; `--profile ask`), nor are the extra packages
(`--install`, `--install ask`); questions are written for a newcomer (help, labelled choices,
package titles, parts with progress).

### The prototype (first, once cli/03 has landed)

**Built 2026-12-14** (`anfs-eysi-revisit.log.md`): declared questions, `ppm list --meta`, `--collect`/`--answers`,
profiles `core/onboard-minimal` and `core/onboard-full`, gum, `--by manual`; and stack/bitwarden's
declarations (vsm/05 decided 5). Follow-ups the same day (anfs-eysi-revisit.log.md, open questions 2-4): stack/git's
github and publish are `confirm` questions (no terminal: github skipped with a `next:` line);
the steps in play follow `depends:`, dependencies first; `anfs onboard --answers FILE -n` is a
dry run with each install's claims. Open still: anfs-eysi-revisit.log.md's questions 1 and 5-7. Not yet tried at a
terminal, nor on a VM.

`--collect` with declared questions for a few real steps (the profile, packages, repo, git
identity, ssh key, vsm's backends) and two profiles; gum wired into cli.sh's `-i`. The person runs
it at a terminal on this Mac: it writes only the answers file. Then `--answers` on a VM from the
`clean` snapshot.

## To decide when it starts (2026-12-12; 1, 2 and 4 are largely answered by the design above)

1. Is plan 02's manifest runner (`setup:` lists, the record, offboarding as its reverse) still the
   shape, or do the steps become one guided command (`anfs setup`) that calls the tools?
2. What a newcomer's first run covers, in order: identity (git, ssh key), sources, packages,
   secrets (vsm), the tailnet (tsm), agents (harnesses).
3. How each step shows progress and what's next (04's summary and NEXT), and how it looks (03).
4. What happens to `anfs onboard`, `onboard:` in package.yml, `ppm __onboard` and
   `lib/ppm/onboard.sh` (plan 03 said they go; confirm, and what replaces each).
5. Which of plans 02–05 survive as written, which are rewritten, which are dropped.

## Note: git onboarding (2026-12-13)

From the fresh-install runs in a VM (machines/01, `~/scratch/vm-mac`):
- `install.sh --repo` now adds the person's repo under the alias its own `user.list` gives it
  (`rjayroach`), not `user` (core f1a82ba); `user` is only a brand-new repo's alias
  (`PPM_USER_REPO_ALIAS`). Who "your repo" is comes from `ppm_user_repo` / `gitsrc_own_repo`.
- stack/git's onboard steps used `$PPM_USER_REPO_ALIAS` for `ppm file add <alias>/git` and the
  publish rewrite of `user.list`; moved to `$(ppm_user_repo)` (stack branch `repo-alias-git`,
  2026-12-13). Review the rest of git onboarding with that in mind.
- The newcomer has no git repos and maybe no GitHub account: git onboarding has to cover git's
  identity, an ssh key, a GitHub account (or none), and creating and publishing a customization
  repo (`anfs onboard --repo` / a new `user` repo), in that order, each skippable.
- Test it on clean VMs with install.sh's own flags (anfs-reya-install-sources.md), with and without
  `--repo`.
