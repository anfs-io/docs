---
plan: vsm/01-core
job: vsm
created_at: "2026-12-12T16:55:51+08:00"
summary: stack/vsm 0.1.0, vsm's core with the user scope (init, account, vault, stamp, status, the plugin contract, fnox's providers), tested against a fake plugin; stack/fnox 0.2.0 imports $XDG_STATE_HOME/fnox/imports.d/*.toml
---

# Log: records/anfs-yp0x-core.md

Worked in `~/work/vsm/stack` and `~/work/vsm/docs`, branch `vsm`. Nothing installed, pushed or
merged; no `ppm install`/`remove`. Every test ran with a temp `HOME` and every `XDG_*` inside it,
`</dev/null`, and a PATH without `~/.local/bin`, mise's shims or Homebrew's `bin` (the real `op`
is there): stubs for `anfs`, `ppm` and `op` (one that fails and logs: the real one must never
run). The live checkouts and the real `~/.config`, `~/.local`, `~/.cache` were only read
(`~/.local/lib/anfs`, the installed core libraries the tests link; `anfs src list --json`, once,
to see its keys).

`op --version` was run once, by mistake, while checking tool versions (it printed `2.39.0`; it
asks for nothing and touches no account). Every other `op` call was `op <cmd> --help`.

## What was built

**stack/vsm 0.1.0** (new, `categories: [pde]`, `depends: [anfs, fnox]`, `links: [.local/lib/vsm/]`):

- `home/.local/bin/vsm`: an anfs tool like ventoy (`cli_cmd`, `anfs_table`, `--json`, `-d`,
  `--version`, the log, the `config` group, exit codes 1/2/64/69/73/77).
- `home/.local/lib/vsm/`: `plugin.sh` (finding, registering, checking and calling plugins;
  `vsm_tsv`), `files.sh` (the two files: read, checked with lines, written with `yq -i`),
  `source.sh` (the source vsm writes to), `backend.sh` (what the backends say, the statuses,
  fnox's providers).
- `home/.config/vsm/vsm.env`: `VSM_ACCOUNT`, `VSM_SOURCE`.
- `home/.config/sh/20-tools/vsm.sh`: `anfs_complete vsm`.
- `README.md`: the files' keys, the commands, the plugin contract as built.
- `tests/`: `helper.bash`, `fake/` (the `fake` plugin and its descriptor), and `cli`, `plugins`,
  `files`, `init`, `vault`, `status`, `providers` (48 tests).

**stack/fnox 0.2.0**: `_fnox_state_config` imports every `$XDG_STATE_HOME/fnox/imports.d/*.toml`
after the package files, a dangling link skipped as before. AGENTS.md (a "generated" layer, the
drop-in directory) and README ("Providers from vsm"). `wrap.bats`: a test of the drop-in, and its
`script` helper now sets a temp `HOME` and all four `XDG_*` (it set only CONFIG and STATE).

**stack**: AGENTS.md names vsm among the tools, the `vsm.d` extension and the keys of
`vsm account list`, `vsm vault list`, `vsm status`; `docs/pde.md` has a Vsm section.

Commit: stack `318e940`.

## The contract as built

It wins over the unit's sketch; the README (`packages/vsm/README.md`) has it in full.

**Plugins.** `home/.local/lib/vsm.d/<package>/<type>.sh`, linked as one directory. vsm sources
every `vsm.d/*/*.sh` (by package, then file: `anfs_lib_ext vsm`), only when a command needs the
backends (not for help, completion or `config`). A plugin calls `vsm_plugin <type>` (type:
`^[a-z0-9][a-z0-9._-]*$`) and defines `vsm_<t>_<op>`, `<t>` the type with every non-alphanumeric
character turned into `_`. Every error is collected, each naming its file, then vsm stops (1):
a type registered twice (naming both files), two types mapping to the same functions, an
operation not defined, `vault_stamp` declared without `vsm_<t>_vault_stamp`.

| Function | Prints / does | Required |
| --- | --- | --- |
| `capabilities` | one per line: `vault_stamp` (and `remote_identity`, later) | yes |
| `accounts` | TSV `id url email remote` (`true`/`false`/`unknown`) | yes |
| `account_info <id>` | TSV `remote plan` | yes |
| `vault_list <id>` | TSV `name description` | yes |
| `vault_create <id> <name> <stamp>` | makes it, stamped; an existing name: 73 | yes |
| `vault_stamp <id> <name> <stamp>` | sets the stamp | with `vault_stamp` |
| `private_vaults <id>` | one per line | yes |
| `ref_vault <reference>` | the vault; non-zero for a reference not of this type | yes |
| `provider <id>` | the fnox provider block's lines | yes |
| `vault_keys` | the type's own keys in `vaults.yml` | no (added) |

Plugins run in vsm's process; a TSV field is separated by one tab, read with vsm's `vsm_tsv`
(bash's `read` folds two tabs into one, losing an empty field: this bit the fake plugin first).

**Files.** `accounts.yml`: `name` (required, unique, `[a-z0-9][a-z0-9_-]*`), `type`, `id`
(required), `url`, `remote` (bool, default false), `default` (bool, at most one). `vaults.yml`:
`name` (unique per account), `account` (optional: the only account, else the default), `kind`
(`user`|`space`), `purpose` (`dev`|`ops`), and the type's `vault_keys`. A missing file is an
empty list. Errors name `~/.config/vsm/<file>:<line>` (yq's `line`, corrected: yq leaves out the
comment lines before the first node, so vsm adds them back).

**Stamp**: `anfs: <kind>, <purpose>` (decision 8); a vault is `unstamped` when its type has
`vault_stamp` and the backend's description is not exactly that.

**Commands and keys.**

| Command | Keys / behaviour |
| --- | --- |
| `vsm init [--source S] [--add A,B] [--default A] [-n] [-y]` | as the plan; `--add` takes short names, or `NAME=<id\|url\|email>` for an account with no suggested name (`my.1password.com`); writes the providers every time |
| `vsm account list` | `account`, `status` (`signed in`, `not signed in`, `no plugin`, `unreachable`), `type`, `url`, `remote`, `default`, `id` (`--json` only) |
| `vsm vault list` | `vault`, `status` (`ok`, `missing`, `unstamped`, `unknown account`, `no plugin`, `unreachable`), `account`, `type`, `kind`, `purpose`, `description` (`--json` only) |
| `vsm vault create <name> [--account A]` | a declared, missing vault, made stamped; there already 73; undeclared 1 |
| `vsm vault add <name> --purpose P [--kind user] [--account A] [-f]` | the entry, then made (or stamped when it is there); the remote rule, `-f`; declared already 73 |
| `vsm stamp <vault>\|--all` | the `unstamped` ones |
| `vsm status` | `check`, `status` (`ok`/`warn`/`fail`), `detail`; checks `accounts` (none: warn), `account <name>`, `vault <name>` (missing/unknown: fail; unstamped: warn), `providers`, `private vault` (a row per hit), `uncommitted` (warn); exit 1 on a fail |

Every change prints its plan, then `anfs_confirm` (`-y`; no terminal: 77); `-n` stops after the
plan. The account a command means: `--account`, else `VSM_ACCOUNT`, else the only one, else the
default, else 64 naming them.

**fnox's providers**: `$XDG_STATE_HOME/fnox/imports.d/vsm.toml`, a header, then per account
`[providers.<name>]` and the plugin's lines; an account without a plugin is a comment. Written
by `vsm init` only when it differs; removed when there is no account. `status` compares it with
what `accounts.yml` gives.

**Source.** The `accounts.yml`/`vaults.yml` link, resolved, must end in
`packages/vsm/home/.config/vsm/<file>`; a plain file or a link elsewhere stops vsm. With
neither file: `--source`, else `VSM_SOURCE`, else the one `list: user` source, else 64 naming
them. The source's checkout is `$ANFS_SOURCES_HOME/<alias>` (a local-path source is a link
there). The first `init` writes `<source>/packages/vsm/package.yml` (version 0.1.0, author the
source's alias, a description) and both files with a header comment.

## Deviations from the plan, and why

1. **The user layer's `package.yml` has no `depends: [vsm]`.** It is a layer of stack/vsm (same
   name), and every user layer in rjayroach has no `depends:`; a package depending on its own name
   risks a cycle in ppm. `ppm install vsm` installs both layers; init suggests
   `ppm install <source>/vsm`, as the plan says.
2. **Column order and names follow core's list rules.** `status` is the second column of
   `account ls` and `vault ls` (core AGENTS.md, rule 2); the plan listed vault ls's `status` last.
   `account ls`'s first key is `account` (rule 1, and as `vault ls`'s is `vault`), not `name`;
   its `signed_in` is `status` (`signed in`, `not signed in`), with `no plugin` and
   `unreachable` added. `vault ls` adds `no plugin` and `unreachable` too: without them a backend
   that cannot answer would read as `missing`.
3. **A vault naming an unknown account is a warning with its line, not a stopping error.** The
   plan asks for both a validation error and the `unknown account` status; a stopping error
   would make the status unreachable. Unknown keys, missing values and duplicates stop vsm.
4. **The account choice puts what is named first**: `--account`, then `VSM_ACCOUNT`, then the only
   account, then the default. Decision 3 lists "the one account, else default, else `--account`";
   read literally, `--account` could never pick a second account while there is a default.
5. **`init`'s answers at a terminal are tested with `ANFS_TEST_TERMINAL=1`** (core's convention
   for piped answers), with `-y` for the final confirmation. macOS's `script` sent a `^D` and lost
   the first line in a probe, so it is not used; `anfs_confirm` at a real terminal is untested.
6. **`vault_keys`, an optional plugin function, was added** so `vaults.yml`'s "type's own fields"
   (bitwarden `collection`) can be checked on read like every other key.
7. **`VSM_SOURCE` (a setting) was added.** On this machine six sources are `list: user`
   (rjayroach, lgat, cnfs, anfs-dev, anfs-admin, rws), so the default is 64 naming them; the
   person runs `vsm init --source rjayroach` once (or sets `VSM_SOURCE`), and after that vsm
   follows the link.
8. **`accounts.yml` keeps no email.** The source may be public; `url` and `id` are enough. The
   email shows in `init`'s questions only.
9. **`init` without a terminal and with new accounts but no `--add` is 64** every time, also when
   the person declined those accounts earlier (nothing records a refusal). With a terminal it asks
   again about the declined ones.
10. **The real-fnox check lives in vsm's `providers.bats`** (it needs vsm's output); fnox's own
    test of the drop-in uses its stub, under bash and zsh.

## Tests

From `~/work/vsm/stack`:

- `timeout 300 bats packages/vsm/tests </dev/null`: **48/48 ok** (cli 6, files 8, init 9,
  plugins 7, providers 3, status 5, vault 10).
- `timeout 300 bats packages/fnox/tests </dev/null`: **9/9 ok** (8 before, and the drop-in).

`providers.bats`'s last test runs the real fnox 1.52 (from mise, linked into the test's PATH):
with `fnox.sh` sourced, `fnox config-files` lists `imports.d/vsm.toml` and a values file, and
`fnox provider list` gives `onepass`, `personal`, `roteoh`: providers of two files both load.
fnox's `plain` provider type stands in for the fake plugin's.

## Open questions

1. **`depends: [anfs]`** follows the plan, but no other stack package declares it (core installs
   whole). Keep it, or drop it as the others do?
2. **Declined accounts** (deviation 9): record a refusal (an `ignore:` list, or a key in
   `accounts.yml`) so `init` stops offering them?
3. **The `private vault` check reads only `~/.config/fnox/*.toml`**, as the plan says. A project's
   `fnox.toml` is not checked; should `status` take a directory?
4. **`status` exits 1 on avante's key in Private** until it moves (secrets/03): the person's
   first `vsm status` fails by design.
