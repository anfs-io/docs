---
type: document
kind: research
created_at: "2026-12-28T12:02:25+08:00"
description: "Every environment variable anfs reads or sets, by class, and one naming rule: ANFS_ for what is set from outside, _HOME only for the paths register"
generated: {by: claude-code, at: "2026-12-28T11:57:45+08:00"}
---

# Research: Environment variables: one naming rule, ANFS_ for every public one and _HOME for the paths register

For [pug (anfs-5q0ek)](anfs-5q0ek-environment-variables-one-naming-rule.md). Names only: no value
was printed or read, and no `.env` or credentials file was opened (a tool's shipped `<tool>.env` is
a declaration file of names and defaults, read as such).

Every row: [the inventory](anfs-5q0ek-environment-variables-one-naming-rule.inventory.csv) (CSV:
`name, owner, where, class, public, documented, proposed, note`).

## How it was counted

A scan of kernel and extensions (`~/.local/share/anfs/sources/anfs/{kernel,extensions}`) and
runtime's Go, test directories, vendored code and `.git` left out:

- **shell** (`*.sh`, the tools' executables, hooks): a name read with an unset default
  (`${NAME:-}`, `${NAME-}`, `${NAME:=}`, `${NAME+}`), exported (`export`, `declare -x`, `env
  NAME=`), or unset for a child (`env -u`);
- **the settings files** (`<tool>.env`): a `#NAME=` or `NAME=` line is a declared setting; a
  `# NAME: why` line under `# --- Internal ---` a declared internal;
- **Go**: `os.Getenv`, `os.LookupEnv`, a settings key (`v["ANFS_..."]`) and a `"NAME="` written
  into a child's environment; **Ruby**: `ENV[...]`, `ENV.fetch`;
- **resources** (containers' compose files, hooks, images' steps): `${ANFS_*}`, `${PCM_*}` and the
  other tools' prefixes.

A shell name read with a default but assigned in the same file under a file's own short prefix
(`RN_`, `FMT_`, `WM_`, and the library prefixes `CLI_`, `GITSRC_`, `RPC_`: 163 such) is a file's or a library's global and not counted; one with a tool's prefix or
`ANFS_` is counted whatever (it looks like a setting). The SDK was read by hand (below). The scan
is a heuristic: a name passed only as `NAME=value cmd` is missed, and "help" means the name is
written as text in a tool's executable, not proof it is in `--help`.

## The count

| Class | Names | Public | What it is |
|---|---|---|---|
| setting | 190 | yes | a value stated at a level (venture Q38): declared `#NAME=` in a `<tool>.env` |
| path | 30 | yes | a directory's override: a base, a register root, a tool's directory (environment only) |
| context | 54 | yes | a per-process value a command, an adapter or the person sets for one run: environment only |
| secret | 6 | kept apart | a credential anfs itself names (sardine's) |
| test | 48 | no | a hook only a test sets (`*_NOW`, `*_OS`, fakes) |
| internal | 327 | no | a tool's or a library's own global, exported at most to its own children |
| external | 209 | left alone | another program's (`XDG_*`, `CLAUDE_*`, `HOMEBREW_*`, `LISTEN_*`, a container's `POSTGRES_*`, `GF_*`) |

**274 public, 375 internal** (test hooks included), 6 secrets, 209 external: 864 names. Of the
public, 68 have no line in any `<tool>.env` (the paths are generic; the rest are undeclared), and
212 change name under the rule proposed. Of the internal, 152 change (core's `ANFS_` internals and
the `_HOME` ones).

By owner (external left out):

| owner | setting | path | context | secret | test | internal | public, no .env line | renamed |
|---|---|---|---|---|---|---|---|---|
| anfs (core) | 26 | 5 | 33 | 3 | 21 | 106 | 22 | 147 |
| pmm | 14 | 4 | 0 | 0 | 7 | 21 | 4 | 22 |
| pcm | 11 | 4 | 15 | 1 | 2 | 12 | 16 | 34 |
| cim | 5 | 4 | 0 | 2 | 0 | 29 | 4 | 9 |
| ppm | 6 | 2 | 0 | 0 | 1 | 28 | 2 | 8 |
| anfs-ui | 11 | 0 | 0 | 0 | 0 | 15 | 0 | 15 |
| anfsd | 21 | 2 | 1 | 0 | 0 | 1 | 3 | 24 |
| agm | 10 | 2 | 3 | 0 | 4 | 4 | 2 | 15 |
| nats | 15 | 1 | 0 | 0 | 0 | 0 | 8 | 9 |
| bosun | 8 | 0 | 0 | 0 | 0 | 7 | 0 | 8 |
| tsm | 5 | 0 | 0 | 0 | 0 | 8 | 1 | 5 |
| dvm | 6 | 0 | 0 | 0 | 2 | 3 | 0 | 6 |
| dsm | 1 | 1 | 2 | 0 | 3 | 2 | 1 | 4 |
| others (23 owners) | 51 | 5 | 0 | 0 | 8 | 24 | 5 | 59 |
| file globals with no tool prefix | 0 | 0 | 0 | 0 | 0 | 67 | 0 | 0 |

## What is there today

The machinery is mostly built; the names are what is uneven.

- **Settings** are declared in the tool's shipped `~/.config/anfs/tools/<tool>/<tool>.env`
  (`#NAME=default`), a machine's values in `<tool>.local.env`, the environment over both
  (`lib/anfs/config.sh`: FROM env, local, shipped, default, layer). `<tool> config list` lists
  them. An internal is a `# NAME: why` line under the file's `# --- Internal ---` heading, kept out
  of `config list`.
- **A tool's directories** are `<TOOL>_{CONFIG,DATA,STATE,CACHE}_HOME`, set by `anfs_tool_paths`
  from the paths register (`<base>/anfs/tools/<tool>`) unless the environment already set them;
  `anfs_conf_env_only` refuses them in a settings file.
- **The register's roots** are already named mechanically: `ANFS_<BASE>_<WORD>_HOME` for the root
  `<base>.<word>` (`anfs_root_env`: `ANFS_DATA_SOURCES_HOME`, `ANFS_CACHE_IMAGES_HOME`,
  `ANFS_CONFIG_TOOLS_HOME`), then `machine.yml`'s `paths:`, then the register. `anfs path list
  --json` carries each root's `env`; the table does not show it.
- **The check** (`lib/anfs/validate.sh`, `config.declared`, about line 280): a name in the
  environment under the tool's prefix that its file does not declare is a warn, except names ending
  `_HOME|_DIR|_LIB|_BIN|_DEBUG|_IN_FNOX|_BASH_REEXEC` and `_anfs_validate_runtime`'s list (line
  302: `ANFS_SCOPE_RUN ANFS_VERBOSE ANFS_QUIET ANFS_JSON ANFS_TABLE* ANFS_RUN* ANFS_RPC ANFS_ACTOR
  ANFS_SPACE ANFS_EVENT_SPOOL ANFS_JOB* ANFS_TEST_* ANFS_LOG_ID ANFS_TIME ANFS_LIST_COMPLETING
  ANFS_DRY_RUN ANFS_MACHINE_DEFAULT ANFS_CONF_LOADED`), which is in effect the context class
  written as an exception list.

## What is uneven

1. **Two prefixes for one toolkit.** Core's are `ANFS_*`; a tool's are its bare name (`PCM_`,
   `AGM_`); but `nats` uses `ANFS_NATS_*`, the ui `ANFS_UI_*`, and anfsd `ANFSD_*`. Bare
   three-letter prefixes collide with other software: IBM Storage Protect's client reads `DSM_DIR`,
   `DSM_CONFIG`, `DSM_LOG`; ActiveState's Perl package manager is `ppm`. A test helper cannot strip
   "every anfs setting" without a list of prefixes (the brief's `env -u PCM_*` line is one).
2. **`_HOME` means three things**: a register directory (`ANFS_DATA_HOME`, `PCM_STATE_HOME`), a
   directory outside the register that the environment may override (`ANFS_ISO_HOME`,
   `TSM_TAILSCALE_HOME`, `VENTOY_HOME`, `OVM_VAULTS_HOME`, `REMOTEFS_MOUNT_HOME`), and an internal
   global assigned unconditionally (`ANFS_RPC_HOME`, `ANFS_SOURCES_HOME`, `PCM_CONTAINERS_HOME`,
   `PCM_ORGS_HOME`, `PMM_IMAGES_HOME`), which exporting silently fails to move.
3. **Internals that read the environment.** `PCM_VOLUMES_HOME` is declared Internal, is read with a
   default, and is the variable the containers' files use 77 times: pcm sets it for a container's run and
   also takes an inherited value as the person's override. The planet case (anfs-384f5):
   `20-tools/pcm.sh` exported it into the shell, tmux kept older `PCM_*`, and pcm's migrate step
   skipped silently.
4. **Context variables declared as internals**: `ANFS_SPACE`, `ANFS_ACTOR`, `DSM_AGENT`,
   `DSM_SESSION`, `AGM_AGENT`, `AGM_HOOK`, `PCM_SERVICE` are under Internal headings, though a
   harness adapter, anfsd or a resource author is meant to set or read them.
5. **One concept, several names.** Who acts: `ANFS_ACTOR` (events, anfsd: `<harness>:<id8>`),
   `DSM_AGENT` and `AGM_AGENT` (both `claude-code`, written by the claude adapter's start hook),
   `DSM_SESSION`. A library directory: `DSM_LIB`, `CXM_LIB`, `TSM_LIB`, `RPI_IMAGER_LIB`,
   `PCM_LIB_DIR`, `PMM_LIB_DIR`, `CIM_LIB_DIR`, `PIM_LIB_DIR`, `DVM_LIB_D`, `ANFS_LIB_DIR`. A test's
   platform: `ANFS_RPC_OS`, `PCM_TOOLKIT_OS`, `BITWARDEN_TEST_OS`. The sources' tree:
   `ANFS_SOURCES_HOME` (internal) beside the root's `ANFS_DATA_SOURCES_HOME`. The tools' binaries:
   `ANFS_BIN_DIR` (paths.sh) and `ANFS_BIN` (the SDK).
6. **Core's form used by others.** `ANFS_<NAME>` is meant to be core's, yet extensions' shell
   packages share `ANFS_SHELL`, the telemetry container has `ANFS_GRAFANA_RUN`, `ANFS_AUTH_PROXY`,
   `ANFS_OPERATORS`, pmm's provision steps read `ANFS_IMAGE_*` and `ANFS_MACHINE_*`, agm's sandbox
   is `ANFS_SANDBOX*`, the claude adapter's session host `ANFS_COORDINATOR` and `ANFS_MESSAGE_HINT`.
   And core's own nouns collide with tools: `ANFS_ISO_*` is iso.sh's, beside the tool `iso` and its
   `ISO_ARCH`.
7. **Settings nobody declares**: the runtime reads `ANFS_NATS_ROLE`, `ANFS_NATS_DOMAIN`,
   `ANFS_NATS_HUB_DOMAIN`, `ANFS_NATS_HOST`, `ANFS_NATS_HUBS`, `ANFS_NATS_SOURCES`,
   `ANFS_NATS_SOURCE_SPACES` from the settings files (`config.ReadSettings`), and `ANFS_KV_TIMEOUT`
   is read in bus.sh: none has a line in `nats.env`. `ANFS_BUS_LAYERS` keeps the retired word
   "layers" (its README says so).
8. **Library parameters in the setting namespace.** `ANFS_ISO_ARCH`, `ANFS_ISO_OFFLINE`,
   `ANFS_MF_*`, `ANFS_RESOLVE_*`, `ANFS_TABLE_*` are arguments a caller sets for a library function
   in the same process; they share `ANFS_` with settings. `CLI_*` (22, cli.sh's) and `GITSRC_*` (22,
   sources.sh's, the library's old name) are the same kind with their own prefixes, never read from
   the environment: they are fine as they are under the rule below.
9. **Value shapes differ.** `wsm exec` sets `ANFS_SPACE` to the space's id; pigeon proposes a path.
   `ANFS_SERVICE_PATH` is a search list (as `PATH`); `CLAUDE_IMPORT_PATH` is one directory.

## The known cases

| Name today | What it is | Proposed | Why |
|---|---|---|---|
| `PCM_VOLUMES_HOME` | pcm sets it for a container's compose file (its volumes' directory); declared Internal; read back from the environment | `ANFS_PCM_VOLUMES_DIR` (context) | a context variable a tool sets for what it runs: set fresh for each child, never read from its own environment; not a register directory, so not `_HOME`. The register's root (`ANFS_DATA_ORGANIZATIONS_HOME`) is what moves volumes |
| `ANFS_ISO_HOME` | the shared ISO cache (`$ANFS_CACHE_HOME/isos`), overridable, declared Internal | `ANFS_CACHE_ISOS_HOME` | a register row (`iso cache isos/...`): an anfs directory the register lacks gets one, and its root's variable is the register's |
| `ANFS_RPC_HOME` | `state/rpc`, assigned in rpc.sh, never moved | `_ANFS_RPC_DIR` (internal) | `_HOME` promises an override that does not exist |
| `ANFS_SOURCES_HOME` | derived from the root `data.sources` | `_ANFS_SOURCES_DIR` (internal) | the override is `ANFS_DATA_SOURCES_HOME`; exporting this one is ignored |
| `PPM_CACHE_HOME`, `PPM_STATE_HOME`, `PSM_STATE_HOME` | a tool's register directories (`anfs_tool_paths`) | `ANFS_PPM_CACHE_HOME`, `ANFS_PPM_STATE_HOME`, `ANFS_PSM_STATE_HOME` | the person's idea: `_HOME` is XDG for one tool; the tool's directory is the root plus `/<tool>` unless this one moves it |
| `TSM_TAILSCALE_HOME` | tailscale's own config directory (`~/.config/tailscale`) | `ANFS_TSM_TAILSCALE_DIR` (setting, declared) | another program's directory, not anfs's: `_DIR`; undeclared today (help only) |
| `GITSRC_*` (22) | sources.sh's globals, mirrors of `ANFS_GITHUB`, `ANFS_GITHUB_SSH`, `ANFS_UPDATE_CACHE_DURATION` | unchanged (internal) | a library's own prefix, never `ANFS_`: internal by the rule; the old word "gitsrc" is a separate clean-up |
| `CLI_*` (22) | cli.sh's API a tool sets before `cli_standard` (`CLI_DESCRIPTION`, `CLI_NOUN`) | unchanged (internal) | shell variables in one process, never environment |
| `RPC_*` (3) | `anfs`'s own globals (`RPC_DECL_LOADED`) | unchanged (internal) | as `CLI_*` |
| `ANFS_SPACE` | the active space; set by `wsm exec` (an id), read by the event log and `agm interaction create` | `ANFS_SPACE` (context) | core's form, the environment form of `--space`; pigeon Q4 a: one variable, the organisation its first segment, no `ANFS_ORGANIZATION` |
| `ANFS_LIB_HOME` | not there yet: weasel's root for `~/.local/lib/anfs` | `ANFS_LIB_HOME` (path) | a new base `lib` in the register: `ANFS_LIB_HOME` the base, `ANFS_LIB_TOOLS_HOME` the root `lib.tools`, `ANFS_<TOOL>_LIB_HOME` one tool's; `ANFS_LIB_ROOT` (paths.sh's `~/.local/lib`) goes |
| `ANFS_LIB` | core's library (`lib/anfs`), chosen before any setting, as `RUBYLIB` | `ANFS_LIB` (setting) | kept: modelled on `RUBYLIB`, 147 files. Option: `ANFS_LIB_DIR`, the suffix rule's form |
| `DSM_AGENT`, `AGM_AGENT`, `DSM_SESSION` | the harness and session, written by the claude adapter; dsm records `generated: {by:}` and refuses verify, agm refuses a skip | `ANFS_ACTOR` (context) | one concept: the developers' glossary's **actor** is `<kind>[:<name>]`; `ANFS_ACTOR=claude-code:<session>` holds both, as anfsd's runs already do |
| `AGM_HOOKS` | agm's setting: `off` turns the hooks off on this machine | `ANFS_AGM_HOOKS` (setting) | a setting, prefix only |
| `ANFS_SECRETS_CMD` | the command that holds this machine's secrets | unchanged | sardine's (anfs-ftkl4): the secrets contract, `TSM_SECRETS_CMD` beside it, is decided there |

## The rule, with its options

### 1. Three public classes, the rest internal

A **setting** (a value stated at a level: the package's default, the person's
`~/.config/anfs/tools/<tool>`, a space's block; declared in `<tool>.env`), a **path** (a directory
the paths register says, moved only from the environment or `machine.yml`), a **context** value (a
per-process value set by a command, an adapter, anfsd or the person, for one run or session: never
in a settings file). What a person, an agent or another tool may set is one of the three;
everything else is internal.

### 2. The grammar

```
ANFS_<NAME>                 core's (a setting, a context value)
ANFS_<TOOL>_<NAME>          a tool's
ANFS_<BASE>_HOME            a base (CONFIG DATA STATE CACHE; LIB with weasel)
ANFS_<BASE>_<ROOT>_HOME     a register root (as anfs_root_env names it today)
ANFS_<TOOL>_<BASE>_HOME     one tool's directory in a base (today <TOOL>_<BASE>_HOME)
```

- **`ANFS_` on every public name; no internal name starts with `ANFS_`.** One prefix to strip in a
  test, to list (`env | grep ^ANFS_`), to check, and no collision with other software.
- **The tool part** (a choice):
  - (a) the tool's settings name, the one `anfs_tool_paths` and `tools/<tool>/<tool>.env` use,
    upper-cased, `-` as `_`, a leading `anfs-` dropped: `ANFS_CIM_`, `ANFS_UI_` (anfs-ui),
    `ANFS_NATS_`, `ANFS_CLAUDE_IMPORT_`, `ANFS_ANFSD_` (anfsd: the stutter is the price of being
    mechanical);
  - (b) the package's name: `cloud-infrastructure-manager`, `1password`, `obsidian`: long, and not
    what a person types. Rec (a).
- **A tool's name is reserved against core's first words**: `ANFS_<X>_...` is the tool `x`'s when
  a tool is named `x`, else core's. Today only iso collides (`ANFS_ISO_*` is iso.sh's): its
  internals leave `ANFS_`, its cache becomes a register root. A tool may not be named after a base
  (`config`, `data`, `state`, `cache`, `lib`).
- **The middle** (a choice):
  - (a) free words, and a last word from a short vocabulary saying the value's type: `_HOME` (a
    register directory), `_DIR` (another directory), `_FILE`, `_URL`, `_CMD` (a command line),
    `_PATH` (a search list, as `PATH`), `_HOST`, `_PORT`, `_TIMEOUT` (seconds), `_MAX`, `_KEEP`;
    existing middles kept (`ANFS_PCM_HEALTH_TIMEOUT`);
  - (b) strict `<NOUN>_<FIELD>`, the noun one of the tool's command nouns (cowbell's `<tool> <noun>
    <verb>`), every middle renamed (`ANFS_PCM_CONTAINER_HEALTH_TIMEOUT`).
  Rec (a): a setting is found by `<tool> config list`, which the listing (below) widens; the suffix
  is what a reader and the check can use. Most names already end in such a word.
- **A global option's environment form is `ANFS_<OPTION>`**: `--json` `ANFS_JSON`, `-q`
  `ANFS_QUIET`, `-v` `ANFS_VERBOSE`, `-d` `ANFS_DEBUG`, `--trace` `ANFS_TRACE`, `--time`
  `ANFS_TIME`, and pigeon's `--space` `ANFS_SPACE`. So "which variable does what this flag does" is
  mechanical. `-n` has none (`ANFS_DRY_RUN` is internal: a dry run never leaks into a child by
  inheritance).

### 3. `_HOME` is the register's

`_HOME` only for a directory the paths register says. A tool's directory is its root plus `/<tool>`
(the person's "the tool appends `/<tool>`": `$ANFS_CACHE_HOME/tools/<tool>`), moved only by
`ANFS_<TOOL>_<BASE>_HOME`. A directory anfs owns that the register lacks gets a row (the ISO cache;
weasel's `lib.tools`). Any other directory is `_DIR`. The person's example `ANFS_WSM_SOURCE_PATH`
resolves to the root `ANFS_DATA_SOURCES_HOME` (the sources are one root, not wsm's).

`anfs path list` shows each row's variable as a column (today `--json` only), and `anfs path show
<activity> --tool <tool>` names the tool's own form.

### 4. Context values

- Core's when more than one tool reads it; one variable per concept: `ANFS_SPACE` (the active
  space), `ANFS_ACTOR` (`<harness>[:<session>]`, replacing `DSM_AGENT`, `AGM_AGENT`, `DSM_SESSION`),
  `ANFS_JOB`, `ANFS_RUN`, `ANFS_EVENT_FILE` (today `ANFS_EVENT`), `ANFS_EVENT_SPOOL_DIR`.
- A tool's when it gives it to what it runs: a compose file, a hook, a provision step, a notify
  command (`ANFS_PCM_VOLUMES_DIR`, `ANFS_PCM_SERVICE`, `ANFS_PCM_POSTGRES_HOST`,
  `ANFS_PMM_IMAGE_USER`, `ANFS_NOTIFY_TITLE`). It is set fresh for each child and never read back
  from the tool's own environment: the PCM_VOLUMES_HOME case cannot recur.
- **The active space and the organisation** (pigeon Q4 to Q6): one variable, `ANFS_SPACE`, the
  environment form of `--space`, holding a space path (`anfs`, `anfs/technical`) or a space id,
  never a bare name; the organisation is its first segment; no `ANFS_ORGANIZATION`. Under this
  rule the three-variable shape (pigeon Q4 b) would put two values that must agree in two
  variables, which the rule's "one concept, one variable" refuses; `wsm exec`'s id is accepted as
  is. `wsm space use` sets it (pigeon Q6), as `wsm cd` changes directory.

### 5. Internal

- (a) **anything of ours not starting `ANFS_`**: a tool's own `<TOOL>_` globals stay as they are
  (`PCM_ITEMS`: once every public name is `ANFS_`, a bare `PCM_` name is internal by
  construction), core's internals move to `_ANFS_` (`ANFS_TABLE_WIDTH` to `_ANFS_TABLE_WIDTH`),
  `CLI_` and `GITSRC_` stay; about 150 renames;
- (b) **every internal `_<OWNER>_<NAME>`**, a tool's included: about 375 renames, uniform. Rec (a).

Either way: an internal is assigned before it is read, never defaulted from the environment, except
a test hook, declared under its file's Internal heading as today; one spelling per test concept
(`<TOOL>_NOW`, `<TOOL>_TEST_OS`); and no `_HOME` (it becomes `_DIR`).

### 6. Secrets, kept apart

A secret's name is the software's that reads it (`ANTHROPIC_API_KEY`, `TS_AUTHKEY`), or
`<CMD>__<VAR>` (the secrets unit's decision 4, fnox's per-command value). anfs's own
(`ANFS_NOTIFY_VAPID_PRIVATE_KEY`, `ANFS_NOTIFY_VAPID_PUBLIC_KEY`, `ANFS_RPC_TOKEN`, the dependency's
`PCM_POSTGRES_PASSWORD`, `CIM_PROXMOX_API_TOKEN`, `CIM_SSH_PRIVATE_KEY`) take the `ANFS_` prefix in
the rename, but how a secret is declared, fetched and given to a child (`ANFS_SECRETS_CMD`,
`TSM_SECRETS_CMD`, `TSM_SECRETS_FILES`) is sardine's (anfs-ftkl4) and not redesigned here.

### 7. Not ours: left alone

`XDG_*`, `CLAUDE_*` (the harness's, `CLAUDE_ENV_FILE` included), `HOMEBREW_*`, `LISTEN_*`
(systemd), `GIT_*`, `SSH_*`, `TMUX`, a container's own (`POSTGRES_*`, `GF_*`, `OPENBAO_*`) and an
image's are left as they are. anfs writes another program's variable only to configure that program
(`HOMEBREW_NO_AUTO_UPDATE` in anfs.env). An extension or a resource never uses core's
`ANFS_<NAME>` form for its own: `ANFS_SHELL` becomes `ANFS_CLI_SHELL` (extensions' `cli` package),
the telemetry container's `ANFS_GRAFANA_RUN` its own `TELEMETRY_GRAFANA_RUN`.

### 8. Runtime (Go) and the SDK

The runtime reads anfsd's settings and the bus's from the same files through
`config.ReadSettings`: the same names, declared in the same `<tool>.env` (the seven
`ANFS_NATS_*` it reads go into `nats.env`), `ANFSD_*` becoming `ANFS_ANFSD_*`. It writes
`ANFS_ACTOR`, `ANFS_RUN`, `ANFS_EVENT`, `ANFS_EVENT_SPOOL` into a run's environment and strips
`ANFS_*` but its own when it supervises (`internal/supervise/env.go`): the prefix rule makes that
strip complete. The SDK reads `ANFS_RPC_URL`, `ANFS_RPC_TOKEN` (what pcm gives a container with
`toolkit:`), `ANFS_RPC_PORT`, `ANFS_BIN` and `ANFS_SDK_LIVE`: `ANFS_BIN` becomes `ANFS_BIN_DIR`
(the suffix rule; paths.sh's internal of that name leaves `ANFS_`), the rest conform. The schema's
generated stubs quote names in their docs: regenerated after the rename.

## The listing: a variable is one layer of a setting

Venture Q38 (decided a): a setting is stated at a level, the person's or a space's block; the
environment is one more layer, the top one, per process (config.sh's FROM env today). Which of
the space's and the person's wins is Q38's page, not decided here.

`anfs config list --all` widens to every public variable: `NAME CLASS VALUE FROM DEFAULT` (`--json`
`tool` and `file` too), CLASS setting, path or context, FROM env, space, local, shipped, default,
machine or register. A path's row comes from the register (`anfs path list`'s), a context value's
from its declaration (set or not). So "which variable does X, and what is it now" has one answer.

## The check

`_anfs_validate_runtime`'s list and the suffix exemptions (`_HOME|_DIR|_LIB|_BIN|_DEBUG|...`) go;
the declarations are the list:

- each `<tool>.env` gains a `# --- Context ---` heading, one `# NAME: who sets it` line each,
  core's in anfs.env (`ANFS_SPACE`, `ANFS_ACTOR`, `ANFS_JOB`, `ANFS_RUN`, the global options'
  forms), as the Internal heading is written; the paths are the register's, derived, never listed;
