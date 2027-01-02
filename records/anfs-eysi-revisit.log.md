# Log: setup/06, the onboarding prototype (2026-12-14)

Built on the design in `anfs-eysi-revisit.md` ("The design", "The prototype"), in six steps, each merged
(`--ff-only`) into core and stack main. Not tried at a terminal or on a VM yet: that is the
person's (below). Then three follow-ups the person approved (open questions 2-4): "Follow-ups"
at the end; the try-it commands there replace the earlier ones.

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
2. ~~**stack/git's github and publish steps** use proposals, not questions~~ **Answered**
   (follow-ups below): declared `confirm` questions `github` and `publish`; with no terminal the
   browser sign-in is skipped with a `next:` line, so `-y` unattended goes on.
3. ~~**Steps a profile's dependencies bring**~~ **Answered** (follow-ups below): `--collect` (and
   `-n`, and the walk) follow `depends:`; dependencies first, each question once.
4. ~~**`--answers` for a profile on this Mac**~~ **Answered** (follow-ups below): `anfs onboard
   --answers FILE -n`, a dry run with each install's claims; acts on nothing.
5. **The answers file's place**: one per machine in CONFIG; for the VM, `-o` to a shared path.
   Should a user repo carry one (a person's preseed for every new machine)?
6. **Bitwarden's step detect** says not done until vsm/05; collect always asks it, apply always
   reports `optional`.
7. setup.md's `setup:` manifest runner (plan 02) and this walk now overlap: the questions are the
   manifest's `-i`. Decide with the VM run whether plans 02-05 are dropped.

## Follow-ups: open questions 2-4 (2026-12-14)

Approved by the person. One job (`~/work/onboard-followups`), merged `--ff-only`:

| | core | stack |
| --- | --- | --- |
| commit | 8c2153b anfs 0.17.0, ppm 0.7.2 | c18bf87 git 0.3.0 |

1. **github and publish are declared `confirm` questions** (stack/git package.yml): `--github
   yes|no` ("Sign in to GitHub (in a browser) and put your ssh key on your account", default yes)
   and `--publish yes|no` (default yes), so `--collect` asks them up front and they go in the
   answers file. `no` skips the step (row `skip`). The answer replaces the step's own proposals
   (sign in, add the key; keep the config, create the repo); with no answer the step still
   proposes. **No terminal and not signed in** (no `gh auth`, no `GH_TOKEN`): github is skipped,
   not the walk's end (it was `anfs_die`): the row is `skip` ("needs a browser, and there is no
   terminal") and, after the table, `next: gh auth login --web --git-protocol ssh --scopes
   admin:public_key (or set GH_TOKEN), then anfs onboard github`. That is a new helper,
   `onboard_next` (lib/ppm/onboard.sh, ppm 0.7.2): a step's `_next` fact, collected by the runner
   and said once the walk is over; git falls back to the fact when an older ppm lacks the helper.
2. **The steps in play follow `depends:`** (`_ob_step_files`): the packages a profile or an
   `installs:` pick brings, plus everything they depend on (resolved by `anfs_resolve`, as ppm
   resolves an install; a bare name every layer). Only files that declare steps; ordered
   **dependencies first**, then `after:`/`before:` as before. Picking stack/git puts stack/ssh's
   `key` in play and asks it before git's identity. A step, and a question, is asked once (by
   name). This holds for the walk too: on a machine with both installed the order is now `key
   access identity github repo publish` (was `identity key ...`); git's test says so.
3. **`anfs onboard --answers FILE -n`** (`--dry-run`): the walk's order, each step said under its
   package (`stack/git (not installed: installed first, then its steps run)`): its detect when its
   package is installed (a done step: "nothing to do"; a skipped one: why), its answers (a secret
   "given", never shown; a `left_out:` one "asked at apply (left out of the answers file)"; one
   nothing answers "asked at apply (default: X)", or with `-y` the default), what anfs's own steps
   would do (the profile's `anfs install -y`, the packages' and the picks' `ppm install --by
   manual`, the repo's init or clone), and **every install with the claims it would make**:
   `stack:<profile>`, `manual`, `dep:<layer>`, with "installed already" or "installed by then"
   (by an earlier step) when the claim is only added. No step runs, nothing is installed or
   asked, ppm is called only for `__onboard` detects and `list` (no `ppm install -n` either: its
   own preview). A given answer a question does not take is 64, as applying; `-n` with
   `--collect` or `--check` is 64.

### Decisions

- **Dependency order applies to the walk too**, not only to `--collect`: one order for collect,
  `-n` and apply, so `-n` says what apply does. Only installed packages, and the closure of the
  profile's and picks' packages, are in play: an installed package's missing dependency is not.
- **When a resolve fails** (an unknown name, a cycle: `anfs_resolve` is fatal) the order found is
  kept and `-n` says the install "would fail" (`not found in your sources`). A source list's
  order matters: on this Mac stack is above core in system.list, so stack/vsm's bare `anfs`
  dependency resolves; with core first it would not (ppm would fail the same way).
- **`-n` prints to stdout** (it is the command's output), no table; ends with a summary and
  `next: anfs onboard --answers FILE [-y]`.
- **github's no-terminal skip is the apply only**: `--check` with no terminal still says `todo`
  for a machine not signed in (a fact set by the apply marks it `skip` for that run's table).
- **onboard `--help` trimmed** (description, the collect/apply options' help) to stay within 60
  lines with `--github`, `--publish` and `-n` added (`anfs tool check anfs`: command-help ok).
  The option list grows with every question a source declares; that limit will bite again.

### Tests (temp HOME with every XDG variable inside it; gum, gh, ssh-add and ppm stubbed)

- core `packages/anfs/tests/onboard.bats` 39 (35 before): depends at collect (a profile package's
  dependency asked first, once; one no profile names too), `-n` with a profile, a pick, a
  `left_out:` secret and `-y`; `-n` on a done step and a refused answer (64); `-n` with
  `--collect`/`--check` (64).
- core `packages/anfs/tests/gum.bats` 6: test 6 ("no gum on PATH") failed once gum was installed
  on this Mac (Homebrew, 17:21 today): the test inherited PATH. It now takes the directory of an
  installed gum off PATH (bash and yq linked in). Not a change to cli.sh.
- stack `packages/git/tests/onboard.bats` 23 (19 before): the questions in `--help`; `--github no
  --publish no`; `-y` with no terminal and gh signed out (skip, `next:`, the walk goes on, repo
  and publish ok); `--collect -y --install stack/git` (key asked, first: `install key github repo
  publish`); `--answers -n` (claims `stack/ssh by: dep:stack/git`, `stack/git by: manual`; no
  ppm install, no gh call, no repo, no git config). One expectation changed: the order (above).
- stack `packages/ssh/tests/ssh-key.bats` 8: unchanged, green.
- `anfs tool check anfs`: all ok but `errors` (sources.sh's `Error:` lines, already in BACKLOG
  under "anfs tool check over today's tools", E1; fails on main too) and claims skip.

### Sample: `anfs onboard --answers ~/onboard-try.yml -n`

A temp HOME (every XDG variable inside it), core and stack (this job's) as sources, stack above
core as on this Mac; core/anfs and core/ppm installed, nothing else; ppm, gh, gum and ssh-add
stubbed (none was called). The answers: onboard-full, both backends, Bitwarden unattended, the
client secret in `left_out:`.

```text
anfs onboard -n: what applying ~/onboard-try.yml would do. Nothing is done: no step runs, nothing is installed or asked (a preview of one install: ppm install -n <package>).

anfs's own steps
== profile: which packages, and so which steps, are in play
   now: core/onboard-full, not installed
   profile: core/onboard-full
   would install the stack core/onboard-full (anfs install -y core/onboard-full), claiming:
     stack/ssh  by: stack:core/onboard-full, dep:stack/git
     stack/git  by: stack:core/onboard-full
     core/ppm  by: dep:core/anfs (installed already: the claim is added)
     core/anfs  by: dep:stack/vsm (installed already: the claim is added)
     stack/fnox  by: dep:stack/vsm
     stack/vsm  by: stack:core/onboard-full
== packages: what your sources offer to install
   now: on offer: stack/bitwarden stack/git stack/ssh stack/vsm (--install)
   install: asked at apply
   would install nothing (none picked)

stack/ssh (not installed: installed first, then its steps run)
== key: An ssh key to be you with
   key: local
   would run the step (ppm __onboard stack/ssh onboard_key)
== access: Your agent's keys for logging in to this host
   authorize: the step asks for it itself, when it needs it
   would run the step (ppm __onboard stack/ssh onboard_access)

stack/git (not installed: installed first, then its steps run)
== identity: Your git name and email
   name: Ada Lovelace
   email: ada@example.com
   would run the step (ppm __onboard stack/git onboard_identity)
== github: Sign in to GitHub; your ssh key on your account
   github: yes
   would run the step (ppm __onboard stack/git onboard_github)

anfs's own steps
== repo: Your own repo, the 'user' source
   now: no repo of your own
   repo: url
   repo-url: git@github.com:ada/anfs.git
   would clone git@github.com:ada/anfs.git, list it first under the alias its own user.list gives it, and stow its anfs package: ppm install --by manual -f <alias>/anfs

stack/git (not installed: installed first, then its steps run)
== publish: Your git config in your repo; your repo on GitHub
   publish: yes
   would run the step (ppm __onboard stack/git onboard_publish)

stack/vsm (not installed: installed first, then its steps run)
== backend: Where your secrets are kept, a backend's package
   backend: stack/bitwarden, stack/1password
   would install: ppm install --by manual stack/bitwarden stack/1password, claiming:
     stack/fnox  by: dep:stack/vsm, dep:stack/bitwarden, dep:stack/1password (installed by then: the claim is added)
     core/ppm  by: dep:core/anfs (installed already: the claim is added)
     core/anfs  by: dep:stack/vsm (installed already: the claim is added)
     stack/vsm  by: dep:stack/bitwarden, dep:stack/1password (installed by then: the claim is added)
     stack/bitwarden  by: manual
     stack/ssh  by: dep:stack/1password (installed by then: the claim is added)
     stack/1password  by: manual
   would run the step (ppm __onboard stack/vsm onboard_backend)

stack/bitwarden (not installed: installed first, then its steps run)
== bitwarden: Your Bitwarden login, and the shared folder vsm keeps its vault in
   bitwarden-email: ada@example.com
   bitwarden-unattended: yes
   bitwarden-client-id: user.0f3a9c1e-1234-4abc-9def-0123456789ab
   bitwarden-client-secret: asked at apply (left out of the answers file)
   bitwarden-folder: ada-dev
   would run the step (ppm __onboard stack/bitwarden onboard_bitwarden)

dry run: 10 steps, 0 done already; nothing done in 1s
next: anfs onboard --answers ~/onboard-try.yml
```

### For the person: trying it on this Mac

Nothing to install: `~/.local/lib/anfs` and `~/.local/lib/ppm` are links into the sources, which
are at core 8c2153b and stack c18bf87 now. `--collect` writes only the answers file; `-n` changes
nothing at all.

```sh
anfs onboard --collect --fresh -o ~/onboard-try.yml   # pick core/onboard-full: now asks github and
                                                      # publish, and ssh's key comes with git
cat ~/onboard-try.yml
anfs onboard --answers ~/onboard-try.yml -n           # what applying would do, and the claims
anfs onboard --answers ~/onboard-try.yml -n -y        # the same, -y's defaults for what is missing
```

Without `--fresh` (collect) the steps done here are said and not asked, and `-n` says them
"done: ...; nothing to do". Applying (`--answers ... -y`) is still for the VM from `clean`: on a
VM with no terminal, github is skipped with its `next:` line and the walk goes on.


## The UX pass: onboarding for a newcomer (2026-12-14)

The person, after `--collect` on this Mac: "it needs to be more helpful to the user mostly in the
text labeling department - I couldn't even understand some of what it was doing ... it lists
`stack/bitwarden` which a non tech user would have no idea what that means ... by default it can
assume `onboard-full` unless an option from a power user is specified ... 'Packages on offer to
install' and mentions vsm's vault - no new user is going to understand this. Also, why is this even
asked b/c later it asks the user for their password manager anyway". The goal: a newcomer who has
never heard of anfs, ppm, vsm or fnox can answer every question and knows why it is asked; power
users keep everything through flags. One job (`~/work/onboard-newcomer`), merged `--ff-only`:

| | core | stack |
| --- | --- | --- |
| commit | c45f1d8 anfs 0.20.0, ppm 0.9.0 (stacks onboard-full, onboard-minimal 0.2.0) | 2579f54 git 0.4.0, ssh 0.3.0, vsm 0.7.0, bitwarden 0.2.0, 1password 0.7.1 |

Versions: main had moved while this was built (core 8788735 anfs 0.18.0; stack f861794 1password
0.7.0), and open branches claim anfs 0.19.0 (detail-views) and ppm 0.8.0 (ppm-software,
detail-views), so this takes anfs 0.20.0, ppm 0.9.0 and 1password 0.7.1; those branches bump past
them when they rebase. ppm-software (ppm 0.8.0, `ppm list`'s `latest` column) landed on main
before the merge: rebased onto it, `title` sits after `value` in `ppm list`'s columns, and
`ppm upgrade -n` (which prints list rows) declares `PPM_LIST_TITLE` too; ppm's 195 tests green.

### What it was, and what changed

1. **"Packages on offer to install" was anfs's own `packages` step** (core/anfs's package.yml, its
   `install` question): a multi over `anfs __offers`, every package of the sources with an
   `onboard.offer` that is not installed, shown as `source/name  <offer>`. vsm's offer was "Your
   vaults and secrets for fnox (vsm), on 1Password or another backend": that is the vault line.
   It overlapped the password managers because stack/bitwarden and stack/vsm are packages with
   offers, and onboard-full's own packages (git, ssh, vsm) were offered again too. **Now a power
   question** (`power: true`): never asked unless `--install` names packages or `--install ask`;
   `--collect` does not show the step at all otherwise. The password managers are asked once, by
   vsm's `backend` question.
2. **The profile is not asked**: `core/onboard-full` (the highest-priority source's onboard-full;
   `none` when no source has one) unless `--profile` names another. **`--profile ask`** shows the
   choice, by the stacks' descriptions (at a terminal, without `-y`; not tied to `-i`, which only
   asks what is missing). The intro says the profile in one line, its description written for a
   newcomer ("The full setup: about you, your keys and GitHub, your settings and your
   passwords."); `-v` adds the id. Default for every mode, not only `--collect`: `anfs onboard -y`
   on a machine whose sources have onboard-full now installs that profile (`--profile none`: the
   old walk of what is installed).
3. **Plain names**: package.yml's **`title:`** (ppm owns it; `title: 1Password`, `Bitwarden`,
   `Git and GitHub`, `SSH keys`, `Secrets for your tools`). Core had nothing equivalent
   (`description:` is the technical one-liner, `Name:` in `ppm show` is `source/name`). `ppm list`
   has a `title` column (`--json`, `--columns`), `ppm show` a `Title:` line. vsm's backend
   choices are `ppm list --all --meta vsm.backend --columns=package,title`: shown "1Password",
   "Bitwarden", stored `stack/1password`, `stack/bitwarden`.
4. **Every question declares human text**: `prompt` is the label (the existing field, kept rather
   than adding `label:` beside it: one name for one thing), **`help:`** (one line, why; shown
   under the question), **`flag:`** (the option's `--help` text for a power user, default the
   prompt: the technical wording moved there), choices as **`{value, label, help}`** (a command's
   lines `value<TAB>label<TAB>help`), **`none:`** (a multi's "Neither": value `none`, installs
   nothing; with other picks it is dropped), and a default **`{answer: email}`** (Bitwarden's email
   is the one given for git). Every declared question in core and stack was rewritten from the
   newcomer's side; the script below is the result.
5. **Shape**: an intro (what happens, the profile, the parts, that nothing changes yet, Enter and
   Ctrl-C); the steps grouped by a step's **`topic:`** ("About you", "Your keys and GitHub", "Your
   settings", "Passwords") with progress per part ("Your settings (3 of 4)"); a step already done
   is "Already set up: <summary> (<detail>)"; the end says the answers back by label, where they
   were saved, that nothing changed, and the command that applies them.
6. **Rules**: core's `skills/anfs-tool` gained "Onboarding text" (MUSTs: newcomer text, no tool
   names or ids, every question says why; choices by human names; power options are flags, not
   questions). `anfs tool check` has an **`onboard`** row: fail for a declared question with no
   `prompt` or `help`, or a listed choice whose label is a `source/name` id (a command's choices
   cannot be checked statically).

### Decisions

- **Four parts, not three**: the person's examples were "About you", "Your keys and GitHub",
  "Passwords"; your repo and git's publish are neither, so "Your settings" between keys and
  passwords. The settings repo is called "your settings repository" (a git repo is "a folder that
  keeps their history"); `new` is "On this computer and on GitHub".
- **Progress is by part** ("2 of 4"), not by question: the number of questions changes as answers
  come (`when:`, a pick's steps), so a question count would jump. The parts are counted before the
  first question (steps done already count; steps whose questions the line already answered do
  not) and again when a pick brings a part of its own.
- **Part order**: a package's steps set the order (walk order, so dependencies and `after:`), anfs's
  own (your repo) last, so a profile without git does not lead with the repo. **ssh's key is now
  `after: [identity]`**: "About you" comes first, and the walk applies identity before the key too
  (stack/git's test order changed: `identity key access github repo publish`).
- **`n/a` is not done** for `--collect`: git's publish said "n/a" (no repo yet) and so was skipped
  as done on a fresh machine; now it is asked. A fix the newcomer text made visible ("Already set
  up: ... (no repo of your own yet)").
- **A pick is one of those shown**: at a prompt, a command's choices (not checked when given as an
  option, since they may differ when applying) now refuse a value none of them has (a typo, "4" of
  3), unless the question's check takes it. Refusals say "pick from the list (its number)" or
  "that does not look right"; the regex only with `-v`.
- **`-y` shows no part headings** (nothing is asked): the intro and the answers said back only.
- **Secrets in the summary**: "(hidden, and not saved: you are asked for it again when you set
  things up)". A question with no answer under `-y`: "(no answer yet: you are asked when you set
  things up)".
- **gum**: a named choice is shown `Label — help` and mapped back to its value by the line (not
  the first word), the question's help is the header's second line. Choice labels and helps avoid
  commas: gum's `--selected` is a comma list (they are still turned into `;`).
- **Plain prompts with a help**: the question on its line, the help indented under it (wrapped at
  76), then `Answer:`, `Choice [n]:`, `Yes or no [Y/n]:`, `Pick any, by number, with spaces
  between (Enter: ...)`; without a help the one-line prompts are as before (every other tool's
  `anfs_prompt`, `anfs_ask`, `-i`).
- **`--answers -n`** keeps ids and step names (power detail); a power question is said as its
  default, or "none (not asked: --install names some)".
- **Not changed**: the apply walk's output (`== step: summary` lines and the STEP/PACKAGE table) is
  still the technical one; its questions get the new prompts and helps. The newcomer runs
  `--collect` first; the apply's report is the next UX pass (BACKLOG).

### The script (the default profile, a fresh machine: `anfs onboard --collect --fresh`)

As a newcomer reads it at a terminal without gum (with gum: the same text, the question and help as
the picker's header, a choice `Label — help`). The answers here are an example: Ada, Enter for the
suggestions, Bitwarden. `(robertroach-dev)` is this Mac's user name.

```text
Let's set up this computer for you.
The full setup: about you, your keys and GitHub, your settings and your passwords.

There are a few questions, in 4 parts: About you, Your keys and GitHub, Your settings, Passwords.
Nothing on this computer changes now: your answers are saved to a file,
and you choose when to use them.
Press Enter to take the suggested answer; Ctrl-C stops at any time.

About you (1 of 4)

What is your full name?
  It goes on every change you save with git, so others can see who made it.
  Answer: Ada Lovelace

What email address should go on your work?
  It is saved with your changes too. If you use GitHub, give the email of
  your account there.
  Answer: ada@example.com

Your keys and GitHub (2 of 4)

Which SSH key should this computer use?
  An SSH key lets GitHub and other computers know it is you, with no password
  to type. Not sure? Make a new one.
  1) Make a new one — recommended
  2) The one already on this computer — if you made one before
  3) The one my password manager holds — like 1Password's SSH agent
  4) None for now
  Choice [1]:

