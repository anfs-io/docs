---
objective: Onboarding is redone on what the toolkit is now: a newcomer is taken from a fresh machine to a working one by ordinary commands, asked only for what is missing, in the CLI's own look
status: draft 2026-12-12; starts after units/cli.md 03 (help and colour), 04 (summary and next) and 05 (-i)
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

## To decide when it starts

1. Is plan 02's manifest runner (`setup:` lists, the record, offboarding as its reverse) still the
   shape, or do the steps become one guided command (`anfs setup`) that calls the tools?
2. What a newcomer's first run covers, in order: identity (git, ssh key), sources, packages,
   secrets (vsm), the tailnet (tsm), agents (harnesses).
3. How each step shows progress and what's next (04's summary and NEXT), and how it looks (03).
4. What happens to `anfs onboard`, `onboard:` in package.yml, `ppm __onboard` and
   `lib/ppm/onboard.sh` (plan 03 said they go; confirm, and what replaces each).
5. Which of plans 02–05 survive as written, which are rewritten, which are dropped.
