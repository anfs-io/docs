---
plan: secrets/03-values
branch: secrets-03 (stack, rjayroach, docs)
created_at: "2026-12-12T19:57:30+08:00"
---

# Log: records/anfs-u8k0-values.md

## Sections 1–2

### 1. The values file

- **rjayroach/packages/fnox** (new layer of stack/fnox): `package.yml` is `version: 0.1.0`,
  `author: rjayroach`, nothing else. No `depends: [fnox]` (a layer depending on its own name is a
  cycle).
- **`home/.config/fnox/rjayroach.toml`**: `[secrets]` only, four entries, every one
  `provider = "personal"` (vsm's account, `accounts.yml`) and `env = "exec"`. No `[providers.*]`.
  - From `git.toml`: `GH_TOKEN`.
  - From `nvim.toml`: `AVANTE_ANTHROPIC_API_KEY`.
  - From `pi.toml`: `ANTHROPIC_API_KEY`, `NVIDIA_API_KEY`.
  - References copied unchanged; none was resolved.
- **Header**: what the file is (one per source, named after it, imported by stack/fnox's
  generated config), references only, providers come from vsm (`imports.d/vsm.toml`), the
  `<CMD>__<VAR>` prefix rule with `PI__ANTHROPIC_API_KEY` as the example, and avante's own name.
- **The plan is out of date on two points** (rjayroach `fc71b9f`, before this branch):
  - `GH_TOKEN` already points at `op://rjayroach-dev/github/token`, not `op://rjayroach/…`. The
    reference was copied as it is. `vsm status`'s `private vault` row should already be `ok` for
    it; whether the item is really in rjayroach-dev is the person's check (verification 1).
  - `NVIDIA_API_KEY` is already in `pi.toml` (`op://rjayroach-dev/NVIDIA/api-key`), so it moved
    with the rest. The person still adds the item to 1Password if it isn't there.
- **Checked** in a temp HOME (every `XDG_*` and `FNOX_CONFIG_DIR` inside it), with the real fnox
  and a stub `[providers.personal]` of type `plain` (it returns the reference, so nothing is
  fetched): the shipped `rjayroach.toml` loads through `fnox.sh`'s generated config, `fnox list
  --sources` names all four, and each `get` succeeds (output discarded).

### 2. What goes

**rjayroach** (one commit):

| Layer | Removed | Left | Result |
|---|---|---|---|
| git | `home/.config/fnox/git.toml` | `home/.config/git/config` | kept, 0.1.1 → 0.1.2 |
| nvim | `home/.config/fnox/nvim.toml`, `package.yml` | nothing | layer gone |
| pi | `home/.config/fnox/pi.toml`, `package.yml` | nothing | layer gone |
| tailscale | nothing | `config.yml`, `fnox.toml` | untouched |

- **rjayroach/tailscale's `~/.config/tailscale/fnox.toml`**: left as it is (tsm is rewritten
  after this unit, `records/umbxis6sgz-tsm.md`). It still carries its own `[providers.onepass]` and
  `provider = "onepass"`, and today's tsm re-execs under `fnox exec` in that directory. That
  works while the directory's own provider is the only one named `onepass`. It is the person's
  last `onepass`.
- No `ppm remove` was run. Removing the installed layers is the person's step (below).

**`onepass` in stack and core.** Core has none (grep of the live checkout, read only), so no
core worktree. Stack, fixed (one commit, fnox 0.4.2):

| File | Was | Now |
|---|---|---|
| fnox `AGENTS.md` | layer table "package: `<package>.toml`"; "today its own `[providers.onepass]`"; vsm's providers "beside the values files' own `onepass`" | layer "source: `<source>.toml`, the values file"; `[secrets]` only, `provider = "<account>"`, no `[providers.*]`, no `depends: [fnox]`; vsm's are "the only providers the values files name"; "package file(s)" → "values file(s)" throughout; `tests/values.bats` in the layout |
| fnox `README.md` | step 2: `git.toml` with `[providers.onepass]`; the prefix example on `onepass` | step 2: `<source>/packages/fnox/…/<source>.toml`, `provider = "personal"` (the account's provider), no provider block; the prefix example on `personal`; "Providers from vsm": the only providers |
| fnox `config.toml`, `fnox.sh` | comments: `<package>.toml`, "git.toml, nvim.toml" | `<source>.toml`, the values file per source. The generated config's header comment changed too, so each machine's `$XDG_STATE_HOME/fnox/config.toml` is rewritten once at the next shell |
| fnox `tests/precedence.bats` | case 1's values file `git.toml` with `[providers.onepass]`; `default_provider = "onepass"` | `me.toml` with `[secrets]` only, `[providers.personal]` in `imports.d/vsm.toml`, the second account appended there; `default_provider = "personal"`. Same assertions |
| fnox `tests/wrap.bats` | the stub's `list` prints `provider (onepass)` | `provider (personal)` (cosmetic: the wrapper reads only names) |
| vsm `README.md` | "Today's values files keep their own `[providers.onepass]`" | these are the only providers; a values file has none |
| vsm `tests/status.bats` | `nvim.toml` with `[providers.onepass]`, the Private secret on `onepass` | no provider block, the secret on `roteoh` (the account that has Private in the fixture) |
| vsm `tests/providers.bats` | "beside a values file's onepass"; providers `onepass personal roteoh` | a values file naming `personal`, no block; providers `personal roteoh` |
| cloudflared `README.md` | `provider = "onepass"` (in `~/.config/pcm/fnox.toml`, no block) | `provider = "<account>"`, the account's name in vsm |
| git, nvim `README.md` | "`packages/<pkg>/home/.config/fnox/<pkg>.toml`" (no `onepass`, but the file this section removes) | your source's values file, `~/.config/fnox/<source>.toml` |

- **vsm's status test, a coverage change.** Before, the Private secret named `onepass`, an
  account vsm doesn't know, so the check looked in every account of the type. Now it names
  `roteoh`, the account the check resolves directly. The "unknown provider: every account" path
  has no case of its own any more. A values file naming an unknown account is now a mistake, so I
  didn't keep one; say if it should be pinned.
- stack/op runs vsm's suite against the 1password plugin, so its run picks up the two changed vsm
  tests. The fixture is the same (`backend_vault ACC1ROTEOH Private`), so it should pass there too.
  Not run here (op's suite is another agent's).

**Left, for section 3 (stack/op, being changed by another agent):**

| File | Line | What |
|---|---|---|
| `packages/op/install.sh` | 90–98 | `_op_gh_declared` and `_op_vault_from_fnox` read `~/.config/fnox/git.toml` (no `onepass`, but the file is gone after this section) |
| `packages/op/install.sh` | 244–270 | the GH_TOKEN writer: the `ppm_fail` hint (248) says `provider = "onepass"`; it writes `<source>/packages/git/home/.config/fnox/git.toml` with `[providers.onepass]` (263) and `provider = "onepass"` (267), then `ppm install <source>/git` |
| `packages/op/AGENTS.md` | 46 | invariant 4: "`provider = "onepass"`" |
| `packages/op/README.md` | 176–184 | "Per package, `<package>.toml`", the onboarding writes `git.toml`, a `[providers.onepass]` example |
| `packages/op/README.md` | 188–202 | `opm link`'s directory `fnox.toml`: `[providers.onepass]` with `vault = "lgat"`, two secrets on `onepass`; "its `[providers.onepass]` replaces the package files'" |
| `packages/op/README.md` | 211 | `fnox list` labels a named one `provider (onepass)` |
| `packages/op/README.md` | 282 | the troubleshooting row: "does not name `provider = "onepass"`" |
| `packages/op/home/.local/bin/opm` | 470–475 | `print_fnox_snippet` (the snippet opm prints for a directory): `[providers.onepass]` with `vault`, the token on `onepass` |
| `packages/op/home/.local/bin/opm` | 508–517 | `opm link`'s writer: `default_provider = "onepass"`, `[providers.onepass]` with `vault`, the token and the commented `DATABASE_URL` on `onepass` |
| `packages/op/tests/opm.bats` | 181 | `grep -q 'provider = "onepass"' fnox.toml` |
| `packages/op/package.yml` | 8 | `onepassword-cli` (the group's name: not ours, stays) |

- **opm's directory provider is not the account's provider.** It is a project-scoped provider
  with `vault = "<name>"`. If section 3 renames it to the account's name, precedence rule 3
  applies: a project's `[providers.<name>]` replaces the global provider of that name for every
  secret in the tree, the person's included. So `personal` with `vault = "lgat"` would send the
  person's `GH_TOKEN` to `op://rjayroach-dev/...` through a provider pinned to `lgat`. 1Password
  ignores `vault` when the reference is a full `op://` URI, so it may still work, but that
  depends on fnox. Section 3 should either keep a name of its own (with `account = <id>` from vsm),
  or test the rename.

**Also left and listed:**

- `packages/tailscale/home/.local/lib/tsm/prereqs.sh:37`: `tsm prereqs`'s text,
  `TS_AUTHKEY = { provider = "onepass", … }`. Only in stack/tailscale's tsm, which is rewritten
  later.
- `packages/git/tests/onboard.bats:296`: asserts op's writer output
  (`GH_TOKEN = { provider = "onepass", … }` in `packages/git/…/git.toml`). It tests stack/op's
  `install.sh` through `anfs onboard`, so it changes with section 3's writer.

**An interim hazard until section 3 lands.** After the person removes `git.toml`, op's
`_op_gh_declared` finds no `GH_TOKEN` (it reads only `~/.config/fnox/git.toml`). Run in that
state, `anfs onboard`'s 1Password `pm-github` step would write a new
`rjayroach/packages/git/home/.config/fnox/git.toml` with `[providers.onepass]`, install the layer
and commit it. Don't run the onboarding's 1Password steps between this merge and section 3.
`ppm install` of op alone doesn't run them (`post_install` doesn't onboard).