Connect this computer to your GitHub account?
  Your browser opens to sign in, then this computer's key is added to your
  account. Say no if you do not use GitHub.
  Yes or no [Y/n]:

Your settings (3 of 4)

Where should your settings be kept?
  In a repository: a folder that keeps their history, so your next computer
  can be set up the same way.
  1) On this computer for now — you can put it online later
  2) On this computer and on GitHub — a private repository in your account
  3) I have one already — you give its address next
  4) Not now
  Choice [1]:

  (only after "I have one already":)
  What is your settings repository's address?
    On GitHub: its green Code button, then SSH (like
    git@github.com:you/settings.git).
    Answer:

Keep your git settings with your other settings?
  Your name and email for git are saved in your settings repository too. If
  you chose GitHub for it, it is created there now.
  Yes or no [Y/n]:

Passwords (4 of 4)

Which password managers do you use?
  Your tools can then get the passwords and keys they need from them, so you
  never paste them in.
  1) 1Password
  2) Bitwarden
  3) Neither (or not now)
  Pick any, by number, with spaces between (Enter: none): 2

  (only after Bitwarden:)
What email do you sign in to Bitwarden with?
  Your Bitwarden password is never asked for here.
  Answer [ada@example.com]:

Should tasks that run on their own be able to get your passwords from Bitwarden?
  Say yes if scripts or AI helpers on this computer need passwords while you
  are away. It takes a Bitwarden API key, kept in this computer's keychain.
  Not sure? Say no.
  Yes or no [y/N]:

  (only after yes:)
  What is your Bitwarden API key's client_id?
    On the Bitwarden website: Settings, Security, Keys, View API key. It starts
    with user.
    Answer:
  What is your Bitwarden API key's client_secret?
    On the same page. It is hidden as you type, and never saved in the answers
    file.
    Answer (hidden):

