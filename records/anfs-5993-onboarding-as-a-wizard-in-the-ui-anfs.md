---
type: item
id: anfs-5993
title: "Onboarding as a wizard in the ui: anfs onboard's steps as forms"
kind: idea
state: draft
unit_id: 4s0uotm6r0
blocked_by_ids: [anfs-nvjor]
tags: [opening-night]
name: ember
created_at: "2026-12-17T10:27:08+08:00"
generated: {by: claude-code, at: "2026-12-17T10:26:13+08:00"}
---

# Onboarding as a wizard in the ui: anfs onboard's steps as forms

The person, 2026-12-17: "Onboard wizard via UI"

## What it means today

`anfs onboard` (core, `lib/anfs/onboard.sh`) is the terminal walk: steps, `--check`, `-n`, `-y`,
`--collect` (answers to `~/.config/anfs/answers.yml`). The ui (core `containers/ui`) runs tools'
commands as jobs but has no forms. [records/4s0uotm6r0-setup.md](4s0uotm6r0-setup.md) already decided the shape:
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

1. The ui runs only once the `ui` stack is up (the base `core/system` runs no ui): is the wizard
   for a machine already scaled up, or does install bring the ui up first to onboard in it?
2. Onboarding asks for secrets (a password manager, keys): does the ui ever take one, or does that
   step hand back to a terminal?

## Proposal (2026-12-19)

What exists makes this small: onboarding's questions are already declared in `package.yml`
(`onboard:` steps, each with `questions:` of `type: select|multi|confirm` or text, `prompt`,
`help`, `choices`/`default` as static values or `{run: [...]}`, `check:` regexes, `secret:
true`, `power:`), `--check` reports each step's state, and `--collect` / `--answers FILE -y`
already split asking from applying. The wizard is a second renderer of the same declarations, and
the apply is the terminal's own command.

1. **`anfs onboard --describe --json`**: the steps in order with their `--check` state, and each
   step's questions with choices and defaults resolved (the `run:`s executed), power questions
   included only when asked, secret questions marked and never given a value. This is units/setup's
   plan 05 (`__describe`) for the one command that needs it first; the shape is the general one.
2. **The ui's Onboarding page** (`/onboard`, Toolkit section; a Home notice while `--check` has a
   step to do): a stepper starting at the first step to do; each step a form rendered from its
   questions by one field renderer, `Views::Fields`, shared with anfs-nvjor's answer panel
   (confirm = a checkbox, select, multi, text; `check:` validated in the browser and again on the
   server). No text of the ui's own for a field (the 2026-12-17 decision).
3. **Applying a step**: the POST writes that step's answers to a temporary answers file and runs
   `anfs onboard <step> --answers FILE -y` as a toolkit-API job; the page streams its output, then
   re-reads `--check`. A rerun does only what is missing, as on the terminal.
4. **Secrets never go through the ui** (open question 2): a step with a `secret: true` question
   shows "finish this in a terminal" with the exact command and a copy button; the page moves on
   when `--check` says the step is done.
5. **Where it runs** (open question 1): the first run stays in the terminal (the base runs no ui).
   The wizard is for a machine whose ui is up: finishing or redoing onboarding, adding a profile's
   or a package's steps, a second person on the host. `install.sh` ends by printing the wizard's
   link when the ui is up.
6. **Who may use it**: it writes the person's config, so operators only (anfs-3u87v); until that
   lands it is on only on the host itself (a setting, off for remote viewers).
7. After anfs-nvjor merges (the shared field renderer, and no two agents in the item page at
   once).

### Questions for the person

1. The first run stays in the terminal; the ui wizard is for after the ui is up: agreed?
2. Secret answers never go through the ui; those steps hand off to a terminal: agreed?
3. Until anfs-3u87v's sign-in lands, allow the wizard for local use only (behind a setting), or
   wait for sign-in?
4. Promote to ready, to start once anfs-nvjor merges?


## Log

### 2026-12-17

**Decided:** one source, two renderings (the person: "the wizard mirrors the onboarding and gets its text from package.yml and all that. A wizard in the UI is the same experience, text-wise and field-wise, as on the terminal."). The terminal's prompts (`-i`) and the ui's forms render the same declared fields, their labels, help, defaults, choices and validation, from the package's or tool's declaration (`package.yml`, the command's `cli_*` declarations through `__describe`); the ui has no text of its own for a field, and a wording fixed once is fixed in both. This is records/4s0uotm6r0-setup.md's "the dashboard's forms are a command's declarations" made a rule for every form, onboarding's included.

**Decided:** (the person, 2026-12-23)
1. Next: bring every organisation up to the minimum spec (its default space with its document store
   and everything else the spec asks), and run onboarding through the ui.
2. The wizard asks what the organisation is about (and a space what it is for), and stores the
   answer in the document store, not in organization.yml (free-form text does not belong there).
3. Every space, the default space and each child space, has one metadata file of a specific type in
   its document store holding it.
Claude's note: that file is the "context" of anfs-3cypa, which a space's feed reads and the
periodic report keeps current; one file, two uses. Its name and format are to be designed.
