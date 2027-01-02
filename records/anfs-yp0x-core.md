---
type: item
id: anfs-yp0x
title: "vsm's core, user scope, against a stub plugin"
kind: plan
state: done
unit_id: dzgujhsh3o
created_at: "2026-12-12T16:34:25+08:00"
---

# Plan 01: vsm's core, user scope, against a stub plugin

Written 2026-12-12 with the person, against stack and core main of that day. The unit's decisions
(`records/dzgujhsh3o-vsm.md`) are settled; this plan builds decisions 1, 3–8, 10 and 11 for the user scope. The
1Password plugin is plan 02. There is no secret handling (`vsm secret`) yet: that is plan 03, after
`records/9s74kxc69o-secrets.md`.

## Context: read these first

- `records/dzgujhsh3o-vsm.md` (all of it) and `records/9s74kxc69o-secrets.md` (decisions 1, 5)
- stack `AGENTS.md`: "Tools shipped by packages" (an anfs tool: `cli_cmd`, `anfs_table`,
  `anfs_tool_paths`, the `config` group, `--json`, exit codes, completion with `anfs_complete`), and
  the `<tool>.d/<package>/` convention for a package that extends a tool
- stack `packages/ventoy/` (the model tool) and `packages/op/home/.local/bin/opm` (what is known about
  1Password, for the stub's shape; opm itself is not changed)
- core `AGENTS.md`: "The Command Line", "Lists and --json", "Messages, Debugging and the Log",
  "Configuration", "Linking", "Shell Integration"
- core `packages/ppm/home/.local/bin/ppm` and `lib/ppm/`: how `ppm.d/<package>/*.sh` extensions are
  found and sourced (`PPM_EXT_DIR`), the pattern for `vsm.d`
- stack `packages/fnox/home/.config/sh/20-tools/fnox.sh` (`_fnox_state_config`: the generated
  config and its `import` list)
- `anfs src list --json`: a source with `"list": "user"` is the person's

## The package: stack/vsm

- `package.yml`: version 0.1.0, a `description:`, `depends: [anfs, fnox]`, categories like stack/op's.
- `home/.local/bin/vsm`: an anfs tool like ventoy (`cli_cmd`, `--json`, `-d`, `--version`, the
  log, exit codes 64/69/73/77 as core says).
- `home/.local/lib/vsm/`: the tool's own library (one link).
- `home/.config/vsm/vsm.env`: every setting, `#VSM_NAME=default`. At least `VSM_ACCOUNT`. A
  machine's values go in `vsm.local.env`.
- `home/.config/sh/20-tools/vsm.sh`: `anfs_complete vsm`.
- `README.md`, `tests/`.

## Plugins

- **Where:** a backend's package ships `home/.local/lib/vsm.d/<package>/<type>.sh`, linked as one
  directory (`links: [.local/lib/vsm.d/<package>/]`). vsm sources every `vsm.d/*/*.sh`, the way ppm
  sources `ppm.d`.
- **Registration:** a plugin calls `vsm_plugin <type>` when it loads (type: `1password`,
  `bitwarden`, `keepass`, …). A type registered twice is an error naming both files.
- **Functions** (decision 11, and the unit's contract table): `vsm_<t>_<op>`, where `<t>` is the
  type with each non-alphanumeric character turned into `_` (`vsm_1password_accounts`). The
  operations:

| Function | Prints / does |
| --- | --- |
| `vsm_<t>_capabilities` | the capabilities, one per line (`vault_stamp`, `remote_identity`, …) |
| `vsm_<t>_accounts` | TSV: `id`, `url`, `email`, `remote` (`true`/`false`/`unknown`): the accounts the backend can see |
| `vsm_<t>_account_info <id>` | TSV: `remote` (true/false), `plan` |
| `vsm_<t>_vault_list <id>` | TSV: `name`, `description`: the account's vaults |
| `vsm_<t>_vault_create <id> <name> <stamp>` | creates it with the stamp |
| `vsm_<t>_vault_stamp <id> <name> <stamp>` | sets the stamp, where `vault_stamp` is a capability |
| `vsm_<t>_private_vaults <id>` | the vaults working secrets must not be in (Private, Personal) |
| `vsm_<t>_ref_vault <reference>` | the vault a secret reference points into (`op://V/…` gives `V`) |
| `vsm_<t>_provider <id>` | the fnox provider block's lines for the account (`type = "1password"`, `account = "<id>"`) |

  vsm checks that a plugin defines each required function when it registers. A missing optional
  one (a capability) means unsupported.
- **The test plugin:** a stub type `fake` in `tests/`, backed by files in the temp HOME, so every
  command is tested with no backend. Plan 02 runs the same tests against the 1Password plugin with
  `op` stubbed.

## Files and source

- `~/.config/vsm/accounts.yml` and `vaults.yml`, in the unit's format (decision 3). The plan settles
  the exact keys in the README, and every key is validated on read (unknown key, missing `type`,
  a vault naming an unknown account).
- **The source:** vsm follows the `vaults.yml` (or `accounts.yml`) link to its checkout and package
  (`<source>/packages/vsm/home/.config/vsm/`). With neither file there yet, `vsm init` takes
  `--source S`. It defaults to the source `anfs src list --json` marks `"list": "user"`, or stops
  (64) naming the choice.
- **Writing:** vsm writes into the source's checkout, never into `~/.config` directly (it is a link).
  Every write prints the file and suggests a commit. It doesn't commit (open question 1, as
  recommended). A YAML edit keeps the file's comments and order: use `yq -i`.
- **First time:** `vsm init` creates `<source>/packages/vsm/package.yml` (version 0.1.0, a
  description, `depends: [vsm]`) and the two files. It says to `ppm install <source>/vsm`, and with
  `-y` runs it.

## Commands

All of them use plan and confirm before a change (`-y`, `-n`); `--json` on lists; nothing secret in
argv.

- `vsm init [--source S] [--add A,B] [--default A]`: decision 5.
  - It asks each plugin's `accounts`. With a terminal it asks per account: add? (y/n), short name
    (suggested: the url's first label; asked for `my.1password.com`), then the default.
  - Without one, `--add`/`--default` are required (else 64, naming them).
  - `remote` comes from `account_info`.
  - Run again, it offers only accounts not in the file and keeps the rest.
- `vsm account ls`: `name`, `type`, `url`, `remote`, `default`, `signed_in` (from `accounts`).
- `vsm vault ls`: `vault`, `account`, `type`, `kind`, `purpose`, `status`.
  - `status` is `ok`; `missing` (not in the backend); `unstamped` (the stamp is absent or different,
    where the type can stamp); or `unknown account`.
- `vsm vault create <name>`: a declared vault that is `missing`, made and stamped.
- `vsm vault add <name> --purpose dev|ops [--kind user] [--account A]`: the entry into `vaults.yml`,
  then `create`.
  - **The rule** (decision 7): the account must be `remote: true` for `kind: user`, or vsm says why
    and stops (`-f` to add anyway).
  - The account is chosen as decision 3 says.
- `vsm status`: every check, one row each: `check`, `status` (`ok`, `warn`, `fail`), `detail`.
  - accounts signed in;
  - vaults ok and stamped;
  - the providers file current;
  - **working secrets in a private vault**: every `op://…` (or a type's reference) in
    `~/.config/fnox/*.toml`, mapped to its vault by `ref_vault` and checked against
    `private_vaults`. avante's key in Private is the first real hit;
  - declarations not yet committed (`git status` of the source's vsm and fnox files).

  It exits 1 when any row fails.
- `vsm stamp <vault>|--all`: re-stamps (for vaults made by hand).

## fnox's providers (decision 6)

- After `init` and any account change, vsm writes `[providers.<name>]` for each account from the
  plugin's `provider` lines. The file is `$XDG_STATE_HOME/fnox/imports.d/vsm.toml`, a drop-in
  directory that stack/fnox owns.
- **stack/fnox:** `_fnox_state_config` also imports every `$XDG_STATE_HOME/fnox/imports.d/*.toml`.
  This is a small change, with a test: a drop-in appears in the generated `import` list, and a
  dangling one is skipped. Bump the version. A tool writes generated config there; the person's
  files stay in `~/.config/fnox/`.
- The existing values files keep their `[providers.onepass]` (secrets/03 moves them). `onepass` and
  the account providers coexist. Check with the real fnox (a plain provider type in the test) that
  two providers named differently, from two files, both load.

## Out of scope

- The 1Password plugin (02); `vsm secret` (03).
- Spaces, ssh, remote identities beyond reading `remote`; input modes (open question 2).
- opm and stack/op: unchanged here.

## Test Spec

bats in `packages/vsm/tests/` (and the fnox drop-in in `packages/fnox/tests/`), with a temp HOME and
every `XDG_*` inside it, a fake source checkout (a git repo) in the temp tree, and the `fake` plugin.
No backend, no network.

- **Plugins:** found and registered; a duplicate type, or a missing required function, is an error
  naming the file; `vsm_<t>_` name mapping.
- **init:**
  - with a terminal, answers fed on stdin through `script` or an equivalent;
  - without one: `--add`/`--default`, and 64 without them;
  - a second run keeps the existing entries and offers only new accounts;
  - the first time, the source package is created and the install is suggested;
  - `"list": "user"` as the default source (with `anfs` stubbed).
- **Files:** validation errors (an unknown key, a missing type, an unknown account) with a
  message naming the file and the line.
- **account ls / vault ls:** the columns and `--json` keys; each `status`.
- **vault add / create:**
  - entries written with yq, keeping comments;
  - the `remote` rule and `-f`;
  - `-n` changes nothing;
  - the stamp passed to the plugin.
- **`status`:** each check's ok, warn and fail, including the private-vault hit and an uncommitted
  file; the exit code.
- **Providers:** the drop-in's content from two accounts. stack/fnox imports it (the real fnox:
  `fnox config-files` lists it).
- `bash -n` on every file; the tool's `--help` and `--version`.

## Verification

- `timeout 300 bats packages/vsm/tests </dev/null` and `timeout 300 bats packages/fnox/tests
  </dev/null` in the job. No other suites.
- After the merge, with plan 02 merged too, the person: `ppm install stack/vsm`, `vsm init`.
