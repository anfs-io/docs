# Log: setup/06, the onboarding prototype (2026-12-14)

Built on the design in `plan.md` ("The design", "The prototype"), in six steps, each merged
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

