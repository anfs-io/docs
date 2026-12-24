---
type: item
id: anfs-u8k0
title: "one values file per source"
kind: plan
state: done
unit: secrets
alias: [secrets/03]
created: 2026-12-12
objective: "The person's secrets are one values file per source, ~/.config/fnox/<source>.toml, naming the account providers vsm generates; no toml-only packages, no provider block in any values file, and fnox's cache set so a wrapped command rarely waits on 1Password"
v1_status: "built 2026-12-12, merged (stack 0699099, 5525630; core 87b6adc)"
---

# Plan 03: one values file per source

The unit: `units/secrets.md`, decisions 1 and 5. After 01 (precedence, the prefix) and 02 (wraps
from `meta.fnox.wrap`), the last hand-written glue is where the values live.

## Context: read these first

- `units/secrets.md`, `units/secrets/0{1,2}-*/{plan,log}.md`, `units/vsm.md` (decisions 1, 7, 11;
  `vsm status`'s `private vault` check).
- stack/fnox: `fnox.sh` (`_fnox_state_config`: the generated `$XDG_STATE_HOME/fnox/config.toml`
  and its imports, glob order), `home/.config/fnox/config.toml` (`[daemon]`), AGENTS.md, README.
- stack/vsm: how it writes `$XDG_STATE_HOME/fnox/imports.d/vsm.toml` (`[providers.<account>]`), and
  the plugin's `vsm_1password_provider`.
- stack/op `install.sh`: the onboarding steps `pm`, `pm-key`, `pm-github`; `_op_gh_declared` and
  the GH_TOKEN writer (lines ~90–270) write `~/.config/fnox/git.toml` in the person's layer of
  git, with `provider = "onepass"`.

## Today (2026-12-12, on the person's Mac)

| File | Shipped by | Holds |
| --- | --- | --- |
| `~/.config/fnox/config.toml` | stack/fnox | `[daemon] enabled = true, idle_timeout = "4h"`, comments |
| `~/.config/fnox/git.toml` | rjayroach/git | `[providers.onepass]`, `GH_TOKEN` → `op://rjayroach/…` |
| `~/.config/fnox/nvim.toml` | rjayroach/nvim | `[providers.onepass]`, `AVANTE_ANTHROPIC_API_KEY` → `op://rjayroach-dev/…` |
| `~/.config/fnox/pi.toml` | rjayroach/pi | `[providers.onepass]`, `ANTHROPIC_API_KEY` → `op://rjayroach-dev/…` |
| `~/.config/tailscale/fnox.toml` | rjayroach/tailscale | tsm's `TS_AUTHKEY` (today's tsm re-execs under it) |
| `~/.local/state/fnox/imports.d/vsm.toml` | vsm (generated) | `[providers.personal]`, the account |