### Tests

- `tests/values.bats` (new, real fnox 1.52 in a temp HOME, `plain` stub provider, daemon off):
  1. a values file with `provider = "acct"` and no provider block resolves (`get`, `exec`)
     through a generated `imports.d/vsm.toml` in vsm's shape declaring `[providers.acct]`;
     `list --sources` names the values file;
  2. without the import it doesn't resolve;
  3. an account vsm didn't generate doesn't resolve: fnox says "Provider 'acct' not configured".
     fnox's error quotes the file's line, which is the reference, not a value;
  4. `rjayroach.toml` and `rws.toml` both load, each on its own account, and `list --sources`
     names each file;
  5. the same name in both: the first file by name wins (the glob order, Precedence 2).
- `timeout 300 bats packages/fnox/tests </dev/null`: 45/45 ok.
- `timeout 300 bats packages/vsm/tests/status.bats packages/vsm/tests/providers.bats </dev/null`:
  8/8 ok. The first run failed on status.bats case 2 with the secret on `personal`, the account
  without Private in the fixture. I moved it to `roteoh` (above).

### Commits

- rjayroach `d7bcce5`: fnox: one values file, rjayroach.toml.
- stack `7a17538`: fnox 0.4.2: one values file per source on vsm's providers.
- docs: this log.

