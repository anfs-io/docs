---
type: unit
objective: "A tool's secrets reach it by convention. stack/fnox owns the provider and the wrapping, a package declares what its tool reads, and the person's source holds only the values"
state: active
id: 9s74kxc69o
name: secrets
created_at: "2026-12-12T14:59:42+08:00"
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

1. **Done (03). The providers come from the person's accounts** (revised 2026-12-12, with `records/dzgujhsh3o-vsm.md`). <!-- id: ix76xiqlj3 -->
   Each account in vsm's `accounts.yml` becomes `[providers.<account>]` of its type: 1Password
   with `account = "<id>"`, and later Bitwarden or KeePass. vsm generates them, and stack/fnox's
   generated config imports them. Secrets name `provider = "<account>"`. There is no fixed
   `onepass`, and no provider block in any values file. (First decided as one `onepass` in
   stack/fnox's `config.toml`. A 1Password account per provider, and backends other than
   1Password, made it per account.)
2. **A package declares what its tool reads**, in `package.yml`: <!-- id: lkymzqfah9 -->

   ```yaml
   meta:
     fnox:
       wrap:
         pi: [ANTHROPIC_API_KEY, NVIDIA_API_KEY, OPENAI_API_KEY]
   ```

   It lists everything the tool can read, not only what this person has. A variable that no file
   declares is skipped quietly (today's behaviour), so the person only ever edits values.
3. **stack/fnox does the wrapping.** Done in 02 (`../items/anfs-rut0-declared.log.md`). <!-- id: n24mhuwvig -->
   - It registers a ppm callback (`anfs_callback_register ppm`, on `package.installed` and
     `package.removed`).
   - The callback keeps one generated file, `$XDG_STATE_HOME/fnox/wraps`, one line per command:
     `pi ANTHROPIC_API_KEY NVIDIA_API_KEY …`.
   - `fnox.sh` reads it at shell start and wraps each command. It parses no YAML at shell start.
   - Two packages declaring the same command add up.
   - Every `<pkg>-secrets.sh` and its `anfs_on fnox.loaded` line goes.
4. **A per-command value by prefix.** For command `pi` and variable `ANTHROPIC_API_KEY`, the wrapper <!-- id: c5d8lgd74s -->
   uses `PI__ANTHROPIC_API_KEY` if a file declares it, else `ANTHROPIC_API_KEY`. Either way it exports
   the result as `ANTHROPIC_API_KEY`. Shared by default; one more entry separates one tool. The
   double underscore marks the name as ours (revised 2026-12-12 from one underscore: avante reads
   its own `AVANTE_ANTHROPIC_API_KEY`). A project's value beats the person's prefixed one inside
   the project.
5. **One values file, a standard name: `~/.config/fnox/secrets.toml`** (revised with the person, <!-- id: ut5h2yolqi -->
   2026-12-12, built in vsm/04 section 0): one source per OS user (RWS is its own user), so the
   file needn't be named after the source; several sources exist only while anfs is in
   development, and then layering decides (a higher source's file replaces a lower one's whole).
   Was, as built in 03: **One values file per source**: `~/.config/fnox/<source>.toml` (`rjayroach.toml`, `rws.toml`),
   shipped by that source's layer of the fnox package (`rjayroach/packages/fnox`).
   - It is named after the source, so two sources never replace each other's file.
   - A secret for a tool that isn't installed costs nothing: nothing asks for it.
   - Packages like `rjayroach/pi` that exist only to hold a toml go away.
6. **A project's secrets stay in its `fnox.toml`** (the project layer), never in the person's file. <!-- id: ndx97wlxlp -->
   ssh is deferred (`records/dzgujhsh3o-vsm.md`, decision 9). Until then `OP_SERVICE_ACCOUNT_TOKEN` stays per
   directory, `env = false`, out of argv.

## What plan 01 settles

Its plan, `../items/anfs-ebue-contract.md`, has the detail:
- fnox's precedence, tested and written down: a secret with no provider, the same name in two
  places, a project's provider of an account's name (recorded only);
- the prefix against a project's value (the most specific scope wins first, then the prefix);
- onboarding without a shell;
- `fnox_wrap`: the per-command prefix `<CMD>__<VAR>` (a double underscore), wrapping more than once,
  and the cost.

"Where working secrets live" is a rule (`records/dzgujhsh3o-vsm.md`, decision 7). Moving the avante key out of
Private is the person's, in 03.

## Checked (2026-12-12)

- fnox 1.52's `1password` provider takes `vault`, `account`, `token`, `auth_command` and cache
  settings, and passes `account` to `op --account`. A key fnox doesn't know is an error ("unknown
  field"), so nothing of ours goes in fnox's toml.
- `op` with the desktop integration sees every account signed in to the app. Without `--account`
  or `OP_ACCOUNT`, it uses the one signed in last. `op://` references name no account.

## Plans

Order (with the person, 2026-12-12): vsm/01 and vsm/02 first (the accounts, the vaults, the
1Password plugin: credentials have a place before fnox uses them), then 01–03 here, then vsm/03
(`vsm secret`, which writes this unit's format).

1. `01-contract`: built. fnox's precedence written down, and `fnox_wrap` with the prefix and with
   wrapping more than once.
2. `02-declared`: built. `meta.fnox.wrap`, the ppm callback and `$XDG_STATE_HOME/fnox/wraps`;
   git, nvim, pi and opencode declare; no `*-secrets.sh` left; mise's file is `fnox-tool.toml`.
   - the `meta.fnox.wrap` key (ppm's package.yml docs, the validator if it checks `meta`);
   - stack/fnox's callback and the `wraps` file, rebuilt from every installed package when stack/fnox
     itself is installed;
   - git, nvim and pi move to declarations, and opencode gets one;
   - every `*-secrets.sh` goes.
3. `03-values`: built (`../items/anfs-u8k0-values.log.md`). `rjayroach.toml`, the toml-only layers gone,
   fnox's cache lifetimes from vsm (`VSM_CACHE_TTL`, an account's `cache_ttl:`), opencode's
   service started under the wrapper. op's onboarding steps were removed, not moved (the person:
   secrets setup is vsm's, onboarding is being redesigned).
   - `rjayroach/packages/fnox` with `rjayroach.toml`, which takes `git.toml`, `nvim.toml` and
     `pi.toml`; `rjayroach/pi` and any other toml-only package goes;
   - op's onboarding steps write there (not built: removed instead);
   - the person's NVIDIA and per-tool keys go in it, the person adding the `op://` references.

After the merge, the person: a new shell, then `pi` and `opencode` against Anthropic and NVIDIA, and
`gh` and nvim as before.

4. `04-simplify` (draft, 2026-12-12): a review, after Bitwarden (vsm/05), tsm and remote-agents
   are built: keep the config chain flexible as built, or a static fnox config (`secrets.toml`, vsm's
   providers, an optional `local.toml`) with no generation at shell start.

## Related

- `records/dzgujhsh3o-vsm.md`: vsm, the generic tool on this contract, after 01.
- `records/fnes4st9ev-op-001-remote-credential-forwarding.md`: what crosses ssh (the token only); unchanged.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-0pj3](anfs-0pj3-fnox-on-openbao-the-vault-provider-with.md) plan, ready: fnox on OpenBao: the vault provider with bao, AppRole login, cim's Proxmox token moved in
- [anfs-2ee4](anfs-2ee4-tofu-state-encryption-on-openbao-transit.md) plan, ready: Tofu state encryption on OpenBao transit: a key per cim site, per ctm tenant; break-glass
- [anfs-1sw5](anfs-1sw5-simplify.md) plan, draft: simplify, or keep flexible (a review)
- [anfs-c3tc](anfs-c3tc-agent-credentials-by-proxy-vms-get.md) plan, draft: Agent credentials by proxy: VMs get placeholders, the host injects the real values
- [anfs-j9te](anfs-j9te-openbao-in-production-the-key-from.md) plan, draft: OpenBao in production: the key from 1Password, recovery keys, restore drill, audit
- [anfs-qnx7](anfs-qnx7-vsm-openbao-plugin-a-vault-is-a-kv-v2.md) plan, draft: vsm openbao plugin (a vault is a KV v2 mount)
- [anfs-ftkl4](anfs-ftkl4-vsm-redesigned-for-three-actors-a-fleet.md) plan, draft: vsm redesigned for three actors: a fleet owner, an individual with a laptop and a phone, an end user
- [anfs-c1lgf](anfs-c1lgf-secrets-out-of-transcripts-harnesses.md) task, draft: Secrets out of transcripts: harnesses' transcripts, the event log and reports never hold a secret
- [anfs-y6ptp](anfs-y6ptp-vsm-s-accounts-yml-and-vaults-yml-are.md) bug, draft: vsm's accounts.yml and vaults.yml are tracked in rjayroach's .anfs, against their header
- [anfs-zud2s](anfs-zud2s-git-over-https-as-an-organisation-s.md) plan, draft: Git over https as an organisation's GitHub App: a credential helper minting installation tokens
- [anfs-n5phd](anfs-n5phd-security-review-before-opening-night-a.md) task, draft: Security review before opening night: a full audit, our own credential mechanisms above all
- [anfs-ebue](anfs-ebue-contract.md) plan, done: fnox's precedence, written down, and `fnox_wrap` with a per-command prefix
- [anfs-rut0](anfs-rut0-declared.md) plan, done: declared wraps
- [anfs-u8k0](anfs-u8k0-values.md) plan, done: one values file per source
- [anfs-dzje](anfs-dzje-one-gh-token-helper-that-follows-fnox-s.md) bug, done: One gh-token helper that follows fnox's prefix rule (GH__GH_TOKEN)
- [anfs-avta](anfs-avta-evaluate-openbao-and-alternatives-as.md) plan, done: Evaluate: OpenBao (and alternatives) as anfs's machine-secrets store (incorporate)
- [anfs-dnae](anfs-dnae-openbao-on-node2-stack-openbao-the-pcm.md) plan, done: OpenBao on node2: stack/openbao, the pcm container (Raft, static seal, self-init), TLS
- [anfs-mrzy0](anfs-mrzy0-secrets-by-whose-they-are-an.md) plan, done: Secrets by whose they are: an organisation's in a store it owns, never the person's vault
- [anfs-vjo8e](anfs-vjo8e-gitleaks-in-every-repository-s-pre.md) task, done: gitleaks in every repository's pre-commit hook: staged changes only
- [anfs-dximz](anfs-dximz-every-machine-brings-anfs-gitleaks-so.md) task, done: Every machine brings anfs/gitleaks, so its pre-commit piece runs everywhere
- [anfs-92t8](anfs-92t8-cim-the-secrets-contract-site-key-from.md) plan, dropped: cim: the secrets contract (site key from the vault, created credentials recreated and stored) (G7)
<!-- /dsm:items -->