- `anfs tool validate` (a `variables` row): a fail for an `ANFS_` name the code reads that no file
  declares and the register does not derive; a public name that breaks the grammar (the prefix, the
  tool part, a reserved word, the suffix vocabulary, `_HOME` outside the register); an internal
  read with a default from the environment that is not a declared test hook; an extension or
  resource using core's `ANFS_<NAME>` form;
- `anfs validate` (the machine): a warn for an old name (the rename's map) or an undeclared
  `ANFS_` name in the environment, `fix=` the new name.

## The rename and how it fits

- **One pass, no shims** (nothing is in production). A map (old name, new name) generated from
  this inventory's `proposed` column, once the questions are answered; applied per repository in
  one job (kernel, extensions, runtime, sdk), every package's `.env`, code, tests, READMEs and
  resources (compose files, hooks, image steps) together; the generator's template
  (`lib/anfs/tool/template`) and `anfs_tool_paths`, `anfs_conf_env_only`, config.sh's prefix and
  validate.sh first. The docs store's closed items keep the old names as history; open items and
  units are updated as words are (venture's way).
- **`anfs migrate`** gains a step: rewrite the names in the person's `*.local.env` files and
  `anfs.local.env` (shown with `-n`, reversed by its remove), and report, never edit, the old names
  in the shell's environment, tmux's global environment and the person's own sources (their
  dotfiles' `export` lines): those are the person's to change. The services' unit files are
  rewritten by reinstalling their packages (anfs/core, anfs/nats, anfs/anfsd); the claude
  adapter's `CLAUDE_ENV_FILE` lines are written fresh at each session's start.
- **Other organisations' sources** (cnfs, rws-io, the person's own) are not edited by this job:
  `anfs validate` there lists what to change.
- **pigeon (anfs-0zvi6)**: its variable is this rule's first context value: its Q4 (a) and Q5
  are answered by Q8 here, and its Q6 (`wsm space use`) sets that variable; its resolver reads `ANFS_SPACE` only. Pigeon can land first: `ANFS_SPACE`
  does not change name.
- **weasel (anfs-3bcqh)**: its names come from here (`ANFS_LIB_HOME` the base lib,
  `ANFS_LIB_TOOLS_HOME` its root, `ANFS_<TOOL>_LIB_HOME` one tool's library directory, replacing the
  ten `<TOOL>_LIB*` spellings); both change paths.sh and `anfs_tool_paths`, so one job, weasel's
  move and this rename together.
- **venture Q38**: the listing above is the layers' view; the environment its top layer.

## The SDK and resources, by hand

SDK (`sdk/ruby/lib/anfs/sdk/client.rb`): `ANFS_RPC_URL`, `ANFS_RPC_TOKEN`, `ANFS_RPC_PORT`,
`ANFS_BIN`, `ANFS_SDK_LIVE`, `ANFS_UI_BIND`, `ANFS_UI_REMOTE_ACTIONS`. Resources read `PCM_VOLUMES_HOME`
(77 uses), `PCM_STATE_HOME` (19), `PCM_DEPENDENT` (13), `ANFS_IMAGE_USER` (12), `PCM_PROJECT` (8),
`PCM_PODMAN_SOCKET` (5), `ANFS_IMAGE_FILES` (5), the `PCM_POSTGRES_*` and `PCM_VALKEY_URL` a
dependency gives (4 each), `ANFS_STATE_HOME`, `WSM_STATE_HOME`, `PMM_IMAGES_HOME`, `PMM_DATA_HOME`,
`PCM_DATA_HOME`, `ANFS_UI_*`, `ANFS_TEST_*`: each is in the CSV with its proposed name.
