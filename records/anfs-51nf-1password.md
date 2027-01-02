---
type: item
id: anfs-51nf
title: "the 1Password plugin, in stack/op"
kind: plan
state: done
unit_id: dzgujhsh3o
created_at: "2026-12-12T16:34:25+08:00"
---

# Plan 02: the 1Password plugin, in stack/op

Written 2026-12-12 with the person. After plan 01 (the contract, the `fake` plugin and its tests).
This is the first real backend.

## Context: read these first

- `records/dzgujhsh3o-vsm.md`; plan 01 and its log (the contract as built, which wins over the unit's sketch)
- stack `packages/op/`: `AGENTS.md` (the invariants), `README.md`, `home/.local/bin/opm` (what
  already works against `op`: `op_`, `vault_exists`, `op item list --tags … | op item get -`, the
  error handling), `tests/opm.bats` (how `op` is stubbed)
- `op` 2.39's help for `account list|get`, `vault list|get|create|edit`, and the global `--account`
  (read it with `op <cmd> --help`; nothing here needs a sign-in)

## The plugin

`packages/op/home/.local/lib/vsm.d/op/1password.sh`, linked as one directory
(`links: [.local/lib/vsm.d/op/]`), calling `vsm_plugin 1password` and defining plan 01's contract:

- **Every `op` call:**
  - `env -u OP_SERVICE_ACCOUNT_TOKEN op --account <id> …` (invariant 6, and decision 4);
  - `--format json` parsed with `jq`;
  - nothing secret in argv (invariant 5).
- **`capabilities`:** `vault_stamp`. `remote_identity` is not declared yet: service accounts are
  later (decision 9 and spaces).
- **`accounts`:** `op account list --format json` gives `id` (the account uuid), `url`, `email`.
  `remote` is `unknown` there (it needs an unlock).
- **`account_info <id>`:** `op account get --account <id> --format json` gives the plan type.
  Business and Teams give `remote: true`; Individual and Families give `false`. Record the exact
  values `op` prints in the log.
- **`vault_list`, `vault_create`, `vault_stamp`:** the vault's description holds the stamp
  (`op vault create --description`, `op vault edit --description`). `vault_create` refuses a name
  that already exists (73), saying so.
- **`private_vaults`:** `Private` and `Personal`, the names 1Password gives them. Check whether
  `op vault list --format json` marks them (a type field), and use that if so.
- **`ref_vault`:** the vault from `op://<vault>/<item>[/<section>]/<field>`.
- **`provider <id>`:** `type = "1password"` and `account = "<id>"`.

## stack/op

- `package.yml`: the link above; `depends:` adds `vsm`; bump the version.
- **opm stays, unchanged, until vsm's spaces plan.** It still manages the person's existing scopes
  (their service accounts and tokens), which vsm can't yet. Its README and AGENTS say it is
  deprecated for the user scope and will be replaced by vsm's spaces. Removing opm is that plan's
  job.
- README and AGENTS: a section for the plugin. The invariants now name the plugin as well as opm.

## Out of scope

- Service accounts, tokens, spaces, ssh (later); `vsm secret` (03).
- Moving any existing secret; changing `op-ssh.sh` or the sshd drop-in.

## Test Spec

bats in `packages/op/tests/vsm-plugin.bats`, with a temp HOME and every `XDG_*` inside it, and `op` as
a stub script on PATH. The stub records its argv to a log and prints canned JSON for
`account list`, `account get`, `vault list`, `vault create` and `vault edit`, shaped like real
`op` 2.39 output.

- Plan 01's command tests, run with the 1Password plugin in place of `fake` (reuse them; a helper
  that selects the plugin). They must pass unchanged.
- **Every `op` call:**
  - has `--account <id>`;
  - runs without `OP_SERVICE_ACCOUNT_TOKEN` in its environment, even when the caller has it set;
  - has no secret in argv.
- `account_info`: Business gives `remote: true`, Individual gives `false`.
- `vault_create` with the stamp; an existing name gives 73. `vault_stamp` edits the description.
- `ref_vault` on the reference shapes: with and without a section; a vault name with spaces.
- `private_vaults` for a Private and a Personal vault.
- The existing op suites still pass (`opm.bats`, `ssh-hook.bats`).

## Verification

- `timeout 300 bats packages/op/tests </dev/null` and `timeout 300 bats packages/vsm/tests
  </dev/null` in the job.
- After the merge, the person:
  - `ppm install stack/vsm stack/op`;
  - `vsm init` (one Touch ID per account), then `vsm account ls`;
  - `vsm vault add rjayroach-dev --purpose dev` and `rjayroach-ops --purpose ops`;
  - `vsm vault ls` shows both `ok`;
  - `vsm status` lists avante's key in Private.
