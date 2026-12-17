---
type: item
id: anfs-5993
title: "Onboarding as a wizard in the ui: anfs onboard's steps as forms"
kind: idea
state: draft
unit: setup
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T10:26:13+08:00"}
---

# Onboarding as a wizard in the ui: anfs onboard's steps as forms

The person, 2026-12-17: "Onboard wizard via UI"

## What it means today

`anfs onboard` (core, `lib/anfs/onboard.sh`) is the terminal walk: steps, `--check`, `-n`, `-y`,
`--collect` (answers to `~/.config/anfs/answers.yml`). The ui (core `containers/ui`) runs tools'
commands as jobs but has no forms. [units/setup.md](../units/setup.md) already decided the shape:
"the dashboard's forms are a command's declarations ... no wizard code" and its plan 05-forms
(`<tool> __describe <command> --json`, the dashboard renders a command as a form and a stack's
setup as a wizard), which has no item and no code yet (`__describe` is not in cli.sh). This item is
that plan 05, asked for by the person: a ui page that walks onboarding's steps, each step a form
from the command's declarations, with `--check`'s state as where the walk starts.

## Depends on

- `-i` on every command, its declarations: [anfs-dkhj](anfs-dkhj-interactive.md) (done)
- onboarding as it is now: [anfs-eysi](anfs-eysi-revisit.md) (done), the newcomer's walk [anfs-ur4x](anfs-ur4x-anfs-onboard-s-apply-walk-for-a-newcomer.md)
- the forms are shared with the dashboard's create-space and add-skills: [anfs-2ywq](anfs-2ywq-ui-dashboard-create-a-space-add-skills.md)

## Open questions

1. The ui runs only once the chorus stack is up (the base `core/system` runs no ui): is the wizard
   for a machine already scaled up, or does install bring the ui up first to onboard in it?
2. Onboarding asks for secrets (a password manager, keys): does the ui ever take one, or does that
   step hand back to a terminal?

## Log

### 2026-12-17

**Decided:** one source, two renderings (the person: "the wizard mirrors the onboarding and gets its text from package.yml and all that. A wizard in the UI is the same experience, text-wise and field-wise, as on the terminal."). The terminal's prompts (`-i`) and the ui's forms render the same declared fields, their labels, help, defaults, choices and validation, from the package's or tool's declaration (`package.yml`, the command's `cli_*` declarations through `__describe`); the ui has no text of its own for a field, and a wording fixed once is fixed in both. This is units/setup.md's "the dashboard's forms are a command's declarations" made a rule for every form, onboarding's included.
