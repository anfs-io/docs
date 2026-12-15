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
