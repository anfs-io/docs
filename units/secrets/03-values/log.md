---
plan: secrets/03-values
branch: secrets-03 (stack, rjayroach, docs)
date: 2026-12-12
---

# Log: secrets/03-values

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
  after this unit, `units/tsm.md`). It still carries its own `[providers.onepass]` and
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
