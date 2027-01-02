---
type: document
kind: review
id: irwp9fu1w4
title: "cnfs: a review against anfs today (2026-12-15)"
created_at: "2026-12-15T10:32:02+08:00"
---

# cnfs: a review against anfs today (2026-12-15)

Asked by the person. `cnfs` is cnfs's tool for the Rails apps and engines built on Partitia:
`cnfs/packages/rails/home/.local/bin/cnfs` (rails 0.1.6, about 1,400 lines), on anfs's libraries
(paths, log, cli, table, config, the `ANFS_WORK` hand-over). Another agent uses it daily and is
not anfs-aware, by design: it only uses cnfs.

## The rule: cnfs is a known caller of anfs's tools

The person, 2026-12-15: the agent using cnfs never changes it; cnfs is maintained from anfs-dev's
side, because anfs's tools are what change under it. **A breaking change to an anfs tool that
cnfs calls (pcm above all: `run`, `exec`, `bind`/`unbind`, its containers' settings) updates cnfs
in the same change, runs `cnfs/packages/rails/tests/cnfs.bats`, and merges together.** cnfs is
its own repo, not governed by chorus: work on a branch, fast-forward only, never push, and stop
if it holds edits nobody here made.

First case: machines/08 renames `pcm provision|deprovision` to `bind|unbind` with no alias;
`cnfs services` calls them (`_svc_pcm`, the help, the messages), so 08 updates cnfs too.

## State

- 60 of 61 tests pass against today's anfs (`ANFS_TEST_LIB=~/.local/lib/anfs`, a temp HOME).
  The failure: test 1 expects `template <list|apply>`, help's group form before cli/03.
- pcm validates both its containers (`ruby-ci`, `gemstash`); gemstash warns that host port 9292
  is also core/ui's.
- `anfs tool check`: `package.yml` has no description; `CNFS_CD_FILE` undeclared; `--help` 90
  wide. cnfs is outside the check's survey (it covers core and stack).

## Help: a polish (the person asked for this section)

`cnfs --help` today is 76 lines and reads badly:

1. **Every multi-line description is cut at its first line**, in the command list and in the
   command's own help: `new` "Create a Rails app in CNFS_APPS_HOME with the templates. The
   recipe", `services -h` "Provision the pcm services the app's engines declare (gemspec
   metadata" and then nothing. The rest of each description is lost. Each `cli_cmd` gets a short
   one-line summary; the detail moves into the command's help (its long form) or a topic.
2. **No summary line** under the tool's name (vsm: "vaults and secrets for fnox, on any backend,
   a plugin per backend"). Say what cnfs is for in one line.
3. **No sections.** Group with `cli_section`: *Apps* (`new`, `list`, `path`, `cd`, `server`,
   `log`), *Services and sign-in* (`services`, `bootstrap`, `smoke`), *Engines and CI*
   (`engine`, `ci`, `template`). The app's life is a sequence, which `cli_section --steps` shows
   in order: `new` → `services` → `server` → `bootstrap` → `smoke`.
4. **The settings block** (about 30 lines) leaves the top help: `cnfs config list` already shows
   every setting, its value and where it is from; the prose moves to a topic.
5. **Help topics** (`cli_topic`, as cim, chorus and ovm have; `cnfs help <topic>`):
   - `getting-started`: a new app from nothing to a signed-in, smoke-tested app (the steps of 3,
     with what each needs and prints);
   - `recipes`: where a recipe is looked for (`CNFS_RECIPES_PATH`, `CNFS_APPS_HOME`, the shipped
     `single`/`multi`), `<name>.yml` and `<name>.sh` beside the app, the engine catalog;
   - `services`: what an engine declares (`partitia.services`), what `cnfs services` does with
     pcm, where secrets go (`CNFS_SECRETS_STORE`: local or fnox), `CNFS_HOST` and the callbacks;
   - `tenants`: subdomains on `*.localhost`, why an IP needs wildcard DNS (not yet);
   - `engines`: the engine contract `engine check` enforces, the dummy app, `path` between them;
   - `settings`: today's settings prose.
6. **Examples** in each command's help (`cnfs new multi shop`, `cnfs server 4000`, `cnfs log
   test`), and **`next:` hints** after each step (`new` → `next: cnfs services shop`; `services`
   → `next: cnfs server`; `server` prints the URL and `next: cnfs bootstrap`).
7. Then `anfs tool check` passes (width, help length, description, settings declared), and the
   help test is updated with it.

## Not urgent

- `cnfs services` provisions from the engines' gemspec metadata. pcm's project files
  (machines/07: a `compose.yml` with `x-pcm` found upward) fit an app well: its services and
  bindings declared in the app, `cnfs services` a thin layer over `pcm up` and `pcm bind`.
- Secrets: `cnfs services` writes an app's `fnox.toml` with `fnox set` itself; vsm now owns fnox's
  providers. Align with secrets/04.
- `list`, `services` and `smoke` against cli/08 and cli/09 (`--json` shapes, detail views).
- Include cnfs (and other sources' tools) in `anfs tool check`'s survey.

## Done (2026-12-15, cnfs `f71ab31`, rails 0.1.8)

- **Tool check**: no fail. `package.yml` has a quoted description; `CNFS_CD_FILE` is declared
  under `# --- Internal ---` in `cnfs.env` (a per-run handshake with the shell function, not a
  setting: `config list` leaves it out); help within 80 columns. Help: bare 12 lines, -h 29,
  --help 53 (was 76).