### The person, after the merge (for sections 1–2)

1. `ppm install -s fnox rjayroach/fnox` (and `ppm install -f rjayroach/git`, which drops the
   dangling `~/.config/fnox/git.toml` link; fnox.sh skips a dangling one anyway).
2. `ppm remove rjayroach/nvim rjayroach/pi`.
3. A new shell.
4. `ls ~/.config/fnox/`: `config.toml`, `rjayroach.toml`. No `git.toml`, `nvim.toml`, `pi.toml`.
5. `fnox list --sources`: `GH_TOKEN`, `AVANTE_ANTHROPIC_API_KEY`, `ANTHROPIC_API_KEY` and
   `NVIDIA_API_KEY`, each from `~/.config/fnox/rjayroach.toml`. Names only.
6. `vsm status`: `providers ok`, `private vault ok`.
7. `gh auth status`, `pi` (Anthropic, NVIDIA), and nvim with avante still get their keys.

## Sections 3–6

Order changed by the coordinator: 4, 5 and 6 first, 3 last, after the person's decision on op's
onboarding.

### 4. fnox's cache

**What fnox 1.52 does** (docs: fnox.jdx.dev /guide/daemon and /reference/configuration; checked
in a temp HOME with a stub `op` that logs each call, every XDG_* and FNOX_CONFIG_DIR inside it;
pinned in stack `packages/fnox/tests/cache.bats`):