Which Bitwarden shared folder should keep your tools' passwords?
  The passwords and keys your tools use are kept there, apart from your own.
  Not sure? Take the suggestion.
  Answer [robertroach-dev]:

Your answers
  What is your full name? Ada Lovelace
  What email address should go on your work? ada@example.com
  Which SSH key should this computer use? Make a new one
  Connect this computer to your GitHub account? Yes
  Where should your settings be kept? On this computer for now
  Keep your git settings with your other settings? Yes
  Which password managers do you use? Bitwarden
  What email do you sign in to Bitwarden with? ada@example.com
  Should tasks that run on their own be able to get your passwords from Bitwarden? No
  Which Bitwarden shared folder should keep your tools' passwords? robertroach-dev

Saved 11 answers to ~/onboard-try.yml (only you can read it).
Nothing on this computer was changed.
When you are ready to set things up with these answers:
next: anfs onboard --answers ~/onboard-try.yml
```

Without `--fresh`, a step done here is said under its part instead of asked: "Already set up: Your
name and email for git (Ada Lovelace <ada@example.com>)", and listed at the end ("Already set up,
so not asked: ..."). The answers file is unchanged in shape: `profile: core/onboard-full`, ids for
choices (`key: local`, `repo: local`, `backend: [stack/bitwarden]`; Neither is `[none]`).

Power users, by flag: `--profile onboard-minimal|none|ask`, `--install <pkg>|all|ask`, every
question's `--<name>` (`anfs onboard --help` lists them with their technical `flag:` text), `-v`
(ids, step names, the profile's id), `--answers FILE -n` (what applying does, with ids and claims).

### Tests (temp HOME, every XDG variable inside it; gum, gh, ssh-add and ppm stubbed)

- core `packages/anfs/tests/onboard.bats` 42 (39 before): expectations moved to the new text, the
  profile and the extra packages through `--profile ask` / `--install ask`; new: onboard-full by
  default and never asked, the intro (and `-v`'s id); parts with progress, helps, labels shown and
  values written, Neither, a refused pick; the power `--install`.
- core `packages/anfs/tests/gum.bats` 7 (6): a named choice through gum and the plain prompt, the
  question's help.
- core `packages/ppm/tests/list.bats` 16: `title` in `--json` and `--columns`; all of ppm's tests
  green (180).
- stack `packages/git/tests/onboard.bats` 24 (23): order (identity first), the key's choices, the
  backends by title; new: a newcomer's `--collect` names no tool and no id in anything said or
  asked (all but the `next:` line), and Neither skips the backend step when applying.
- stack `packages/bitwarden/tests/bitwarden.bats` 4 (3): a title, every question a prompt and a
  help with no tool names, the email's `{answer: email}` default.
- Also green: core `tool.bats`, `stacks.bats`; stack vsm `item.bats`, `secret.bats`.
- `anfs tool check anfs` (this job's libraries): all ok, `onboard` ok (4 questions), but `errors`
  (BACKLOG E1, as before) and claims skip; ppm all ok; the onboard row ok on stack git, ssh, vsm,
  bitwarden.

### For the person: trying it on this Mac

`~/.local/lib/anfs` and `~/.local/lib/ppm` are links into the sources (core c45f1d8, stack
2579f54 once merged); nothing to install. `--collect` writes only the answers file.

```sh
anfs onboard --collect --fresh -o ~/onboard-try.yml     # the newcomer's walk, onboard-full
anfs onboard --collect --fresh --profile ask -o ~/onboard-try.yml   # pick the setup
anfs onboard --collect --fresh -v -o ~/onboard-try.yml  # the same, with ids and step names
cat ~/onboard-try.yml
anfs onboard --answers ~/onboard-try.yml -n             # what applying would do (power detail)
```