- `onepass` (no account) and `personal` (vsm's, `account = <id>`) are the same 1Password account
  under two provider names.
- `GH_TOKEN`'s vault, `rjayroach`, is not declared in vsm's `vaults.yml`.
- rjayroach/pi holds only `pi.toml`; rjayroach/git and rjayroach/nvim hold only their toml too
  (check: their package.yml has no other content).

## 1. The values file

- `rjayroach/packages/fnox/home/.config/fnox/rjayroach.toml`, a layer of stack/fnox (same name).
  No `depends: [fnox]` on itself (vsm/01's lesson: a layer depending on its own name is a cycle).
- It holds `[secrets]` only, each `provider = "<account>"` (vsm's name: `personal`) and
  `env = "exec"`, and a header saying what the file is and the prefix rule (`PI__…`).
- Takes every entry of `git.toml`, `nvim.toml` and `pi.toml`. The person adds `NVIDIA_API_KEY` and
  any per-command `<CMD>__<VAR>` entries (their `op://` references; never values).
- No `[providers.*]` anywhere in it (decision 1). The test: fnox loads it with vsm's generated
  import alone.
- `GH_TOKEN`'s item: the person moves it into `rjayroach-dev` (or declares `rjayroach` with
  `vsm vault add`), so `vsm status` is all `ok`. The plan writes the reference to wherever it ends.

## 2. What goes

- `git.toml`, `nvim.toml`, `pi.toml` from rjayroach's git, nvim and pi layers; the layers
  themselves when that leaves them empty (`rjayroach/pi` certainly). Remove with `ppm remove` of
  the layer, not by deleting the links.
- `[providers.onepass]` everywhere; grep stack and core for `onepass` in code, tests and docs and
  move each to "the account's provider" (stack/op's README, its onboarding messages, fnox's
  AGENTS.md, `tsm prereqs`'s text). Anything that must name one provider uses the default account
  from vsm (`vsm account ls --json`, `default`).
- rjayroach/tailscale's `fnox.toml`: leave it (tsm is rewritten after this unit, `units/tsm.md`);
  note it in the log.

## 3. op's onboarding writes there

- `pm-github`'s writer (stack/op `install.sh`) writes `GH_TOKEN` into the person's source's
  `packages/fnox/home/.config/fnox/<source>.toml` (creating the layer as above if absent), with
  `provider = "<the default account>"` from vsm. If vsm isn't installed or has no account, it says to
  run `vsm init` first and stops.
- `_op_gh_declared` reads the values file, not `git.toml`.
- Which source: vsm's (`VSM_SOURCE`, else the one user source; the same resolution as `vsm init`).
  Reuse vsm's function, don't copy it.

- **opm's directory provider** (`opm link`, `print_fnox_snippet`; decided with the person,
  2026-12-12): keeps a name of its own, not the account's (a project provider named `personal`
  would replace the person's provider inside that project, secrets/01 finding 4), with
  `account = "<id>"` added. opm is deprecated and goes when vsm gets spaces; no more than that.

## 4. fnox's cache

The person noticed a wrapped command waiting on 1Password more often than expected (nvim as
`EDITOR`, 2026-12-12). `[daemon] idle_timeout = "4h"` is how long an idle daemon lives, not how
long a value is cached; `fnox daemon status` showed 0 cached entries soon after use.

- Find out (fnox's docs, `fnox daemon --help`, a test with a stub provider that logs each call):
  the default cache lifetime, and what `cache_ttl` / `max_cache_ttl` on a provider change.
- **The person's preference, with a default** (with the person, 2026-12-12). vsm writes the provider
  blocks, so vsm owns the setting; fnox's own config has no global cache key, and `FNOX_*` names are
  fnox's own (`FNOX_PROFILE`, `FNOX_DAEMON`), so none of ours use that prefix.
  - Default: `VSM_CACHE_TTL` in stack/vsm's `vsm.env` (`#VSM_CACHE_TTL=<default>`), the value chosen
    from what fnox's default turns out to be and a working session's length, the reason in the log.
    `vsm config set VSM_CACHE_TTL=8h` sets it for this machine (`vsm.local.env`).
  - Per account, in `accounts.yml`: `cache_ttl: 8h` beats the setting, so an ops account can be
    shorter than a dev one. It travels with the person's source; the setting is per machine.
  - `max_cache_ttl` likewise if fnox's semantics make it worth exposing; otherwise one setting.
  - The plugin's `provider` function receives the resolved value and writes it in fnox's form;
    vsm regenerates `imports.d/vsm.toml` when the setting or `accounts.yml` changes (`vsm status`'s
    `providers` row says when it is stale).
  - Not in a values file (decision 1).
- If 01 found that fnox's directory-change hook fetches secrets on `cd`, apply the fix 01 proposed
  here or say where it went.

## 5. opencode's background service (found 2026-12-12, with the person)

opencode 2 runs a background service (`opencode serve --service`; `opencode service
start|stop|restart|status`), and the CLI only talks to it. The wrapper exports the keys to the CLI
process, so a service started earlier, or by anything but the wrapper (the desktop app, a login
item, `command opencode`), has none. Seen: `opencode models` lists no Anthropic or NVIDIA model
through the service, all of them with `--standalone`; `opencode service restart` through the
wrapper fixes it until the service is restarted some other way. Keys that change don't reach a
running service either.

Find out, then fix in stack/opencode (and say what in its package.yml comment and fnox's AGENTS.md,
"Declared wraps": a command whose work runs in a long-lived service):
1. **First:** whether opencode's config can name a key for the service to read at request time
   (`"apiKey": "{env:…}"` or `"{file:…}"` in `provider.<id>.options`). `{env:…}` only helps if the
   service, not the CLI, resolves it and the service has the variable, so likely not. A `{file:…}`
   pointing at a file would put the key on disk: not acceptable. Test with a stub server or
   `--print-logs`, never a real key in a log.
2. **Else:** the wrapper (stack/opencode's, around fnox's) makes sure the service it talks to was
   started under fnox: start it when not running; when it runs but wasn't started by the wrapper
   (a marker the wrapper writes in `$XDG_STATE_HOME/opencode/`, with the service's pid), restart it
   under the wrapper, saying so once. Never restart while sessions are open without saying so
   (`opencode service status` may tell).
3. **Fallback:** `--standalone` on every wrapped run, if 2 can't tell reliably. Measure the start
   cost first.

Tests in stack/opencode (new suite) with a stub `opencode` that records the env of `service start`.

## 6. Docs

- stack/fnox's README: "your secrets", the one file per source, an example, the prefix.
- stack/op's README: onboarding writes the values file; no `onepass`.
- The unit: decisions 1 and 5 done; the unit's status.

## Out of scope

- `vsm secret` / `vsm item` writing this file (vsm/03).
- Space and project secrets, ssh (deferred, `units/vsm.md`).
- tsm (its own unit).

## Test Spec

- stack/fnox: a values file with `provider = "acct"` and a generated import declaring
  `[providers.acct]` (a stub provider type) resolves; two sources' files (`rjayroach.toml`,
  `rws.toml`) both load; the cache settings are in the generated provider (fixture of vsm's output).
- stack/op: the GH_TOKEN writer writes the values file with the default account's provider; with no
  vsm account it stops with the message; `_op_gh_declared` finds it there.
- stack/vsm and the op plugin: the provider block carries the cache settings.
- A grep test: no `onepass` left in stack outside the CHANGELOG/log history.
- Run only: `timeout 300 bats packages/{fnox,op,vsm,opencode}/tests </dev/null`. Never the whole stack
  suite, cim or pmm. No real op.

## Verification (the person, after the merge)

1. Move `GH_TOKEN`'s item to `rjayroach-dev` (or `vsm vault add rjayroach`), and add the NVIDIA key
   to `rjayroach-dev`.
2. `ppm install -s fnox vsm op rjayroach/fnox`; `ppm remove` the emptied rjayroach layers
   (`rjayroach/pi`, and git/nvim if empty); `vsm init` again only if asked; new shell.
3. `ls ~/.config/fnox/`: `config.toml`, `rjayroach.toml`. `fnox list --sources` (no values) names
   each secret's file.
4. `vsm status`: all `ok` (no `private vault` rows).
5. `gh auth status`, `pi` with Anthropic and NVIDIA, `opencode`, nvim with avante. Then open nvim
   twice ten minutes apart: the second open doesn't wait.
