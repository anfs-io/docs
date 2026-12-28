---
type: item
id: anfs-wlms
title: "vsm secret, and secrets/03's follow-ups"
kind: plan
state: ready
unit: vsm
tags: [fleet]
alias: [azure, vsm/04]
created: 2026-12-12
objective: "`vsm secret` writes and reads the person's fnox values file, so adding a secret is one command from the item in the vault to the variable a command gets; and the follow-ups secrets/03 left are closed"
v1_status: "built 2026-12-12 (branch vsm-secret: stack, rjayroach, docs; not merged); log.md"
---

# Plan 04: vsm secret, and secrets/03's follow-ups

The unit: `units/vsm.md`, decision 12 (`item` is the thing in the vault, `secret` the variable a
command gets) and the commands table. secrets/03 settled the values file (section 0 renames it): `[secrets]` only, each `provider = "<account>"`, `env = "exec"`,
shipped by the source's layer of stack/fnox (`rjayroach/packages/fnox`).

## 0. The values file gets a standard name (the person, 2026-12-12)

`~/.config/fnox/<source>.toml` (`rjayroach.toml`) becomes **`~/.config/fnox/secrets.toml`**: one
source per OS user, so no source name is needed (`units/secrets.md`, decision 5 revised).
- rjayroach: `git mv` the file in `packages/fnox/home/.config/fnox/`.
- stack: every mention of `<source>.toml` (fnox's README "Your secrets", AGENTS.md, `values.bats`'s
  two-sources case becomes "a higher source's `secrets.toml` replaces a lower one's", vsm's README,
  op's/opm's if any) says `secrets.toml`.
- vsm writes `packages/fnox/home/.config/fnox/secrets.toml` in the person's source.
- After merge the person runs `ppm install -s rjayroach/fnox` (check the old `rjayroach.toml` link
  doesn't stay dangling).

## 1. `vsm secret add NAME [--for CMD] [--item ITEM] [--vault V] [--field F]`

- Writes `NAME = { provider = "<account>", value = "<reference>", env = "exec" }` into the values
  file in the person's source checkout (vsm's source resolution; `VSM_SOURCE`), keeping comments and
  layout; says what to commit.
- `--for CMD` writes the per-command name `<CMD>__<NAME>` (the prefix rule, units/secrets.md
  decision 4), with `CMD` upper-cased and non-alphanumerics `_`.
- The reference comes from an existing item (`--item`, checked with the plugin) or a new one
  (`vsm item add` first, the value from a hidden prompt or stdin). The vault must be declared.
- Warns when no installed package declares NAME for any command (`$XDG_STATE_HOME/fnox/wraps`):
  nothing will receive it.
- Plan and confirm (`-y`, `-n`); refuses a name already declared at the same scope.

## 2. `vsm secret ls [--dir PATH]`

- Columns: `secret`, `status`, `file`, `item` (vault/item), `for` (the commands whose wraps list
  it, from the wraps file; the prefix's command for a `CMD__` name). Status: `ok` (the item
  exists), `missing` (it doesn't), `unwrapped` (no command reads it).
- `--dir`: the project's scope too, as `fnox list --sources` there shows; the nearer scope wins,
  as fnox_wrap decides.
- Each end shows the other: `item ls`'s `used by` and `secret ls`'s `item`.

## 3. Follow-ups from secrets/03 (decided with the person, 2026-12-12)

1. **Any vsm command regenerates a stale providers file**, not only `init` and `config set|unset`:
   when `$XDG_STATE_HOME/fnox/imports.d/vsm.toml` doesn't match what `accounts.yml` and the
   settings give, vsm rewrites it (no secrets touched) and says so once. `vsm status` then never
   shows `providers` stale for long.
2. **fnox's daemon `idle_timeout` from 4h to 8h** in stack/fnox's shipped `config.toml`, so
   `VSM_CACHE_TTL` (8h) decides how long a value lives, not the daemon exiting first. Measure
   nothing new; document the pair in fnox's README "The cache".
3. **A project's secrets are fetched once per project** (fnox's cache is keyed by config content):
   accepted, no change. Recorded in fnox's README.
4. **opencode's service and the desktop app:** if both restart the service in turn, the wrapper's
   restart message shows it. Watch, no change; a BACKLOG entry if it is ever seen.

## Tests

stack/vsm with the fake plugin (values file writes and comment-keeping, `--for` naming, refusals,
`secret ls` statuses and `--dir`, the stale-providers rewrite); stack/fnox for the shipped
`idle_timeout`. Only `timeout 400 bats packages/{vsm,fnox,op}/tests </dev/null`; never the whole
stack suite, cim or pmm; never the real `op`.

## Verification (the person)

`vsm secret add OPENAI_API_KEY --item <an item>` then `vsm secret ls` (ok, for pi and opencode);
`vsm secret add NVIDIA_API_KEY --for opencode --item <another>`: opencode alone gets it.
