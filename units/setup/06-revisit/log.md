# Log: setup/06, the onboarding prototype (2026-12-14)

Built on the design in `plan.md` ("The design", "The prototype"), in six steps, each merged
(`--ff-only`) into core and stack main. Not tried at a terminal or on a VM yet: that is the
person's (below).

## Commits

| Step | core | stack |
| --- | --- | --- |
| 1 declared questions | f4da9b2 anfs 0.12.0, ppm 0.6.2 | 3d574a6 git 0.2.0, ssh 0.2.0 |
| 2 the meta query | 9cd4d5c ppm 0.7.0, anfs 0.13.0 | 34545b3 op 0.5.0, vsm 0.6.0 |
| 3 collect, then apply | ad881d5 anfs 0.14.0 | |
| + Bitwarden (vsm/05 decided 5) | | 6676dfb bitwarden 0.1.0 (new), vsm 0.6.1 |
| 4 profiles | 890388f anfs 0.15.0 (stacks onboard-minimal, onboard-full) | |
| 5 gum | 78b2c09 anfs 0.16.0 | |
| 6 `--by manual` | 5adbe26 anfs 0.16.1 | e144a4d vsm 0.6.2 |
| fix | 3790800 anfs 0.16.2 (repo-url checked; left_out's comment) | |

## What was built

1. **Declared questions.** A step's `questions:` in package.yml: `name`, `type`
   (input|confirm|select|multi), `prompt`, `choices` (a list, or `{run: [argv]}` printing
   `value<TAB>description`), `default` (a value, a list, or `{run: [...]}`), `check` (ERE),
   `when: {other: value}`, `kind`, `collect: false`, `secret: true`, `installs: true`. Every
   question is an `anfs onboard` option (`--<name> KIND`), derived; `options:` is gone. Before a
   step that is not done runs, the walk answers what it lacks: given (checked, 64), asked at a
   terminal (`anfs_prompt`), `-y`'s default, else the step asks itself as before. anfs's own steps
   are declared in core/anfs's package.yml (profile, packages, repo). Converted: stack/git
   identity (name, email; defaults from git config), stack/ssh key (select) and access
   (authorize, `collect: false`). `cli_cmd --asks`: under `-i` onboard asks itself, cli.sh does
   not ask every option.
2. **`ppm list --meta <dotted.key>`**: only the packages declaring `meta.<key>`, with its value
   (`VALUE`; `value` in `--json`); `--all` the ones not installed. stack/op declares
   `meta.vsm.backend: 1password`. vsm's `backend` step: its choices are `ppm list --all --meta
   vsm.backend "--columns=package,value"`, `installs: true`: the walk installs the pick (`ppm
   install --by manual`) and then looks for the steps it brings.
3. **`anfs onboard --collect [-o FILE] [--fresh] [step...]`** asks every question of the steps in
   play, acts on nothing (detects only), writes `~/.config/anfs/answers.yml` (mode 600):
   `answers:`, `done:` (steps already done, not asked), `left_out:` (secrets). **`--answers
   FILE`** applies them as options (the line wins); `-y` unattended, `-i` asks what is missing.
4. **Profiles**: stacks `core/onboard-minimal` (stack/git) and `core/onboard-full` (stack/git,
   stack/ssh, stack/vsm). The first question when a source has one (`anfs __profiles`, plus
   `none`). Collect puts the profile's packages' steps in play uninstalled; apply is `anfs install
   -y <profile>`, so the packages are claimed by `stack:core/onboard-full` and `anfs remove` undoes
   it.
5. **gum**: core/anfs `brew: [gum]`; `anfs_prompt`, `-i`, `anfs_ask`/`anfs_choose`/`anfs_confirm`
   use it when it is on PATH and stdin and stderr are a terminal (choose, `--no-limit`, filter past
   10, input `--value`, `--password`, confirm). Otherwise the plain prompts; `-i` with no terminal
   is still 77.
6. `--by manual` on onboard.sh's three installs (now 584, 672, 683, and the new picks install) and
   vsm:565. `anfs tool check`: calls ok, stack-blind ok, claims skip (no record.sh) for anfs and
   vsm.

**stack/bitwarden** (asked mid-way, vsm/05 "Decided" 5): `brew: [bitwarden-cli]`, `depends: [fnox,
vsm]`, `meta.vsm.backend: bitwarden`, step `bitwarden` (after backend): `bitwarden-email`
(input, default git's email, checked), `bitwarden-unattended` (confirm, default no),
`bitwarden-client-id` and `bitwarden-client-secret` (when unattended; the secret `secret: true`),
`bitwarden-folder` (default `{user}-dev`). Applying it is a stub: `Bitwarden integration: vsm/05
(not built yet)`, state `optional`; no plugin, no bw, no keychain.

## Decisions the plan did not make (the conservative choice)

- **Answers are flat**, keyed by question name = option name (`answers: {name: ..., key: ...}`),
  not per step: a question's name is already global (it is a flag). The profile is an answer too
  (`profile:`), not a top-level key.
- **The answers file is CONFIG** (`~/.config/anfs/answers.yml`): the person's declaration, written
  by an explicit command. Replaced only after a yes, or with `-y`.
- **Secrets are never written.** A `secret: true` answer goes nowhere: not the file (its name is in
  `left_out:`), not the run's facts file. Applying asks it again (`-i`) or takes its option. Not
  "provided, to the keychain": nothing is kept, and vsm/05 decides how the step receives it (see
  open questions).
- **vsm's backend question is a multi**: both backends installed is normal (vsm/05 decided 4).
- **`run:` commands** are argument lists, no shell; the first word is anfs itself, a tool in
  `~/.local/bin`, else PATH (so `git config` works); they must only read. A failing one gives no
  choices or default.
- **`{user}` in a default value** is the local user name (`id -un`), for bitwarden-folder's
  `<user>-dev`. On this Mac that is `robertroach-dev`, not `rjayroach-dev`: the person types theirs.
- **Profiles are plain stacks** (no `onboard:` key in stack.yml: stacks refuse unknown keys). A
  profile picks packages, so steps; anfs's own steps (packages, repo) are in every profile.
  Only the stack's own `packages:` (not its `stacks:`). Default `none` = today's walk, so `anfs
  onboard -y` installs nothing new. The profile question and row exist only when a source has an
  `onboard-*` stack (none in tests that have none).
- **`--fresh`** (collect only): look at nothing, ask everything, as on a new machine: lets the
  person try the whole flow on this Mac, where most steps are done.
- **A select takes only listed choices**, unless its `check` matches (repo: a git URL or path, as
  `--repo` always took). Dynamic choices (`run:`) are not checked (they may differ when applying).
- **gum's shown items** are `value  description`, commas turned into `;` (gum's `--selected` is a
  comma list); the value is the first word. `-i` adds `(none)` for an optional and `(other)` for a
  value the candidates lack, since a kind's completion is not exhaustive.
- **anfs_confirm with gum**: counts as a terminal when gum would ask (needed for tests); a real
  terminal is required for gum anyway.
- **The repo step gained `url` and `skip`**; `--repo <url>` still works.
- The stub steps of a package that is not installed are never run: collect asks their questions
  from package.yml only.

## Tests (temp HOME, every XDG var inside; gum, ppm installs, gh, ssh-add stubbed)

- core `packages/anfs/tests/onboard.bats` 35 (15 before): questions, installs:, collect, answers,
  secrets, profiles (with a real `anfs install` of a fixture stack over the ppm stub), gum.
- core `packages/anfs/tests/gum.bats` 6 (new): each prompt type through a gum stub, abort, -i,
  no gum / no terminal.
- core `packages/ppm/tests/list.bats` 13 (`--meta`).
- stack `packages/git/tests/onboard.bats` 19 (13 before): identity's questions, the derived
  flags, vsm's backends from the real `ppm list --meta`, collect with both backends and
  Bitwarden's questions (the secret not written), apply of both.
- stack `packages/bitwarden/tests/bitwarden.bats` 3 (new).
- Also run, green: core registry (75), settings, config, xdg, tool, stacks, system, ppm confirm,
  categories, records; stack vsm init, plugins; op vsm-plugin. cim.bats has one failure that is
  there with the old lib too (test 6: `ip` is required).
- Ad hoc: `--collect` over core and stack worktrees as sources in a temp HOME, all XDG vars there:
  the sample below.

## Sample answers.yml (from that run: onboard-full, both backends, Bitwarden unattended)

```yaml
# anfs onboard answers (anfs onboard --collect, 2026-12-14, Roberts-MBP-2)
# Apply them: anfs onboard --answers ~/.config/anfs/answers.yml (-y: unattended; -i: asked what is missing)
answers:
  profile: core/onboard-full
  name: Ada Lovelace
  email: ada@example.com
  key: local
  repo: url
  repo-url: git@github.com:ada/anfs.git
  backend:
    - stack/bitwarden
    - stack/op
  bitwarden-email: ada@example.com
  bitwarden-unattended: yes
  bitwarden-client-id: user.0f3a9c1e-1234-4abc-9def-0123456789ab
  bitwarden-folder: robertroach-dev
# Secrets answered but not written: given when applying (-i asks, or the option)
left_out:
  - bitwarden-client-secret
```

## For the person: trying --collect on this Mac

`--collect` writes only the answers file; it installs nothing and changes no git config, key or
account. gum comes from core/anfs's declaration:

```sh
anfs src update                      # or: the sources are already at core 3790800, stack e144a4d
ppm install core/anfs                # anfs 0.16.2; installs the declared brew formula gum
gum --version
anfs onboard --collect --fresh -o ~/onboard-try.yml   # --fresh: ask every step, as on a new machine
cat ~/onboard-try.yml
```

Without `--fresh`, steps already done here (identity, key, repo, ...) are said and not asked.
Pick `core/onboard-full`, then `stack/bitwarden` (and `stack/op`) at the backend question to
reach Bitwarden's. `anfs onboard --answers ~/onboard-try.yml` applies them; on this Mac that acts
(installs the profile stack and the backends), so it is for the VM from `clean`.

## Open questions

1. **How a secret reaches the step when applying.** It is asked (or given as `--bitwarden-client-
   secret`, which leaks into shell history and `ps`) but deliberately kept out of the facts file;
   vsm/05 needs a channel: an env var to `ppm __onboard`, or the step asking itself (`onboard_ask`
   with a hidden prompt), or straight into the keychain by the runner.
2. **stack/git's github and publish steps** use proposals (`onboard_propose`), not questions: in
   `onboard-minimal` they come along with identity, and under `-y` with no terminal github stops
   (`gh auth login` needs a browser). Declare them as confirm questions ("Sign in to GitHub?",
   "Publish your repo?"), or a profile that names steps, not only packages?
3. **Steps a profile's dependencies bring** (stack/git depends on ssh): only the listed packages'
   steps are in play at collect; after the stack is installed, ssh's steps join anyway (it is
   installed). Follow `depends:` at collect too?
4. **`--answers` for a profile on this Mac**: applying installs the stack with claims; on a VM that
   is the point, here it is a real install. A `--dry-run` for apply (detects + the plan) may be
   wanted before the VM run.
5. **The answers file's place**: one per machine in CONFIG; for the VM, `-o` to a shared path.
   Should a user repo carry one (a person's preseed for every new machine)?
6. **Bitwarden's step detect** says not done until vsm/05; collect always asks it, apply always
   reports `optional`.
7. setup.md's `setup:` manifest runner (plan 02) and this walk now overlap: the questions are the
   manifest's `-i`. Decide with the VM run whether plans 02-05 are dropped.