- **Help**: `CLI_DESCRIPTION` "Rails apps and engines on Partitia: make, serve, sign in, check,
  CI" and `CLI_COMMON`; every command a one-line summary, its detail after a blank line (cli.sh's
  commit-message form: `-h` shows the summary, `--help` the whole); examples on every command.
- **Sections**: the steps need one section to number them, so the order is a `--steps` section
  "An app, from new to signed in" (new, services, server, bootstrap, smoke), then *Apps* (list,
  path, cd, log), *Engines and CI* (engine, ci, template), *Settings and help* (config,
  completion, help: cli_standard's, which would otherwise fall into the last section). *Services
  and sign-in* is the steps section's second half rather than a section of its own.
- **Topics**: getting-started, recipes, services, tenants, engines, settings (the old epilogue's
  settings prose); the epilogue is one line pointing at getting-started and settings.
- **`next:`**: `new` → `cnfs services <name>` (stdout); `services` → `cnfs server` (`cnfs cd
  <app> && cnfs server` when an app was named; stderr, since stdout is the table; none after
  `--down` or a failure); `server` → `cnfs bootstrap` (`--url` with the port when it is not
  CNFS_PORT; only for an app with partitia-iam in its Gemfile.lock, or the engine's for a dummy);
  `bootstrap` → `cnfs smoke` (`--host <tenant>.CNFS_HOST` or `--url`; stderr, since stdout is
  ROOT=/LINK_TOKEN=/LOGIN_URL=). `-q` silences them. No other output or behaviour changed.
- **Tests**: 65 of 65 pass (`ANFS_TEST_LIB` at `~/.local/lib/anfs`, a temp HOME): test 1 on the
  sections; new tests for the top help (summary line, ≤ 80 lines and columns, no settings prose),
  the topics, a command's full `--help` vs `-h`, and the hints.
- **Sync with origin (cnfs `7c35fd9`, rails 0.1.9)**: origin/main had 0022e25 (every list
  declares its `--table` and calls `anfs_table` bare, so the list flags; `engine check` and `ci`
  take patterns; STATUS tones; `--version` from package.yml), 25138fc (ruby-ci `CI=true`, taken
  as is) and its own 0.1.5. Merged, not rebased, in one resolution: this polish's structure with
  0022e25's tables, patterns, tones and list-flag examples folded in; `CLI_HELP_STYLE` dropped
  (today's cli.sh has only sections); smoke's `--login`/`--host` help short, so its `--help`
  fits tool check's 60 lines. cnfs.bats 67 of 67 (the colour test forces colour with
  `CLICOLOR_FORCE=1`); tool check no fail. Not pushed: origin/main..main is the four local
  commits and the merge.
