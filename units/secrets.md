---
objective: A tool's secrets reach it by convention. stack/fnox owns the provider and the wrapping, a package declares what its tool reads, and the person's source holds only the values
status: decided 2026-12-12 with the person; plans to write
---

# secrets

From the person's questions on 2026-12-12, while getting Pi and OpenCode to work with Anthropic and
NVIDIA keys. Today the fnox model (stack/fnox's AGENTS.md, "The secrets model") works, but every
secret costs hand-written glue in three places:

- **A provider block in every file.** Every `~/.config/fnox/<package>.toml` (`git.toml`, `nvim.toml`,
  `pi.toml`) repeats the same `[providers.onepass]` block.
- **A snippet per wrapped tool.** Each one is a `<pkg>-secrets.sh` (stack/git, stack/nvim,
  stack/pi) holding `_x() { fnox_wrap <cmd> VAR; }; anfs_on fnox.loaded _x`. The variables are
  fixed when the wrapper is made, and a second `fnox_wrap` of the same command is ignored, so
  another package can't add a variable.
- **A package in the person's source that holds only a toml file.** `rjayroach/pi` is one.

On top of that, one name means one value across the merged config. There is no way to give pi and
opencode different `ANTHROPIC_API_KEY`s.

## Decisions (with the person, 2026-12-12)

1. **The providers come from the person's accounts** (revised 2026-12-12, with `units/vsm.md`).
   Each account in vsm's `accounts.yml` becomes `[providers.<account>]` of its type: 1Password
   with `account = "<id>"`, and later Bitwarden or KeePass. vsm generates them, and stack/fnox's
   generated config imports them. Secrets name `provider = "<account>"`. There is no fixed
   `onepass`, and no provider block in any values file. (First decided as one `onepass` in
   stack/fnox's `config.toml`. A 1Password account per provider, and backends other than
   1Password, made it per account.)
2. **A package declares what its tool reads**, in `package.yml`:

   ```yaml
   meta:
     fnox:
       wrap:
         pi: [ANTHROPIC_API_KEY, NVIDIA_API_KEY, OPENAI_API_KEY]
   ```

   It lists everything the tool can read, not only what this person has. A variable that no file
   declares is skipped quietly (today's behaviour), so the person only ever edits values.
3. **stack/fnox does the wrapping.**
   - It registers a ppm callback (`anfs_callback_register ppm`, on `package.installed` and
     `package.removed`).
   - The callback keeps one generated file, `$XDG_STATE_HOME/fnox/wraps`, one line per command:
     `pi ANTHROPIC_API_KEY NVIDIA_API_KEY …`.
   - `fnox.sh` reads it at shell start and wraps each command. It parses no YAML at shell start.
   - Two packages declaring the same command add up.
   - Every `<pkg>-secrets.sh` and its `anfs_on fnox.loaded` line goes.
4. **A per-command value by prefix.** For command `pi` and variable `ANTHROPIC_API_KEY`, the wrapper
   uses `PI_ANTHROPIC_API_KEY` if a file declares it, else `ANTHROPIC_API_KEY`. Either way it exports
   the result as `ANTHROPIC_API_KEY`. Shared by default; one more entry separates one tool.
5. **One values file per source**: `~/.config/fnox/<source>.toml` (`rjayroach.toml`, `rws.toml`),
   shipped by that source's layer of the fnox package (`rjayroach/packages/fnox`).
   - It is named after the source, so two sources never replace each other's file.
   - A secret for a tool that isn't installed costs nothing: nothing asks for it.
   - Packages like `rjayroach/pi` that exist only to hold a toml go away.
6. **A project's secrets stay in its `fnox.toml`** (the project layer), never in the person's file.
   ssh is deferred (`units/vsm.md`, decision 9). Until then `OP_SERVICE_ACCOUNT_TOKEN` stays per
   directory, `env = false`, out of argv.

## To settle in plan 01, before anything is built on it

- **Two docs disagree about provider resolution.** stack/op's README and AGENTS (invariant 4) say a
  bare `{ value = "op://…" }` resolves through 1Password even when a second provider is configured.
  stack/fnox's AGENTS says it then resolves through neither ("not found", exit 0). Test fnox and
  correct the one that's wrong.
- **The same name in two places.** One source per OS user means one values file, but a name can
  still be in the person's file and a project's `fnox.toml`. stack/op's README says the directory's
  file wins: test it, and the order between two imported files, and write the rule down.
- **A project's provider of the same name.** opm's `link` wrote `[providers.onepass]` with
  `vault = "<scope>"` into project files. Does a project file's provider of the same name as an
  account's replace it for every secret, the person's included? If so, project files never declare
  an account's provider name (the vsm unit applies it, with spaces).
- **Prefix names:** a command like `claude-code` or `git-account` becomes `CLAUDE_CODE_…` (upper
  case, any non-alphanumeric to `_`). Check that no tool already reads a variable of that shape for
  something else.
- **Onboarding:** `fnox --config <file>` alone, before any shell has run `fnox.sh`. That was the
  reason for self-contained files. It now uses the generated config, or the onboarding step
  generates it first.
- **Where working secrets live.** Not in Private, Personal or a vault shared with people: in the
  person's dev and ops vaults (`units/vsm.md`, decision 7), which a service account can read. The
  avante key in Private today resolves on this Mac only; it moves.

## Checked (2026-12-12)

- fnox 1.52's `1password` provider takes `vault`, `account`, `token`, `auth_command` and cache
  settings, and passes `account` to `op --account`. A key fnox doesn't know is an error ("unknown
  field"), so nothing of ours goes in fnox's toml.
- `op` with the desktop integration sees every account signed in to the app. Without `--account`
  or `OP_ACCOUNT`, it uses the one signed in last. `op://` references name no account.

## Plans

1. `01-contract`: settle the questions above, with tests against the real fnox where they're
   about fnox (no 1Password: a stub provider or fnox's plain-value provider). Then:
   - stack/fnox's generated config imports vsm's generated providers file when there is one; until
     vsm exists, the values files keep their provider blocks (03 and vsm's first plan remove them);
   - `fnox_wrap` gets the prefix lookup, and a second wrap of a command adds its variables;
   - the fnox and op AGENTS and READMEs say the same thing.
2. `02-declared`:
   - the `meta.fnox.wrap` key (ppm's package.yml docs, the validator if it checks `meta`);
   - stack/fnox's callback and the `wraps` file, rebuilt from every installed package when stack/fnox
     itself is installed;
   - git, nvim and pi move to declarations, and opencode gets one;
   - every `*-secrets.sh` goes.
3. `03-values`:
   - `rjayroach/packages/fnox` with `rjayroach.toml`, which takes `git.toml`, `nvim.toml` and
     `pi.toml`; `rjayroach/pi` and any other toml-only package goes;
   - op's onboarding steps write there;
   - the person's NVIDIA and per-tool keys go in it, the person adding the `op://` references.

After the merge, the person: a new shell, then `pi` and `opencode` against Anthropic and NVIDIA, and
`gh` and nvim as before.

## Related

- `units/vsm.md`: vsm, the generic tool on this contract, after 01.
- `adr/op-001-remote-credential-forwarding.md`: what crosses ssh (the token only); unchanged.