- **Default lifetime: none.** A value is cached until its daemon exits. `[daemon] idle_timeout`
  (fnox's default 8h, stack/fnox ships 4h) is how long a daemon with no request lives. Three
  `get`s = one provider call; `daemon status --verbose` shows the entry with IDLE LEFT and MAX
  LEFT `-`.
- **`cache_ttl`** (on `[daemon]`, a provider or a secret; the most specific wins) is sliding: each
  read restarts it. **`max_cache_ttl`** is absolute, counted from the fetch. Either expiring means
  the next read fetches. Tested with 3s/6s: reads at 0, 2, 4 s cached, 7 s fetched (max), then 4 s
  unread fetched (sliding). Both are keys fnox's 1password provider takes (its own error lists
  `vault, account, token, auth_command, daemon_cache, merge, cache_ttl, max_cache_ttl`), and the
  `plain` type too. Durations: whole numbers with s, m, h or d (`2h30m`, `1d`); `0s`, `1w`,
  `30min`, `8 h` are refused by the daemon ("invalid cache_ttl"), and then **every** call through
  the daemon fails; `--no-daemon` doesn't check them; a bare `90` is taken.
- **Why the person's daemon showed 0 entries: it was another daemon.** With `socket_scope =
  "context"` (the default), `--if-missing`, a profile or `--no-defaults` select a separate
  daemon. The wrapper runs `fnox --if-missing error get`, so its values live in that daemon;
  plain `fnox daemon status` talks to the plain one (the prompt hook's), which holds nothing of
  ours. `fnox --if-missing error daemon status --verbose` shows the wrapper's. (The person's
  machine has three daemons running: two `--if-missing error`, one `--non-interactive`. I read
  only their process list, nothing else.)
- **What fetches again** (each a cache miss, so a Touch ID wait once op's own session has
  lapsed):
  - a directory with a project `fnox.toml`: its config set has its own entries, so the first
    wrapped run in each project fetches once (back at home, the home entries are still there);
  - a changed config file (content, not mtime): every entry of that config fetches once. So does
    vsm rewriting `imports.d/vsm.toml` (the new cache lines will do it once after the merge);
  - another value of any `FNOX_*` variable of the caller (`FNOX_SHELL=zsh` vs `bash` are two
    entries); other variables (`__FNOX_SESSION`, `PWD`, `TERM_SESSION_ID`) don't count;
  - the daemon exiting (4 idle hours: overnight), `fnox daemon stop` or `clear`.
- My reading of the person's nvim wait (not reproduced): not an expiry, since nothing expires
  inside 4 idle hours. Likely a miss from the list above (another project, an edited values file),
  and 1Password's own CLI session had lapsed, so op asked again. Also: `$EDITOR` started by
  another program (git) runs the binary, not the wrapper, so it gets no key at all (fnox's
  AGENTS already says so).

**What was built** (stack `8a74449`: vsm 0.3.0, op 0.3.1, fnox 0.4.3):

- `VSM_CACHE_TTL` in vsm.env, **default `8h`**, and `VSM_MAX_CACHE_TTL`, default none. Both
  take a duration or `none`; set but empty is none.
- **Why 8h.** fnox's default is "until the daemon exits", so a lifetime can only make values go
  sooner, never later. A sliding 8h keeps everything in use for a working day (no new waits),
  and drops a value nothing has read for a working day, which bounds how long an unused key sits
  in memory. Shorter (1h, 30m) would bring back the waits the person reported. In practice it
  bites only when other secrets keep the daemon alive past its 4h idle exit.
- **Why `max_cache_ttl` is exposed:** the daemon never learns that a vault value changed, and a
  daemon in constant use never idles out, so a rotated key would stay stale indefinitely. Its
  default is none (today's behaviour). Setting it, e.g. `1d`, bounds staleness.
- Per account in `accounts.yml` (the map with `accounts:` and `ignore:`): `cache_ttl:` and
  `max_cache_ttl:` beat the settings; `none` there is no limit for that account. Checked on read
  like every key (`accounts.yml:5: cache_ttl '1w': a duration like 30m, 8h, 2h30m or 1d (s, m, h,
  d), or none`). A bad setting stops vsm naming it, never reaching fnox.
- The plugin contract: `vsm_<t>_provider <id> <cache_ttl> <max_cache_ttl>`, each empty for none;
  op's 1password plugin and the fake one write `cache_ttl = "8h"` / `max_cache_ttl = "…"`.
- The generated file's header names the settings; `vsm status`'s `providers` row: "stale, not
  what accounts.yml and VSM_CACHE_TTL, VSM_MAX_CACHE_TTL give: vsm init writes it again".
- `vsm config set|unset` of either setting writes the providers again (core's
  `anfs_config_changed` hook). It re-reads the setting unless the environment gave it.
- Not in any values file (decision 1).
- fnox: `tests/cache.bats` (5 cases, real fnox, a stub op, the daemons stopped in teardown), README
  "The cache" and a troubleshooting row, AGENTS "The cache", a comment in `config.toml`.
- **The directory hook (section 4's last bullet):** resolved in 01. The hook never fetches
  `env = "exec"` secrets; nothing to apply.

### 5. opencode's background service

Found with `opencode --help`, `opencode service --help`, `opencode serve --help`, the real
`opencode service status` (it printed the URL, nothing else), and a temp-HOME opencode 2.5.1 with
its own service. The person's service (pid 36909) was never started, stopped or restarted; its
environment was not read.

- opencode keeps the service in `$XDG_STATE_HOME/opencode/service.json`: `id`, `version`, `url`,
  `pid`, `password`. The port comes from `$XDG_CONFIG_HOME/opencode/service.json` and defaults to
  a fixed one (49374 here), so a second user-level service collides. For the temp one I set
  another port with `opencode service set port`, in the temp config.
- `opencode service set env <NAME> <value>` exists: it would put a key on disk, so not used.
- **Step 1 (config) fails.** Test: a temp-HOME config with `provider.anthropic.options.apiKey =
  "{env:STUB_KEY}"` and `baseURL` at a local stub server that logs the `x-api-key` header. A fake
  value only.
  - Service started without `STUB_KEY`, CLI run with `STUB_KEY=cli-key-FAKE`: the request
    carried no key.
  - Service restarted from a CLI with `STUB_KEY=svc-key-FAKE`: every later request carried
    `svc-key-FAKE`, whatever the CLI had, `opencode reload` included.
  - So the service resolves `{env:}` from its own environment. `{file:}` would put the key on
    disk (excluded by the plan).
- The same test proves step 2 works: `opencode service restart` run from a CLI with the keys
  gives the new service those keys.
- **Step 3 cost** (temp HOME): `opencode models` takes 60–80 ms through the service and
  470–490 ms with `--standalone`. Not needed: step 2 tells reliably by pid.

**Built: step 2** (stack `8e4ea8a`: opencode 0.2.0, fnox 0.4.4).

- `packages/opencode/home/.config/sh/10-lib/opencode.sh` defines `opencode()`. It is in `10-lib/`
  (definitions) so that it exists before `20-tools/fnox.sh` wraps the name, and fnox's wrapper
  chains to it (`_fnox_next_opencode`). Within one band, load order may not matter (core's
  rule), so it could not go in `20-tools/`.
- **A contract added to fnox.sh:** `_fnox_wrap_run` sets `_fnox_wrapping=<command>` in the subshell
  where it exported at least one value. The function acts only then. Without fnox, or with no key
  resolved (none declared, 1Password locked), it is `command opencode`: it never starts or
  records a keyless service.
- Under the wrapper, before a run that uses the service:
  - not running: `opencode service start` (it inherits the keys), and records the pid in
    `$XDG_STATE_HOME/opencode/fnox-service.pid`;
  - running with the recorded pid: nothing;
  - running with another pid (the desktop app, `command opencode`, an older shell, a reboot):
    restart under the wrapper, saying once "its background service (pid N) was not started here,
    so it has none of your keys; restarting it under fnox (a session open in it elsewhere is
    interrupted)". `opencode service status` prints only a URL, so open sessions can't be
    detected; the message always says what a restart costs;
  - `service.json` has no pid but the service runs: a warning once per shell; no restart.
- `opencode service restart` through the wrapper records the new service; `service start` records
  only a service it actually started; `service stop` drops the record. `--standalone`, `--server`,
  `-h`, `-v`, `--completions`, `serve`, `auth`, `upgrade`, `uninstall` and `help` start nothing.
- Changed keys reach the service after `opencode service restart` through the wrapper (said in
  package.yml and the fnox README). The wrapper doesn't compare keys: it would need a value
  fingerprint on disk.
- Said in: stack/opencode's package.yml comment; fnox AGENTS "Declared wraps" ("A command whose
  work runs in a long-lived service"); fnox README troubleshooting.
- Tests: `packages/opencode/tests/service.bats`, 8 cases, bash 5.2+ and `zsh -f`, through the real
  fnox.sh with a stub fnox. A stub `opencode` records the key each `service start|restart` was
  started with and writes `service.json`; every stand-in service is killed in teardown.
- **A ping-pong risk:** if the desktop app restarts the service each time it opens, each CLI run
  after that restarts it back. Not seen; the message makes it visible.

### 6. Docs

- stack/fnox README: "Your secrets: one file per source" (the layer, the link, a full example
  file with the prefix), "The cache", troubleshooting rows (the cache's daemon, opencode). Step 2
  no longer says `anfs onboard` writes `GH_TOKEN`; it says `vsm item add`.
- stack/op README and AGENTS: in section 3 below.
- stack/vsm README: `cache_ttl:` and `max_cache_ttl:` keys, "fnox's cache", `vsm config`'s row, the
  plugin contract's `provider`. The "any account of the type" example is no longer `onepass`.
- Plan: status built. The unit: decisions 1 and 5 done, 03 built.

### 3. op's onboarding, opm, the last `onepass`

**The person's decision (relayed by the coordinator, 2026-12-12): remove op's onboarding entirely,
port nothing.** Secrets setup is vsm's (`vsm init`, `vsm vault add`, `vsm item add`); onboarding is
being redesigned (anfs-dev units/onboarding.md, the coordinator's). The plan's writer (values
file, `provider = <default account>`, vsm's source resolution) was not built, and no vsm command
was added for it. A second decision: **op is plumbing, not person-facing.** Its README and AGENTS
open with that: what it installs, and what other tools use (vsm's plugin, the ssh agent config,
the token-forwarding hook). opm is deprecated until vsm's spaces. Person-facing secrets point to
vsm.

Stack `0699099` (op 0.4.0, ssh 0.1.8, git 0.1.12):

- **stack/op:**
  - `package.yml`'s `onboard:` block is gone (steps `pm`, `pm-key`, `pm-github`, `--vault`).
  - `install.sh` keeps only the sshd `AcceptEnv` hooks. Gone: `_op_ready`, `_op_gh_declared`,
    `_op_vault_from_fnox`, `_op_key_find`, `_op_gh_item_exists`, every `onboard_pm*` and the
    GH_TOKEN writer.
  - `description:` reads "1Password plumbing: the CLI, vsm's plugin, the ssh agent and token
    forwarding". It is quoted: unquoted, its `: ` made the YAML invalid, which broke every
    `anfs onboard` option read (`yq` over all package.ymls). git's suite caught it.
  - AGENTS: invariant 4 is `provider = "<account>"` / `"opm"`; a new invariant 8, "No
    onboarding steps".
  - README: "fnox configuration" rewritten. Yours: the values file on vsm's provider. A
    directory: `[providers.opm]` with `account`, and why not an account's name.
  - Troubleshooting row: no `onepass`.
- **opm link:**
  - writes `default_provider = "opm"`, `[providers.opm]` (`type`, `account = "<id>"`, `vault`) and
    every secret on `opm`;
  - the account is vsm's default, from `vsm account ls --json`: the only account, else the one
    `default: true`;
  - no vsm, or no account: no `account` line, and a warning that op uses the account signed in
    last;
  - `-n` prints the same body.
  - `opm.bats`: a `vsm` stub on PATH (the real one never runs); three link cases (the default
    account, the only one and none, `-n`).
- **stack/ssh:**
  - `key` no longer comes `after: [pm, pm-key]`;
  - `--key op` is gone (`agent, existing, local or skip`; `op` is now a usage error);
  - the key step no longer reads a key another step found.
  - ssh's own suites were not run (not in this job's set). git's `onboard.bats` runs ssh's steps.
- **stack/git:**
  - `github` comes `after: [key]`;
  - README: the token goes in the values file, the item through `vsm item add`;
  - `tests/onboard.bats`: op's stub, `OPLOG`, the `user/git` fnox link in the ppm stub and the
    three 1Password cases are gone. Cases changed: what is on offer (git and ssh: op offers
    nothing now), the order with op installed (`identity key access github repo publish`), and a
    new one: `--key op` is refused.
- **core** (worktree `~/work/secrets-03/core`, branch `secrets-03`, `87b6adc`, anfs 0.3.2):
  AGENTS.md's onboarding section and `lib/anfs/onboard.sh`'s comments no longer name op's steps;
  the options example is `--install ssh --key local`. No core code or test named them
  (`ppm/tests/manifest.bats`'s `stack/op` is a fixture of its own). Ran
  `packages/anfs/tests/onboard.bats`: 15/15.
- **Every `onepass` left, after this branch** (grep of stack, core, rjayroach):
  - `packages/op/package.yml:8`: `onepassword-cli`, the group's name (stays);
  - `packages/tailscale/home/.local/lib/tsm/prereqs.sh:37`: `tsm prereqs`'s text (left: tsm is
    rewritten in its own unit);
  - rjayroach/tailscale's `~/.config/tailscale/fnox.toml`: its own `[providers.onepass]` (left,
    the same reason; section 2 above);
  - `packages/fnox/tests/values.bats`: the grep test's own pattern. Case 6, added
    (stack `5525630`), fails on any other `onepass` in stack's packages or AGENTS.md.
  - Core: none. Logs and plans in docs keep theirs as history.
- **The interim hazard from sections 1–2 is gone:** no onboarding step writes `git.toml` any more.

### Tests (this branch, after every commit)

| Suite | Result |
|---|---|
| `timeout 400 bats packages/fnox/tests` | 51/51 (cache 5, values 6, precedence, profiles, scope, wrap, wraps) |
| `timeout 400 bats packages/vsm/tests` | 78/78 (providers 8: five new cache cases) |
| `timeout 400 bats packages/op/tests` | 54/54 (vsm's suites with the 1password plugin, opm 29, a new plugin case for the cache lines) |
| `timeout 400 bats packages/opencode/tests` | 8/8 (new) |
| `ANFS_REPO=<core> timeout 400 bats packages/git/tests` | 27/27 |
| core `packages/anfs/tests/onboard.bats` | 15/15 |

### Commits

- stack:
  - `8a74449`: 4. vsm 0.3.0, op 0.3.1, fnox 0.4.3; the cache lifetimes. fnox AGENTS also carries
    section 5's "long-lived service" note.
  - `8e4ea8a`: 5. opencode 0.2.0, fnox 0.4.4.
  - `a3a5949`: 6. fnox README.
  - `0699099`: 3. op 0.4.0, ssh 0.1.8, git 0.1.12.
  - `5525630`: the `onepass` grep case.
- core `87b6adc`: anfs 0.3.2, docs only.
- rjayroach: nothing in sections 3–6.
- docs: this log; plan and unit status.

### Deviations

- Order: 4, 5, 6, then 3 (the coordinator).
- Section 3 is not the plan's: op's onboarding was removed, not moved to the values file (the
  person). So there is no `vsm` subcommand for the source, and nothing in stack/op calls vsm's
  source resolution. opm calls `vsm account ls --json`, which runs `op account list` (no unlock).
- `max_cache_ttl` is exposed (`VSM_MAX_CACHE_TTL`, default none), for rotated values (above).
- The generated providers file is rewritten by `vsm init` and by `vsm config set|unset`. An edit
  by hand to `accounts.yml` needs `vsm init`, which `vsm status` says. Other commands don't
  regenerate it, so status can report stale.
- opencode: the plan's marker is a pid file (`fnox-service.pid`), compared with opencode's own
  `service.json` pid.
- fnox.sh gained `_fnox_wrapping` (a small contract for chained functions), and fnox's version
  went up twice on this branch (0.4.3, 0.4.4). The README commit (`a3a5949`) has no bump: docs
  only.

### Open questions

1. Should vsm regenerate a stale providers file on any command (not only `init` and `config
   set`)? Today a hand edit of `accounts.yml` or a pulled one waits for `vsm init`, and `vsm
   status` says so.
2. `idle_timeout = "4h"` (stack/fnox) ends the cache overnight and at long breaks. Raise it to
   fnox's 8h so `VSM_CACHE_TTL` decides?
3. A project directory fetches the person's keys once more (its own cache entries). Acceptable,
   or worth `share_across_commands`/`socket_scope = "user"` (fnox options, not tried)?
4. opencode and the desktop app: if the app restarts the service on open, the two will take
   turns restarting it. Watch for the message; if it repeats, the fallback is `--standalone` for
   CLI runs (about +0.4 s per run).
5. ssh's suites (`packages/ssh/tests`) were not run here: its `install.sh` changed only in the
   onboarding key step, which git's `onboard.bats` covers.

### The person, after the merge: all of 03

1. 1Password: `GH_TOKEN`'s item is at `rjayroach-dev/github` (or `vsm vault add rjayroach`), and
   the NVIDIA item is at `rjayroach-dev/NVIDIA` (field `api-key`).
2. `ppm install -s fnox vsm op git opencode rjayroach/fnox`.
3. `ppm install -f rjayroach/git`: drops the dangling `~/.config/fnox/git.toml` link.
4. `ppm remove rjayroach/nvim rjayroach/pi`.
5. `vsm status`: `providers` says stale (the new cache lines). Then `vsm init`, which offers no new
   account and writes them; `vsm status` again: `providers ok`. To change the lifetime:
   `vsm config set VSM_CACHE_TTL=4h`, which writes them too.
6. A new shell. Then `opencode service restart` once, through the wrapper, so the service has
   your keys and is recorded.
7. Checks:
   - `ls ~/.config/fnox/`: `config.toml`, `rjayroach.toml`, nothing else;
   - `fnox list --sources`: `GH_TOKEN`, `AVANTE_ANTHROPIC_API_KEY`, `ANTHROPIC_API_KEY`,
     `NVIDIA_API_KEY`, each from `~/.config/fnox/rjayroach.toml` (names only);
   - `grep -A4 'providers.personal' ~/.local/state/fnox/imports.d/vsm.toml`: `cache_ttl = "8h"`;
   - `vsm status`: all `ok` (no `private vault` rows);
   - `gh auth status`; `pi` with Anthropic and NVIDIA; nvim with avante;
   - `opencode models`: Anthropic and NVIDIA models are listed. Then `command opencode service
     restart` (a keyless service), then `opencode models` again: it says it restarts the service
     under fnox, once, and the models are back;
   - `fnox --if-missing error daemon status --verbose`: the wrapped commands' entries (names and
     timers, `IDLE LEFT` counting down from 8h);
   - open nvim twice ten minutes apart in the same directory: the second doesn't wait. In a
     project with its own `fnox.toml` the first open there fetches once (expected).
8. `opm link <scope> -n` in a scratch directory: `[providers.opm]` with `account = "<your default
   account's uuid>"`.
9. `anfs onboard --check`: no `pm`, `pm-key`, `pm-github` rows.
