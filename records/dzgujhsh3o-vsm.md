---
type: unit
objective: "vsm manages the person's secrets for anfs's fnox setup, across any backend (1Password now; Bitwarden and KeePass later) through a plugin per backend. It knows the accounts, the vaults and the rules, so nobody hand-writes a provider block, a secret reference or a vault policy"
state: active
id: dzgujhsh3o
name: vsm
created_at: "2026-12-12T16:20:04+08:00"
---

# vsm

The vault and secrets manager. Decided with the person on 2026-12-12, replacing the plan to rewrite
stack/1password's `opm`. Today's opm (526 lines) "was written from a different perspective than what we
have designed recently". It manages a scope's 1Password vault, service account and token, and
writes a directory's `fnox.toml`. It knows nothing about the person's own secrets or any backend
but 1Password. fnox is already multi-provider, so the tool on top of it is too.

## Decisions (with the person, 2026-12-12)

1. **vsm is generic, with a plugin per backend.** <!-- id: o0ej1304w0 -->
   - **vsm** is its own stack package, depending on fnox. It owns the registry, the rules, the
     commands, writing the person's fnox values file, and fnox's provider blocks.
   - **A backend's plugin** is shipped by that backend's package, in `~/.local/lib/vsm.d/<type>/`
     (stack AGENTS.md's convention for a package that extends a tool). stack/1password ships `1password`.
     stack/bitwarden and stack/keepass would ship theirs later, with no change to vsm.
   - stack/1password stays 1Password's package: the CLI, the ssh agent, the token forwarding. What opm
     knows about 1Password moves into the plugin. opm stays, deprecated, until vsm's spaces replace
     its scope lifecycle (the person's existing service accounts), and then goes.
2. **The user scope first.** A solid user-scoped design and build comes before spaces (today's <!-- id: pnawcg9p03 -->
   scope lifecycle) and before ssh (decision 9).
3. **vsm's own files, in its own directory:** `~/.config/anfs/tools/vsm/accounts.yml` and `vaults.yml`, from one <!-- id: wo9pp1b622 -->
   source per OS user. That source's layer of stack/vsm ships them (`rjayroach/packages/vsm/`). A
   second organisation (RWS) is a separate OS user on the host, with its own `~/.config` and
   sources. vsm finds the source to write to by following the `vaults.yml` link to its checkout.

   ```yaml
   # accounts.yml
   - name: roteoh                 # the short name: --account roteoh; also the fnox provider's name
     type: 1password              # the plugin
     id: <account uuid>           # what the plugin passes to op --account (unique; the url is not)
     url: roteoh.1password.com    # for people
     remote: true                 # it can have service accounts, from the plugin
     default: true
   ```

   ```yaml
   # vaults.yml
   - name: rjayroach-dev
     account: roteoh              # may be left out when there is one account; its type is the account's
     kind: user                   # user | space (later)
     purpose: dev                 # dev | ops
     # a type's own fields: bitwarden `collection`, keepass `database`, ...
   ```

   - A vault is "a place secrets live" for any backend: a 1Password vault, a Bitwarden collection,
     a KeePass database.
   - vsm shows only what these files declare: a subset of what the person really has.
   - Account selection: the one account, else `default: true`, else `--account` or `VSM_ACCOUNT`.
4. **vsm always names the account to the backend** (`op --account <id>` for 1Password). Two <!-- id: fe4h3y5opd -->
   accounts can have vaults of the same name, and `op://vault/item/field` names no account; without
   it, op uses whichever account was signed in last. Checked: fnox 1.52's `1password` provider takes
   `account` (and `vault`, `token`, ...), and rejects keys it doesn't know.
5. **`vsm init` writes `accounts.yml` from the backend.** <!-- id: i1cj0873wy -->
   - It asks each plugin for the accounts it can see (`op account list`). For each one it asks:
     add it? under what short name (the address's first label, or asked for `my.1password.com`)?
     Then which is the default.
   - It records whether an account can have remote identities from the plugin (`op account get`'s
     plan type, one Touch ID). It doesn't ask the person.
   - Run again, it offers new accounts and keeps the entries it has.
   - Without a terminal: `vsm init --add roteoh,personal --default roteoh`.
6. **fnox's providers come from the accounts.** Each account becomes `[providers.<name>]` of its type <!-- id: 0750mjnkv9 -->
   with the plugin's fields (`account = "<id>"` for 1Password). vsm writes them to a generated file
   in its state directory, which stack/fnox's generated config imports. Secrets name
   `provider = "<account>"`. That replaces secrets' fixed `onepass` (`records/9s74kxc69o-secrets.md`, decision 1).
   **Amended for a type whose reference names no vault** (Bitwarden; vsm/05's decided 6,
   2026-12-15): its plugin says `vault_provider`, and each declared vault of it becomes
   `[providers.<account>-<vault>]` (its `collection` from `vaults.yml`), which its secrets name.
7. **Working secrets never live in Private, Personal or a vault shared with people.** They go in the <!-- id: 9q74cmj703 -->
   person's dev and ops vaults, which a remote identity can read and nobody else is given.
   - vsm creates those vaults and holds to this rule: it refuses a secret whose reference is in
     Private or Personal, and `vsm installation validate` lists the ones already there (avante's key).
   - Private keeps only items the person reads themselves, such as service-account tokens.
8. **The backend can't always tag a vault** (1Password: name, description, icon, travel mode; op <!-- id: hccshs35ep -->
   2.39). So `vaults.yml` is the authority for a vault's kind and purpose. The plugin stamps
   what the backend shows (1Password's description: `anfs: user, dev`), and `vault ls` reports a
   missing stamp.
9. **ssh is deferred** until the user and space scopes of fnox and vsm are settled. The direction <!-- id: px8khmarag -->
   recorded for then: which token a host gets is mapped by host (`ssh -G` resolves user and host; a
   map from the person's source; most specific match wins), not by directory. Still one token per
   connection (ADR op-001). Until then, `op-ssh.sh` and the sshd drop-in stay as they are.
10. **Rules that hold in every plugin:** nothing secret in argv; plan and confirm before changing <!-- id: w7cf2ys5ov -->
    anything (`--yes`, `--dry-run`). The 1Password plugin keeps op's own: `env -u
    OP_SERVICE_ACCOUNT_TOKEN` when it runs `op`; the tag as the item index; rotate creates the new
    account before revoking the old.

11. **A feature lives where the backend can do it** (with the person, 2026-12-12). <!-- id: oqi1wezxhx -->
    - A plugin declares what its backend does natively (`<type>_capabilities`: `vault_tags`,
      `remote_identity`, ...). Where it can, the plugin implements the feature natively.
    - Where a backend can't, vsm implements the feature once, generically, keeping what it needs in
      its own YAML.
    - anfs's own attributes (kind, purpose, the default account) are always kept in vsm's YAML.
      A plugin whose backend can show them (a description stamp, a tag) mirrors them there, never
      the other way round, so there is one source of truth (decision 8 is the first case).
    - A feature that can't be done generically (remote identities on KeePass) is reported as
      unsupported for that type, not imitated.

12. **`vsm item`, beside `vsm secret`** (with the person, 2026-12-12). An item is the backend's <!-- id: hff06sdpuu -->
    object in a vault; a secret is the fnox variable a command gets. vsm never reads a value (fnox
    and the backend do): it lists names and field names, and cross-checks items against the fnox
    references (vsm's own work, decision 11). The plugin lists, creates and moves items.

13. **A backend's package is plumbing** (with the person, 2026-12-12). stack/1password installs and <!-- id: a8w911bfrs -->
    configures the 1Password CLI and provides what other tools use: vsm's plugin, the 1Password ssh
    agent config, the ssh hook that forwards a service-account token. Nothing person-facing: no
    onboarding steps (removed in secrets/03), and secrets setup is vsm's. opm stays only as
    deprecated until vsm's spaces. A later backend's package (Bitwarden, KeePass) is the same.

## The plugin contract (first sketch)

Bash functions per type, sourced from `~/.local/lib/vsm.d/<type>/`:

| Function | Does |
| --- | --- |
| `<type>_capabilities` | what the backend does natively (decision 11) |
| `<type>_accounts` | the accounts the backend can see, for `init` |
| `<type>_account_info <id>` | its plan: whether it can have remote identities |
| `<type>_vault_list\|create\|stamp` | the places secrets live |
| `<type>_item_list <account> <vault>` | the items: name, id, field names, updated; never values |
| `<type>_item_create\|exists` | a secret's item, its value never in argv |
| `<type>_item_move <account> <item> <from> <to>` | moves an item between vaults (a backend without a native move: create then delete, in the plugin) |
| `<type>_ref <vault> <item> [field]` | how a secret's reference is written (`op://…`) |
| `<type>_provider <account>` | the fnox provider block's fields |
| `<type>_remote_*` (optional, later) | remote identities: service accounts, machine accounts. A type without them says so |

## The user-scoped commands (first sketch)

| Command | Does |
| --- | --- |
| `vsm init [--source S]` | `accounts.yml` from the backends (decision 5); the first time, creates the files in the source's `vsm` package and says to `ppm install` it |
| `vsm account ls` | the accounts: name, type, url, remote, default, signed in |
| `vsm vault ls` | the vaults: `vault`, `account`, `type`, `kind`, `purpose`, `status` (`ok`, `missing`, `unstamped`, `unknown account`) |
| `vsm vault create <name>` | makes a declared vault, stamped |
| `vsm vault add <name> --purpose dev\|ops [--account A]` | adds the entry to `vaults.yml`, then creates it |
| `vsm secret add NAME [--for CMD] [--vault V]` | the item in the vault, and its declaration in the person's fnox values file (`records/9s74kxc69o-secrets.md`); `--for` writes the per-command name (`PI__ANTHROPIC_API_KEY`) |
| `vsm secret ls` | what is declared, where, and whether it resolves |
| `vsm item ls [VAULT]` | the items in the declared vaults, across accounts: `item`, `status`, `vault`, `fields` (names only), `updated`, `used by` (`pi: ANTHROPIC_API_KEY`, from the fnox files). Status `ok`, `unused` (nothing references it); a reference to no item shows as `missing` |
| `vsm item add NAME --vault V` | creates the item, the value from a hidden prompt or stdin, never argv |
| `vsm item mv ITEM --to V` | moves it between declared vaults and rewrites the references to it in the fnox files (the step the person did by hand on 2026-12-12, from Private to rjayroach-dev) |
| `vsm secret validate`, `vsm installation validate`, `vsm status` | the rules (7) and unresolved secrets (validate); the accounts and unstamped vaults (status) |

`item` and `secret` are the two ends of one link (decision 12): the thing in the vault, and the
variable a command gets. `vsm item ls` and `vsm secret ls` each show the other end.

Later: spaces (a space's vaults and remote identity, via wsm's space list); the person's remote
identity; ssh (9).

**For spaces, consider fnox profiles** (noted with the person, 2026-12-12). A fnox profile is a
named set of secrets that overrides the default set (`[profiles.<name>.secrets]`, chosen with
`fnox exec --profile <name>` or `FNOX_PROFILE`), falling back to the defaults for names it doesn't
define. It is fnox's own way to switch environments (a space's `dev` and `ops`, or staging and
prod). secrets/01 tested it for per-command values and rejected it there: a profile no file
defines is an error, and a named profile beats a project's `fnox.toml` (`records/anfs-ebue-contract.log.md`,
section 0, and `packages/fnox/tests/profiles.bats`). Neither stops its use for environments,
where the profile is chosen on purpose. So per-command values use the `<CMD>__<VAR>` prefix and
profiles stay free for this.

## Open questions

1. **Writing into the source checkout.** vsm edits `vaults.yml` and the fnox values file in the
   source's git checkout. Recommended: it says what to commit and doesn't commit itself;
   `vsm validate` lists declarations not yet committed.
2. **Input modes:** keep a wizard and a prompt mode, as opm has? Deferred by the person until the
   user design is settled.
3. **Expiring remote identities** (`--expires-in`; ADR op-001's revision): deferred likewise.
4. **Tool compliance:** check against `records/hrm27yxj8v-tool-compliance-review.md`.

## Plans

Order (with the person, 2026-12-12): 01 and 02 first, since credentials need a place before fnox
uses them. Then `records/9s74kxc69o-secrets.md` 01–03, then 04 here (03 first, 2026-12-12: it needs nothing
from secrets/03).

1. `01-core` (ready) — **vsm core with the user scope:** the files, `init`, `account`, `vault` and `status`, the plugin
   contract, the generated fnox providers. Tested against a stub plugin.
2. `02-1password` (ready) — **The 1Password plugin, in stack/1password:** what opm knows about 1Password
   moves there; opm stays, deprecated, until spaces.
3. `03-item` (built) — **`vsm item ls|add|mv`** (decision 12) with the plugin's `item_list`,
   `item_create` and `item_move`; `status` checks references to undeclared vaults (`--dir` for a
   project); 01/02's open questions closed (`ignore:` for declined accounts, yq not jq). Split from
   the old 03 (with the person, 2026-12-12): nothing here needs the values-file layout.
4. `04-secret` (built, not merged; `04-secret/log.md`) — `vsm secret add|ls`, writing and reading
   the fnox values file, now `~/.config/fnox/secrets.toml` (`records/9s74kxc69o-secrets.md` decision 5,
   revised); any vsm command writes stale fnox providers; fnox's `idle_timeout` 8h, paired with
   `VSM_CACHE_TTL`. stack/vsm 0.4.0, stack/fnox 0.4.6, rjayroach/fnox 0.1.1.
5. `05-bitwarden` (draft, 2026-12-12) — a second backend: `stack/bitwarden` (plumbing) with vsm's
   plugin, against bitwarden.com (no self-hosting: the person, 2026-12-12); how vaults and
   remote identities map. Its questions first.
6. `06-trace` (draft, 2026-12-12) — `vsm secret trace NAME --for CMD`: the chain walked (wrapper,
   name, file, reference, account, item, what the command received as a fingerprint, the cache),
   `--expect` from stdin. Not a blocker for anything else.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-wlms](anfs-wlms-secret.md) plan, ready: vsm secret, and secrets/03's follow-ups
- [anfs-qxvzc](anfs-qxvzc-vsm-after-writing-the-providers-file.md) bug, ready: vsm: after writing the providers file, fnox's imports list is stale until a new shell
- [anfs-zp6a](anfs-zp6a-trace.md) plan, draft: vsm secret trace
- [anfs-xx79](anfs-xx79-upstream-fnox-the-bitwarden-session-in.md) idea, draft: Upstream (fnox): the Bitwarden session in bw's argv
- [anfs-zq6a](anfs-zq6a-vsm-05-s-leftovers-bitwarden.md) idea, draft: vsm/05's leftovers (Bitwarden)
- [anfs-3ycw0](anfs-3ycw0-vsm-setup-fails-on-the-bitwarden-backend.md) bug, draft: vsm setup fails on the Bitwarden backend after the renames
- [anfs-w3poj](anfs-w3poj-gam-a-command-on-path-written-back.md) bug, draft: gam: a command on PATH, written-back credentials kept, profiles (roteoh's GAM7 eval)
- [anfs-oju4](anfs-oju4-op-ssh-hook-bats-4-tests-fail-ssh-zsh.md) bug, done: op/ssh-hook.bats: 4 tests fail, ssh.zsh calls zcomp which zsh -f lacks
- [anfs-51nf](anfs-51nf-1password.md) plan, done: the 1Password plugin, in stack/op
- [anfs-yp0x](anfs-yp0x-core.md) plan, done: vsm's core, user scope, against a stub plugin
- [anfs-d2h7](anfs-d2h7-item.md) plan, done: vsm item, and 01/02's open questions
- [anfs-i8o2](anfs-i8o2-bitwarden.md) plan, done: Bitwarden, a second backend
- [anfs-1whd](anfs-1whd-vsm-s-no-plugin-for-type-doesn-t-name.md) bug, done: vsm's 'no plugin for type' doesn't name the package to install
<!-- /dsm:items -->
