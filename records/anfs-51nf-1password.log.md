---
plan: vsm/02-1password
job: vsm
created_at: "2026-12-12T17:02:41+08:00"
summary: stack/op 0.2.0 ships vsm's 1password plugin (~/.local/lib/vsm.d/op/1password.sh); vsm's whole suite passes against it with op stubbed; opm deprecated for the user scope, unchanged
---

# Log: records/anfs-51nf-1password.md

Worked in `~/work/vsm/stack` and `~/work/vsm/docs`, branch `vsm`, after plan 01 (stack
`318e940`). Nothing installed, pushed or merged. The real `op` ran only as `op <cmd> --help`
(account list, account get, vault list, vault get, vault create, vault edit), plus the one
`op --version` plan 01's log owns up to. Every test ran with a temp `HOME` and every `XDG_*`
inside it, and a PATH without Homebrew's `bin` (where the real `op` is): `op` is a stub.

## What was built

**stack/op 0.2.0**:

- `home/.local/lib/vsm.d/op/1password.sh`, linked as one directory (`links:` gains
  `.local/lib/vsm.d/op/`), `depends:` gains `vsm`. It calls `vsm_plugin 1password` and defines
  plan 01's contract (below); its own helpers are `_vsm_1password_*`.
- README: "vsm's 1Password plugin" (what vsm asks, what op runs); opm deprecated for the user
  scope, kept for the scopes it manages until vsm's spaces; the files and testing tables.
- AGENTS.md: the layout, invariants 5 and 6 name the plugin, a new invariant 8 (the account on
  every call), a "vsm's plugin" section with the op facts it relies on, testing.
- opm, `op-ssh.sh`, the sshd drop-in: unchanged.
- `tests/vsm-plugin.bash`: the plugin's descriptor for vsm's suites (`PT=1password`,
  `plugin_setup` linking the plugin and writing the `op` stub, `test_ref`, `provider_lines`). The
  stub serves the same backend files as plan 01's fake plugin, shaped like op 2.39's JSON, and
  logs each call's argv and whether `OP_SERVICE_ACCOUNT_TOKEN` reached it.
- `tests/vsm-plugin.bats` (10 tests).

**stack/vsm** (no version change): `tests/helper.bash` finds its package from its own path, so
stack/op's suite can `load ../../vsm/tests/helper`.

Commit: stack `8f02c07`.

## The plugin as built

| Function | op | Notes |
| --- | --- | --- |
| `capabilities` | | `vault_stamp` |
| `accounts` | `op account list --format json` | `account_uuid`, `url`, `email`; `remote` `unknown` |
| `account_info <id>` | `op --account <id> account get --format json` | `.type`: contains `BUSINESS`, `TEAM` or `ENTERPRISE`: `true`; `INDIVIDUAL`, `FAMIL`, `PERSONAL`: `false`; anything else `false`, with a warning naming it. The plan column is the value as op gives it |
| `vault_list <id>` | `op vault list` then `op vault get -` (stdin) | `op vault list` has no description; `jq -s 'flatten(1)'` reads `vault get -`'s array or stream of objects. No vault: no second call |
| `vault_create <id> <name> <stamp>` | `op vault get <name>` (exists: 73, said), then `op vault create <name> --description <stamp> --format json` | |
| `vault_stamp <id> <name> <stamp>` | `op vault edit <name> --description <stamp>` | |
| `private_vaults <id>` | as `vault_list` | `Private` and `Personal` always, then every vault whose `type` is `PERSONAL` or `EVERYONE`; op failing: the two names |
| `ref_vault <ref>` | | `op://<vault>/<item>[/<section>]/<field>`, a `?attribute=` dropped; fewer than three parts, or not `op://`: non-zero |
| `provider <id>` | | `type = "1password"`, `account = "<id>"` (quotes escaped) |

Every call is `env -u OP_SERVICE_ACCOUNT_TOKEN op --account <id> … --format json` (except
`account list`), parsed with `jq`; the only values in argv are account ids, vault names and
stamps. `op` or `jq` missing: 69, said.

**The values op prints** (the plan asks for them in the log): not seen. Reading them needs a
signed-in `op`, which this job may not run. The stub's shapes come from op's help and opm:
`account list` → `[{url, email, user_uuid, account_uuid}]`; `account get` → `{id, name, domain,
type, state, created_at}` with `type` one of `BUSINESS`, `TEAM`, `INDIVIDUAL`, `FAMILY`;
`vault get` → `{id, name, description, attribute_version, content_version, items, type,
created_at, updated_at}`, `type` one of `PERSONAL`, `EVERYONE`, `USER_CREATED`. `vsm init`
prints the plan type op gives for each account it adds (`ADD account roteoh: 1password,
roteoh.1password.com, remote true (BUSINESS)`), so the person's first run shows the real value;
a value the plugin does not know is warned of, by name.

## Deviations from the plan, and why

1. **`op account list` has no `--account`.** It lists the accounts, so there is none to name yet;
   every other call has one. The test allows exactly that call without it.
2. **`private_vaults` adds vaults op types `EVERYONE`** (a Families or Teams "Shared" vault) to
   Private and Personal: decision 7 says working secrets never live "in a vault shared with
   people". It also adds any vault typed `PERSONAL` whatever its name.
3. **"Plan 01's command tests, reused"** is one test that runs stack/vsm's whole suite (48 tests)
   in a nested `bats` with `VSM_TEST_PLUGIN` set to stack/op's descriptor, and fails on any
   failure or skip. bats cannot include another file's tests; a nested run keeps them unchanged.
   It takes about 20 seconds.
4. **`jq` is not declared.** The plan says to parse with `jq`, as opm does; macOS has
   `/usr/bin/jq`, and stack/op never declared it. On a Linux host without jq the plugin says so
   (69). Open question 1.

## Tests

From `~/work/vsm/stack`:

- `timeout 300 bats packages/op/tests </dev/null`: **45/45 ok**: `opm.bats` and `ssh-hook.bats`
  as before (35), `vsm-plugin.bats` 10 (vsm's suite with the plugin, 48/48 inside it; every op
  call has `--account` and no token, with `OP_SERVICE_ACCOUNT_TOKEN` set by the caller; accounts;
  account_info for Business, Teams, Individual, Families and an unknown id; vault_list through
  `vault get -`; vault_create stamped, and 73; vault_stamp; private_vaults; ref_vault's shapes;
  provider).
- `timeout 300 bats packages/vsm/tests </dev/null`: **48/48 ok** (the fake plugin).
- `timeout 300 bats packages/fnox/tests </dev/null`: **9/9 ok** (unchanged since plan 01).

## Open questions

1. **jq on Linux**: declare `brew: [jq]` (or `system:`) in stack/op, or have the plugin read
   op's JSON with yq, which core always installs?
2. **Touch ID count.** `vsm status` and `vault ls` call `op vault list`/`vault get` per account,
   and `private_vaults` again (vsm runs each plugin call in a subshell, so nothing is cached
   between them). With the desktop app's session that should be one unlock; if it prompts more,
   the plugin could cache per process in a file under `$XDG_CACHE_HOME`.
3. **The plan types** are inferred (above): the person's first `vsm init` confirms them.

## After merge (2026-12-12)

- The person's one account is a `FAMILY` plan (`op account get`), and it has service accounts. The
  plugin's mapping (only Business and Teams can) was inferred and wrong. op 0.2.1 takes every
  known plan type as able to have them; an unknown type is still warned about and taken as cannot.
- `op user list` on that account shows 3 members and no service accounts, so it can't be used to
  check for them.
- The person's `accounts.yml` was corrected to `remote: true` for `personal`.

